package com.example.datn.dto.danhgia;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;

/**
 * Khách gửi đánh giá cho 1 sản phẩm trong đơn đã hoàn thành.
 * hinhAnh: url đã upload qua POST /api/danh-gia/anh (không bắt buộc, tối đa 5).
 */
public record DanhGiaRequest(
        @NotNull(message = "Thiếu sản phẩm cần đánh giá!")
        Integer hoaDonChiTietId,
        @NotNull(message = "Vui lòng chọn số sao!")
        @Min(value = 1, message = "Số sao từ 1 đến 5!")
        @Max(value = 5, message = "Số sao từ 1 đến 5!")
        Integer soSao,
        @Size(max = 2000, message = "Bình luận tối đa 2000 ký tự!")
        String noiDung,
        @Size(max = 5, message = "Tối đa 5 hình ảnh!")
        List<String> hinhAnh
) {}
