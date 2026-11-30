package com.example.datn.dto.danhgia;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Shop phản hồi đánh giá. */
public record PhanHoiRequest(
        @NotBlank(message = "Vui lòng nhập nội dung phản hồi!")
        @Size(max = 1000, message = "Phản hồi tối đa 1000 ký tự!")
        String noiDung
) {}
