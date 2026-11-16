package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

import java.math.BigDecimal;

/**
 * Dòng hàng trong hóa đơn — bảng HOA_DON_CHI_TIET (theo đúng db.sql).
 * Mỗi dòng = 1 biến thể (CHI_TIET_SAN_PHAM) được bán với số lượng và đơn giá.
 */
@Entity
@Table(name = "HOA_DON_CHI_TIET")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class HoaDonChiTietEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hoa_don_id")
    HoaDonEntity hoaDon;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "chi_tiet_san_pham_id")
    SanPhamChiTietEntity chiTietSanPham;

    @Column(name = "so_luong", nullable = false)
    Integer soLuong;

    @Column(name = "don_gia", precision = 12, scale = 2)
    BigDecimal donGia;

    @Column(name = "thanh_tien", precision = 12, scale = 2)
    BigDecimal thanhTien;

    // ── Ảnh chụp giá LÚC BÁN: đổi giá sản phẩm sau này không làm sai hoá đơn / thống kê cũ ──

    /** Giá bán TRƯỚC sale lúc mua (null nếu lúc đó không sale) — để in "giá gốc / được giảm" trên hoá đơn. */
    @Column(name = "gia_goc", precision = 12, scale = 2)
    BigDecimal giaGoc;

    /** Giá vốn (giá nhập) lúc bán — tính lợi nhuận gộp đúng kể cả khi giá nhập thay đổi về sau. */
    @Column(name = "gia_von", precision = 12, scale = 2)
    BigDecimal giaVon;

    /**
     * Tạo dòng hoá đơn, chụp lại giá tại thời điểm này.
     * @param donGia giá khách trả (đã trừ sale — lấy từ GiaService.giaHieuLuc)
     */
    public static HoaDonChiTietEntity chupGia(HoaDonEntity hoaDon, SanPhamChiTietEntity spct, int soLuong, BigDecimal donGia) {
        return HoaDonChiTietEntity.builder()
                .hoaDon(hoaDon)
                .chiTietSanPham(spct)
                .soLuong(soLuong)
                .donGia(donGia)
                .thanhTien(donGia.multiply(BigDecimal.valueOf(soLuong)))
                .giaGoc(spct.getGiaBan() != null && donGia.compareTo(spct.getGiaBan()) < 0 ? spct.getGiaBan() : null)
                .giaVon(spct.getGiaNhap())
                .build();
    }
}
