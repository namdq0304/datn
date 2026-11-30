package com.example.datn.dto.hoadon;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record HoaDonResponse(
        Integer id, String maHoaDon, Long khachHangId, String tenKhachHang,
        Long nhanVienId, String tenNhanVien, LocalDateTime ngayTao,
        BigDecimal tongTien, BigDecimal tienGiam, BigDecimal thanhTien,
        BigDecimal daThanhToan, BigDecimal conPhaiTra, Integer trangThai,
        List<ChiTietResponse> chiTiet,
        // Thông tin giao hàng — chỉ có ở đơn online (loaiHoaDon = ONLINE), còn lại null
        String loaiHoaDon, String tenNguoiNhan, String sdtNguoiNhan, String diaChiGiao,
        String ghiChu, BigDecimal phiVanChuyen, String phuongThucThanhToan,
        // Lịch sử trạng thái (cũ → mới, tăng dần theo thời gian) — chỉ có ở API chi tiết, danh sách trả rỗng
        List<LichSuResponse> lichSu
) {
    public record ChiTietResponse(
            Integer id, Long chiTietSanPhamId, String maChiTiet,
            String tenSanPham, String mauSac, String kichThuoc, Integer soLuong,
            BigDecimal donGia, BigDecimal thanhTien,
            Long sanPhamId, String maSanPham,
            String hinhAnh   // url ảnh đại diện sản phẩm (ảnh chính) — chỉ có ở API chi tiết
    ) {}

    public record LichSuResponse(
            Integer id, Integer trangThaiCu, Integer trangThaiMoi, String tenTrangThai,
            String lyDo, LocalDateTime thoiGian, String nguoiThucHien
    ) {}
}
