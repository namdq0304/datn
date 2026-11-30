package com.example.datn.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.event.ApplicationEnvironmentPreparedEvent;
import org.springframework.context.ApplicationListener;
import org.springframework.core.env.Environment;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Tạo database SQL Server (vd VibeFlowDB) nếu chưa có — chạy trước khi Spring tạo DataSource,
 * để máy mới chỉ cần cài SQL Server rồi bấm Run (Hibernate tạo bảng, DuLieuMauSeeder nạp dữ liệu).
 * Lỗi (không kết nối được, không có quyền...) chỉ ghi cảnh báo, ứng dụng vẫn khởi động như cũ.
 * Đăng ký trong {@link com.example.datn.DatnApplication#main}.
 */
public class TaoDatabaseNeuChuaCo implements ApplicationListener<ApplicationEnvironmentPreparedEvent> {

    private static final Pattern DATABASE_NAME = Pattern.compile("(?i);\\s*databaseName\\s*=\\s*([^;]+)");
    private static final Pattern TEN_HOP_LE = Pattern.compile("[A-Za-z0-9_]+");

    @Override
    public void onApplicationEvent(ApplicationEnvironmentPreparedEvent event) {
        Environment env = event.getEnvironment();
        if (!env.getProperty("app.db.auto-create", Boolean.class, true)) return;

        String url = env.getProperty("spring.datasource.url");
        if (url == null || !url.startsWith("jdbc:sqlserver:")) return;
        Matcher m = DATABASE_NAME.matcher(url);
        if (!m.find()) return;
        String ten = m.group(1).trim();
        Logger log = LoggerFactory.getLogger(TaoDatabaseNeuChuaCo.class);
        if (!TEN_HOP_LE.matcher(ten).matches()) {
            log.warn("[db] Tên database '{}' có ký tự lạ → không tự tạo", ten);
            return;
        }

        String urlMaster = m.replaceFirst("");
        try (Connection c = DriverManager.getConnection(urlMaster,
                env.getProperty("spring.datasource.username"), env.getProperty("spring.datasource.password"));
             Statement st = c.createStatement()) {
            st.execute("IF DB_ID(N'" + ten + "') IS NULL CREATE DATABASE [" + ten + "]");
            log.info("[db] Database {} sẵn sàng", ten);
        } catch (Exception e) {
            log.warn("[db] Không tự tạo được database {}: {}", ten, e.getMessage());
        }
    }
}
