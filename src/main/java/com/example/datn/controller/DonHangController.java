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
 * POST /api/don-hang            → đặt hàng từ giỏ trên server (COD) → hóa đơn trạng thái 7 Chờ xác nhận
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
    public HoaDonResponse datHang(@Valid @RequestBody DatHangOnlineRequest req) {
        return service.datHang(req);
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
