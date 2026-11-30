package com.example.datn.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.core.io.Resource;
import org.springframework.core.io.support.PathMatchingResourcePatternResolver;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.StatementCallback;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Comparator;
import java.util.regex.Pattern;

/**
 * Nạp dữ liệu mẫu lúc khởi động — thay cho việc chạy tay các file .sql trong SSMS.
 *
 * <ul>
 *   <li>Bảng: Hibernate tự tạo / thêm cột từ entity ({@code spring.jpa.hibernate.ddl-auto=update}).</li>
 *   <li>Dữ liệu: chạy lần lượt {@code classpath:db/seed/*.sql} (theo tên file), batch tách bằng dòng {@code GO}.</li>
 *   <li>Chỉ chạy khi DB còn trống (bảng VAI_TRO chưa có dòng nào) → DB đang có dữ liệu không bị đụng tới.</li>
 *   <li>Toàn bộ seed nằm trong 1 transaction: lỗi giữa chừng thì rollback hết, lần khởi động sau chạy lại.</li>
 * </ul>
 * Tắt: {@code app.seed.enabled=false}.
 */
@Slf4j
@Component
@Order(0)
@RequiredArgsConstructor
public class DuLieuMauSeeder implements ApplicationRunner {

    private static final String THU_MUC_SEED = "classpath:db/seed/*.sql";
    /** Dòng chỉ chứa GO (không phân biệt hoa thường) = kết thúc 1 batch, giống SSMS / sqlcmd. */
    private static final Pattern TACH_BATCH = Pattern.compile("(?im)^\\s*GO\\s*;?\\s*$");

    private final JdbcTemplate jdbc;
    private final TransactionTemplate tx;

    @Value("${app.seed.enabled:true}")
    private boolean batSeed;

    @Override
    public void run(ApplicationArguments args) throws Exception {
        if (!batSeed) {
            log.info("[seed] app.seed.enabled=false → bỏ qua nạp dữ liệu mẫu");
            return;
        }
        Integer soVaiTro = jdbc.queryForObject("SELECT COUNT(*) FROM VAI_TRO", Integer.class);
        if (soVaiTro != null && soVaiTro > 0) {
            log.info("[seed] DB đã có dữ liệu (VAI_TRO = {} dòng) → bỏ qua nạp dữ liệu mẫu", soVaiTro);
            return;
        }

        Resource[] files = new PathMatchingResourcePatternResolver().getResources(THU_MUC_SEED);
        Arrays.sort(files, Comparator.comparing(r -> String.valueOf(r.getFilename())));
        log.info("[seed] DB trống → nạp dữ liệu mẫu từ {} file", files.length);

        tx.executeWithoutResult(status -> {
            for (Resource file : files) chayFile(file);
        });

        log.info("[seed] Xong: {} sản phẩm, {} biến thể, {} nhân viên, {} khách hàng",
                dem("SAN_PHAM"), dem("CHI_TIET_SAN_PHAM"), dem("NHAN_VIEN"), dem("KHACH_HANG"));
    }

    private void chayFile(Resource file) {
        String noiDung;
        try {
            noiDung = file.getContentAsString(StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new IllegalStateException("Không đọc được file seed " + file.getFilename(), e);
        }
        String[] batches = TACH_BATCH.split(noiDung);
        int stt = 0;
        for (String batch : batches) {
            stt++;
            if (batch.isBlank()) continue;
            try {
                chayBatch(batch);
            } catch (RuntimeException e) {
                throw new IllegalStateException("Seed lỗi ở file " + file.getFilename() + ", batch #" + stt
                        + ": " + e.getMessage(), e);
            }
        }
        log.info("[seed] Đã chạy {}", file.getFilename());
    }

    /**
     * Chạy 1 batch T-SQL. Driver SQL Server chỉ báo lỗi của các câu phía sau khi duyệt hết kết quả,
     * nên phải đọc hết update count / result set.
     */
    private void chayBatch(String sql) {
        jdbc.execute((StatementCallback<Void>) st -> {
            boolean coResultSet = st.execute(sql);
            while (coResultSet || st.getUpdateCount() != -1) {
                coResultSet = st.getMoreResults();
            }
            return null;
        });
    }

    private Integer dem(String bang) {
        return jdbc.queryForObject("SELECT COUNT(*) FROM " + bang, Integer.class);
    }
}
