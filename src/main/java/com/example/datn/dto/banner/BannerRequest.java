package com.example.datn.dto.banner;

import jakarta.validation.constraints.*;

import java.time.LocalDateTime;

public record BannerRequest(
        @NotBlank(message = "Vui lòng nhập tiêu đề banner!")
        @Size(max = 150, message = "Tiêu đề tối đa 150 ký tự!")
        String tieuDe,

        @Size(max = 500, message = "Mô tả tối đa 500 ký tự!")
        String moTa,

        @Size(max = 60, message = "Nhãn tối đa 60 ký tự!")
        String nhan,

        @Size(max = 60, message = "Chữ trên nút tối đa 60 ký tự!")
        String chuNut,

        @NotBlank(message = "Vui lòng tải ảnh banner!")
        @Size(max = 500, message = "Đường dẫn ảnh quá dài!")
        String urlAnh,

        @NotNull(message = "Chọn kiểu hiển thị!")
        @Min(value = 1, message = "Kiểu hiển thị không hợp lệ!")
        @Max(value = 2, message = "Kiểu hiển thị không hợp lệ!")
        Integer kieuHienThi,

        @Size(max = 30, message = "Màu nền không hợp lệ!")
        String mauNen,

        @NotBlank(message = "Chọn loại liên kết!")
        @Pattern(regexp = "NONE|ALL|BRAND|SALE|GENDER|PRODUCT|URL", message = "Loại liên kết không hợp lệ!")
        String loaiLienKet,

        @Size(max = 500, message = "Giá trị liên kết tối đa 500 ký tự!")
        String giaTriLienKet,

        @Min(value = 0, message = "Thứ tự phải ≥ 0!")
        @Max(value = 9999, message = "Thứ tự tối đa 9999!")
        Integer thuTu,

        LocalDateTime ngayBatDau,
        LocalDateTime ngayKetThuc,
        Boolean trangThai
) {}
