package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * Đánh giá sản phẩm — bảng DANH_GIA_SAN_PHAM.
 * Khách đã mua (đơn online Hoàn thành) chấm 1..5 sao + bình luận + ảnh (tuỳ chọn).
 * Mỗi dòng hoá đơn (hoa_don_chi_tiet_id, UNIQUE) đánh giá 1 lần. Shop xem và phản hồi.
 */
@Entity
@Table(name = "DANH_GIA_SAN_PHAM",
        uniqueConstraints = @UniqueConstraint(name = "UK_DANH_GIA_HDCT", columnNames = "hoa_don_chi_tiet_id"),
        indexes = {
                @Index(name = "IX_DANH_GIA_SP", columnList = "san_pham_id, so_sao"),
                @Index(name = "IX_DANH_GIA_KH", columnList = "khach_hang_id")
        })
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class DanhGiaSanPhamEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    /** FK HOA_DON_CHI_TIET.id — dòng hàng được đánh giá. */
    @Column(name = "hoa_don_chi_tiet_id", nullable = false)
    Integer hoaDonChiTietId;

    /** FK HOA_DON.id */
    @Column(name = "hoa_don_id", nullable = false)
    Integer hoaDonId;

    /** FK SAN_PHAM.id */
    @Column(name = "san_pham_id", nullable = false)
    Long sanPhamId;

    /** FK CHI_TIET_SAN_PHAM.id — biến thể đã mua. */
    @Column(name = "chi_tiet_san_pham_id")
    Long chiTietSanPhamId;

    /** FK KHACH_HANG.id */
    @Column(name = "khach_hang_id", nullable = false)
    Long khachHangId;

    /** 1..5 sao */
    @Column(name = "so_sao", nullable = false)
    Integer soSao;

    @Column(name = "noi_dung", columnDefinition = "NVARCHAR(2000)")
    String noiDung;

    /** Phân loại lúc mua, vd "Đen, 42". */
    @Column(name = "phan_loai", columnDefinition = "NVARCHAR(200)")
    String phanLoai;

    // ── Phản hồi của shop ──
    @Column(name = "phan_hoi_shop", columnDefinition = "NVARCHAR(1000)")
    String phanHoiShop;

    @Column(name = "ngay_phan_hoi")
    LocalDateTime ngayPhanHoi;

    /** FK NHAN_VIEN.id — người phản hồi. */
    @Column(name = "nhan_vien_phan_hoi_id")
    Long nhanVienPhanHoiId;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;
}
