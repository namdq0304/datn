package com.example.datn.service;

import com.example.datn.dto.common.PageResponse;
import com.example.datn.dto.danhgia.*;
import com.example.datn.entity.*;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.ConflictException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.*;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Đánh giá sản phẩm: khách đã mua chấm sao + bình luận + ảnh (tuỳ chọn); shop xem và phản hồi.
 * <pre>
 *  - Chỉ đánh giá dòng hàng thuộc đơn ONLINE của chính khách, đơn đã Hoàn thành (trang_thai = 5).
 *  - Mỗi dòng hàng đánh giá 1 lần.
 *  - Ảnh: JPG/PNG/WEBP, ≤ 5MB, tối đa 5 ảnh.
 * </pre>
 */
@Service
@RequiredArgsConstructor
public class DanhGiaService {

    public static final int TOI_DA_ANH = 5;
    private static final int HOAN_THANH = 5;
    private static final String URL_PREFIX = "/api/hinh-anh/file/";
    private static final String FILE_PREFIX = "danhgia_";
    private static final Map<String, String> ANH_HOP_LE = Map.of(
            "image/jpeg", ".jpg", "image/png", ".png", "image/webp", ".webp");

    private final DanhGiaSanPhamRepository repo;
    private final DanhGiaHinhAnhRepository anhRepo;
    private final HoaDonChiTietRepository hdctRepo;
    private final HoaDonRepository hoaDonRepo;
    private final KhachHangRepository khachHangRepo;
    private final NhanVienRepository nhanVienRepo;
    private final SanPhamRepository sanPhamRepo;
    private final HinhAnhRepository hinhAnhRepo;

    @Value("${app.upload-dir}")
    private String uploadDir;
    private Path root;

    @PostConstruct
    void init() throws IOException {
        root = Paths.get(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(root);
    }

    // ═══════════════════════════ CÔNG KHAI ═══════════════════════════

    @Transactional(readOnly = true)
    public TongQuanDanhGiaResponse tongQuan(Long sanPhamId) {
        Map<Integer, Long> theoSao = new LinkedHashMap<>();
        for (int s = 5; s >= 1; s--) theoSao.put(s, 0L);
        long tong = 0, tongDiem = 0;
        for (Object[] r : repo.demTheoSao(sanPhamId)) {
            int sao = ((Number) r[0]).intValue();
            long dem = ((Number) r[1]).longValue();
            theoSao.put(sao, dem);
            tong += dem;
            tongDiem += sao * dem;
        }
        double tb = tong == 0 ? 0 : Math.round(tongDiem * 10.0 / tong) / 10.0;
        return new TongQuanDanhGiaResponse(sanPhamId, tb, tong, theoSao);
    }

    /** {sanPhamId: {diemTrungBinh, tongSo}} — cho thẻ sản phẩm ở trang danh sách. */
    @Transactional(readOnly = true)
    public Map<Long, Map<String, Object>> tongQuanNhieu(Collection<Long> sanPhamIds) {
        if (sanPhamIds == null || sanPhamIds.isEmpty()) return Map.of();
        Map<Long, Map<String, Object>> kq = new HashMap<>();
        for (Object[] r : repo.tongHopNhieuSanPham(sanPhamIds)) {
            double tb = ((Number) r[1]).doubleValue();
            kq.put(((Number) r[0]).longValue(), Map.of(
                    "diemTrungBinh", Math.round(tb * 10) / 10.0,
                    "tongSo", ((Number) r[2]).longValue()));
        }
        return kq;
    }

    @Transactional(readOnly = true)
    public PageResponse<DanhGiaResponse> danhSachTheoSanPham(Long sanPhamId, Integer soSao, int page, int size) {
        Page<DanhGiaSanPhamEntity> p = repo.timTheoSanPham(sanPhamId, soSao,
                PageRequest.of(Math.max(page - 1, 0), Math.min(Math.max(size, 1), 50), Sort.by(Sort.Order.desc("ngayTao"))));
        return PageResponse.of(p, mapper(p.getContent(), false));
    }

    // ═══════════════════════════ KHÁCH HÀNG ═══════════════════════════

    /** Upload ảnh đánh giá (trước khi gửi) → danh sách url. */
    public List<String> uploadAnh(List<MultipartFile> files) throws IOException {
        khachHangHienTai();
        if (files == null || files.isEmpty()) throw new BadRequestException("Chưa chọn ảnh nào!");
        if (files.size() > TOI_DA_ANH) throw new BadRequestException("Tối đa " + TOI_DA_ANH + " ảnh!");
        List<String> urls = new ArrayList<>();
        for (MultipartFile f : files) {
            if (f.isEmpty()) continue;
            String ext = ANH_HOP_LE.get(f.getContentType());
            if (ext == null) throw new BadRequestException("Chỉ chấp nhận ảnh JPG, PNG, WEBP!");
            if (f.getSize() > 5L * 1024 * 1024) throw new BadRequestException("Mỗi ảnh tối đa 5MB!");
            String ten = FILE_PREFIX + UUID.randomUUID() + ext;
            Files.copy(f.getInputStream(), root.resolve(ten).normalize(), StandardCopyOption.REPLACE_EXISTING);
            urls.add(URL_PREFIX + ten);
        }
        return urls;
    }

    /** Sản phẩm trong 1 đơn của khách + đánh giá (nếu đã có). */
    @Transactional(readOnly = true)
    public List<SanPhamChoDanhGiaResponse> sanPhamCuaDon(Integer hoaDonId) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findById(hoaDonId)
                .filter(h -> Objects.equals(h.getKhachHangId(), kh.getId()))
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));

        List<HoaDonChiTietEntity> dong = hdctRepo.findByHoaDon_Id(hd.getId());
        if (dong.isEmpty()) return List.of();
        List<DanhGiaSanPhamEntity> daCo = repo.findByHoaDonChiTietIdIn(dong.stream().map(HoaDonChiTietEntity::getId).toList());
        Function<DanhGiaSanPhamEntity, DanhGiaResponse> map = mapper(daCo, true);
        Map<Integer, DanhGiaResponse> theoDong = daCo.stream()
                .collect(Collectors.toMap(DanhGiaSanPhamEntity::getHoaDonChiTietId, map));
        Map<Long, String> anh = anhSanPham(dong.stream().map(c -> c.getChiTietSanPham().getSanPham().getId()).collect(Collectors.toSet()));

        return dong.stream().map(c -> {
            SanPhamChiTietEntity spct = c.getChiTietSanPham();
            SanPhamEntity sp = spct.getSanPham();
            return new SanPhamChoDanhGiaResponse(c.getId(), hd.getId(), hd.getMaHoaDon(),
                    sp.getId(), sp.getTenSanPham(), anh.get(sp.getId()), phanLoai(spct), c.getSoLuong(),
                    theoDong.get(c.getId()));
        }).toList();
    }

    @Transactional
    public DanhGiaResponse tao(DanhGiaRequest req) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonChiTietEntity ct = hdctRepo.findById(req.hoaDonChiTietId())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy sản phẩm trong đơn hàng"));
        HoaDonEntity hd = ct.getHoaDon();
        if (!Objects.equals(hd.getKhachHangId(), kh.getId()))
            throw new AccessDeniedException("Đây không phải đơn hàng của bạn");
        if (!Objects.equals(hd.getTrangThai(), HOAN_THANH))
            throw new BadRequestException("Chỉ đánh giá được khi đơn hàng đã hoàn thành!");
        if (repo.existsByHoaDonChiTietId(ct.getId()))
            throw new ConflictException("Bạn đã đánh giá sản phẩm này rồi!");

        String nd = req.noiDung() == null ? "" : req.noiDung().trim();
        SanPhamChiTietEntity spct = ct.getChiTietSanPham();
        DanhGiaSanPhamEntity dg = repo.save(DanhGiaSanPhamEntity.builder()
                .hoaDonChiTietId(ct.getId())
                .hoaDonId(hd.getId())
                .sanPhamId(spct.getSanPham().getId())
                .chiTietSanPhamId(spct.getId())
                .khachHangId(kh.getId())
                .soSao(req.soSao())
                .noiDung(nd.isEmpty() ? null : nd)
                .phanLoai(phanLoai(spct))
                .build());
        luuAnh(dg.getId(), req.hinhAnh());
        return mapper(List.of(dg), true).apply(dg);
    }

    // ═══════════════════════════ QUẢN TRỊ ═══════════════════════════

    @Transactional(readOnly = true)
    public PageResponse<DanhGiaResponse> danhSachQuanTri(Integer soSao, Boolean daPhanHoi, int page, int size) {
        Page<DanhGiaSanPhamEntity> p = repo.timQuanTri(soSao, daPhanHoi,
                PageRequest.of(Math.max(page - 1, 0), Math.min(Math.max(size, 1), 100), Sort.by(Sort.Order.desc("ngayTao"))));
        return PageResponse.of(p, mapper(p.getContent(), true));
    }

    @Transactional(readOnly = true)
    public long soChuaPhanHoi() {
        return repo.countByPhanHoiShopIsNull();
    }

    @Transactional
    public DanhGiaResponse phanHoi(Integer id, String noiDung) {
        DanhGiaSanPhamEntity dg = timTheoId(id);
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        dg.setPhanHoiShop(noiDung.trim());
        dg.setNgayPhanHoi(LocalDateTime.now());
        dg.setNhanVienPhanHoiId(nhanVienRepo.findByEmail(email).map(NhanVienEntity::getId).orElse(null));
        repo.save(dg);
        return mapper(List.of(dg), true).apply(dg);
    }

    @Transactional
    public DanhGiaResponse xoaPhanHoi(Integer id) {
        DanhGiaSanPhamEntity dg = timTheoId(id);
        dg.setPhanHoiShop(null);
        dg.setNgayPhanHoi(null);
        dg.setNhanVienPhanHoiId(null);
        repo.save(dg);
        return mapper(List.of(dg), true).apply(dg);
    }

    // ═══════════════════════════ HỖ TRỢ ═══════════════════════════

    private DanhGiaSanPhamEntity timTheoId(Integer id) {
        return repo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy đánh giá"));
    }

    private void luuAnh(Integer danhGiaId, List<String> urls) {
        if (urls == null || urls.isEmpty()) return;
        int i = 0;
        for (String url : urls) {
            // Chỉ nhận ảnh do API upload đánh giá tạo ra (chặn chèn link ngoài)
            if (url == null || !url.matches("^/api/hinh-anh/file/danhgia_[0-9a-fA-F-]{36}\\.(jpg|png|webp)$"))
                throw new BadRequestException("Ảnh đánh giá không hợp lệ!");
            anhRepo.save(DanhGiaHinhAnhEntity.builder().danhGiaId(danhGiaId).urlAnh(url).thuTu(i++).build());
        }
    }

    /** Nạp theo lô ảnh / tên khách / tên + ảnh sản phẩm / mã đơn rồi trả về hàm map entity → response. */
    private Function<DanhGiaSanPhamEntity, DanhGiaResponse> mapper(List<DanhGiaSanPhamEntity> ds, boolean kemMaDon) {
        if (ds.isEmpty()) return d -> null;
        List<Integer> ids = ds.stream().map(DanhGiaSanPhamEntity::getId).toList();

        Map<Integer, List<String>> anh = new HashMap<>();
        for (DanhGiaHinhAnhEntity h : anhRepo.findByDanhGiaIdInOrderByThuTuAscIdAsc(ids))
            anh.computeIfAbsent(h.getDanhGiaId(), k -> new ArrayList<>()).add(h.getUrlAnh());

        Map<Long, String> tenKh = khachHangRepo.findAllById(ds.stream().map(DanhGiaSanPhamEntity::getKhachHangId).collect(Collectors.toSet()))
                .stream().collect(Collectors.toMap(KhachHangEntity::getId, k -> Optional.ofNullable(k.getHoTen()).orElse("Khách hàng")));

        Set<Long> spIds = ds.stream().map(DanhGiaSanPhamEntity::getSanPhamId).collect(Collectors.toSet());
        Map<Long, String> tenSp = sanPhamRepo.findAllById(spIds.stream().map(Long::intValue).toList()).stream()
                .collect(Collectors.toMap(SanPhamEntity::getId, SanPhamEntity::getTenSanPham));
        Map<Long, String> anhSp = anhSanPham(spIds);

        Map<Integer, String> maHd = new HashMap<>();
        if (kemMaDon) {
            hoaDonRepo.findAllById(ds.stream().map(DanhGiaSanPhamEntity::getHoaDonId).collect(Collectors.toSet()))
                    .forEach(h -> maHd.put(h.getId(), h.getMaHoaDon()));
        }

        return d -> new DanhGiaResponse(
                d.getId(), d.getSanPhamId(), tenSp.get(d.getSanPhamId()), anhSp.get(d.getSanPhamId()),
                d.getSoSao(), d.getNoiDung(), d.getPhanLoai(), anh.getOrDefault(d.getId(), List.of()),
                tenKh.getOrDefault(d.getKhachHangId(), "Khách hàng"), d.getNgayTao(),
                d.getPhanHoiShop(), d.getNgayPhanHoi(),
                kemMaDon ? maHd.get(d.getHoaDonId()) : null);
    }

    private Map<Long, String> anhSanPham(Collection<Long> spIds) {
        Map<Long, String> kq = new HashMap<>();
        if (spIds.isEmpty()) return kq;
        for (var h : hinhAnhRepo.findAnhDaiDien(spIds.stream().map(Long::intValue).toList()))
            kq.putIfAbsent(((Number) h.getSanPhamId()).longValue(), h.getUrlAnh());
        return kq;
    }

    private static String phanLoai(SanPhamChiTietEntity spct) {
        List<String> p = new ArrayList<>();
        if (spct.getMauSac() != null && spct.getMauSac().getTenMau() != null) p.add(spct.getMauSac().getTenMau());
        if (spct.getKichThuoc() != null && spct.getKichThuoc().getTenKichThuoc() != null) p.add("Size " + spct.getKichThuoc().getTenKichThuoc());
        return p.isEmpty() ? null : String.join(" · ", p);
    }

    private KhachHangEntity khachHangHienTai() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return khachHangRepo.findByEmail(email)
                .orElseThrow(() -> new AccessDeniedException("Tài khoản không phải khách hàng"));
    }
}
