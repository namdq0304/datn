package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

import java.math.BigDecimal;

/**
 * Giá trị thuộc tính của 1 sản phẩm.
 * - Kiểu CHON_1 / CHON_NHIEU: mỗi giá trị đã chọn là 1 dòng (gia_tri_id).
 * - Kiểu SO: 1 dòng với gia_tri_so.
 * Gắn ở cấp sản phẩm (không theo size/màu): loại đinh, độ đệm... không đổi theo size.
 */
@Entity
@Table(name = "SAN_PHAM_THUOC_TINH")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class SanPhamThuocTinhEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "san_pham_id", nullable = false)
    Integer sanPhamId;

    @Column(name = "thuoc_tinh_id", nullable = false)
    Long thuocTinhId;

    @Column(name = "gia_tri_id")
    Long giaTriId;

    @Column(name = "gia_tri_so", precision = 10, scale = 2)
    BigDecimal giaTriSo;
}
