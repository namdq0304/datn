package com.example.datn.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class GiaTriThuocTinhDTO {
    Long id;
    Long thuocTinhId;

    @Size(max = 30, message = "Mã giá trị tối đa 30 ký tự")
    String maGiaTri;

    @NotBlank(message = "Giá trị không được để trống")
    @Size(max = 100, message = "Giá trị tối đa 100 ký tự")
    String giaTri;

    @Size(max = 255, message = "Mô tả tối đa 255 ký tự")
    String moTa;

    Integer thuTu;
    Boolean trangThai;
}
