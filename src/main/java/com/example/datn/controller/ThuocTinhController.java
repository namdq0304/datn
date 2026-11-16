package com.example.datn.controller;

import com.example.datn.dto.GiaTriThuocTinhDTO;
import com.example.datn.dto.ThuocTinhDTO;
import com.example.datn.exception.BadRequestException;
import com.example.datn.service.ThuocTinhService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * Thuộc tính theo môn (giày bóng đá: loại đinh; chạy bộ: mặt đường, độ đệm, drop...).
 *
 * GET   /thuoc-tinh?danhMucId=&chiLoc=     public — thuộc tính đang dùng của môn + dùng chung, kèm giá trị
 * GET   /thuoc-tinh/quan-tri?danhMucId=    ADMIN/NV — gồm cả thuộc tính / giá trị đã ngừng dùng
 * POST  /thuoc-tinh                        ADMIN — thêm thuộc tính
 * PUT   /thuoc-tinh/{id}                   ADMIN — sửa
 * PATCH /thuoc-tinh/{id}/trang-thai        ADMIN — bật / tắt
 * POST  /thuoc-tinh/{id}/gia-tri           ADMIN — thêm giá trị
 * PUT   /thuoc-tinh/gia-tri/{id}           ADMIN — sửa giá trị
 * PATCH /thuoc-tinh/gia-tri/{id}/trang-thai ADMIN — bật / tắt giá trị
 */
@RestController
@RequestMapping("/thuoc-tinh")
@RequiredArgsConstructor
public class ThuocTinhController {

    private final ThuocTinhService service;

    @GetMapping
    public List<ThuocTinhDTO> danhSach(@RequestParam(required = false) Integer danhMucId,
                                       @RequestParam(defaultValue = "false") boolean chiLoc) {
        return service.danhSach(danhMucId, false, chiLoc, true);
    }

    @GetMapping("/quan-tri")
    @PreAuthorize("hasAnyRole('ADMIN','NHAN_VIEN')")
    public List<ThuocTinhDTO> quanTri(@RequestParam(required = false) Integer danhMucId) {
        return service.danhSach(danhMucId, danhMucId == null, false, false);
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ThuocTinhDTO> tao(@Valid @RequestBody ThuocTinhDTO dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.taoThuocTinh(dto));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ThuocTinhDTO sua(@PathVariable Long id, @Valid @RequestBody ThuocTinhDTO dto) {
        return service.suaThuocTinh(id, dto);
    }

    @PatchMapping("/{id}/trang-thai")
    @PreAuthorize("hasRole('ADMIN')")
    public ThuocTinhDTO trangThai(@PathVariable Long id, @RequestBody Map<String, Boolean> body) {
        return service.doiTrangThaiThuocTinh(id, docTrangThai(body));
    }

    @PostMapping("/{id}/gia-tri")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<GiaTriThuocTinhDTO> taoGiaTri(@PathVariable Long id, @Valid @RequestBody GiaTriThuocTinhDTO dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.taoGiaTri(id, dto));
    }

    @PutMapping("/gia-tri/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public GiaTriThuocTinhDTO suaGiaTri(@PathVariable Long id, @Valid @RequestBody GiaTriThuocTinhDTO dto) {
        return service.suaGiaTri(id, dto);
    }

    @PatchMapping("/gia-tri/{id}/trang-thai")
    @PreAuthorize("hasRole('ADMIN')")
    public GiaTriThuocTinhDTO trangThaiGiaTri(@PathVariable Long id, @RequestBody Map<String, Boolean> body) {
        return service.doiTrangThaiGiaTri(id, docTrangThai(body));
    }

    private static boolean docTrangThai(Map<String, Boolean> body) {
        Boolean v = body == null ? null : body.get("trangThai");
        if (v == null) throw new BadRequestException("Thiếu trường trangThai");
        return v;
    }
}
