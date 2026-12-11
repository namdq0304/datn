package com.example.datn.repository;

import com.example.datn.entity.HoaDonEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public interface HoaDonRepository extends JpaRepository<HoaDonEntity, Integer> {

    boolean existsByMaHoaDon(String maHoaDon);

    /** Doanh thu + số đơn trong kỳ (POS + online gộp chung; bỏ hóa đơn chờ thanh toán 0 và đã hủy 6). */
    @Query("""
           SELECT COALESCE(SUM(h.thanhTien), 0), COUNT(h)
           FROM HoaDonEntity h
           WHERE h.ngayTao >= :tu AND h.ngayTao < :den
             AND h.trangThai NOT IN (0, 4, 6, 7)
           """)
    Object[] tongHopTheoKy(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Doanh thu kỳ trước — so % tăng trưởng trên KPI card. */
    @Query("""
           SELECT COALESCE(SUM(h.thanhTien), 0), COUNT(h)
           FROM HoaDonEntity h
           WHERE h.ngayTao >= :tu AND h.ngayTao < :den
             AND h.trangThai NOT IN (0, 4, 6, 7)
           """)
    Object[] tongHopKyTruoc(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /**
     * Doanh thu bán tại quầy = hóa đơn POS hoàn thành (trang_thai = 3, không phải đơn online/giao hàng — các đơn đó dùng 3 = Đang giao)
     * + đơn tại quầy giao về nhà (GIAO_HANG) còn hiệu lực (bỏ 0, 4, 6, 7).
     */
    @Query("""
           SELECT COALESCE(SUM(h.thanhTien), 0)
           FROM HoaDonEntity h
           WHERE h.ngayTao >= :tu AND h.ngayTao < :den
             AND ((h.trangThai = 3 AND (h.loaiHoaDon IS NULL OR h.loaiHoaDon NOT IN ('ONLINE', 'GIAO_HANG')))
                  OR (h.loaiHoaDon = 'GIAO_HANG' AND h.trangThai NOT IN (0, 4, 6, 7)))
           """)
    BigDecimal doanhThuPos(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Doanh thu online = mọi hóa đơn hợp lệ không thuộc POS (bỏ 0 chờ thanh toán, 6 đã hủy, 7 chờ xác nhận). */
    @Query("""
           SELECT COALESCE(SUM(h.thanhTien), 0)
           FROM HoaDonEntity h
           WHERE h.ngayTao >= :tu AND h.ngayTao < :den
             AND h.trangThai NOT IN (0, 4, 6, 7)
             AND (h.trangThai <> 3 OR h.loaiHoaDon = 'ONLINE')
             AND (h.loaiHoaDon IS NULL OR h.loaiHoaDon <> 'GIAO_HANG')
           """)
    BigDecimal doanhThuOnline(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Doanh thu từng ngày (biểu đồ 7 ngày) — native vì cần CONVERT date của SQL Server. */
    @Query(value = """
           SELECT CONVERT(date, h.ngay_tao) AS ngay,
                  COALESCE(SUM(h.thanh_tien), 0) AS doanhThu
           FROM hoa_don h
           WHERE h.ngay_tao >= :tu AND h.ngay_tao < :den
             AND h.trang_thai NOT IN (0, 4, 6, 7)
           GROUP BY CONVERT(date, h.ngay_tao)
           ORDER BY CONVERT(date, h.ngay_tao)
           """, nativeQuery = true)
    List<Object[]> doanhThuTheoNgay(@Param("tu") LocalDateTime tu, @Param("den") LocalDateTime den);

    /** Danh sách hóa đơn mới nhất trước — màn Quản lý hóa đơn. */
    List<HoaDonEntity> findAllByOrderByNgayTaoDesc();

    /** "Đơn hàng của tôi" — đơn online của 1 khách, mới nhất trước. */
    List<HoaDonEntity> findByKhachHangIdAndLoaiHoaDonOrderByNgayTaoDesc(Long khachHangId, String loaiHoaDon);

    /** Khóa dòng hóa đơn theo mã (VNPay Return/IPN/hủy có thể chạy đồng thời → xử lý tuần tự). */
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT h FROM HoaDonEntity h WHERE h.maHoaDon = :ma")
    java.util.Optional<HoaDonEntity> findByMaHoaDonForUpdate(@Param("ma") String ma);

    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT h FROM HoaDonEntity h WHERE h.id = :id")
    java.util.Optional<HoaDonEntity> findByIdForUpdate(@Param("id") Integer id);
}
