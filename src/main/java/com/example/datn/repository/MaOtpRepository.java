package com.example.datn.repository;

import com.example.datn.entity.MaOtpEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.Optional;

public interface MaOtpRepository extends JpaRepository<MaOtpEntity, Long> {

    /** OTP mới nhất còn dùng được của 1 email cho 1 mục đích. */
    Optional<MaOtpEntity> findFirstByEmailAndLoaiAndDaDungFalseOrderByIdDesc(String email, String loai);

    /** OTP gửi gần nhất (kể cả đã dùng) — để chặn gửi liên tục. */
    Optional<MaOtpEntity> findFirstByEmailAndLoaiOrderByIdDesc(String email, String loai);

    long countByEmailAndLoaiAndNgayTaoAfter(String email, String loai, LocalDateTime from);

    @Modifying
    @Query("UPDATE MaOtpEntity o SET o.daDung = true WHERE o.email = :email AND o.loai = :loai AND o.daDung = false")
    void huyTatCa(@Param("email") String email, @Param("loai") String loai);

    @Modifying
    @Query("DELETE FROM MaOtpEntity o WHERE o.hetHan < :moc")
    int xoaHetHan(@Param("moc") LocalDateTime moc);
}
