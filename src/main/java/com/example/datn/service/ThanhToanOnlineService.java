package com.example.datn.service;

import com.example.datn.entity.*;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Thanh toán trước cho đơn online: VNPay (tự xác nhận qua IPN / Return) và VietQR (shop xác nhận khi thấy tiền về).
 *
 * Đơn trả trước: HOA_DON.trang_thai 0 (Chờ thanh toán) — hàng đã được giữ (trừ kho).
 *   Thanh toán xong → 7 (Chờ xác nhận) → luồng giao hàng như COD.
 *   Thất bại / quá hạn / khách hủy → 6 (Đã hủy), hoàn kho, trả sản phẩm lại vào giỏ để khách đặt lại.
 * CHI_TIET_THANH_TOAN của đơn: 0 = chờ, 1 = thành công, 2 = thất bại / hủy.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class ThanhToanOnlineService {

    public static final String PT_COD = "COD", PT_VNPAY = "VNPAY", PT_VIETQR = "VIETQR";
    public static final String TEN_COD = "Thanh toán khi nhận hàng (COD)";
    public static final String TEN_VNPAY = "Thanh toán qua VNPay";
    public static final String TEN_VIETQR = "Chuyển khoản VietQR";
    /** Hình thức thanh toán trong HINH_THUC_THANH_TOAN */
    public static final String HT_VNPAY = "VNPAY", HT_CHUYEN_KHOAN = "CHUYEN_KHOAN";

    private static final int TT_CHO = 0, TT_THANH_CONG = 1, TT_THAT_BAI = 2;

    private final HoaDonRepository hoaDonRepo;
    private final HoaDonChiTietRepository hdctRepo;
    private final ChiTietThanhToanRepository thanhToanRepo;
    private final HinhThucThanhToanRepository hinhThucRepo;
    private final GioHangRepository gioHangRepo;
    private final LichSuHoaDonRepository lichSuRepo;
    private final NhanVienRepository nhanVienRepo;
    private final HoaDonService hoaDonService;
    private final VietQrService vietQrService;
    private final VnPayService vnPayService;

    @Value("${don-online.han-chuyen-khoan-phut:1440}")
    private int hanChuyenKhoanPhut;

    /** Chế độ thử nghiệm thanh toán online: cho giả lập "ngân hàng báo đã nhận tiền" VietQR. TẮT khi chạy thật. */
    @Value("${thanh-toan.sandbox:true}")
    private boolean sandbox;

    public boolean sandbox() { return sandbox; }

    /** Cấu hình hiển thị cho web khách (không lộ bí mật). */
    public Map<String, Object> cauHinhCongKhai() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("sandbox", sandbox);
        m.put("vnpaySandbox", vnPayService.laSandbox());
        m.put("vnpayDaCauHinh", vnPayService.daCauHinh());
        m.put("vnpayHetHanPhut", vnPayService.getHetHanPhut());
        m.put("hanChuyenKhoanPhut", hanChuyenKhoanPhut);
        if (vnPayService.laSandbox()) {
            // Thẻ test công khai của VNPay sandbox (tài liệu VNPay) — chỉ trả khi đang dùng sandbox
            m.put("vnpayTheTest", Map.of("nganHang", "NCB", "soThe", "9704198526191432198",
                    "tenChuThe", "NGUYEN VAN A", "ngayPhatHanh", "07/15", "otp", "123456"));
        }
        return m;
    }

    /**
     * SANDBOX: giả lập webhook ngân hàng báo đã nhận tiền chuyển khoản VietQR (thay cho Casso / SePay khi thử nghiệm).
     * Chỉ chạy khi thanh-toan.sandbox=true; đúng chủ đơn; đơn đang chờ chuyển khoản.
     */
    @Transactional
    public void sandboxGiaLapChuyenKhoan(Integer hoaDonId, Long khachHangId) {
        if (!sandbox) throw new NotFoundException("Chế độ thử nghiệm thanh toán đang tắt");
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(hoaDonId)
                .filter(h -> Objects.equals(h.getKhachHangId(), khachHangId) && h.laDonOnline())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.CHO_THANH_TOAN))
            throw new BadRequestException("Đơn không ở trạng thái chờ thanh toán");
        ChiTietThanhToanEntity tt = giaoDichTraTruoc(hoaDonId);
        if (tt == null || !HT_CHUYEN_KHOAN.equals(tt.getHinhThuc().getMaHinhThuc()) || !Objects.equals(tt.getTrangThai(), TT_CHO))
            throw new BadRequestException("Đơn không có giao dịch chuyển khoản đang chờ");
        String maGd = "SANDBOX-" + System.currentTimeMillis();
        ghiNhanThanhCong(hd, tt, maGd, null, "[SANDBOX] Giả lập ngân hàng báo đã nhận chuyển khoản VietQR - mã GD " + maGd);
    }

    /** "COD" / "VNPAY" / "VIETQR" từ giá trị FE gửi (nhận cả tên hiển thị cũ). */
    public static String chuanPhuongThuc(String s) {
        String x = s == null ? "" : s.trim().toUpperCase(Locale.ROOT);
        if (x.isEmpty() || x.equals(PT_COD) || x.contains("COD") || x.contains("NHẬN HÀNG")) return PT_COD;
        if (x.contains("VNPAY")) return PT_VNPAY;
        if (x.contains("VIETQR") || x.contains("CHUYỂN KHOẢN") || x.contains("CHUYEN KHOAN")) return PT_VIETQR;
        throw new BadRequestException("Phương thức thanh toán không hợp lệ (COD, VNPAY, VIETQR)");
    }

    public static String tenPhuongThuc(String pt) {
        return switch (pt) { case PT_VNPAY -> TEN_VNPAY; case PT_VIETQR -> TEN_VIETQR; default -> TEN_COD; };
    }

    /** Kiểm tra trước khi giữ hàng (VNPay chưa cấu hình → báo lỗi sớm). */
    public void kiemTraTruocKhiDat(String pt, BigDecimal thanhTien) {
        if (PT_VNPAY.equals(pt)) {
            vnPayService.kiemTraCauHinh();
            if (thanhTien.compareTo(VnPayThanhToanService.SO_TIEN_TOI_THIEU) < 0)
                throw new BadRequestException("VNPay chỉ nhận thanh toán từ 5.000đ");
        }
    }

    /**
     * Gọi ngay sau khi tạo hoá đơn trả trước (trạng thái 0): ghi giao dịch chờ + trả thông tin để khách thanh toán.
     * VNPay: paymentUrl; VietQR: ảnh QR (số tiền + nội dung CK = mã đơn) + thông tin tài khoản.
     */
    @Transactional
    public Map<String, Object> batDauThanhToan(HoaDonEntity hd, String pt, String ipKhach) {
        return taoGiaoDich(hd, pt, ipKhach, hd.getMaHoaDon());
    }

    /**
     * Khách thanh toán lại đơn đang "Chờ thanh toán" (lỡ đóng trang VNPay, muốn đổi VNPay ↔ VietQR...).
     * Giao dịch chờ cũ → thất bại; tạo giao dịch mới. VNPay không nhận lại vnp_TxnRef đã dùng → mã R2, R3...
     * Không cho kéo dài quá hạn chuyển khoản tính từ lúc đặt đơn.
     */
    @Transactional
    public Map<String, Object> thanhToanLai(HoaDonEntity hd, String pt, String ipKhach) {
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.CHO_THANH_TOAN))
            throw new BadRequestException("Đơn không ở trạng thái chờ thanh toán");
        if (PT_COD.equals(pt)) throw new BadRequestException("Đơn đã chọn thanh toán trước — chọn VNPay hoặc VietQR");
        if (hd.getNgayTao() != null && hd.getNgayTao().plusMinutes(hanChuyenKhoanPhut).isBefore(LocalDateTime.now()))
            throw new BadRequestException("Đơn đã quá hạn thanh toán, vui lòng đặt lại");
        kiemTraTruocKhiDat(pt, hd.getThanhTien());

        List<ChiTietThanhToanEntity> cu = thanhToanRepo.findByHoaDon_Id(hd.getId());
        if (cu.stream().anyMatch(t -> Objects.equals(t.getTrangThai(), TT_THANH_CONG) && laTraTruoc(t)))
            throw new BadRequestException("Đơn đã được thanh toán");
        for (ChiTietThanhToanEntity t : cu) {
            if (laTraTruoc(t) && Objects.equals(t.getTrangThai(), TT_CHO)) {
                t.setTrangThai(TT_THAT_BAI);          // lần thử trước bị thay thế
                thanhToanRepo.save(t);
            }
        }
        long soLanVnPay = cu.stream().filter(t -> t.getHinhThuc() != null && HT_VNPAY.equals(t.getHinhThuc().getMaHinhThuc())).count();
        String thamChieu = PT_VNPAY.equals(pt) && soLanVnPay > 0 ? hd.getMaHoaDon() + "R" + (soLanVnPay + 1) : hd.getMaHoaDon();

        hd.setPhuongThucThanhToan(tenPhuongThuc(pt));
        hoaDonRepo.save(hd);
        lichSuRepo.save(LichSuHoaDonEntity.builder().hoaDon(hd).trangThaiCu(HoaDonService.CHO_THANH_TOAN)
                .trangThaiMoi(HoaDonService.CHO_THANH_TOAN).lyDo("Khách thanh toán lại bằng " + tenPhuongThuc(pt))
                .thoiGian(LocalDateTime.now()).build());
        return taoGiaoDich(hd, pt, ipKhach, thamChieu);
    }

    private Map<String, Object> taoGiaoDich(HoaDonEntity hd, String pt, String ipKhach, String thamChieu) {
        String maHt = PT_VNPAY.equals(pt) ? HT_VNPAY : HT_CHUYEN_KHOAN;
        HinhThucThanhToanEntity ht = hinhThucRepo.findByMaHinhThuc(maHt)
                .orElseThrow(() -> new BadRequestException("Chưa có hình thức thanh toán " + maHt + " trong hệ thống"));
        // ma_giao_dich lúc chờ = mã tham chiếu (VNPay: vnp_TxnRef; VietQR: nội dung CK) → đối chiếu đúng lần thử
        thanhToanRepo.save(ChiTietThanhToanEntity.builder()
                .hoaDon(hd).hinhThuc(ht).soTien(hd.getThanhTien())
                .maGiaoDich(thamChieu)
                .trangThai(TT_CHO).build());

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("hoaDonId", hd.getId());
        m.put("phuongThuc", pt);
        if (PT_VNPAY.equals(pt)) {
            m.put("paymentUrl", vnPayService.taoUrlThanhToan(thamChieu, hd.getThanhTien(), ipKhach));
            m.put("hetHanPhut", vnPayService.getHetHanPhut());
        } else {
            m.putAll(vietQrService.taoMaQr(hd.getThanhTien(), hd.getMaHoaDon()));
            m.put("hetHanPhut", hanChuyenKhoanPhut);
        }
        return m;
    }

    /** Trạng thái thanh toán của đơn (khách xem / trang QR hỏi định kỳ). */
    @Transactional(readOnly = true)
    public Map<String, Object> trangThai(HoaDonEntity hd) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("hoaDonId", hd.getId());
        m.put("maHoaDon", hd.getMaHoaDon());
        m.put("trangThaiDon", hd.getTrangThai());
        m.put("thanhTien", hd.getThanhTien());
        // Đơn COD (kể cả khi shop ghi nhận tiền chuyển khoản lúc giao) → không có bước trả trước
        ChiTietThanhToanEntity tt = TEN_COD.equals(hd.getPhuongThucThanhToan()) ? null : giaoDichTraTruoc(hd.getId());
        if (tt == null) { m.put("trangThai", "KHONG_CAN"); return m; }
        boolean vnpay = HT_VNPAY.equals(tt.getHinhThuc().getMaHinhThuc());
        int t = tt.getTrangThai() == null ? TT_CHO : tt.getTrangThai();
        m.put("phuongThuc", vnpay ? PT_VNPAY : PT_VIETQR);
        m.put("trangThai", t == TT_THANH_CONG ? "THANH_CONG" : t == TT_THAT_BAI ? "THAT_BAI" : "CHO");
        LocalDateTime han = tt.getNgayThanhToan() == null ? null
                : tt.getNgayThanhToan().plusMinutes(vnpay ? vnPayService.getHetHanPhut() : hanChuyenKhoanPhut);
        m.put("hanThanhToan", han);
        m.put("sandbox", sandbox);
        if (!vnpay && t == TT_CHO) m.putAll(vietQrService.taoMaQr(hd.getThanhTien(), hd.getMaHoaDon()));
        return m;
    }

    /** Thanh toán thành công (VNPay hoặc shop xác nhận chuyển khoản): giao dịch → 1, đơn 0 → 7. */
    @Transactional
    public void ghiNhanThanhCong(HoaDonEntity hd, ChiTietThanhToanEntity tt, String maGiaoDich, Long nhanVienId, String ghiChu) {
        tt.setTrangThai(TT_THANH_CONG);
        if (maGiaoDich != null && !maGiaoDich.isBlank()) tt.setMaGiaoDich(maGiaoDich.trim());
        thanhToanRepo.save(tt);
        int cu = hd.getTrangThai() == null ? HoaDonService.CHO_THANH_TOAN : hd.getTrangThai();
        if (cu == HoaDonService.CHO_THANH_TOAN) {
            hd.setTrangThai(HoaDonService.CHO_XAC_NHAN);
            hoaDonRepo.save(hd);
            lichSuRepo.save(LichSuHoaDonEntity.builder().hoaDon(hd).nhanVienId(nhanVienId)
                    .trangThaiCu(cu).trangThaiMoi(HoaDonService.CHO_XAC_NHAN).lyDo(ghiChu)
                    .thoiGian(LocalDateTime.now()).build());
        }
    }

    /**
     * Đơn trả trước không thanh toán được (thất bại / quá hạn / khách hủy):
     * giao dịch → 2, hủy đơn (hoàn kho), trả sản phẩm về giỏ của khách.
     */
    @Transactional
    public void huyChoThanhToan(Integer hoaDonId, String lyDo, String email) {
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(hoaDonId).orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        ChiTietThanhToanEntity tt = giaoDichTraTruoc(hoaDonId);
        if (tt != null && Objects.equals(tt.getTrangThai(), TT_THANH_CONG))
            throw new BadRequestException("Đơn đã được thanh toán — không thể hủy kiểu này");
        if (tt != null && Objects.equals(tt.getTrangThai(), TT_CHO)) {
            tt.setTrangThai(TT_THAT_BAI);
            thanhToanRepo.save(tt);
        }
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.DA_HUY)) {
            hoaDonService.huyHoaDon(hoaDonId, email, lyDo);
            khoiPhucGioHang(hd);
        }
    }

    /** Trả sản phẩm của đơn bị hủy về giỏ hàng khách (cộng dồn nếu giỏ đã có). */
    @Transactional
    public void khoiPhucGioHang(HoaDonEntity hd) {
        if (hd.getKhachHangId() == null) return;
        Integer khId = hd.getKhachHangId().intValue();
        for (HoaDonChiTietEntity ct : hdctRepo.findByHoaDon_Id(hd.getId())) {
            if (ct.getChiTietSanPham() == null) continue;
            Integer ctspId = ct.getChiTietSanPham().getId().intValue();
            GioHangEntity g = gioHangRepo.findByKhachHangIdAndChiTietSanPhamIdAndTrangThaiTrue(khId, ctspId)
                    .orElseGet(() -> GioHangEntity.builder().khachHangId(khId).chiTietSanPhamId(ctspId)
                            .soLuong(0).trangThai(true).giaLucThem(ct.getDonGia()).build());
            g.setSoLuong((g.getSoLuong() == null ? 0 : g.getSoLuong()) + ct.getSoLuong());
            gioHangRepo.save(g);
        }
    }

    /** Shop xác nhận đã nhận tiền chuyển khoản VietQR (đối chiếu app ngân hàng: đúng số tiền + nội dung = mã đơn). */
    @Transactional
    public void xacNhanChuyenKhoan(Integer hoaDonId, String emailNhanVien, String maGiaoDich) {
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(hoaDonId).orElseThrow(() -> new NotFoundException("Không tìm thấy hóa đơn"));
        if (!hd.laDonOnline()) throw new BadRequestException("Chỉ dùng cho đơn online");
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.CHO_THANH_TOAN))
            throw new BadRequestException("Đơn không ở trạng thái chờ thanh toán");
        ChiTietThanhToanEntity tt = giaoDichTraTruoc(hoaDonId);
        if (tt == null || !HT_CHUYEN_KHOAN.equals(tt.getHinhThuc().getMaHinhThuc()) || !Objects.equals(tt.getTrangThai(), TT_CHO))
            throw new BadRequestException("Đơn không có giao dịch chuyển khoản đang chờ");
        Long nvId = emailNhanVien == null ? null : nhanVienRepo.findByEmail(emailNhanVien).map(NhanVienEntity::getId).orElse(null);
        ghiNhanThanhCong(hd, tt, maGiaoDich, nvId,
                "Shop xác nhận đã nhận chuyển khoản VietQR" + (maGiaoDich == null || maGiaoDich.isBlank() ? "" : " - mã GD " + maGiaoDich.trim()));
    }

    /** Đơn chuyển khoản chờ quá hạn (dọn tự động). */
    @Transactional(readOnly = true)
    public List<Integer> donChuyenKhoanQuaHan() {
        LocalDateTime moc = LocalDateTime.now().minusMinutes(hanChuyenKhoanPhut);
        return thanhToanRepo.findByHinhThuc_MaHinhThucAndTrangThaiAndNgayThanhToanBefore(HT_CHUYEN_KHOAN, TT_CHO, moc).stream()
                .map(ChiTietThanhToanEntity::getHoaDon)
                .filter(h -> h.laDonOnline() && Objects.equals(h.getTrangThai(), HoaDonService.CHO_THANH_TOAN))
                .map(HoaDonEntity::getId).distinct().toList();
    }

    /**
     * Kết quả VNPay cho đơn online (gọi từ VnPayThanhToanService sau khi đã kiểm chữ ký).
     * Đối chiếu đúng lần thử theo vnp_TxnRef (DH… hoặc DH…R2). Lần thử cũ trả tiền thành công khi đơn còn chờ → vẫn nhận.
     */
    @Transactional
    public VnPayThanhToanService.KetQua xuLyVnPay(HoaDonEntity hd, String thamChieu, Map<String, String> p) {
        String ma = hd.getMaHoaDon();
        long canThu = hd.getThanhTien().longValue() * 100;
        if (!String.valueOf(canThu).equals(p.get("vnp_Amount"))) {
            log.warn("VNPay: sai số tiền, đơn {} cần {} nhận {}", ma, canThu, p.get("vnp_Amount"));
            return new VnPayThanhToanService.KetQua("04", "Invalid amount", false, ma, true);
        }
        List<ChiTietThanhToanEntity> vnpay = thanhToanRepo.findByHoaDon_Id(hd.getId()).stream()
                .filter(t -> t.getHinhThuc() != null && HT_VNPAY.equals(t.getHinhThuc().getMaHinhThuc()))
                .sorted(Comparator.comparing(ChiTietThanhToanEntity::getId)).toList();
        ChiTietThanhToanEntity tt = vnpay.stream().filter(t -> thamChieu.equals(t.getMaGiaoDich())).findFirst()
                .orElse(vnpay.isEmpty() ? null : vnpay.get(vnpay.size() - 1));   // dữ liệu cũ chưa lưu mã tham chiếu
        if (tt == null) return new VnPayThanhToanService.KetQua("01", "Order not found", false, ma, true);

        boolean thanhCong = "00".equals(p.get("vnp_ResponseCode")) && "00".equals(p.get("vnp_TransactionStatus"));
        boolean donCho = Objects.equals(hd.getTrangThai(), HoaDonService.CHO_THANH_TOAN);

        if (Objects.equals(tt.getTrangThai(), TT_THANH_CONG))
            return new VnPayThanhToanService.KetQua("02", "Order already confirmed", true, ma, true);

        if (thanhCong) {
            if (!donCho) {
                log.error("VNPay: đơn {} không còn chờ thanh toán (trạng thái {}) nhưng khách đã trả tiền (mã GD {}) — kiểm tra, hoàn tiền nếu cần!",
                        ma, hd.getTrangThai(), p.get("vnp_TransactionNo"));
                return new VnPayThanhToanService.KetQua("02", "Order already confirmed", false, ma, true);
            }
            // Các giao dịch chờ khác (vd vừa đổi sang VietQR) → thất bại
            for (ChiTietThanhToanEntity t : thanhToanRepo.findByHoaDon_Id(hd.getId())) {
                if (t != tt && laTraTruoc(t) && Objects.equals(t.getTrangThai(), TT_CHO)) {
                    t.setTrangThai(TT_THAT_BAI);
                    thanhToanRepo.save(t);
                }
            }
            ghiNhanThanhCong(hd, tt, p.get("vnp_TransactionNo"), null,
                    "VNPay thành công - mã GD " + p.get("vnp_TransactionNo") + " (" + p.get("vnp_BankCode") + ")");
            return new VnPayThanhToanService.KetQua("00", "Confirm Success", true, ma, true);
        }

        // Thất bại: chỉ hủy đơn nếu đây là lần thử đang chờ; lần thử cũ (đã bị thay thế) thì bỏ qua
        if (Objects.equals(tt.getTrangThai(), TT_CHO) && donCho) {
            huyChoThanhToan(hd.getId(), "VNPay không thành công - mã lỗi " + p.get("vnp_ResponseCode"), null);
            return new VnPayThanhToanService.KetQua("00", "Confirm Success", false, ma, true);
        }
        return new VnPayThanhToanService.KetQua("02", "Order already confirmed", false, ma, true);
    }

    private static boolean laTraTruoc(ChiTietThanhToanEntity t) {
        return t.getHinhThuc() != null
                && (HT_VNPAY.equals(t.getHinhThuc().getMaHinhThuc()) || HT_CHUYEN_KHOAN.equals(t.getHinhThuc().getMaHinhThuc()));
    }

    /** Giao dịch trả trước (VNPay / chuyển khoản) mới nhất của đơn. */
    public ChiTietThanhToanEntity giaoDichTraTruoc(Integer hoaDonId) {
        return thanhToanRepo.findByHoaDon_IdOrderByNgayThanhToanDesc(hoaDonId).stream()
                .filter(t -> t.getHinhThuc() != null
                        && (HT_VNPAY.equals(t.getHinhThuc().getMaHinhThuc()) || HT_CHUYEN_KHOAN.equals(t.getHinhThuc().getMaHinhThuc())))
                .max(Comparator.comparing(ChiTietThanhToanEntity::getId))
                .orElse(null);
    }
}
