package com.example.datn.repository;

import com.example.datn.entity.DiaChiKhachHangEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface DiaChiKhachHangRepository extends JpaRepository<DiaChiKhachHangEntity, Integer> {

    List<DiaChiKhachHangEntity> findByKhachHangIdOrderByMacDinhDescIdDesc(Long khachHangId);

    Optional<DiaChiKhachHangEntity> findByIdAndKhachHangId(Integer id, Long khachHangId);

    Optional<DiaChiKhachHangEntity> findFirstByKhachHangIdOrderByIdDesc(Long khachHangId);

    long countByKhachHangId(Long khachHangId);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("UPDATE DiaChiKhachHangEntity d SET d.macDinh = false WHERE d.khachHangId = :khId")
    void boMacDinh(@Param("khId") Long khachHangId);
}
