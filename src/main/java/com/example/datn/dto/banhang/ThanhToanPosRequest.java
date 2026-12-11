package com.example.datn.dto.banhang;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.math.BigDecimal;
import java.util.List;

/**
 * Body POST /api/ban-hang/thanh-toan.
 * Tiền giảm KHÔNG nhận từ FE — chỉ nhận mã khuyến mãi, backend tự tính.
 */
public record ThanhToanPosRequest(
        @NotEmpty(message = "Hóa đơn đang trống!")
        @Size(max = 100, message = "Hóa đơn tối đa 100 dòng hàng")
        List<@Valid DongHang> items,

        /** TIEN_MAT | CHUYEN_KHOAN (mặc định TIEN_MAT). */
        String phuongThuc,

        /** Mã khuyến mãi (tùy chọn). */
        @Size(max = 50, message = "Mã khuyến mãi không hợp lệ")
        String maKhuyenMai,

        /** null = khách vãng lai. */
        Long khachHangId,

        @DecimalMin(value = "0", message = "Tiền khách đưa không được âm")
        BigDecimal tienKhachDua,

        /** Chuyển khoản: nội dung CK (mã tham chiếu VietQR) hoặc mã giao dịch ngân hàng. */
        @Size(max = 100, message = "Mã giao dịch tối đa 100 ký tự")
        String maGiaoDich,

        /** null = khách nhận hàng tại quầy; có giá trị = giao về nhà (đơn GIAO_HANG). */
        @Valid GiaoHang giaoHang
) {
    /** Thông tin giao hàng của đơn bán tại quầy giao về nhà. */
    public record GiaoHang(
            @NotBlank(message = "Vui lòng nhập tên người nhận")
            @Size(max = 100, message = "Tên người nhận tối đa 100 ký tự") String tenNguoiNhan,
            @NotBlank(message = "Vui lòng nhập SĐT người nhận")
            @Pattern(regexp = "^0\\d{9}$", message = "SĐT người nhận gồm 10 số, bắt đầu bằng 0") String sdtNguoiNhan,
            @NotBlank(message = "Vui lòng chọn tỉnh / thành phố")
            @Size(max = 100) String tinhThanh,
            @NotBlank(message = "Vui lòng chọn phường / xã")
            @Size(max = 100) String phuongXa,
            @NotBlank(message = "Vui lòng nhập số nhà, tên đường")
            @Size(max = 255, message = "Địa chỉ chi tiết tối đa 255 ký tự") String diaChiChiTiet,
            @Size(max = 255, message = "Ghi chú tối đa 255 ký tự") String ghiChu,
            /** null = hệ thống tự tính theo bảng phí / GHN; nhân viên nhập (vd 0 = miễn phí) thì dùng số này. */
            @DecimalMin(value = "0", message = "Phí vận chuyển không được âm")
            @DecimalMax(value = "1000000", message = "Phí vận chuyển tối đa 1.000.000đ") BigDecimal phiVanChuyen,
            /** true = thu hộ (COD): shipper thu toàn bộ khi giao; false = khách trả đủ tại quầy. */
            boolean thuHo
    ) {}

    public record DongHang(
            @NotNull(message = "Thiếu biến thể sản phẩm") Long chiTietId,
            @NotNull(message = "Thiếu số lượng")
            @Min(value = 1, message = "Số lượng phải lớn hơn 0")
            @Max(value = 999, message = "Số lượng tối đa 999")
            Integer soLuong
    ) {}
}
