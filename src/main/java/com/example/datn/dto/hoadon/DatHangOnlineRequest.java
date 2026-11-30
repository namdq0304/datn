package com.example.datn.dto.hoadon;

import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Khách đặt hàng online từ giỏ hàng trên server (POST /api/don-hang).
 * Truyền diaChiId (địa chỉ trong sổ) HOẶC bộ tenNguoiNhan + sdtNguoiNhan + diaChiGiao (địa chỉ nhập mới).
 * Sản phẩm, giá, tồn kho đều lấy từ server — không nhận từ FE.
 */
public record DatHangOnlineRequest(
        Integer diaChiId,
        @Size(max = 100, message = "Tên người nhận tối đa 100 ký tự") String tenNguoiNhan,
        @Pattern(regexp = "^$|^0\\d{9}$", message = "SĐT gồm 10 số, bắt đầu bằng 0") String sdtNguoiNhan,
        @Size(max = 500, message = "Địa chỉ tối đa 500 ký tự") String diaChiGiao,
        @Size(max = 255, message = "Ghi chú tối đa 255 ký tự") String ghiChu,
        @Size(max = 100) String phuongThucThanhToan,
        /** Tổng tiền hàng khách đang thấy — lệch giá hiện tại → báo "giá đã thay đổi" (null = không kiểm) */
        java.math.BigDecimal tongTienDuKien,
        /** Tỉnh / phường khi nhập địa chỉ mới (để tính phí ship); địa chỉ trong sổ thì lấy từ sổ */
        @Size(max = 100) String tinhThanh,
        @Size(max = 100) String phuongXa,
        /** Phí ship khách đang thấy — lệch phí server tính → báo lại (null = không kiểm) */
        java.math.BigDecimal phiVanChuyenDuKien,
        /** Mã khuyến mãi / voucher (null = không dùng). Tiền giảm do server tính — FE chỉ gửi mã */
        @Size(max = 50, message = "Mã khuyến mãi tối đa 50 ký tự") String maKhuyenMai
) {}
