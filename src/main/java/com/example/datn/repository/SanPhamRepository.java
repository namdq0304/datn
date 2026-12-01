package com.example.datn.repository;

import com.example.datn.entity.SanPhamEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public interface SanPhamRepository extends JpaRepository<SanPhamEntity, Integer> {

    List<SanPhamEntity> findByTrangThaiTrueOrderByNgayTaoDesc();

    Optional<SanPhamEntity> findByIdAndTrangThaiTrue(Integer id);

    boolean existsByMaSanPham(String maSanPham);

    @Query("""
           SELECT s FROM SanPhamEntity s
           WHERE s.trangThai = true
             AND (LOWER(s.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
               OR LOWER(s.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%')))
           ORDER BY s.ngayTao DESC
           """)
    List<SanPhamEntity> search(@Param("q") String q);

    /**
     * Lưới sản phẩm màn Bán hàng POS (phân trang).
     * - Chỉ sản phẩm đang bán, có ít nhất 1 biến thể đang bán ĐÃ CÓ GIÁ (bán được).
     * - q: tên / mã sản phẩm (gần đúng) hoặc mã chi tiết = quét mã vạch (chính xác).
     * - conHang = true: chỉ sản phẩm còn biến thể tồn > 0.
     */
    @Query("""
           SELECT s FROM SanPhamEntity s
           WHERE s.trangThai = true
             AND EXISTS (SELECT c.id FROM SanPhamChiTietEntity c
                         WHERE c.sanPham = s AND c.trangThai = true AND c.giaBan IS NOT NULL
                           AND (:conHang = false OR c.soLuong > 0)
                           AND (:kichThuocId IS NULL OR c.kichThuoc.id = :kichThuocId)
                           AND (:mauSacId    IS NULL OR c.mauSac.id    = :mauSacId)
                           AND (:minPrice    IS NULL OR c.giaBan >= :minPrice)
                           AND (:maxPrice    IS NULL OR c.giaBan <= :maxPrice))
             AND (:gioiTinh IS NULL OR s.gioiTinh = :gioiTinh
                  OR (s.gioiTinh = 2 AND (:gioiTinh = 0 OR :gioiTinh = 1)))
             AND (:q = ''
                  OR LOWER(s.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                  OR LOWER(s.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%'))
                  OR EXISTS (SELECT c2.id FROM SanPhamChiTietEntity c2
                             WHERE c2.sanPham = s AND c2.trangThai = true
                               AND LOWER(c2.maChiTiet) = LOWER(:q)))
             AND (:danhMucId    IS NULL OR s.danhMucId    = :danhMucId)
             AND (:thuongHieuId IS NULL OR s.thuongHieuId = :thuongHieuId)
             AND (:dangSale = false OR EXISTS (SELECT x.id FROM SaleSanPhamEntity x
                         WHERE x.sanPhamId = s.id AND x.trangThai = true
                           AND x.ngayBatDau <= :now AND x.ngayKetThuc > :now))
           """)
    Page<SanPhamEntity> findBanHang(
            @Param("q") String q,
            @Param("danhMucId") Integer danhMucId,
            @Param("thuongHieuId") Integer thuongHieuId,
            @Param("conHang") boolean conHang,
            @Param("dangSale") boolean dangSale,
            @Param("now") java.time.LocalDateTime now,
            @Param("kichThuocId") Long kichThuocId,
            @Param("mauSacId") Long mauSacId,
            @Param("minPrice") java.math.BigDecimal minPrice,
            @Param("maxPrice") java.math.BigDecimal maxPrice,
            @Param("gioiTinh") Integer gioiTinh,
            Pageable pageable);

    /** Khoá dòng sản phẩm (SQL Server: UPDLOCK) — tuần tự hoá thao tác tạo / bật sale của cùng sản phẩm. */
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM SanPhamEntity s WHERE s.id = :id")
    java.util.Optional<SanPhamEntity> khoaDeGhi(@Param("id") Long id);

    /** Phân trang màn Quản lý sản phẩm — gồm cả sản phẩm ngừng bán (trangThai = null: tất cả) */
    @Query("""
           SELECT s FROM SanPhamEntity s
           WHERE (:trangThai IS NULL OR s.trangThai = :trangThai)
             AND (:q = '' OR LOWER(s.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                         OR LOWER(s.maSanPham)   LIKE LOWER(CONCAT('%', :q, '%')))
             AND (:thuongHieuId IS NULL OR s.thuongHieuId = :thuongHieuId)
             AND (:dangSale = false OR EXISTS (SELECT x.id FROM SaleSanPhamEntity x
                         WHERE x.sanPhamId = s.id AND x.trangThai = true
                           AND x.ngayBatDau <= :now AND x.ngayKetThuc > :now))
             AND (:danhMucId IS NULL OR s.danhMucId = :danhMucId)
             AND (:gioiTinh IS NULL OR s.gioiTinh = :gioiTinh
                  OR (s.gioiTinh = 2 AND (:gioiTinh = 0 OR :gioiTinh = 1)))
             AND (:locBienThe = false OR EXISTS (SELECT c.id FROM SanPhamChiTietEntity c
                         WHERE c.sanPham = s AND c.trangThai = true
                           AND (:kichThuocId IS NULL OR c.kichThuoc.id = :kichThuocId)
                           AND (:mauSacId    IS NULL OR c.mauSac.id    = :mauSacId)
                           AND (:minPrice    IS NULL OR c.giaBan >= :minPrice)
                           AND (:maxPrice    IS NULL OR c.giaBan <= :maxPrice)))
             AND (:tonKho = ''
                  OR (:tonKho = 'out' AND NOT EXISTS (SELECT c2.id FROM SanPhamChiTietEntity c2
                                                      WHERE c2.sanPham = s AND c2.trangThai = true AND c2.soLuong > 0))
                  OR (:tonKho = 'low' AND (SELECT COALESCE(SUM(c3.soLuong), 0) FROM SanPhamChiTietEntity c3
                                           WHERE c3.sanPham = s AND c3.trangThai = true) BETWEEN 1 AND 10))
           """)
    Page<SanPhamEntity> findWithPaging(
            @Param("q") String q,
            @Param("thuongHieuId") Integer thuongHieuId,
            @Param("dangSale") boolean dangSale,
            @Param("now") java.time.LocalDateTime now,
            @Param("danhMucId") Integer danhMucId,
            @Param("gioiTinh") Integer gioiTinh,
            @Param("locBienThe") boolean locBienThe,
            @Param("kichThuocId") Long kichThuocId,
            @Param("mauSacId") Long mauSacId,
            @Param("minPrice") java.math.BigDecimal minPrice,
            @Param("maxPrice") java.math.BigDecimal maxPrice,
            @Param("tonKho") String tonKho,
            @Param("trangThai") Boolean trangThai,
            Pageable pageable);

    /** Public — danh sách sản phẩm đang bán (không cần đăng nhập) */

    // Điều kiện dùng chung cho query dữ liệu và query đếm.
    String PUBLIC_FROM_WHERE = """
        FROM SanPhamEntity sp, SanPhamChiTietEntity ct
        WHERE ct.sanPham.id = sp.id
          AND sp.trangThai = true
          AND ct.trangThai = true
          AND (:inStock = false OR ct.soLuong > 0)
          AND (:q = '' OR LOWER(sp.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                        OR LOWER(sp.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%')))
          AND (:thuongHieuId IS NULL OR sp.thuongHieuId = :thuongHieuId)
          AND (:danhMucId    IS NULL OR sp.danhMucId    = :danhMucId)
          AND (:chatLieuId   IS NULL OR sp.chatLieuId   = :chatLieuId)
          AND (:xuatXuId     IS NULL OR sp.xuatXuId     = :xuatXuId)
          AND (:gioiTinh IS NULL OR sp.gioiTinh = :gioiTinh
               OR (:gioiTinh < 2 AND (sp.gioiTinh = 2 OR sp.gioiTinh IS NULL)))
          AND (:locThuocTinh = false OR sp.id IN :spIds)
          AND (:mauSacId     IS NULL OR ct.mauSac.id     = :mauSacId)
          AND (:kichThuocId  IS NULL OR ct.kichThuoc.id  = :kichThuocId)
          AND (:minPrice     IS NULL OR ct.giaBan >= :minPrice)
          AND (:maxPrice     IS NULL OR ct.giaBan <= :maxPrice)
          AND (:onSale = false OR EXISTS (SELECT 1 FROM SaleSanPhamEntity sl WHERE sl.sanPhamId = sp.id
               AND sl.trangThai = true AND sl.ngayBatDau <= CURRENT_TIMESTAMP AND sl.ngayKetThuc > CURRENT_TIMESTAMP))
        """;

    // Query 1 thương hiệu (giữ nguyên để backward-compat)
    @Query(value = "SELECT sp.id " + PUBLIC_FROM_WHERE + " GROUP BY sp.id, sp.ngayTao",
            countQuery = "SELECT COUNT(DISTINCT sp.id) " + PUBLIC_FROM_WHERE)
    Page<Integer> findPublicIds(
            @Param("q") String q,
            @Param("thuongHieuId") Integer thuongHieuId,
            @Param("danhMucId") Integer danhMucId,
            @Param("chatLieuId") Integer chatLieuId,
            @Param("xuatXuId") Integer xuatXuId,
            @Param("gioiTinh") Integer gioiTinh,
            @Param("locThuocTinh") boolean locThuocTinh,
            @Param("spIds") List<Long> spIds,
            @Param("mauSacId") Integer mauSacId,
            @Param("kichThuocId") Integer kichThuocId,
            @Param("minPrice") BigDecimal minPrice,
            @Param("maxPrice") BigDecimal maxPrice,
            @Param("onSale") boolean onSale,
            @Param("inStock") boolean inStock,
            Pageable pageable);

    // Query nhiều thương hiệu — dùng khi thuongHieuIds không rỗng
    @Query(value = """
        SELECT sp.id
        FROM SanPhamEntity sp, SanPhamChiTietEntity ct
        WHERE ct.sanPham.id = sp.id
          AND sp.trangThai = true
          AND ct.trangThai = true
          AND (:inStock = false OR ct.soLuong > 0)
          AND (:q = '' OR LOWER(sp.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                        OR LOWER(sp.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%')))
          AND sp.thuongHieuId IN (:thuongHieuIds)
          AND (:danhMucId   IS NULL OR sp.danhMucId   = :danhMucId)
          AND (:chatLieuId  IS NULL OR sp.chatLieuId  = :chatLieuId)
          AND (:xuatXuId    IS NULL OR sp.xuatXuId    = :xuatXuId)
          AND (:gioiTinh IS NULL OR sp.gioiTinh = :gioiTinh
               OR (:gioiTinh < 2 AND (sp.gioiTinh = 2 OR sp.gioiTinh IS NULL)))
          AND (:locThuocTinh = false OR sp.id IN :spIds)
          AND (:mauSacId    IS NULL OR ct.mauSac.id    = :mauSacId)
          AND (:kichThuocId IS NULL OR ct.kichThuoc.id = :kichThuocId)
          AND (:minPrice    IS NULL OR ct.giaBan >= :minPrice)
          AND (:maxPrice    IS NULL OR ct.giaBan <= :maxPrice)
          AND (:onSale = false OR EXISTS (SELECT 1 FROM SaleSanPhamEntity sl WHERE sl.sanPhamId = sp.id
               AND sl.trangThai = true AND sl.ngayBatDau <= CURRENT_TIMESTAMP AND sl.ngayKetThuc > CURRENT_TIMESTAMP))
        GROUP BY sp.id, sp.ngayTao
        """,
        countQuery = """
        SELECT COUNT(DISTINCT sp.id)
        FROM SanPhamEntity sp, SanPhamChiTietEntity ct
        WHERE ct.sanPham.id = sp.id
          AND sp.trangThai = true
          AND ct.trangThai = true
          AND (:inStock = false OR ct.soLuong > 0)
          AND (:q = '' OR LOWER(sp.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                        OR LOWER(sp.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%')))
          AND sp.thuongHieuId IN (:thuongHieuIds)
          AND (:danhMucId   IS NULL OR sp.danhMucId   = :danhMucId)
          AND (:chatLieuId  IS NULL OR sp.chatLieuId  = :chatLieuId)
          AND (:xuatXuId    IS NULL OR sp.xuatXuId    = :xuatXuId)
          AND (:gioiTinh IS NULL OR sp.gioiTinh = :gioiTinh
               OR (:gioiTinh < 2 AND (sp.gioiTinh = 2 OR sp.gioiTinh IS NULL)))
          AND (:locThuocTinh = false OR sp.id IN :spIds)
          AND (:mauSacId    IS NULL OR ct.mauSac.id    = :mauSacId)
          AND (:kichThuocId IS NULL OR ct.kichThuoc.id = :kichThuocId)
          AND (:minPrice    IS NULL OR ct.giaBan >= :minPrice)
          AND (:maxPrice    IS NULL OR ct.giaBan <= :maxPrice)
          AND (:onSale = false OR EXISTS (SELECT 1 FROM SaleSanPhamEntity sl WHERE sl.sanPhamId = sp.id
               AND sl.trangThai = true AND sl.ngayBatDau <= CURRENT_TIMESTAMP AND sl.ngayKetThuc > CURRENT_TIMESTAMP))
        """)
    Page<Integer> findPublicIdsMultiBrand(
            @Param("q") String q,
            @Param("thuongHieuIds") List<Integer> thuongHieuIds,
            @Param("danhMucId") Integer danhMucId,
            @Param("chatLieuId") Integer chatLieuId,
            @Param("xuatXuId") Integer xuatXuId,
            @Param("gioiTinh") Integer gioiTinh,
            @Param("locThuocTinh") boolean locThuocTinh,
            @Param("spIds") List<Long> spIds,
            @Param("mauSacId") Integer mauSacId,
            @Param("kichThuocId") Integer kichThuocId,
            @Param("minPrice") BigDecimal minPrice,
            @Param("maxPrice") BigDecimal maxPrice,
            @Param("onSale") boolean onSale,
            @Param("inStock") boolean inStock,
            Pageable pageable);
    /**
     * Sản phẩm hot: tổng số lượng bán (SUM hoa_don_chi_tiet.so_luong qua chi_tiet_san_pham)
     * Chỉ tính các hóa đơn đã hoàn thành (trang_thai = 3 hoặc > 0 tùy quy ước — dùng != 0 và != -1)
     * Trả về Object[] { sanPhamId, tongBan }
     */
    @Query(value = """
   SELECT TOP (:limit)
       sp.id              AS sanPhamId,
       SUM(hdct.so_luong) AS tongBan
   FROM SAN_PHAM sp
   JOIN CHI_TIET_SAN_PHAM ctsp ON ctsp.san_pham_id = sp.id AND ctsp.trang_thai = 1
   JOIN HOA_DON_CHI_TIET  hdct ON hdct.chi_tiet_san_pham_id = ctsp.id
   JOIN HOA_DON            hd  ON hd.id = hdct.hoa_don_id
   WHERE sp.trang_thai = 1
     AND hd.trang_thai = 3                                   -- chỉ đơn hoàn thành (đổi theo hệ thống bạn)
     AND hd.ngay_tao >= DATEADD(DAY, -90, GETDATE())         -- tuỳ chọn: 90 ngày gần nhất
   GROUP BY sp.id
   HAVING SUM(hdct.so_luong) > 0
   ORDER BY tongBan DESC, sp.id DESC
   """, nativeQuery = true)
    List<Object[]> findSanPhamHotIds(@Param("limit") int limit);

    /** Đếm tổng (dùng cho thống kê) */
    long countByTrangThaiTrue();
}