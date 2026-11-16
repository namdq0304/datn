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
        String ghiChu, BigDecimal phiVanChuyen, String phuongThucThanhToan
) {
    public record ChiTietResponse(
            Integer id, Long chiTietSanPhamId, String maChiTiet,
            String tenSanPham, String mauSac, String kichThuoc, Integer soLuong,
            BigDecimal donGia, BigDecimal thanhTien
    ) {}
}
