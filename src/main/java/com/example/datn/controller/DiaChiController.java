package com.example.datn.controller;

import com.example.datn.dto.diachi.DiaChiRequest;
import com.example.datn.dto.diachi.DiaChiResponse;
import com.example.datn.service.DiaChiService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Sổ địa chỉ của khách hàng đang đăng nhập.
 *
 * GET    /api/dia-chi                 → danh sách (mặc định lên đầu)
 * POST   /api/dia-chi                 → thêm (địa chỉ đầu tiên tự thành mặc định)
 * PUT    /api/dia-chi/{id}            → sửa
 * PATCH  /api/dia-chi/{id}/mac-dinh   → đặt làm mặc định
 * DELETE /api/dia-chi/{id}            → xóa
 */
@RestController
@RequestMapping("/dia-chi")
@RequiredArgsConstructor
@PreAuthorize("hasRole('KHACH_HANG')")
public class DiaChiController {

    private final DiaChiService service;

    @GetMapping
    public List<DiaChiResponse> danhSach() {
        return service.danhSach();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DiaChiResponse them(@Valid @RequestBody DiaChiRequest req) {
        return service.them(req);
    }

    @PutMapping("/{id}")
    public DiaChiResponse capNhat(@PathVariable Integer id, @Valid @RequestBody DiaChiRequest req) {
        return service.capNhat(id, req);
    }

    @PatchMapping("/{id}/mac-dinh")
    public DiaChiResponse datMacDinh(@PathVariable Integer id) {
        return service.datMacDinh(id);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> xoa(@PathVariable Integer id) {
        service.xoa(id);
        return ResponseEntity.noContent().build();
    }
}
