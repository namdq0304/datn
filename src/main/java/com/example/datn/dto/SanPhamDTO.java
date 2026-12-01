package com.example.datn.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.*;

import java.math.BigDecimal;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SanPhamDTO {

    private Long id;
    private String maSanPham;

    @NotBlank(message = "Tên sản phẩm không được để trống")
    @Size(max = 150, message = "Tên sản phẩm tối đa 150 ký tự")
    private String tenSanPham;

    private Integer danhMucId;
    private Integer thuongHieuId;
    private String tenThuongHieu;  // chỉ đọc — hiển thị trên thẻ / trang chi tiết
    private String tenDanhMuc;     // chỉ đọc
    private Integer xuatXuId;
    private Integer chatLieuId;

    @Size(max = 500, message = "Mô tả tối đa 500 ký tự")
    private String moTa;

    // SAN_PHAM không có cột giá — giá nằm ở từng biến thể. Trường này chỉ để form gửi "giá mặc định", không bắt buộc.
    @DecimalMin(value = "0.0", message = "Giá bán không được âm")
    private BigDecimal giaBan;

    /** Không còn dùng (giảm giá = sale theo sản phẩm). Giữ để tương thích. */
    private BigDecimal giaGoc;

    private Boolean trangThai;
    private String ngayTao;
    private Long tongTonKho;
    private Long tongBan;      // tổng số lượng đã bán — dùng cho sản phẩm hot
    private Integer gioiTinh;  // 0=nam, 1=nữ, 2=unisex, 3=trẻ em (null coi như unisex)
    private String urlAnhChinh; // ảnh chính từ bảng HINH_ANH

    // ── Chỉ đọc (màn Quản lý sản phẩm): giá tổng hợp từ các biến thể đang bán ──
    private BigDecimal giaMin;        // giá bán thấp nhất (chưa trừ sale)
    private BigDecimal giaMax;        // giá bán cao nhất (chưa trừ sale)
    private BigDecimal giaMinSale;    // sau sale đang chạy (null nếu không có sale)
    private BigDecimal giaMaxSale;
    private Long soBienTheChuaGia;    // số biến thể đang bán nhưng chưa nhập giá
}