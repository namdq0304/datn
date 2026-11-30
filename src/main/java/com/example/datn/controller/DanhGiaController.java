package com.example.datn.controller;

import com.example.datn.dto.common.PageResponse;
import com.example.datn.dto.danhgia.*;
import com.example.datn.security.PublicApi;
import com.example.datn.service.DanhGiaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Đánh giá sản phẩm (sao + bình luận + ảnh tuỳ chọn).
 *
 * ── Công khai ──
 * GET  /api/danh-gia/san-pham/{spId}?soSao=&page=1&size=5
 * GET  /api/danh-gia/san-pham/{spId}/tong-quan
 * GET  /api/danh-gia/tong-quan?ids=1,2,3
 *
 * ── Khách hàng ──
 * POST /api/danh-gia/anh  (multipart "files")   → ["/api/hinh-anh/file/danhgia_..."]
 * GET  /api/danh-gia/don-hang/{hoaDonId}        → sản phẩm trong đơn + đánh giá (nếu có)
 * POST /api/danh-gia      {hoaDonChiTietId, soSao, noiDung, hinhAnh[]}
 *
 * ── Nhân viên (ADMIN, NHAN_VIEN) ──
 * GET    /api/danh-gia/quan-tri?soSao=&daPhanHoi=&page=&size=
 * GET    /api/danh-gia/quan-tri/chua-phan-hoi   → số đánh giá chưa phản hồi
 * PUT    /api/danh-gia/{id}/phan-hoi            {noiDung}
 * DELETE /api/danh-gia/{id}/phan-hoi
 */
@RestController
@RequestMapping("/danh-gia")
@RequiredArgsConstructor
public class DanhGiaController {

    private final DanhGiaService service;

    // ── Công khai ────────────────────────────────────────────────────────
    @PublicApi
    @GetMapping("/san-pham/{sanPhamId}")
    public PageResponse<DanhGiaResponse> danhSach(@PathVariable Long sanPhamId,
                                                  @RequestParam(required = false) Integer soSao,
                                                  @RequestParam(defaultValue = "1") int page,
                                                  @RequestParam(defaultValue = "5") int size) {
        return service.danhSachTheoSanPham(sanPhamId, soSao, page, size);
    }

    @PublicApi
    @GetMapping("/san-pham/{sanPhamId}/tong-quan")
    public TongQuanDanhGiaResponse tongQuan(@PathVariable Long sanPhamId) {
        return service.tongQuan(sanPhamId);
    }

    @PublicApi
    @GetMapping("/tong-quan")
    public Map<Long, Map<String, Object>> tongQuanNhieu(@RequestParam List<Long> ids) {
        return service.tongQuanNhieu(ids.stream().limit(200).toList());
    }

    // ── Khách hàng ───────────────────────────────────────────────────────
    @PreAuthorize("hasRole('KHACH_HANG')")
    @PostMapping(value = "/anh", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public List<String> uploadAnh(@RequestParam("files") List<MultipartFile> files) throws IOException {
        return service.uploadAnh(files);
    }

    @PreAuthorize("hasRole('KHACH_HANG')")
    @GetMapping("/don-hang/{hoaDonId}")
    public List<SanPhamChoDanhGiaResponse> sanPhamCuaDon(@PathVariable Integer hoaDonId) {
        return service.sanPhamCuaDon(hoaDonId);
    }

    @PreAuthorize("hasRole('KHACH_HANG')")
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DanhGiaResponse tao(@Valid @RequestBody DanhGiaRequest req) {
        return service.tao(req);
    }

    // ── Quản trị ─────────────────────────────────────────────────────────
    @PreAuthorize("hasAnyRole('ADMIN', 'NHAN_VIEN')")
    @GetMapping("/quan-tri")
    public PageResponse<DanhGiaResponse> quanTri(@RequestParam(required = false) Integer soSao,
                                                 @RequestParam(required = false) Boolean daPhanHoi,
                                                 @RequestParam(defaultValue = "1") int page,
                                                 @RequestParam(defaultValue = "10") int size) {
        return service.danhSachQuanTri(soSao, daPhanHoi, page, size);
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'NHAN_VIEN')")
    @GetMapping("/quan-tri/chua-phan-hoi")
    public Map<String, Long> soChuaPhanHoi() {
        return Map.of("soLuong", service.soChuaPhanHoi());
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'NHAN_VIEN')")
    @PutMapping("/{id}/phan-hoi")
    public DanhGiaResponse phanHoi(@PathVariable Integer id, @Valid @RequestBody PhanHoiRequest req) {
        return service.phanHoi(id, req.noiDung());
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'NHAN_VIEN')")
    @DeleteMapping("/{id}/phan-hoi")
    public DanhGiaResponse xoaPhanHoi(@PathVariable Integer id) {
        return service.xoaPhanHoi(id);
    }
}
