package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

/** Sổ địa chỉ giao hàng của khách — map vào bảng DIA_CHI_KHACH_HANG có sẵn trong db.sql. */
@Entity
@Table(name = "DIA_CHI_KHACH_HANG")
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class DiaChiKhachHangEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    @Column(name = "khach_hang_id")
    Long khachHangId;

    @Column(name = "nguoi_nhan", columnDefinition = "NVARCHAR(100)", nullable = false)
    String nguoiNhan;

    @Column(name = "sdt", length = 15, nullable = false)
    String sdt;

    @Column(name = "tinh_thanh", columnDefinition = "NVARCHAR(100)")
    String tinhThanh;

    /** Không bắt buộc — từ 07/2025 nhiều nơi bỏ cấp quận/huyện. */
    @Column(name = "quan_huyen", columnDefinition = "NVARCHAR(100)")
    String quanHuyen;

    @Column(name = "phuong_xa", columnDefinition = "NVARCHAR(100)")
    String phuongXa;

    @Column(name = "dia_chi_chi_tiet", columnDefinition = "NVARCHAR(255)")
    String diaChiChiTiet;

    @Column(name = "mac_dinh")
    Boolean macDinh;
}
