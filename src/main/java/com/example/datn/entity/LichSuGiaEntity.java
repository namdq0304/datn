package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Lịch sử thay đổi giá của biến thể (giá bán / giá niêm yết / giá nhập): cũ → mới, ai đổi, lúc nào, lý do.
 * Chỉ ghi thêm, không sửa/xoá. Hoá đơn cũ không phụ thuộc bảng này (đã chụp giá trong HOA_DON_CHI_TIET).
 */
@Entity
@Table(name = "LICH_SU_GIA")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class LichSuGiaEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "chi_tiet_san_pham_id", nullable = false)
    Long chiTietSanPhamId;

    @Column(name = "gia_ban_cu", precision = 12, scale = 2)
    BigDecimal giaBanCu;
    @Column(name = "gia_ban_moi", precision = 12, scale = 2)
    BigDecimal giaBanMoi;

    @Column(name = "gia_goc_cu", precision = 12, scale = 2)
    BigDecimal giaGocCu;
    @Column(name = "gia_goc_moi", precision = 12, scale = 2)
    BigDecimal giaGocMoi;

    @Column(name = "gia_nhap_cu", precision = 12, scale = 2)
    BigDecimal giaNhapCu;
    @Column(name = "gia_nhap_moi", precision = 12, scale = 2)
    BigDecimal giaNhapMoi;

    @Column(name = "ly_do", columnDefinition = "NVARCHAR(255)")
    String lyDo;

    /** Email người đổi */
    @Column(name = "nguoi_thay_doi", length = 100)
    String nguoiThayDoi;

    @CreationTimestamp
    @Column(name = "ngay_thay_doi", updatable = false)
    LocalDateTime ngayThayDoi;
}
