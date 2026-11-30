package com.example.datn.service;

import com.example.datn.dto.diachi.DiaChiResponse;
import com.example.datn.dto.hoadon.DatHangOnlineRequest;
import com.example.datn.dto.hoadon.HoaDonResponse;
import com.example.datn.entity.*;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Đơn hàng online của khách đang đăng nhập (DonHangController, /api/don-hang).
 *
 * Đặt hàng: lấy giỏ hàng trên server → khóa + kiểm tồn kho → tạo HOA_DON (loai_hoa_don = ONLINE,
 * trang_thai = 7 Chờ xác nhận) + HOA_DON_CHI_TIET → trừ kho → xóa giỏ.
 * - COD: đơn vào thẳng 7; nhân viên ghi nhận tiền ở màn Quản lý hóa đơn khi giao xong.
 * - VNPay / VietQR: đơn ở 0 (Chờ thanh toán, đã giữ hàng) → thanh toán xong sang 7 (ThanhToanOnlineService).
 * Hủy (khách hoặc admin) đi qua HoaDonService.huyHoaDon → hoàn kho.
 */
@Service
@RequiredArgsConstructor
public class DonHangOnlineService {

    public static final String PHUONG_THUC_COD = ThanhToanOnlineService.TEN_COD;

    /** Kết quả đặt hàng: đơn + thông tin để thanh toán trước (null nếu COD). */
    public record KetQuaDatHang(HoaDonResponse donHang, Map<String, Object> thanhToan) {}

    private final HoaDonRepository hoaDonRepo;
    private final HoaDonChiTietRepository chiTietRepo;
    private final SanPhamChiTietRepository sanPhamChiTietRepo;
    private final GioHangRepository gioHangRepo;
    private final KhachHangRepository khachHangRepo;
    private final DiaChiKhachHangRepository diaChiRepo;
    private final LichSuHoaDonRepository lichSuRepo;
    private final MaHoaDonGenerator maHoaDonGenerator;
    private final HoaDonService hoaDonService;
    private final GiaService giaService;
    private final PhiVanChuyenService phiVanChuyenService;
    private final ThanhToanOnlineService thanhToanOnline;
    private final KhuyenMaiService khuyenMaiService;

    @Transactional
    public KetQuaDatHang datHang(DatHangOnlineRequest req, String ipKhach) {
        KhachHangEntity kh = khachHangHienTai();

        // ── Người nhận / địa chỉ
        String ten, sdt, diaChi, tinhNhan, phuongNhan;
        if (req.diaChiId() != null) {
            DiaChiKhachHangEntity dc = diaChiRepo.findById(req.diaChiId())
                    .filter(d -> Objects.equals(d.getKhachHangId(), kh.getId()))
                    .orElseThrow(() -> new NotFoundException("Không tìm thấy địa chỉ nhận hàng"));
            ten = dc.getNguoiNhan();
            sdt = dc.getSdt();
            diaChi = DiaChiResponse.of(dc).diaChiDayDu();
            tinhNhan = dc.getTinhThanh();
            phuongNhan = dc.getPhuongXa();
        } else {
            ten = trim(req.tenNguoiNhan());
            sdt = trim(req.sdtNguoiNhan());
            diaChi = trim(req.diaChiGiao());
            if (ten.isEmpty() || sdt.isEmpty() || diaChi.isEmpty())
                throw new BadRequestException("Vui lòng nhập đủ tên người nhận, số điện thoại và địa chỉ giao hàng");
            // Tỉnh / phường để tính phí ship: FE gửi riêng; thiếu thì tách từ chuỗi địa chỉ (phần cuối = tỉnh)
            String[] tp = PhiVanChuyenService.tachTinhPhuong(diaChi);
            tinhNhan = !trim(req.tinhThanh()).isEmpty() ? trim(req.tinhThanh()) : tp[0];
            phuongNhan = !trim(req.phuongXa()).isEmpty() ? trim(req.phuongXa()) : tp[1];
        }

        // COD | VNPAY | VIETQR
        String pt = ThanhToanOnlineService.chuanPhuongThuc(req.phuongThucThanhToan());
        boolean traTruoc = !ThanhToanOnlineService.PT_COD.equals(pt);

        // ── Giỏ hàng trên server (gộp theo biến thể; TreeMap = khóa theo id tăng dần, tránh deadlock)
        Integer khIdInt = kh.getId().intValue();
        List<GioHangEntity> gio = gioHangRepo.findByKhachHangIdAndTrangThaiTrue(khIdInt);
        if (gio.isEmpty()) throw new BadRequestException("Giỏ hàng của bạn đang trống");
        Map<Long, Integer> soLuongTheoId = new TreeMap<>();
        for (GioHangEntity g : gio) {
            if (g.getChiTietSanPhamId() == null || g.getSoLuong() == null || g.getSoLuong() <= 0) continue;
            soLuongTheoId.merge(g.getChiTietSanPhamId().longValue(), g.getSoLuong(), Integer::sum);
        }
        if (soLuongTheoId.isEmpty()) throw new BadRequestException("Giỏ hàng của bạn đang trống");

        BigDecimal tong = BigDecimal.ZERO;
        List<SanPhamChiTietEntity> variants = new ArrayList<>();
        for (var e : soLuongTheoId.entrySet()) {
            SanPhamChiTietEntity spct = sanPhamChiTietRepo.findDangBanForUpdate(e.getKey())
                    .orElseThrow(() -> new BadRequestException(
                            "Có sản phẩm trong giỏ đã ngừng bán, vui lòng xóa khỏi giỏ hàng"));
            int ton = spct.getSoLuong() == null ? 0 : spct.getSoLuong();
            if (ton < e.getValue())
                throw new BadRequestException("Sản phẩm " + tenBienThe(spct) + " chỉ còn " + ton + " đôi trong kho");
            if (spct.getGiaBan() == null)
                throw new BadRequestException("Sản phẩm " + tenBienThe(spct) + " chưa có giá bán");
            tong = tong.add(giaService.giaHieuLuc(spct).multiply(BigDecimal.valueOf(e.getValue())));
            variants.add(spct);
        }

        // Giá vừa đổi trong lúc khách đang xem giỏ → không tự tính tiền mới, báo khách kiểm tra lại (như Shopee)
        if (req.tongTienDuKien() != null && req.tongTienDuKien().compareTo(tong) != 0) {
            throw new com.example.datn.exception.ConflictException("Giá một số sản phẩm vừa thay đổi (tổng mới: "
                    + String.format("%,.0f", tong).replace(',', '.') + "đ). Vui lòng kiểm tra lại giỏ hàng trước khi đặt.");
        }

        // ── Voucher: khóa dòng + kiểm tra hợp lệ + trừ 1 lượt (hủy đơn → HoaDonService.huyHoaDon hoàn lượt)
        KhuyenMaiEntity khuyenMai = null;
        BigDecimal tienGiam = BigDecimal.ZERO;
        if (!trim(req.maKhuyenMai()).isEmpty()) {
            khuyenMai = khuyenMaiService.apDung(req.maKhuyenMai(), tong);
            tienGiam = khuyenMaiService.tinhTienGiam(khuyenMai, tong);
        }

        // ── Phí vận chuyển (server tự tính: bảng phí theo vùng hoặc báo giá GHN; freeship theo tiền hàng)
        int soDoi = soLuongTheoId.values().stream().mapToInt(Integer::intValue).sum();
        var phi = phiVanChuyenService.tinh(tinhNhan, phuongNhan, tong, soDoi);
        BigDecimal phiShip = phi.phiVanChuyen();
        if (req.phiVanChuyenDuKien() != null && req.phiVanChuyenDuKien().compareTo(phiShip) != 0) {
            throw new com.example.datn.exception.ConflictException("Phí vận chuyển đã thay đổi (mới: "
                    + String.format("%,.0f", phiShip).replace(',', '.') + "đ). Vui lòng kiểm tra lại trước khi đặt.");
        }

        // Ngưỡng freeship xét theo tiền hàng trước giảm giá; khách trả = tiền hàng - giảm giá + phí ship
        BigDecimal thanhTien = tong.subtract(tienGiam).add(phiShip);
        thanhToanOnline.kiemTraTruocKhiDat(pt, thanhTien);
        int trangThaiDau = traTruoc ? HoaDonService.CHO_THANH_TOAN : HoaDonService.CHO_XAC_NHAN;

        HoaDonEntity hd = hoaDonRepo.save(HoaDonEntity.builder()
                .maHoaDon(maHoaDonGenerator.sinh(MaHoaDonGenerator.PREFIX_ONLINE))
                .khachHangId(kh.getId())
                .tongTien(tong)
                .khuyenMaiId(khuyenMai == null ? null : khuyenMai.getId())
                .tienGiam(tienGiam)
                .phiVanChuyen(phiShip)
                .thanhTien(thanhTien)
                .trangThai(trangThaiDau)
                .loaiHoaDon(HoaDonEntity.LOAI_ONLINE)
                .tenNguoiNhan(ten)
                .sdtNguoiNhan(sdt)
                .diaChiGiao(diaChi)
                .ghiChu(trim(req.ghiChu()).isEmpty() ? null : trim(req.ghiChu()))
                .phuongThucThanhToan(ThanhToanOnlineService.tenPhuongThuc(pt))
                .build());

        for (SanPhamChiTietEntity spct : variants) {
            int sl = soLuongTheoId.get(spct.getId());
            chiTietRepo.save(HoaDonChiTietEntity.chupGia(hd, spct, sl, giaService.giaHieuLuc(spct)));
            spct.setSoLuong(spct.getSoLuong() - sl);
            sanPhamChiTietRepo.save(spct);
        }
        gioHangRepo.clearByKhachHang(khIdInt);
        lichSuRepo.save(LichSuHoaDonEntity.builder().hoaDon(hd).trangThaiCu(null)
                .trangThaiMoi(trangThaiDau)
                .lyDo((traTruoc ? "Khách đặt hàng online - chờ thanh toán " + ThanhToanOnlineService.tenPhuongThuc(pt) : "Khách đặt hàng online")
                        + (khuyenMai == null ? "" : " - voucher " + khuyenMai.getMaKhuyenMai()))
                .thoiGian(LocalDateTime.now()).build());

        // Trả trước: ghi giao dịch chờ + link VNPay / mã VietQR (lỗi → rollback cả đơn, không giữ hàng)
        Map<String, Object> thanhToan = traTruoc ? thanhToanOnline.batDauThanhToan(hd, pt, ipKhach) : null;
        return new KetQuaDatHang(hoaDonService.chiTiet(hd.getId()), thanhToan);
    }

    @Transactional(readOnly = true)
    public List<HoaDonResponse> donCuaToi() {
        KhachHangEntity kh = khachHangHienTai();
        return hoaDonRepo.findByKhachHangIdAndLoaiHoaDonOrderByNgayTaoDesc(kh.getId(), HoaDonEntity.LOAI_ONLINE)
                .stream().map(hd -> hoaDonService.chiTiet(hd.getId())).toList();
    }

    /** Trạng thái thanh toán trước của đơn (trang QR / kết quả VNPay hỏi định kỳ). */
    @Transactional(readOnly = true)
    public Map<String, Object> thanhToanCuaDon(Integer id) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findById(id)
                .filter(h -> Objects.equals(h.getKhachHangId(), kh.getId()) && h.laDonOnline())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        return thanhToanOnline.trangThai(hd);
    }

    /** Thanh toán lại đơn chờ thanh toán (VNPAY | VIETQR) → link VNPay mới / mã QR. */
    @Transactional
    public Map<String, Object> thanhToanLai(Integer id, String phuongThuc, String ipKhach) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(id)
                .filter(h -> Objects.equals(h.getKhachHangId(), kh.getId()) && h.laDonOnline())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        return thanhToanOnline.thanhToanLai(hd, ThanhToanOnlineService.chuanPhuongThuc(phuongThuc), ipKhach);
    }

    /** SANDBOX: giả lập ngân hàng báo đã nhận tiền chuyển khoản cho đơn của khách. */
    @Transactional
    public Map<String, Object> sandboxChuyenKhoan(Integer id) {
        KhachHangEntity kh = khachHangHienTai();
        thanhToanOnline.sandboxGiaLapChuyenKhoan(id, kh.getId());
        return thanhToanOnline.trangThai(hoaDonRepo.findById(id).orElseThrow());
    }

    /** Tìm đơn của khách theo mã (trang kết quả VNPay chỉ có mã đơn). */
    @Transactional(readOnly = true)
    public Map<String, Object> thanhToanTheoMa(String maHoaDon) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findByKhachHangIdAndLoaiHoaDonOrderByNgayTaoDesc(kh.getId(), HoaDonEntity.LOAI_ONLINE).stream()
                .filter(h -> h.getMaHoaDon().equals(maHoaDon)).findFirst()
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        return thanhToanOnline.trangThai(hd);
    }

    /**
     * Khách tự hủy: khi shop chưa xác nhận (7), hoặc đơn trả trước chưa thanh toán (0 —
     * hủy giao dịch chờ, sản phẩm trả về giỏ để đặt lại / đổi phương thức).
     */
    @Transactional
    public HoaDonResponse huyDon(Integer id, String lyDo) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(id)
                .filter(h -> Objects.equals(h.getKhachHangId(), kh.getId()) && h.laDonOnline())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        if (Objects.equals(hd.getTrangThai(), HoaDonService.CHO_THANH_TOAN)) {
            thanhToanOnline.huyChoThanhToan(id, "Khách hủy đơn chưa thanh toán" + (trim(lyDo).isEmpty() ? "" : ": " + trim(lyDo)), null);
            return hoaDonService.chiTiet(id);
        }
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.CHO_XAC_NHAN))
            throw new BadRequestException("Shop đã xác nhận đơn, bạn không thể tự hủy. Vui lòng liên hệ cửa hàng.");
        String lyDoHuy = "Khách hủy đơn" + (trim(lyDo).isEmpty() ? "" : ": " + trim(lyDo));
        return hoaDonService.huyHoaDon(id, null, lyDoHuy.length() > 255 ? lyDoHuy.substring(0, 255) : lyDoHuy);
    }

    // ─────────────────────────────────────────────── helpers

    private KhachHangEntity khachHangHienTai() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return khachHangRepo.findByEmail(email)
                .orElseThrow(() -> new AccessDeniedException("Tài khoản không phải khách hàng"));
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String tenBienThe(SanPhamChiTietEntity x) {
        String ten = x.getSanPham() == null ? x.getMaChiTiet() : x.getSanPham().getTenSanPham();
        String size = x.getKichThuoc() == null ? "" : " size " + x.getKichThuoc().getTenKichThuoc();
        return "\"" + ten + size + "\"";
    }
}
