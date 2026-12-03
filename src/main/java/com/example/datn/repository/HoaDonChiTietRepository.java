package com.example.datn.repository;

import com.example.datn.entity.HoaDonChiTietEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface HoaDonChiTietRepository extends JpaRepository<HoaDonChiTietEntity, Integer> {

    List<HoaDonChiTietEntity> findByHoaDon_Id(Integer hoaDonId);

    /** Số đôi giày xuất kho trong kỳ (POS + online). */
    @Query("""
           SELECT COALESCE(SUM(ct.soLuong), 0)
           FROM HoaDonChiTietEntity ct
           WHERE ct.hoaDon.ngayTao >= :tu AND ct.hoaDon.ngayTao < :den
             AND ct.hoaDon.trangThai NOT IN (0, 4, 6, 7)
           """)
    Long tongSoLuongXuatKho(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /**
     * Lợi nhuận gộp theo GIÁ CHỤP LÚC BÁN (không đọc giá hiện tại của sản phẩm):
     * { tiền hàng (SUM thanh_tien), giá vốn (SUM gia_von * so_luong), số dòng thiếu giá vốn }.
     */
    @Query("""
           SELECT COALESCE(SUM(ct.thanhTien), 0),
                  COALESCE(SUM(ct.giaVon * ct.soLuong), 0),
                  COALESCE(SUM(CASE WHEN ct.giaVon IS NULL THEN 1 ELSE 0 END), 0)
           FROM HoaDonChiTietEntity ct
           WHERE ct.hoaDon.ngayTao >= :tu AND ct.hoaDon.ngayTao < :den
             AND ct.hoaDon.trangThai NOT IN (0, 4, 6, 7)
           """)
    List<Object[]> tongHopGiaVon(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Tổng tiền giảm (voucher) của các hoá đơn hợp lệ trong kỳ. */
    @Query("""
           SELECT COALESCE(SUM(h.tienGiam), 0) FROM HoaDonEntity h
           WHERE h.ngayTao >= :tu AND h.ngayTao < :den AND h.trangThai NOT IN (0, 4, 6, 7)
           """)
    java.math.BigDecimal tongTienGiam(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Top sản phẩm bán chạy trong kỳ: { sanPhamId, tenSanPham, soLuongBan, doanhThu }.
     *  Không dùng Pageable với GROUP BY (count query sinh ra sẽ sai) — limit ở Service. */
    @Query("""
           SELECT ct.chiTietSanPham.sanPham.id,
                  ct.chiTietSanPham.sanPham.tenSanPham,
                  SUM(ct.soLuong),
                  SUM(ct.thanhTien)
           FROM HoaDonChiTietEntity ct
           WHERE ct.hoaDon.ngayTao >= :tu AND ct.hoaDon.ngayTao < :den
             AND ct.hoaDon.trangThai NOT IN (0, 4, 6, 7)
           GROUP BY ct.chiTietSanPham.sanPham.id, ct.chiTietSanPham.sanPham.tenSanPham
           ORDER BY SUM(ct.soLuong) DESC
           """)
    List<Object[]> topBanChay(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);
}
