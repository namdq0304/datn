package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "SAN_PHAM")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class SanPhamEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "ma_san_pham", length = 20, nullable = false)
    String maSanPham;

    @Column(name = "ten_san_pham", length = 150, nullable = false)
    String tenSanPham;

    @Column(name = "danh_muc_id")
    Integer danhMucId;

    @Column(name = "thuong_hieu_id")
    Integer thuongHieuId;

    @Column(name = "xuat_xu_id")
    Integer xuatXuId;

    @Column(name = "chat_lieu_id")
    Integer chatLieuId;

    @Column(name = "mo_ta", length = 500)
    String moTa;

    @Column(name = "trang_thai")
    Boolean trangThai;

    /** 0 = nam, 1 = nữ, 2 = unisex, 3 = trẻ em (xem GIOI_TINH_*) */
    @Column(name = "gioi_tinh")
    private Integer gioiTinh;

    // Thuộc tính riêng theo môn (loại đinh, mặt đường, độ đệm, cổ giày...) → bảng SAN_PHAM_THUOC_TINH

    public static final int GIOI_TINH_NAM = 0, GIOI_TINH_NU = 1, GIOI_TINH_UNISEX = 2, GIOI_TINH_TRE_EM = 3;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;
}