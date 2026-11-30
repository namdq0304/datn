package com.example.datn.dto.danhgia;

import java.time.LocalDateTime;
import java.util.List;

/** Một đánh giá trả về FE. maHoaDon chỉ có ở màn quản trị / của chính khách. */
public record DanhGiaResponse(
        Integer id,
        Long sanPhamId,
        String tenSanPham,
        String anhSanPham,
        Integer soSao,
        String noiDung,
        String phanLoai,
        List<String> hinhAnh,
        String tenKhachHang,
        LocalDateTime ngayTao,
        String phanHoiShop,
        LocalDateTime ngayPhanHoi,
        String maHoaDon
) {}
