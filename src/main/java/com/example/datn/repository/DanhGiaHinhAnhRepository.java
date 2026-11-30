package com.example.datn.repository;

import com.example.datn.entity.DanhGiaHinhAnhEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface DanhGiaHinhAnhRepository extends JpaRepository<DanhGiaHinhAnhEntity, Integer> {

    List<DanhGiaHinhAnhEntity> findByDanhGiaIdInOrderByThuTuAscIdAsc(Collection<Integer> danhGiaIds);

    @Modifying(flushAutomatically = true)
    @Query("DELETE FROM DanhGiaHinhAnhEntity h WHERE h.danhGiaId = :id")
    void xoaTheoDanhGia(@Param("id") Integer danhGiaId);
}
