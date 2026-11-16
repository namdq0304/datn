package com.example.datn.dto.diachi;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record DiaChiRequest(
        @NotBlank(message = "Vui lòng nhập tên người nhận!")
        @Size(max = 100, message = "Tên người nhận tối đa 100 ký tự!")
        String nguoiNhan,

        @NotBlank(message = "Vui lòng nhập số điện thoại!")
        @Pattern(regexp = "^0\\d{9}$", message = "Số điện thoại gồm 10 chữ số, bắt đầu bằng 0!")
        String sdt,

        @NotBlank(message = "Vui lòng nhập Tỉnh / Thành phố!")
        @Size(max = 100, message = "Tỉnh / Thành phố tối đa 100 ký tự!")
        String tinhThanh,

        @Size(max = 100, message = "Quận / Huyện tối đa 100 ký tự!")
        String quanHuyen,

        @NotBlank(message = "Vui lòng nhập Phường / Xã!")
        @Size(max = 100, message = "Phường / Xã tối đa 100 ký tự!")
        String phuongXa,

        @NotBlank(message = "Vui lòng nhập số nhà, tên đường!")
        @Size(max = 255, message = "Địa chỉ chi tiết tối đa 255 ký tự!")
        String diaChiChiTiet,

        Boolean macDinh
) {}
