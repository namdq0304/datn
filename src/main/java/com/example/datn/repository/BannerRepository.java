package com.example.datn.repository;

import com.example.datn.entity.BannerEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface BannerRepository extends JpaRepository<BannerEntity, Integer> {

    List<BannerEntity> findAllByOrderByThuTuAscIdDesc();

    /** Banner đang bật và đang trong thời gian hiển thị. */
    @Query("""
            SELECT b FROM BannerEntity b
            WHERE b.trangThai = true
              AND (b.ngayBatDau IS NULL OR b.ngayBatDau <= :now)
              AND (b.ngayKetThuc IS NULL OR b.ngayKetThuc > :now)
            ORDER BY b.thuTu ASC, b.id DESC
            """)
    List<BannerEntity> findDangHienThi(@Param("now") LocalDateTime now);

    long countByUrlAnh(String urlAnh);
}
