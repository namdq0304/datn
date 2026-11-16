package com.example.datn.service;

import com.example.datn.entity.MaOtpEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.repository.MaOtpRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.HexFormat;

/**
 * OTP 6 số gửi qua email.
 *  - Hết hạn sau app.otp.het-han-phut (mặc định 5 phút).
 *  - Gửi lại tối thiểu cách nhau 60 giây, tối đa 5 lần / giờ / email / mục đích.
 *  - Nhập sai 5 lần → mã bị hủy, phải gửi mã mới.
 */
@Service
@RequiredArgsConstructor
public class OtpService {

    public static final String DANG_KY = "DANG_KY";
    public static final String QUEN_MAT_KHAU = "QUEN_MAT_KHAU";

    private static final int SO_LAN_SAI_TOI_DA = 5;
    private static final int GUI_TOI_DA_MOI_GIO = 5;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final MaOtpRepository repo;
    private final EmailService emailService;

    @Value("${app.otp.het-han-phut:5}")
    private int hetHanPhut;

    @Value("${app.otp.cho-gui-lai-giay:60}")
    private int choGuiLaiGiay;

    public int getChoGuiLaiGiay() {
        return choGuiLaiGiay;
    }

    /** Sinh + gửi OTP mới (mã cũ của cùng email/mục đích bị hủy). */
    @Transactional
    public void guiOtp(String email, String loai) {
        LocalDateTime now = LocalDateTime.now();
        repo.findFirstByEmailAndLoaiOrderByIdDesc(email, loai).ifPresent(cu -> {
            long daQua = Duration.between(cu.getNgayTao(), now).getSeconds();
            if (daQua < choGuiLaiGiay) {
                throw new BadRequestException("Vui lòng đợi " + (choGuiLaiGiay - daQua) + " giây trước khi gửi lại mã!");
            }
        });
        if (repo.countByEmailAndLoaiAndNgayTaoAfter(email, loai, now.minusHours(1)) >= GUI_TOI_DA_MOI_GIO) {
            throw new BadRequestException("Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau 1 giờ!");
        }

        repo.huyTatCa(email, loai);
        String ma = String.format("%06d", RANDOM.nextInt(1_000_000));
        repo.save(MaOtpEntity.builder()
                .email(email).loai(loai).maHash(hash(email, loai, ma))
                .hetHan(now.plusMinutes(hetHanPhut))
                .soLanSai(0).daDung(false)
                .build());

        String mucDich = DANG_KY.equals(loai) ? "đăng ký tài khoản" : "đặt lại mật khẩu";
        try {
            emailService.guiOtp(email, ma, mucDich, hetHanPhut);
        } catch (IllegalStateException e) {
            throw new BadRequestException(e.getMessage()); // rollback → không lưu mã chưa gửi được
        }
    }

    /**
     * Kiểm tra OTP; đúng → đánh dấu đã dùng. Sai → tăng số lần sai (được lưu lại dù ném lỗi).
     * Chạy transaction riêng để lần nhập sai vẫn được ghi nhận.
     */
    @Transactional(propagation = Propagation.REQUIRES_NEW, noRollbackFor = BadRequestException.class)
    public void xacMinh(String email, String loai, String ma) {
        if (ma == null || !ma.trim().matches("\\d{6}")) {
            throw new BadRequestException("Mã OTP gồm 6 chữ số!");
        }
        MaOtpEntity otp = repo.findFirstByEmailAndLoaiAndDaDungFalseOrderByIdDesc(email, loai)
                .orElseThrow(() -> new BadRequestException("Mã OTP không đúng hoặc đã hết hạn. Vui lòng gửi mã mới!"));

        if (otp.getHetHan().isBefore(LocalDateTime.now())) {
            otp.setDaDung(true);
            repo.save(otp);
            throw new BadRequestException("Mã OTP đã hết hạn. Vui lòng gửi mã mới!");
        }
        if (!MessageDigest.isEqual(otp.getMaHash().getBytes(StandardCharsets.UTF_8),
                hash(email, loai, ma.trim()).getBytes(StandardCharsets.UTF_8))) {
            int sai = otp.getSoLanSai() + 1;
            otp.setSoLanSai(sai);
            if (sai >= SO_LAN_SAI_TOI_DA) otp.setDaDung(true);
            repo.save(otp);
            throw new BadRequestException(sai >= SO_LAN_SAI_TOI_DA
                    ? "Nhập sai quá " + SO_LAN_SAI_TOI_DA + " lần. Vui lòng gửi mã mới!"
                    : "Mã OTP không đúng! Còn " + (SO_LAN_SAI_TOI_DA - sai) + " lần thử.");
        }
        otp.setDaDung(true);
        repo.save(otp);
    }

    /** Dọn OTP hết hạn quá 1 ngày (mỗi giờ). */
    @Scheduled(fixedDelay = 3_600_000, initialDelay = 60_000)
    @Transactional
    public void donDep() {
        repo.xoaHetHan(LocalDateTime.now().minusDays(1));
    }

    private static String hash(String email, String loai, String ma) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] h = md.digest((email + "|" + loai + "|" + ma).getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(h);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
