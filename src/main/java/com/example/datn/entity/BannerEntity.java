package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

/**
 * Banner slider trang chủ web khách hàng — admin quản lý ở tab "Quản Lý Banner".
 * Bảng BANNER (xem sql/migration_banner_otp.sql; ddl-auto=update cũng tự tạo).
 */
@Entity
@Table(name = "BANNER")
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class BannerEntity {

    /** Ảnh sản phẩm nằm bên phải, nền màu gradient. */
    public static final int KIEU_ANH_SAN_PHAM = 1;
    /** Ảnh phủ kín toàn banner, chữ nằm trên lớp phủ tối. */
    public static final int KIEU_ANH_NEN = 2;

    /** Loại liên kết của nút bấm. */
    public static final String LK_KHONG = "NONE", LK_TAT_CA = "ALL", LK_THUONG_HIEU = "BRAND",
            LK_SALE = "SALE", LK_GIOI_TINH = "GENDER", LK_SAN_PHAM = "PRODUCT", LK_URL = "URL";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    @Column(name = "tieu_de", columnDefinition = "NVARCHAR(150)", nullable = false)
    String tieuDe;

    @Column(name = "mo_ta", columnDefinition = "NVARCHAR(500)")
    String moTa;

    /** Nhãn nhỏ phía trên tiêu đề, vd "⚡ Hàng mới về". */
    @Column(name = "nhan", columnDefinition = "NVARCHAR(60)")
    String nhan;

    @Column(name = "chu_nut", columnDefinition = "NVARCHAR(60)")
    String chuNut;

    @Column(name = "url_anh", length = 500, nullable = false)
    String urlAnh;

    @Column(name = "kieu_hien_thi", nullable = false)
    Integer kieuHienThi;

    /** Mã màu nền (preset gradient phía FE), vd "indigo", "rose". */
    @Column(name = "mau_nen", length = 30)
    String mauNen;

    @Column(name = "loai_lien_ket", length = 20, nullable = false)
    String loaiLienKet;

    @Column(name = "gia_tri_lien_ket", columnDefinition = "NVARCHAR(500)")
    String giaTriLienKet;

    @Column(name = "thu_tu", nullable = false)
    Integer thuTu;

    /** Null = hiển thị ngay. */
    @Column(name = "ngay_bat_dau")
    LocalDateTime ngayBatDau;

    /** Null = không hết hạn. */
    @Column(name = "ngay_ket_thuc")
    LocalDateTime ngayKetThuc;

    @Column(name = "trang_thai", nullable = false)
    Boolean trangThai;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;

    @UpdateTimestamp
    @Column(name = "ngay_cap_nhat")
    LocalDateTime ngayCapNhat;
}
