package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;

import java.util.Set;

/**
 * Thuộc tính riêng theo môn (danh mục), admin tự thêm được — không cần sửa cấu trúc DB.
 * Vd: Bóng đá → "Loại đinh / mặt sân"; Chạy bộ → "Mặt đường", "Độ đệm", "Drop (mm)".
 * danh_muc_id = NULL → thuộc tính dùng chung mọi môn (cổ giày, form chân, trọng lượng).
 */
@Entity
@Table(name = "THUOC_TINH")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ThuocTinhEntity {
    /** Chọn 1 giá trị trong danh sách */
    public static final String CHON_1 = "CHON_1";
    /** Chọn nhiều giá trị (vd giày chạy cả Road lẫn máy chạy) */
    public static final String CHON_NHIEU = "CHON_NHIEU";
    /** Nhập số (vd drop 8 mm, trọng lượng 230 g) */
    public static final String SO = "SO";
    public static final Set<String> KIEU_HOP_LE = Set.of(CHON_1, CHON_NHIEU, SO);

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "ma_thuoc_tinh", length = 30, nullable = false)
    String maThuocTinh;

    @Column(name = "ten_thuoc_tinh", nullable = false, columnDefinition = "NVARCHAR(100)")
    String tenThuocTinh;

    /** Môn áp dụng; NULL = dùng chung */
    @Column(name = "danh_muc_id")
    Integer danhMucId;

    /** CHON_1 | CHON_NHIEU | SO */
    @Column(name = "kieu", length = 20, nullable = false)
    String kieu;

    /** Đơn vị cho kiểu SO: mm, g... */
    @Column(name = "don_vi", columnDefinition = "NVARCHAR(20)")
    String donVi;

    /** Hiện trong bộ lọc ở web khách */
    @Column(name = "dung_de_loc")
    Boolean dungDeLoc;

    /** Bắt buộc nhập khi lưu thuộc tính sản phẩm */
    @Column(name = "bat_buoc")
    Boolean batBuoc;

    @Column(name = "thu_tu")
    Integer thuTu;

    @Column(name = "trang_thai")
    Boolean trangThai;

    public boolean laKieuSo() { return SO.equals(kieu); }
}
