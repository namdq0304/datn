package com.example.datn.controller;

import com.example.datn.exception.BadRequestException;
import com.example.datn.service.SaleSanPhamService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Sale theo từng sản phẩm (ADMIN).
 * GET   /sale-san-pham?sanPhamId=        lịch sử sale của sản phẩm (kèm tình trạng + giá trước/sau)
 * GET   /sale-san-pham/dang-chay         sale đang chạy của mọi sản phẩm (badge danh sách)
 * POST  /sale-san-pham                   { sanPhamId, tenChuongTrinh, loaiGiam 1|2, giaTriGiam, ngayBatDau, ngayKetThuc }
 * PUT   /sale-san-pham/{id}              sửa (chưa kết thúc)
 * PATCH /sale-san-pham/{id}/trang-thai   { trangThai } bật / tắt
 * POST  /sale-san-pham/{id}/ket-thuc     kết thúc ngay
 */
@RestController
@RequestMapping("/sale-san-pham")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('ADMIN','NHAN_VIEN')")
public class SaleSanPhamController {

    private final SaleSanPhamService service;

    @GetMapping
    public List<Map<String, Object>> theoSanPham(@RequestParam Long sanPhamId) {
        return service.theoSanPham(sanPhamId);
    }

    @GetMapping("/dang-chay")
    public Map<Long, Map<String, Object>> dangChay() {
        return service.dangChay();
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> tao(@RequestBody Map<String, Object> body) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.tao(body));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, Object> sua(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        return service.sua(id, body);
    }

    @PatchMapping("/{id}/trang-thai")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, Object> trangThai(@PathVariable Long id, @RequestBody Map<String, Boolean> body) {
        Boolean v = body == null ? null : body.get("trangThai");
        if (v == null) throw new BadRequestException("Thiếu trường trangThai");
        return service.doiTrangThai(id, v);
    }

    @PostMapping("/{id}/ket-thuc")
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, Object> ketThuc(@PathVariable Long id) {
        return service.ketThucNgay(id);
    }
}
