package com.example.datn.repository;

import com.example.datn.entity.DanhGiaSanPhamEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface DanhGiaSanPhamRepository extends JpaRepository<DanhGiaSanPhamEntity, Integer> {

    boolean existsByHoaDonChiTietId(Integer hoaDonChiTietId);

    List<DanhGiaSanPhamEntity> findByHoaDonChiTietIdIn(Collection<Integer> hoaDonChiTietIds);

    /** Đánh giá của 1 sản phẩm, lọc theo số sao (null = tất cả). */
    @Query("""
           SELECT d FROM DanhGiaSanPhamEntity d
           WHERE d.sanPhamId = :sp AND (:soSao IS NULL OR d.soSao = :soSao)
           """)
    Page<DanhGiaSanPhamEntity> timTheoSanPham(@Param("sp") Long sanPhamId, @Param("soSao") Integer soSao, Pageable pageable);

    /** [soSao, số lượng] */
    @Query("SELECT d.soSao, COUNT(d) FROM DanhGiaSanPhamEntity d WHERE d.sanPhamId = :sp GROUP BY d.soSao")
    List<Object[]> demTheoSao(@Param("sp") Long sanPhamId);

    /** [sanPhamId, điểm TB, tổng số] cho nhiều sản phẩm. */
    @Query("""
           SELECT d.sanPhamId, AVG(d.soSao * 1.0), COUNT(d) FROM DanhGiaSanPhamEntity d
           WHERE d.sanPhamId IN :ids GROUP BY d.sanPhamId
           """)
    List<Object[]> tongHopNhieuSanPham(@Param("ids") Collection<Long> sanPhamIds);

    /** Màn quản trị: lọc theo sao và đã / chưa phản hồi (null = tất cả). */
    @Query("""
           SELECT d FROM DanhGiaSanPhamEntity d
           WHERE (:soSao IS NULL OR d.soSao = :soSao)
             AND (:daPhanHoi IS NULL
                  OR (:daPhanHoi = true AND d.phanHoiShop IS NOT NULL)
                  OR (:daPhanHoi = false AND d.phanHoiShop IS NULL))
           """)
    Page<DanhGiaSanPhamEntity> timQuanTri(@Param("soSao") Integer soSao, @Param("daPhanHoi") Boolean daPhanHoi, Pageable pageable);

    long countByPhanHoiShopIsNull();
}
