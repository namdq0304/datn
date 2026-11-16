package com.example.datn.controller;

import com.example.datn.dto.banner.BannerRequest;
import com.example.datn.entity.BannerEntity;
import com.example.datn.security.PublicApi;
import com.example.datn.service.BannerService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Banner slider trang chủ.
 *
 * GET    /api/banner/public           → banner đang hiển thị (PUBLIC, web khách hàng)
 * GET    /api/banner                  → tất cả banner (ADMIN)
 * GET    /api/banner/{id}             → chi tiết (ADMIN)
 * POST   /api/banner/upload-anh       → tải ảnh, trả { url } (ADMIN)
 * POST   /api/banner                  → tạo (ADMIN)
 * PUT    /api/banner/{id}             → sửa (ADMIN)
 * PATCH  /api/banner/{id}/trang-thai  → bật / tắt (ADMIN)
 * DELETE /api/banner/{id}             → xóa (ADMIN)
 */
@RestController
@RequestMapping("/banner")
@RequiredArgsConstructor
public class BannerController {

    private final BannerService service;

    @PublicApi
    @GetMapping("/public")
    public List<BannerEntity> dangHienThi() {
        return service.dangHienThi();
    }

    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public List<BannerEntity> danhSach() {
        return service.danhSach();
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public BannerEntity chiTiet(@PathVariable Integer id) {
        return service.chiTiet(id);
    }

    @PostMapping(value = "/upload-anh", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasRole('ADMIN')")
    public Map<String, String> uploadAnh(@RequestParam("file") MultipartFile file) throws IOException {
        return Map.of("url", service.luuAnh(file));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasRole('ADMIN')")
    public BannerEntity tao(@Valid @RequestBody BannerRequest req) {
        return service.tao(req);
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public BannerEntity capNhat(@PathVariable Integer id, @Valid @RequestBody BannerRequest req) {
        return service.capNhat(id, req);
    }

    @PatchMapping("/{id}/trang-thai")
    @PreAuthorize("hasRole('ADMIN')")
    public BannerEntity doiTrangThai(@PathVariable Integer id) {
        return service.doiTrangThai(id);
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Void> xoa(@PathVariable Integer id) {
        service.xoa(id);
        return ResponseEntity.noContent().build();
    }
}
