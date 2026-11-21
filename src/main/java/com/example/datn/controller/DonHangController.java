package com.example.datn.controller;

import com.example.datn.dto.hoadon.DatHangOnlineRequest;
import com.example.datn.dto.hoadon.HoaDonResponse;
import com.example.datn.service.DonHangOnlineService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Đơn hàng online của khách đang đăng nhập.
 *
 * POST /api/don-hang            → đặt hàng từ giỏ trên server. COD → 7 Chờ xác nhận;
 *                                  VNPAY / VIETQR → 0 Chờ thanh toán + { thanhToan: paymentUrl | mã QR }
 * GET  /api/don-hang/cua-toi    → danh sách đơn của tôi
 * POST /api/don-hang/{id}/huy   → khách hủy đơn khi shop chưa xác nhận. Body: { lyDo }
 *
 * Nhân viên xác nhận / cập nhật / hủy đơn ở /api/hoa-don (HoaDonController).
 */
@RestController
@RequestMapping("/don-hang")
@RequiredArgsConstructor
@PreAuthorize("hasRole('KHACH_HANG')")
public class DonHangController {

    private final DonHangOnlineService service;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DonHangOnlineService.KetQuaDatHang datHang(@Valid @RequestBody DatHangOnlineRequest req,
                                                     jakarta.servlet.http.HttpServletRequest http) {
        String ip = http.getHeader("X-Forwarded-For");
        ip = ip != null && !ip.isBlank() ? ip.split(",")[0].trim() : http.getRemoteAddr();
        return service.datHang(req, ip);
    }

    /** GET /api/don-hang/{id}/thanh-toan — trạng thái thanh toán trước (VNPay / VietQR) + mã QR nếu đang chờ */
    @GetMapping("/{id}/thanh-toan")
    public Map<String, Object> thanhToan(@PathVariable Integer id) {
        return service.thanhToanCuaDon(id);
    }

    /** POST /api/don-hang/{id}/thanh-toan-lai  { phuongThuc: VNPAY | VIETQR } — đơn đang chờ thanh toán */
    @PostMapping("/{id}/thanh-toan-lai")
    public Map<String, Object> thanhToanLai(@PathVariable Integer id, @RequestBody(required = false) Map<String, String> body,
                                            jakarta.servlet.http.HttpServletRequest http) {
        String ip = http.getHeader("X-Forwarded-For");
        ip = ip != null && !ip.isBlank() ? ip.split(",")[0].trim() : http.getRemoteAddr();
        return service.thanhToanLai(id, body == null ? null : body.get("phuongThuc"), ip);
    }

    /** POST /api/don-hang/{id}/sandbox/chuyen-khoan — CHỈ khi thanh-toan.sandbox=true: giả lập ngân hàng báo đã nhận tiền */
    @PostMapping("/{id}/sandbox/chuyen-khoan")
    public Map<String, Object> sandboxChuyenKhoan(@PathVariable Integer id) {
        return service.sandboxChuyenKhoan(id);
    }

    /** GET /api/don-hang/ma/{maHoaDon}/thanh-toan — dùng ở trang kết quả VNPay */
    @GetMapping("/ma/{maHoaDon}/thanh-toan")
    public Map<String, Object> thanhToanTheoMa(@PathVariable String maHoaDon) {
        return service.thanhToanTheoMa(maHoaDon);
    }

    @GetMapping("/cua-toi")
    public List<HoaDonResponse> donCuaToi() {
        return service.donCuaToi();
    }

    @PostMapping("/{id}/huy")
    public HoaDonResponse huy(@PathVariable Integer id, @RequestBody(required = false) Map<String, String> body) {
        return service.huyDon(id, body == null ? null : body.get("lyDo"));
    }
}
