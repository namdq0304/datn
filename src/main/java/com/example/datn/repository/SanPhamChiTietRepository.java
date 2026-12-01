package com.example.datn.repository;

import com.example.datn.entity.SanPhamChiTietEntity;
import com.example.datn.entity.SanPhamEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

@Repository
public interface SanPhamChiTietRepository extends JpaRepository<SanPhamChiTietEntity, Long> {

    Optional<SanPhamChiTietEntity> findByMaChiTiet(String maChiTiet);

    boolean existsByMaChiTiet(String maChiTiet);

    List<SanPhamChiTietEntity> findBySanPham_Id(Long sanPhamId);

    List<SanPhamChiTietEntity> findByTrangThai(Boolean trangThai);



    @Query("""
       SELECT c FROM SanPhamChiTietEntity c
       JOIN FETCH c.sanPham
       JOIN FETCH c.mauSac
       JOIN FETCH c.kichThuoc
       WHERE c.sanPham.id = :sanPhamId AND c.trangThai = true
       """)
    List<SanPhamChiTietEntity> findActiveBySanPham(@Param("sanPhamId") Long sanPhamId);

    /** Màn quản trị: mọi biến thể của sản phẩm, kể cả đang NGỪNG BÁN (trangThai = false). */
    @Query("""
       SELECT c FROM SanPhamChiTietEntity c
       JOIN FETCH c.sanPham
       JOIN FETCH c.mauSac
       JOIN FETCH c.kichThuoc
       WHERE c.sanPham.id = :sanPhamId
       """)
    List<SanPhamChiTietEntity> findAllBySanPhamQuanTri(@Param("sanPhamId") Long sanPhamId);

    /** Đã có biến thể (sản phẩm + màu + size) chưa — bất kể đang bán hay ngừng bán. */
    boolean existsBySanPham_IdAndMauSac_IdAndKichThuoc_Id(Long sanPhamId, Long mauSacId, Long kichThuocId);

    Optional<SanPhamChiTietEntity> findByIdAndTrangThaiTrue(Long id);

    /** Giá + tồn cho lưới POS — tính trên mọi biến thể đang bán có giá (kể cả hết hàng). */
    interface GiaBanHang {
        Long getSanPhamId();
        BigDecimal getGiaMin();
        BigDecimal getGiaMax();
        Long getTonKho();
    }

    @Query("""
       SELECT c.sanPham.id AS sanPhamId,
              MIN(c.giaBan) AS giaMin,
              MAX(c.giaBan) AS giaMax,
              SUM(COALESCE(c.soLuong, 0)) AS tonKho
       FROM SanPhamChiTietEntity c
       WHERE c.sanPham.id IN :ids AND c.trangThai = true AND c.giaBan IS NOT NULL
       GROUP BY c.sanPham.id
       """)
    List<GiaBanHang> giaBanHang(@Param("ids") Collection<Long> ids);

    /**
     * Lấy biến thể + KHÓA DÒNG (UPDLOCK) để trừ tồn kho khi tạo hóa đơn.
     * Giao dịch khác muốn bán cùng biến thể phải chờ → không bán vượt tồn.
     * Chỉ lấy biến thể đang bán của sản phẩm đang bán.
     */
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("""
       SELECT c FROM SanPhamChiTietEntity c
       WHERE c.id = :id AND c.trangThai = true AND c.sanPham.trangThai = true
       """)
    Optional<SanPhamChiTietEntity> findDangBanForUpdate(@Param("id") Long id);

    /** Khóa dòng biến thể bất kể trạng thái — dùng khi hoàn kho (hủy hóa đơn). */
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT c FROM SanPhamChiTietEntity c WHERE c.id = :id")
    Optional<SanPhamChiTietEntity> findByIdForUpdate(@Param("id") Long id);

    boolean existsBySanPham_IdAndMauSac_IdAndKichThuoc_IdAndTrangThaiTrue(
            Long sanPhamId, Long mauSacId, Long kichThuocId);
    @Query("""
       SELECT c.sanPham.id, SUM(c.soLuong)
       FROM SanPhamChiTietEntity c
       WHERE c.sanPham.id IN :ids AND c.trangThai = true
       GROUP BY c.sanPham.id
       """)
    List<Object[]> sumSoLuongBySanPhamIds(@Param("ids") List<Long> ids);


    interface GiaTongHop {
        Integer getSanPhamId();
        BigDecimal getGiaMin();
        BigDecimal getGiaMax();
        Long getTonKho();
    }

    @Query("""
    SELECT ct.sanPham.id AS sanPhamId,
           MIN(ct.giaBan) AS giaMin,
           MAX(ct.giaBan) AS giaMax,
           SUM(ct.soLuong) AS tonKho
    FROM SanPhamChiTietEntity ct
    WHERE ct.sanPham.id IN :ids AND ct.trangThai = true AND ct.soLuong > 0
    GROUP BY ct.sanPham.id
    """)
    List<GiaTongHop> tongHopGia(@Param("ids") Collection<Integer> ids);

    /** Màn Quản lý sản phẩm: khoảng giá bán trên các biến thể đang bán (kể cả hết hàng) + số biến thể chưa có giá. */
    interface GiaQuanTri {
        Long getSanPhamId();
        BigDecimal getGiaMin();
        BigDecimal getGiaMax();
        Long getSoChuaGia();
    }

    @Query("""
    SELECT ct.sanPham.id AS sanPhamId,
           MIN(ct.giaBan) AS giaMin,
           MAX(ct.giaBan) AS giaMax,
           SUM(CASE WHEN ct.giaBan IS NULL OR ct.giaBan <= 0 THEN 1 ELSE 0 END) AS soChuaGia
    FROM SanPhamChiTietEntity ct
    WHERE ct.sanPham.id IN :ids AND ct.trangThai = true
    GROUP BY ct.sanPham.id
    """)
    List<GiaQuanTri> giaQuanTri(@Param("ids") Collection<Long> ids);

    // ───────────── Màn "Quản lý biến thể": lọc + phân trang trên mọi sản phẩm ─────────────
    String QUAN_LY_WHERE = """
        WHERE c.trangThai = true
          AND (:conBan IS NULL OR sp.trangThai = :conBan)
          AND (:sanPhamId IS NULL OR sp.id = :sanPhamId)
          AND (:q = '' OR LOWER(sp.tenSanPham) LIKE LOWER(CONCAT('%', :q, '%'))
                       OR LOWER(sp.maSanPham)  LIKE LOWER(CONCAT('%', :q, '%'))
                       OR LOWER(c.maChiTiet)   LIKE LOWER(CONCAT('%', :q, '%')))
          AND (:danhMucId   IS NULL OR sp.danhMucId   = :danhMucId)
          AND (:thuongHieuId IS NULL OR sp.thuongHieuId = :thuongHieuId)
          AND (:mauSacId    IS NULL OR ms.id = :mauSacId)
          AND (:kichThuocId IS NULL OR kt.id = :kichThuocId)
          AND (:tonKho = ''
               OR (:tonKho = 'het'     AND COALESCE(c.soLuong, 0) = 0)
               OR (:tonKho = 'sap_het' AND COALESCE(c.soLuong, 0) BETWEEN 1 AND :nguongSapHet)
               OR (:tonKho = 'con'     AND COALESCE(c.soLuong, 0) > 0))
          AND (:giaMin IS NULL OR c.giaBan >= :giaMin)
          AND (:giaMax IS NULL OR c.giaBan <= :giaMax)
          AND (:chuaCoGia = false OR c.giaBan IS NULL OR c.giaNhap IS NULL)
        """;

    @Query(value = """
        SELECT c FROM SanPhamChiTietEntity c
        JOIN FETCH c.sanPham sp JOIN FETCH c.mauSac ms JOIN FETCH c.kichThuoc kt
        """ + QUAN_LY_WHERE,
        countQuery = """
        SELECT COUNT(c) FROM SanPhamChiTietEntity c
        JOIN c.sanPham sp JOIN c.mauSac ms JOIN c.kichThuoc kt
        """ + QUAN_LY_WHERE)
    org.springframework.data.domain.Page<SanPhamChiTietEntity> quanLy(
            @Param("q") String q,
            @Param("conBan") Boolean conBan,
            @Param("danhMucId") Integer danhMucId,
            @Param("thuongHieuId") Integer thuongHieuId,
            @Param("mauSacId") Long mauSacId,
            @Param("kichThuocId") Long kichThuocId,
            @Param("tonKho") String tonKho,
            @Param("nguongSapHet") int nguongSapHet,
            @Param("giaMin") BigDecimal giaMin,
            @Param("giaMax") BigDecimal giaMax,
            @Param("chuaCoGia") boolean chuaCoGia,
            @Param("sanPhamId") Long sanPhamId,
            org.springframework.data.domain.Pageable pageable);

    /** Tổng quan kho (biến thể đang bán của sản phẩm đang bán): { tổng biến thể, hết hàng, sắp hết, tổng tồn, giá trị tồn theo giá nhập } */
    @Query("""
        SELECT COUNT(c),
               SUM(CASE WHEN COALESCE(c.soLuong, 0) = 0 THEN 1 ELSE 0 END),
               SUM(CASE WHEN COALESCE(c.soLuong, 0) BETWEEN 1 AND :nguong THEN 1 ELSE 0 END),
               COALESCE(SUM(c.soLuong), 0),
               COALESCE(SUM(COALESCE(c.soLuong, 0) * COALESCE(c.giaNhap, 0)), 0)
        FROM SanPhamChiTietEntity c
        WHERE c.trangThai = true AND c.sanPham.trangThai = true
        """)
    List<Object[]> tongQuanKho(@Param("nguong") int nguong);
}