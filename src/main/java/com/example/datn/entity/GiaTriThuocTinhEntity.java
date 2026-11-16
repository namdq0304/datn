package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

/** Giá trị chọn được của 1 thuộc tính (vd "TF – Sân cỏ nhân tạo" của "Loại đinh / mặt sân"). */
@Entity
@Table(name = "GIA_TRI_THUOC_TINH")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class GiaTriThuocTinhEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "thuoc_tinh_id", nullable = false)
    Long thuocTinhId;

    @Column(name = "ma_gia_tri", length = 30)
    String maGiaTri;

    @Column(name = "gia_tri", nullable = false, columnDefinition = "NVARCHAR(100)")
    String giaTri;

    @Column(name = "mo_ta", columnDefinition = "NVARCHAR(255)")
    String moTa;

    @Column(name = "thu_tu")
    Integer thuTu;

    @Column(name = "trang_thai")
    Boolean trangThai;
}
