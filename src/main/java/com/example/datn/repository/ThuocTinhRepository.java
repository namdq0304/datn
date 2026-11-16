package com.example.datn.repository;

import com.example.datn.entity.ThuocTinhEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ThuocTinhRepository extends JpaRepository<ThuocTinhEntity, Long> {

    boolean existsByMaThuocTinh(String ma);
    boolean existsByMaThuocTinhAndIdNot(String ma, Long id);

    /**
     * Thuộc tính áp dụng cho 1 môn: của môn đó + dùng chung (danh_muc_id NULL).
     * danhMucId = NULL → chỉ thuộc tính dùng chung. tatCa = true → mọi thuộc tính (màn admin).
     */
    @Query("""
       SELECT t FROM ThuocTinhEntity t
       WHERE (:tatCa = true OR t.danhMucId IS NULL OR t.danhMucId = :danhMucId)
         AND (:conHoatDong = false OR t.trangThai = true)
       ORDER BY CASE WHEN t.danhMucId IS NULL THEN 1 ELSE 0 END, t.thuTu, t.id
       """)
    List<ThuocTinhEntity> timTheoDanhMuc(@Param("danhMucId") Integer danhMucId,
                                         @Param("tatCa") boolean tatCa,
                                         @Param("conHoatDong") boolean conHoatDong);
}
