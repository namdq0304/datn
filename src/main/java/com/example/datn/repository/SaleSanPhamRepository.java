package com.example.datn.repository;

import com.example.datn.entity.SaleSanPhamEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;

public interface SaleSanPhamRepository extends JpaRepository<SaleSanPhamEntity, Long> {

    List<SaleSanPhamEntity> findBySanPhamIdOrderByNgayBatDauDescIdDesc(Long sanPhamId);

    /** Sale đang chạy của các sản phẩm (mỗi sản phẩm tối đa 1 vì không cho trùng thời gian). */
    @Query("""
       SELECT s FROM SaleSanPhamEntity s
       WHERE s.sanPhamId IN :ids AND s.trangThai = true AND s.ngayBatDau <= :now AND s.ngayKetThuc > :now
       """)
    List<SaleSanPhamEntity> dangChay(@Param("ids") Collection<Long> ids, @Param("now") LocalDateTime now);

    /** Mọi sale đang chạy (badge ở danh sách sản phẩm admin). */
    @Query("""
       SELECT s FROM SaleSanPhamEntity s
       WHERE s.trangThai = true AND s.ngayBatDau <= :now AND s.ngayKetThuc > :now
       """)
    List<SaleSanPhamEntity> tatCaDangChay(@Param("now") LocalDateTime now);

    /** Quy tắc chặt: sản phẩm đã có sale khác CHƯA KẾT THÚC (bất kể bật / tắt) chưa. */
    @Query("""
       SELECT COUNT(s) > 0 FROM SaleSanPhamEntity s
       WHERE s.sanPhamId = :sanPhamId AND s.id <> :boQuaId AND s.ngayKetThuc > :now
       """)
    boolean conSaleChuaKetThuc(@Param("sanPhamId") Long sanPhamId, @Param("now") LocalDateTime now,
                               @Param("boQuaId") Long boQuaId);

    /** Có sale khác (đang bật) trùng khoảng thời gian không. */
    @Query("""
       SELECT COUNT(s) > 0 FROM SaleSanPhamEntity s
       WHERE s.sanPhamId = :sanPhamId AND s.trangThai = true AND s.id <> :boQuaId
         AND s.ngayBatDau < :den AND s.ngayKetThuc > :tu
       """)
    boolean trungThoiGian(@Param("sanPhamId") Long sanPhamId, @Param("tu") LocalDateTime tu,
                          @Param("den") LocalDateTime den, @Param("boQuaId") Long boQuaId);
}
