package com.example.datn.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.springframework.web.util.HtmlUtils;

import java.io.UnsupportedEncodingException;

/**
 * Gửi email qua SMTP (cấu hình spring.mail.* trong application.properties).
 * Chưa cấu hình MAIL_USERNAME → KHÔNG gửi, chỉ in mã ra log (chế độ dev để test trên máy).
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class EmailService {

    private final ObjectProvider<JavaMailSender> mailSenderProvider;

    @Value("${spring.mail.username:}")
    private String username;

    @Value("${app.mail.from-name:VibeFlow Sneakers}")
    private String fromName;

    public boolean daCauHinh() {
        return username != null && !username.isBlank() && mailSenderProvider.getIfAvailable() != null;
    }

    /** Gửi email chứa mã OTP. Ném IllegalStateException nếu SMTP lỗi. */
    public void guiOtp(String toEmail, String maOtp, String mucDich, int phutHetHan) {
        if (!daCauHinh()) {
            log.warn("[DEV] Chưa cấu hình email SMTP — OTP {} cho {} là: {}"
                    + "  (đặt biến môi trường MAIL_USERNAME + MAIL_PASSWORD để gửi mail thật)", mucDich, toEmail, maOtp);
            return;
        }
        String html = """
                <div style="font-family:Arial,sans-serif;max-width:480px;margin:auto;padding:24px;border:1px solid #e2e8f0;border-radius:16px">
                  <h2 style="margin:0 0 8px;color:#0f172a">VibeFlow Sneakers</h2>
                  <p style="color:#334155">Mã xác thực để <b>%s</b> của bạn là:</p>
                  <div style="font-size:32px;font-weight:800;letter-spacing:8px;background:#f1f5f9;border-radius:12px;padding:16px;text-align:center;color:#0f172a">%s</div>
                  <p style="color:#64748b;font-size:13px">Mã có hiệu lực trong %d phút. Không chia sẻ mã này cho bất kỳ ai, kể cả nhân viên VibeFlow.</p>
                  <p style="color:#94a3b8;font-size:12px">Nếu bạn không yêu cầu, hãy bỏ qua email này.</p>
                </div>
                """.formatted(HtmlUtils.htmlEscape(mucDich), maOtp, phutHetHan);
        try {
            JavaMailSender sender = mailSenderProvider.getObject();
            MimeMessage msg = sender.createMimeMessage();
            MimeMessageHelper h = new MimeMessageHelper(msg, false, "UTF-8");
            h.setFrom(username, fromName);
            h.setTo(toEmail);
            h.setSubject("[VibeFlow] Mã xác thực " + maOtp);
            h.setText(html, true);
            sender.send(msg);
            log.info("Đã gửi OTP {} tới {}", mucDich, toEmail);
        } catch (MailException | MessagingException | UnsupportedEncodingException e) {
            log.error("Gửi email OTP thất bại tới {}", toEmail, e);
            throw new IllegalStateException("Không gửi được email, vui lòng thử lại sau!");
        }
    }
}
