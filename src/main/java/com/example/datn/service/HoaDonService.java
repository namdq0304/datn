package com.example.datn.service;

import com.example.datn.dto.hoadon.*;
import com.example.datn.entity.*;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Quản lý hóa đơn & thanh toán — phục vụ tab "Quản lý hóa đơn" (HoaDonController, /api/hoa-don).
 *
 * Trạng thái dùng ở màn này:
 *   0 Chờ thanh toán, 1 Đã thanh toán, 2 Đang chuẩn bị,
 *   3 Đang giao, 4 Giao thất bại, 5 Hoàn thành, 6 Đã hủy, 7 Chờ xác nhận (chỉ đơn online)
 *
 * Đơn online (COD) đi theo ONLINE_TIEP_THEO: 7 → 2 → 3 → 5, hoặc 3 → 4 (giao thất bại - hoàn hàng, cộng lại kho,
 * trạng thái cuối); hủy được trước khi giao (không hủy ở 3, 4, 5).
 * Hoàn thành đơn online yêu cầu đã ghi nhận đủ tiền (COD thu khi giao).
 */
@Service
@RequiredArgsConstructor
public class HoaDonService {

    public static final int CHO_THANH_TOAN = 0, DA_THANH_TOAN = 1, DANG_CHUAN_BI = 2,
            DANG_GIAO = 3, GIAO_THAT_BAI = 4, HOAN_THANH = 5, DA_HUY = 6, CHO_XAC_NHAN = 7,
            GIAO_THAT_BAI_KHONG_HOAN = 8;

    /** Bước tiếp theo hợp lệ của đơn online (không gồm hủy — hủy đi luồng riêng). */
    private static final Map<Integer, Set<Integer>> ONLINE_TIEP_THEO = Map.of(
            CHO_XAC_NHAN, Set.of(DANG_CHUAN_BI),
            DANG_CHUAN_BI, Set.of(DANG_GIAO),
            DANG_GIAO, Set.of(HOAN_THANH, GIAO_THAT_BAI, GIAO_THAT_BAI_KHONG_HOAN));
    // GIAO_THAT_BAI: hàng hoàn về shop + cộng lại tồn kho, là trạng thái cuối.
    // GIAO_THAT_BAI_KHONG_HOAN: hàng mất/hư/khách không trả lại, KHÔNG cộng lại kho, là trạng thái cuối.

    private final HoaDonRepository hoaDonRepo;
    private final HoaDonChiTietRepository chiTietRepo;
    private final ChiTietThanhToanRepository thanhToanRepo;
    private final HinhThucThanhToanRepository hinhThucRepo;
    private final LichSuHoaDonRepository lichSuRepo;
    private final SanPhamChiTietRepository sanPhamChiTietRepo;
    private final KhachHangRepository khachHangRepo;
    private final NhanVienRepository nhanVienRepo;
    private final MaHoaDonGenerator maHoaDonGenerator;
    private final KhuyenMaiService khuyenMaiService;
    private final GiaService giaService;
    private final HinhAnhRepository hinhAnhRepo;

    // ─────────────────────────────────────────────── Tạo hóa đơn

    @Transactional
    public HoaDonResponse taoHoaDon(TaoHoaDonRequest req, String emailNhanVien) {
        NhanVienEntity nv = nhanVienRepo.findByEmail(emailNhanVien)
                .orElseThrow(() -> new AccessDeniedException("Tài khoản không phải nhân viên"));
        if (req.khachHangId() != null && !khachHangRepo.existsById(req.khachHangId()))
            throw new NotFoundException("Không tìm thấy khách hàng");

        // TreeMap: khóa biến thể theo thứ tự id tăng dần → tránh deadlock với giao dịch khác
        Map<Long, Integer> soLuongTheoId = new TreeMap<>();
        for (var item : req.sanPham()) soLuongTheoId.merge(item.chiTietSanPhamId(), item.soLuong(), Integer::sum);

        BigDecimal tong = BigDecimal.ZERO;
        List<SanPhamChiTietEntity> variants = new ArrayList<>();
        for (var e : soLuongTheoId.entrySet()) {
            SanPhamChiTietEntity spct = sanPhamChiTietRepo.findDangBanForUpdate(e.getKey())
                    .orElseThrow(() -> new NotFoundException("Không tìm thấy sản phẩm chi tiết ID " + e.getKey()));
            if (spct.getSoLuong() == null || spct.getSoLuong() < e.getValue())
                throw new BadRequestException("Sản phẩm " + spct.getMaChiTiet() + " không đủ tồn kho");
            tong = tong.add(giaBan(spct).multiply(BigDecimal.valueOf(e.getValue())));
            variants.add(spct);
        }
        BigDecimal giam = req.tienGiam() == null ? BigDecimal.ZERO : req.tienGiam();
        if (giam.compareTo(tong) > 0) throw new BadRequestException("Tiền giảm không được lớn hơn tổng tiền");

        HoaDonEntity hd = hoaDonRepo.save(HoaDonEntity.builder()
                .maHoaDon(maHoaDonGenerator.sinh(MaHoaDonGenerator.PREFIX_HOA_DON))
                .khachHangId(req.khachHangId())
                .nhanVienId(nv.getId())
                .tongTien(tong).tienGiam(giam).thanhTien(tong.subtract(giam))
                .trangThai(CHO_THANH_TOAN)
                .build());

        for (SanPhamChiTietEntity spct : variants) {
            int sl = soLuongTheoId.get(spct.getId());
            BigDecimal gia = giaBan(spct);
            chiTietRepo.save(HoaDonChiTietEntity.chupGia(hd, spct, sl, gia));
            spct.setSoLuong(spct.getSoLuong() - sl);
            sanPhamChiTietRepo.save(spct);
        }
        ghiLichSu(hd, nv.getId(), null, CHO_THANH_TOAN, "Tạo hóa đơn");
        return toResponse(hd, null, null);
    }

    // ─────────────────────────────────────────────── Xem

    @Transactional(readOnly = true)
    public List<HoaDonResponse> danhSach() {
        List<HoaDonEntity> list = hoaDonRepo.findAllByOrderByNgayTaoDesc();
        // Nạp tên khách hàng / nhân viên 1 lần cho cả danh sách (tránh N+1)
        Map<Long, String> tenKh = khachHangRepo.findAllById(list.stream().map(HoaDonEntity::getKhachHangId)
                        .filter(Objects::nonNull).collect(Collectors.toSet())).stream()
                .collect(Collectors.toMap(KhachHangEntity::getId, k -> Objects.toString(k.getHoTen(), "")));
        Map<Long, String> tenNv = nhanVienRepo.findAllById(list.stream().map(HoaDonEntity::getNhanVienId)
                        .filter(Objects::nonNull).collect(Collectors.toSet())).stream()
                .collect(Collectors.toMap(NhanVienEntity::getId, n -> Objects.toString(n.getHoTen(), "")));
        return list.stream().map(hd -> toResponse(hd, tenKh, tenNv, false)).toList();
    }

    @Transactional(readOnly = true)
    public HoaDonResponse chiTiet(Integer id) {
        return toResponse(layHoaDon(id), null, null);
    }

    // ─────────────────────────────────────────────── Trạng thái / hủy

    @Transactional
    public HoaDonResponse capNhatTrangThai(Integer id, CapNhatTrangThaiRequest req, String email) {
        int moi = req.trangThai();
        if (moi < 0 || moi > 8) throw new BadRequestException("Trạng thái hóa đơn không hợp lệ");
        // Chuyển sang "Đã hủy" phải đi qua luồng hủy để hoàn kho
        if (moi == DA_HUY) return huyHoaDon(id, email, req.lyDo());

        HoaDonEntity hd = layHoaDon(id);
        int cu = trangThai(hd);
        if (cu == DA_HUY) throw new BadRequestException("Hóa đơn đã hủy");
        if (cu == GIAO_THAT_BAI) throw new BadRequestException("Đơn đã giao thất bại và hoàn hàng, không thể thao tác tiếp");
        if (cu == GIAO_THAT_BAI_KHONG_HOAN) throw new BadRequestException("Đơn đã giao thất bại (không hoàn hàng), không thể thao tác tiếp");
        if (hd.laDonGiaoHang()) {
            if (!ONLINE_TIEP_THEO.getOrDefault(cu, Set.of()).contains(moi))
                throw new BadRequestException("Không thể chuyển đơn online từ \"" + tenTrangThai(cu)
                        + "\" sang \"" + tenTrangThai(moi) + "\"");
            if (moi == HOAN_THANH) ghiNhanTienCodConLai(hd);
            if (moi == GIAO_THAT_BAI) hoanKhoVaKhuyenMai(hd);
            // GIAO_THAT_BAI_KHONG_HOAN: KHÔNG hoàn kho, chỉ đánh dấu trạng thái cuối
        } else {
            if (moi == GIAO_THAT_BAI) throw new BadRequestException("Trạng thái \"Giao thất bại\" chỉ dùng cho đơn online");
            if (moi == GIAO_THAT_BAI_KHONG_HOAN) throw new BadRequestException("Trạng thái \"Giao thất bại - Không hoàn hàng\" chỉ dùng cho đơn online");
            if (moi == CHO_XAC_NHAN) throw new BadRequestException("Trạng thái \"Chờ xác nhận\" chỉ dùng cho đơn online");
            if (cu == CHO_THANH_TOAN && moi != CHO_THANH_TOAN)
                throw new BadRequestException("Hóa đơn chưa thanh toán");
        }

        hd.setTrangThai(moi);
        hoaDonRepo.save(hd);
        ghiLichSu(hd, timNhanVienId(email), cu, moi, req.lyDo());
        return toResponse(hd, null, null);
    }

    @Transactional
    public HoaDonResponse huyHoaDon(Integer id, String email, String lyDo) {
        HoaDonEntity hd = layHoaDon(id);
        int cu = trangThai(hd);
        if (cu == DA_HUY) throw new BadRequestException("Hóa đơn đã được hủy");
        // Hóa đơn tại quầy thanh toán xong lưu trạng thái 3 (quy ước cũ) = đã hoàn thành → cũng không được hủy
        if (cu == HOAN_THANH || (!hd.laDonGiaoHang() && cu == DANG_GIAO))
            throw new BadRequestException("Không thể hủy hóa đơn đã hoàn thành");
        // Đơn online đã bàn giao vận chuyển → không hủy; giao không được thì chuyển "Giao thất bại - Hoàn hàng"
        if (cu == DANG_GIAO)
            throw new BadRequestException("Đơn đang giao, không thể hủy. Nếu giao không thành công hãy chuyển \"Giao thất bại - Hoàn hàng\"");
        if (cu == GIAO_THAT_BAI) throw new BadRequestException("Đơn đã giao thất bại và hoàn hàng, không thể hủy");
        if (cu == GIAO_THAT_BAI_KHONG_HOAN) throw new BadRequestException("Đơn đã giao thất bại (không hoàn hàng), không thể hủy");

        hoanKhoVaKhuyenMai(hd);
        hd.setTrangThai(DA_HUY);
        hoaDonRepo.save(hd);
        ghiLichSu(hd, timNhanVienId(email), cu, DA_HUY, lyDo == null ? "Hủy hóa đơn" : lyDo);
        return toResponse(hd, null, null);
    }

    /** Cộng lại tồn kho các dòng hàng của hóa đơn + trả lại 1 lượt khuyến mãi đã dùng (khi hủy / giao thất bại). */
    private void hoanKhoVaKhuyenMai(HoaDonEntity hd) {
        // Khóa dòng theo thứ tự id để không mất cập nhật khi POS đang bán cùng biến thể
        List<HoaDonChiTietEntity> dsChiTiet = chiTietRepo.findByHoaDon_Id(hd.getId()).stream()
                .filter(ct -> ct.getChiTietSanPham() != null)
                .sorted(Comparator.comparing(ct -> ct.getChiTietSanPham().getId()))
                .toList();
        for (HoaDonChiTietEntity ct : dsChiTiet) {
            SanPhamChiTietEntity spct = sanPhamChiTietRepo.findByIdForUpdate(ct.getChiTietSanPham().getId())
                    .orElse(null);
            if (spct == null) continue;
            spct.setSoLuong((spct.getSoLuong() == null ? 0 : spct.getSoLuong()) + ct.getSoLuong());
            sanPhamChiTietRepo.save(spct);
        }
        khuyenMaiService.hoanLuot(hd.getKhuyenMaiId());
    }

    // ─────────────────────────────────────────────── Thanh toán

    @Transactional
    public ThanhToanResponse thanhToan(Integer hoaDonId, ThanhToanRequest req) {
        HoaDonEntity hd = layHoaDon(hoaDonId);
        int cu = trangThai(hd);
        if (cu == DA_HUY) throw new BadRequestException("Hóa đơn đã hủy");
        if (cu == HOAN_THANH) throw new BadRequestException("Hóa đơn đã hoàn thành");
        if (cu == GIAO_THAT_BAI) throw new BadRequestException("Đơn đã giao thất bại và hoàn hàng");
        if (cu == GIAO_THAT_BAI_KHONG_HOAN) throw new BadRequestException("Đơn đã giao thất bại (không hoàn hàng)");

        HinhThucThanhToanEntity hinhThuc = hinhThucRepo.findById(req.hinhThucThanhToanId())
                .filter(x -> !Boolean.FALSE.equals(x.getTrangThai()))
                .orElseThrow(() -> new NotFoundException("Hình thức thanh toán không tồn tại hoặc đã khóa"));
        if (VnPayThanhToanService.MA_HINH_THUC.equals(hinhThuc.getMaHinhThuc()))
            throw new BadRequestException("VNPay chỉ thanh toán qua cổng VNPay ở màn Bán hàng POS");
        if (hd.laDonOnline() && cu == CHO_THANH_TOAN)
            throw new BadRequestException("Đơn online đang chờ khách thanh toán trước — dùng nút \"Xác nhận đã nhận chuyển khoản\" (VietQR) hoặc chờ VNPay");

        BigDecimal thanhTien = nz(hd.getThanhTien());
        BigDecimal daTra = tongDaThanhToan(hoaDonId);
        BigDecimal conLai = thanhTien.subtract(daTra);
        if (req.soTien().compareTo(conLai) > 0)
            throw new BadRequestException("Số tiền thanh toán vượt quá số tiền còn phải trả: " + conLai);

        ChiTietThanhToanEntity tt = thanhToanRepo.save(ChiTietThanhToanEntity.builder()
                .hoaDon(hd).hinhThuc(hinhThuc).soTien(req.soTien())
                .maGiaoDich(req.maGiaoDich()).trangThai(1).build());

        if (daTra.add(req.soTien()).compareTo(thanhTien) >= 0 && cu == CHO_THANH_TOAN) {
            hd.setTrangThai(DA_THANH_TOAN);
            hoaDonRepo.save(hd);
            ghiLichSu(hd, hd.getNhanVienId(), cu, DA_THANH_TOAN, "Thanh toán đủ hóa đơn");
        }
        return toThanhToanResponse(tt);
    }

    /**
     * Hoàn thành đơn online = mặc định đã thu đủ tiền: số tiền còn thiếu (COD shipper thu khi giao)
     * được ghi nhận tự động bằng hình thức Tiền mặt.
     */
    private void ghiNhanTienCodConLai(HoaDonEntity hd) {
        BigDecimal conLai = nz(hd.getThanhTien()).subtract(tongDaThanhToan(hd.getId()));
        if (conLai.signum() <= 0) return;
        HinhThucThanhToanEntity tienMat = hinhThucRepo.findByMaHinhThuc("TIEN_MAT")
                .orElseThrow(() -> new NotFoundException("Chưa có hình thức thanh toán Tiền mặt"));
        thanhToanRepo.save(ChiTietThanhToanEntity.builder()
                .hoaDon(hd).hinhThuc(tienMat).soTien(conLai)
                .maGiaoDich("COD-" + hd.getMaHoaDon()).trangThai(1).build());
    }

    @Transactional(readOnly = true)
    public List<ThanhToanResponse> lichSuThanhToan(Integer hoaDonId) {
        layHoaDon(hoaDonId);
        return thanhToanRepo.findByHoaDon_IdOrderByNgayThanhToanDesc(hoaDonId).stream()
                .map(this::toThanhToanResponse).toList();
    }

    @Transactional(readOnly = true)
    public List<Map<String, Object>> danhSachHinhThuc() {
        return hinhThucRepo.findByTrangThaiTrue().stream()
                .filter(x -> !VnPayThanhToanService.MA_HINH_THUC.equals(x.getMaHinhThuc())) // VNPay phải qua cổng
                .map(x -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", x.getId());
            m.put("maHinhThuc", x.getMaHinhThuc());
            m.put("tenHinhThuc", x.getTenHinhThuc());
            m.put("moTa", x.getMoTa());
            return m;
        }).toList();
    }

    // ─────────────────────────────────────────────── helpers

    private HoaDonEntity layHoaDon(Integer id) {
        return hoaDonRepo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy hóa đơn"));
    }

    private static String tenTrangThai(int tt) {
        return switch (tt) {
            case CHO_THANH_TOAN -> "Chờ thanh toán";
            case DA_THANH_TOAN -> "Đã thanh toán";
            case DANG_CHUAN_BI -> "Đang chuẩn bị";
            case DANG_GIAO -> "Đang giao";
            case GIAO_THAT_BAI -> "Giao thất bại - Hoàn hàng";
            case HOAN_THANH -> "Hoàn thành";
            case DA_HUY -> "Đã hủy";
            case CHO_XAC_NHAN -> "Chờ xác nhận";
            case GIAO_THAT_BAI_KHONG_HOAN -> "Giao thất bại - Không hoàn hàng";
            default -> String.valueOf(tt);
        };
    }

    private static int trangThai(HoaDonEntity hd) {
        return hd.getTrangThai() == null ? CHO_THANH_TOAN : hd.getTrangThai();
    }

    private static BigDecimal nz(BigDecimal v) {
        return v == null ? BigDecimal.ZERO : v;
    }

    private Long timNhanVienId(String email) {
        return email == null ? null : nhanVienRepo.findByEmail(email).map(NhanVienEntity::getId).orElse(null);
    }

    /** Giá khách trả = giá bán biến thể sau sale theo sản phẩm (GiaService) — không nhận giá từ FE. */
    private BigDecimal giaBan(SanPhamChiTietEntity x) {
        if (x.getGiaBan() != null) return giaService.giaHieuLuc(x);
        throw new BadRequestException("Sản phẩm " + x.getMaChiTiet() + " chưa được thiết lập giá bán");
    }

    private BigDecimal tongDaThanhToan(Integer hoaDonId) {
        return thanhToanRepo.findByHoaDon_Id(hoaDonId).stream()
                .filter(x -> Objects.equals(x.getTrangThai(), 1))
                .map(ChiTietThanhToanEntity::getSoTien).filter(Objects::nonNull)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    private void ghiLichSu(HoaDonEntity hd, Long nhanVienId, Integer cu, Integer moi, String lyDo) {
        lichSuRepo.save(LichSuHoaDonEntity.builder().hoaDon(hd).nhanVienId(nhanVienId)
                .trangThaiCu(cu).trangThaiMoi(moi).lyDo(lyDo).thoiGian(LocalDateTime.now()).build());
    }

    private HoaDonResponse toResponse(HoaDonEntity hd, Map<Long, String> tenKh, Map<Long, String> tenNv) {
        return toResponse(hd, tenKh, tenNv, true);
    }

    /**
     * tenKh / tenNv: map tên nạp sẵn (danh sách); null → tự tra (chi tiết 1 hóa đơn).
     * day = true: kèm ảnh sản phẩm + lịch sử trạng thái (API chi tiết / đơn của tôi); danh sách admin để false cho nhẹ.
     */
    private HoaDonResponse toResponse(HoaDonEntity hd, Map<Long, String> tenKh, Map<Long, String> tenNv, boolean day) {
        List<HoaDonChiTietEntity> dsCt = chiTietRepo.findByHoaDon_Id(hd.getId());
        Map<Long, String> anh = new HashMap<>();
        if (day) {
            Set<Long> spIds = new HashSet<>();
            dsCt.forEach(ct -> {
                SanPhamChiTietEntity sp = ct.getChiTietSanPham();
                if (sp != null && sp.getSanPham() != null) spIds.add(sp.getSanPham().getId());
            });
            if (!spIds.isEmpty())
                hinhAnhRepo.findAnhDaiDienSanPham(spIds).forEach(a -> anh.putIfAbsent(a.getSanPhamId(), a.getUrlAnh()));
        }
        List<HoaDonResponse.ChiTietResponse> ds = dsCt.stream().map(ct -> {
            SanPhamChiTietEntity sp = ct.getChiTietSanPham();
            if (sp == null) return new HoaDonResponse.ChiTietResponse(ct.getId(), null, "", "", "", "",
                    ct.getSoLuong(), ct.getDonGia(), ct.getThanhTien(), null, "", null);
            SanPhamEntity sanPham = sp.getSanPham();
            Long spId = sanPham == null ? null : sanPham.getId();
            return new HoaDonResponse.ChiTietResponse(ct.getId(), sp.getId(), sp.getMaChiTiet(),
                    sanPham == null ? "" : sanPham.getTenSanPham(),
                    sp.getMauSac() == null ? "" : sp.getMauSac().getTenMau(),
                    sp.getKichThuoc() == null ? "" : sp.getKichThuoc().getTenKichThuoc(),
                    ct.getSoLuong(), ct.getDonGia(), ct.getThanhTien(),
                    spId, sanPham == null ? "" : sanPham.getMaSanPham(), spId == null ? null : anh.get(spId));
        }).toList();

        Long khId = hd.getKhachHangId();
        String tenKhachHang = khId == null ? "Khách vãng lai"
                : ten(tenKh, khId, id -> khachHangRepo.findById(id).map(KhachHangEntity::getHoTen).orElse(""));
        Long nvId = hd.getNhanVienId();
        String tenNhanVien = nvId == null ? ""
                : ten(tenNv, nvId, id -> nhanVienRepo.findById(id).map(NhanVienEntity::getHoTen).orElse(""));

        BigDecimal thanhTien = nz(hd.getThanhTien());
        BigDecimal daTra = tongDaThanhToan(hd.getId());
        BigDecimal conLai = thanhTien.subtract(daTra).max(BigDecimal.ZERO);
        return new HoaDonResponse(hd.getId(), hd.getMaHoaDon(), khId, tenKhachHang, nvId, tenNhanVien,
                hd.getNgayTao(), hd.getTongTien(), hd.getTienGiam(), thanhTien, daTra, conLai,
                hd.getTrangThai(), ds,
                hd.getLoaiHoaDon(), hd.getTenNguoiNhan(), hd.getSdtNguoiNhan(), hd.getDiaChiGiao(),
                hd.getGhiChu(), hd.getPhiVanChuyen(), hd.getPhuongThucThanhToan(),
                day ? lichSu(hd) : List.of());
    }

    /** Lịch sử trạng thái tăng dần theo thời gian. Hóa đơn tại quầy: trạng thái 3 = Hoàn thành (quy ước POS). */
    private List<HoaDonResponse.LichSuResponse> lichSu(HoaDonEntity hd) {
        List<LichSuHoaDonEntity> ds = lichSuRepo.findByHoaDon_IdOrderByIdAsc(hd.getId());
        if (ds.isEmpty()) {
            // Hóa đơn cũ (trước khi POS ghi lịch sử): hiện 1 mốc từ ngày tạo + trạng thái hiện tại
            int tt = trangThai(hd);
            String ten = (!hd.laDonGiaoHang() && tt == DANG_GIAO) ? "Hoàn thành" : tenTrangThai(tt);
            return List.of(new HoaDonResponse.LichSuResponse(null, null, tt, ten,
                    hd.laDonOnline() ? "Tạo đơn hàng" : "Tạo hóa đơn bán tại quầy", hd.getNgayTao(),
                    hd.getNhanVienId() == null ? null
                            : nhanVienRepo.findById(hd.getNhanVienId()).map(NhanVienEntity::getHoTen).orElse(null)));
        }
        Map<Long, String> tenNv = new HashMap<>();
        return ds.stream().map(x -> {
            Integer moi = x.getTrangThaiMoi();
            String ten = moi == null ? "" : (!hd.laDonGiaoHang() && moi == DANG_GIAO) ? "Hoàn thành" : tenTrangThai(moi);
            String nguoi = x.getNhanVienId() == null ? null : tenNv.computeIfAbsent(x.getNhanVienId(),
                    id -> nhanVienRepo.findById(id).map(NhanVienEntity::getHoTen).orElse(null));
            return new HoaDonResponse.LichSuResponse(x.getId(), x.getTrangThaiCu(), moi, ten,
                    x.getLyDo(), x.getThoiGian(), nguoi);
        }).toList();
    }

    private static String ten(Map<Long, String> cache, Long id, Function<Long, String> tra) {
        return cache != null ? cache.getOrDefault(id, "") : tra.apply(id);
    }

    private ThanhToanResponse toThanhToanResponse(ChiTietThanhToanEntity x) {
        HinhThucThanhToanEntity ht = x.getHinhThuc();
        return new ThanhToanResponse(x.getId(), x.getHoaDon().getId(), x.getHoaDon().getMaHoaDon(),
                ht == null ? null : ht.getId(), ht == null ? "" : ht.getTenHinhThuc(),
                x.getSoTien(), x.getNgayThanhToan(), x.getMaGiaoDich(), x.getTrangThai());
    }
}
