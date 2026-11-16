package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;

/**
 * Chương trình sale theo TỪNG SẢN PHẨM (áp cho mọi biến thể của sản phẩm), có thời gian bắt đầu / kết thúc.
 * Giá khách trả = giá bán của biến thể sau khi trừ sale. Giá bán gốc không bị sửa →
 * hết sale tự về giá cũ; hoá đơn đã tạo giữ nguyên giá lúc mua (HOA_DON_CHI_TIET chụp giá).
 */
@Entity
@Table(name = "SALE_SAN_PHAM")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class SaleSanPhamEntity {
    public static final int LOAI_PHAN_TRAM = 1;
    public static final int LOAI_SO_TIEN = 2;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "san_pham_id", nullable = false)
    Long sanPhamId;

    @Column(name = "ten_chuong_trinh", nullable = false, columnDefinition = "NVARCHAR(150)")
    String tenChuongTrinh;

    /** 1 = giảm %, 2 = giảm số tiền cố định */
    @Column(name = "loai_giam", nullable = false)
    Integer loaiGiam;

    @Column(name = "gia_tri_giam", nullable = false, precision = 12, scale = 2)
    BigDecimal giaTriGiam;

    @Column(name = "ngay_bat_dau", nullable = false)
    LocalDateTime ngayBatDau;

    @Column(name = "ngay_ket_thuc", nullable = false)
    LocalDateTime ngayKetThuc;

    /** Bật / tắt thủ công (tắt = dừng sale ngay, giữ lại lịch sử) */
    @Column(name = "trang_thai", nullable = false)
    Boolean trangThai;

    @Column(name = "nguoi_tao", length = 100)
    String nguoiTao;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;

    public boolean dangChay(LocalDateTime now) {
        return Boolean.TRUE.equals(trangThai) && !now.isBefore(ngayBatDau) && now.isBefore(ngayKetThuc);
    }

    /**
     * Giá sau sale, làm tròn đến 1.000đ (như các shop). Không âm.
     * Dùng chung cho thẻ sản phẩm, giỏ hàng, POS, đặt hàng → mọi nơi ra cùng một con số.
     */
    public BigDecimal apDung(BigDecimal gia) {
        if (gia == null) return null;
        BigDecimal kq = loaiGiam != null && loaiGiam == LOAI_PHAN_TRAM
                ? gia.multiply(BigDecimal.valueOf(100).subtract(giaTriGiam)).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP)
                : gia.subtract(giaTriGiam);
        kq = kq.divide(BigDecimal.valueOf(1000), 0, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(1000));
        return kq.signum() < 0 ? BigDecimal.ZERO : kq;
    }

    /** % giảm hiển thị ("-15%") so với giá gốc */
    public int phanTram(BigDecimal giaGoc) {
        if (giaGoc == null || giaGoc.signum() <= 0) return 0;
        BigDecimal sau = apDung(giaGoc);
        return BigDecimal.ONE.subtract(sau.divide(giaGoc, 4, RoundingMode.HALF_UP))
                .multiply(BigDecimal.valueOf(100)).setScale(0, RoundingMode.HALF_UP).intValue();
    }
}
