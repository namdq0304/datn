package com.example.datn.repository;

import com.example.datn.entity.SanPhamThuocTinhEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface SanPhamThuocTinhRepository extends JpaRepository<SanPhamThuocTinhEntity, Long> {

    List<SanPhamThuocTinhEntity> findBySanPhamId(Integer sanPhamId);

    List<SanPhamThuocTinhEntity> findByGiaTriIdIn(Collection<Long> giaTriIds);

    @Modifying
    @Query("DELETE FROM SanPhamThuocTinhEntity x WHERE x.sanPhamId = :sanPhamId")
    void xoaTheoSanPham(@Param("sanPhamId") Integer sanPhamId);

    /** Đổi môn sản phẩm → bỏ các thuộc tính riêng của môn cũ (giữ thuộc tính dùng chung + môn mới). */
    @Modifying
    @Query("""
       DELETE FROM SanPhamThuocTinhEntity x
       WHERE x.sanPhamId = :sanPhamId
         AND x.thuocTinhId IN (SELECT t.id FROM ThuocTinhEntity t
                               WHERE t.danhMucId IS NOT NULL
                                 AND (:danhMucId IS NULL OR t.danhMucId <> :danhMucId))
       """)
    void xoaThuocTinhKhacMon(@Param("sanPhamId") Integer sanPhamId, @Param("danhMucId") Integer danhMucId);

    boolean existsByThuocTinhId(Long thuocTinhId);
    boolean existsByGiaTriId(Long giaTriId);
}
