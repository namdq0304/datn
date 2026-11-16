package com.example.datn.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.*;
import lombok.experimental.FieldDefaults;

import java.math.BigDecimal;
import java.util.List;

/**
 * Thuộc tính theo môn + danh sách giá trị.
 * Dùng cho: màn admin, bộ lọc web khách, và thuộc tính của 1 sản phẩm
 * (khi đó giaTris = các giá trị sản phẩm đã chọn, giaTriSo = số đã nhập).
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ThuocTinhDTO {
    Long id;

    @NotBlank(message = "Mã thuộc tính không được để trống")
    @Size(max = 30, message = "Mã thuộc tính tối đa 30 ký tự")
    String maThuocTinh;

    @NotBlank(message = "Tên thuộc tính không được để trống")
    @Size(max = 100, message = "Tên thuộc tính tối đa 100 ký tự")
    String tenThuocTinh;

    /** Môn áp dụng; null = dùng chung mọi môn */
    Integer danhMucId;

    /** CHON_1 | CHON_NHIEU | SO */
    @NotBlank(message = "Vui lòng chọn kiểu thuộc tính")
    String kieu;

    @Size(max = 20, message = "Đơn vị tối đa 20 ký tự")
    String donVi;

    Boolean dungDeLoc;
    Boolean batBuoc;
    Integer thuTu;
    Boolean trangThai;

    List<GiaTriThuocTinhDTO> giaTris;

    /** Chỉ có trong thuộc tính của sản phẩm, kiểu SO */
    BigDecimal giaTriSo;
}
