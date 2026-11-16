package com.example.datn.entity;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * Mã OTP gửi qua email. Chỉ lưu HASH (SHA-256) của mã, không lưu mã gốc.
 * loai: DANG_KY | QUEN_MAT_KHAU
 */
@Entity
@Table(name = "MA_OTP", indexes = @Index(name = "IX_MA_OTP_EMAIL_LOAI", columnList = "email, loai"))
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor @Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class MaOtpEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    Long id;

    @Column(name = "email", length = 100, nullable = false)
    String email;

    @Column(name = "loai", length = 20, nullable = false)
    String loai;

    @Column(name = "ma_hash", length = 64, nullable = false)
    String maHash;

    @Column(name = "het_han", nullable = false)
    LocalDateTime hetHan;

    @Column(name = "so_lan_sai", nullable = false)
    Integer soLanSai;

    @Column(name = "da_dung", nullable = false)
    Boolean daDung;

    @CreationTimestamp
    @Column(name = "ngay_tao", updatable = false)
    LocalDateTime ngayTao;
}
