package com.example.datn.service;

import com.example.datn.dto.banner.BannerRequest;
import com.example.datn.entity.BannerEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.BannerRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * Quản lý banner trang chủ. Ảnh lưu chung thư mục app.upload-dir với ảnh sản phẩm
 * (tên file bắt đầu bằng "banner_") nên được phục vụ qua GET /api/hinh-anh/file/{tên} (public).
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class BannerService {

    private static final Map<String, String> ALLOWED_TYPES = Map.of(
            "image/jpeg", ".jpg",
            "image/png", ".png",
            "image/webp", ".webp",
            "image/gif", ".gif");
    private static final String URL_PREFIX = "/api/hinh-anh/file/";
    private static final String FILE_PREFIX = "banner_";

    private final BannerRepository repo;

    @Value("${app.upload-dir}")
    private String uploadDir;
    private Path root;

    @PostConstruct
    void init() throws IOException {
        root = Paths.get(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(root);
    }

    @Transactional(readOnly = true)
    public List<BannerEntity> danhSach() {
        return repo.findAllByOrderByThuTuAscIdDesc();
    }

    @Transactional(readOnly = true)
    public List<BannerEntity> dangHienThi() {
        return repo.findDangHienThi(LocalDateTime.now());
    }

    @Transactional(readOnly = true)
    public BannerEntity chiTiet(Integer id) {
        return repo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy banner!"));
    }

    @Transactional
    public BannerEntity tao(BannerRequest req) {
        BannerEntity b = new BannerEntity();
        apDung(b, req);
        return repo.save(b);
    }

    @Transactional
    public BannerEntity capNhat(Integer id, BannerRequest req) {
        BannerEntity b = chiTiet(id);
        String anhCu = b.getUrlAnh();
        apDung(b, req);
        BannerEntity saved = repo.saveAndFlush(b);
        if (!anhCu.equals(saved.getUrlAnh())) xoaFileNeuKhongDung(anhCu);
        return saved;
    }

    @Transactional
    public BannerEntity doiTrangThai(Integer id) {
        BannerEntity b = chiTiet(id);
        b.setTrangThai(!Boolean.TRUE.equals(b.getTrangThai()));
        return repo.save(b);
    }

    @Transactional
    public void xoa(Integer id) {
        BannerEntity b = chiTiet(id);
        repo.delete(b);
        repo.flush();
        xoaFileNeuKhongDung(b.getUrlAnh());
    }

    /** Lưu ảnh banner, trả về URL để gắn vào urlAnh khi tạo / sửa. */
    public String luuAnh(MultipartFile file) throws IOException {
        if (file == null || file.isEmpty()) throw new BadRequestException("Chưa chọn ảnh!");
        String ext = ALLOWED_TYPES.get(file.getContentType());
        if (ext == null) throw new BadRequestException("Chỉ chấp nhận ảnh JPG, PNG, WEBP, GIF!");
        String fileName = FILE_PREFIX + UUID.randomUUID() + ext;
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, root.resolve(fileName).normalize(), StandardCopyOption.REPLACE_EXISTING);
        }
        return URL_PREFIX + fileName;
    }

    // ─────────────────────────────────────────────────────────────────────────

    private void apDung(BannerEntity b, BannerRequest r) {
        if (r.ngayBatDau() != null && r.ngayKetThuc() != null && !r.ngayKetThuc().isAfter(r.ngayBatDau())) {
            throw new BadRequestException("Ngày kết thúc phải sau ngày bắt đầu!");
        }
        String loai = r.loaiLienKet();
        String giaTri = trim(r.giaTriLienKet());
        boolean canGiaTri = List.of(BannerEntity.LK_THUONG_HIEU, BannerEntity.LK_GIOI_TINH,
                BannerEntity.LK_SAN_PHAM, BannerEntity.LK_URL).contains(loai);
        if (canGiaTri && giaTri == null) throw new BadRequestException("Vui lòng nhập giá trị liên kết!");
        if (BannerEntity.LK_SAN_PHAM.equals(loai) && !giaTri.matches("\\d{1,9}")) {
            throw new BadRequestException("Liên kết sản phẩm cần nhập ID sản phẩm (số)!");
        }
        if (BannerEntity.LK_GIOI_TINH.equals(loai) && !giaTri.matches("nam|nu|unisex")) {
            throw new BadRequestException("Giới tính chỉ nhận: nam, nu, unisex!");
        }
        if (BannerEntity.LK_URL.equals(loai) && !(giaTri.startsWith("/") || giaTri.startsWith("https://") || giaTri.startsWith("http://"))) {
            throw new BadRequestException("Đường dẫn phải bắt đầu bằng / hoặc http(s)://");
        }

        b.setTieuDe(trim(r.tieuDe()));
        b.setMoTa(trim(r.moTa()));
        b.setNhan(trim(r.nhan()));
        b.setChuNut(trim(r.chuNut()));
        b.setUrlAnh(r.urlAnh().trim());
        b.setKieuHienThi(r.kieuHienThi());
        b.setMauNen(trim(r.mauNen()) == null ? "indigo" : trim(r.mauNen()));
        b.setLoaiLienKet(loai);
        b.setGiaTriLienKet(canGiaTri ? giaTri : null);
        b.setThuTu(r.thuTu() == null ? 0 : r.thuTu());
        b.setNgayBatDau(r.ngayBatDau());
        b.setNgayKetThuc(r.ngayKetThuc());
        b.setTrangThai(r.trangThai() == null || r.trangThai());
    }

    /** Chỉ xóa file banner do hệ thống upload (banner_*) và không còn banner nào dùng. */
    private void xoaFileNeuKhongDung(String url) {
        if (url == null || !url.startsWith(URL_PREFIX + FILE_PREFIX)) return;
        if (repo.countByUrlAnh(url) > 0) return;
        Path file = root.resolve(url.substring(URL_PREFIX.length())).normalize();
        if (!file.startsWith(root)) return;
        try {
            Files.deleteIfExists(file);
        } catch (IOException e) {
            log.warn("Không xóa được file banner {}: {}", file, e.getMessage());
        }
    }

    private static String trim(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}
