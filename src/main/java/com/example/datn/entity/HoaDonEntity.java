package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Hóa đơn bán hàng — bảng HOA_DON (db.sql + các cột giao hàng ở sql/migration_don_online.sql).
 * khachHangId nullable: POS được bán cho khách vãng lai.
 * Quy ước trang_thai: xem HoaDonService (0..7). POS thanh toán xong = 3.
 * Đơn online (loai_hoa_don = ONLINE): 7 Chờ xác nhận → 2 Đang chuẩn bị → 3 Đang giao → 5 Hoàn thành
 * (4 Giao thất bại, 6 Đã hủy).
 */
@Entity
@Table(name = "HOA_DON")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class HoaDonEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Integer id;

    @Column(name = "ma_hoa_don", length = 20, nullable = false)
    String maHoaDon;

    /** FK sang KHACH_HANG.id — null = khách vãng lai. */
    @Column(name = "khach_hang_id")
    Long khachHangId;

    /** FK sang NHAN_VIEN.id — thu ngân tạo hóa đơn, lấy từ JWT đang đăng nhập. */
    @Column(name = "nhan_vien_id")
    Long nhanVienId;

    /** FK sang KHUYEN_MAI.id — mã khuyến mãi đã áp dụng (null = không dùng). */
    @Column(name = "khuyen_mai_id")
    Integer khuyenMaiId;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;

    @Column(name = "tong_tien", precision = 12, scale = 2)
    BigDecimal tongTien;

    @Column(name = "tien_giam", precision = 12, scale = 2)
    BigDecimal tienGiam;

    @Column(name = "thanh_tien", precision = 12, scale = 2)
    BigDecimal thanhTien;

    @Column(name = "trang_thai")
    Integer trangThai;

    // ── Thông tin giao hàng (đơn online) — thêm 21/11/2026, xem sql/migration_don_online.sql ──

    /** ONLINE = khách đặt trên web; null / TAI_QUAY = hóa đơn tạo tại quầy (dữ liệu cũ để null). */
    @Column(name = "loai_hoa_don", length = 20)
    String loaiHoaDon;

    @Column(name = "ten_nguoi_nhan", columnDefinition = "NVARCHAR(100)")
    String tenNguoiNhan;

    @Column(name = "sdt_nguoi_nhan", length = 15)
    String sdtNguoiNhan;

    @Column(name = "dia_chi_giao", columnDefinition = "NVARCHAR(500)")
    String diaChiGiao;

    @Column(name = "ghi_chu", columnDefinition = "NVARCHAR(255)")
    String ghiChu;

    @Column(name = "phi_van_chuyen", precision = 12, scale = 2)
    BigDecimal phiVanChuyen;

    @Column(name = "phuong_thuc_thanh_toan", columnDefinition = "NVARCHAR(100)")
    String phuongThucThanhToan;

    public static final String LOAI_ONLINE = "ONLINE";
    public static final String LOAI_TAI_QUAY = "TAI_QUAY";
    /** Nhân viên lập tại quầy nhưng giao về nhà khách (POS + giao hàng). */
    public static final String LOAI_GIAO_HANG = "GIAO_HANG";

    /** Khách tự đặt trên web (khách tự hủy, "đơn của tôi", thanh toán online...). */
    public boolean laDonOnline() {
        return LOAI_ONLINE.equals(loaiHoaDon);
    }

    /** Đơn có giao hàng (online hoặc tại quầy giao về nhà) → đi theo luồng 2 → 3 → 5 / 4. */
    public boolean laDonGiaoHang() {
        return LOAI_ONLINE.equals(loaiHoaDon) || LOAI_GIAO_HANG.equals(loaiHoaDon);
    }
}
