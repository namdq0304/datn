package com.example.datn.repository;

import com.example.datn.entity.GiaTriThuocTinhEntity;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface GiaTriThuocTinhRepository extends JpaRepository<GiaTriThuocTinhEntity, Long> {
    List<GiaTriThuocTinhEntity> findByThuocTinhIdInOrderByThuTuAscIdAsc(Collection<Long> thuocTinhIds);
    boolean existsByThuocTinhIdAndGiaTriAndIdNot(Long thuocTinhId, String giaTri, Long id);
    boolean existsByThuocTinhIdAndGiaTri(Long thuocTinhId, String giaTri);
}
