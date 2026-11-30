package com.example.datn.dto.danhgia;

/**
 * Một dòng hàng trong đơn đã hoàn thành — dùng cho popup "Đánh giá sản phẩm" ở trang Đơn mua.
 * danhGia = null → chưa đánh giá.
 */
public record SanPhamChoDanhGiaResponse(
        Integer hoaDonChiTietId,
        Integer hoaDonId,
        String maHoaDon,
        Long sanPhamId,
        String tenSanPham,
        String anhSanPham,
        String phanLoai,
        Integer soLuong,
        DanhGiaResponse danhGia
) {}
