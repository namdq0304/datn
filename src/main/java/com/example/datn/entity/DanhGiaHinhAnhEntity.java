package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

/** Ảnh khách đính kèm trong đánh giá (tối đa 5 ảnh / đánh giá) — bảng DANH_GIA_HINH_ANH. */
@Entity
@Table(name = "DANH_GIA_HINH_ANH", indexes = @Index(name = "IX_DGHA_DANH_GIA", columnList = "danh_gia_id"))
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class DanhGiaHinhAnhEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    /** FK DANH_GIA_SAN_PHAM.id */
    @Column(name = "danh_gia_id", nullable = false)
    Integer danhGiaId;

    /** Dạng /api/hinh-anh/file/danhgia_xxx.jpg */
    @Column(name = "url_anh", length = 255, nullable = false)
    String urlAnh;

    @Column(name = "thu_tu")
    Integer thuTu;
}
