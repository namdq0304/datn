package com.example.datn.controller;

import com.example.datn.dto.ChiTietBulkRequest;
import com.example.datn.dto.ChiTietUpdateRequest;
import com.example.datn.dto.SanPhamChiTietDTO;
import com.example.datn.entity.KichThuocEntity;
import com.example.datn.entity.MauSacEntity;
import com.example.datn.entity.SanPhamChiTietEntity;
import com.example.datn.entity.SanPhamEntity;
import com.example.datn.repository.KichThuocRepository;
import com.example.datn.repository.MauSacRepository;
import com.example.datn.repository.SanPhamChiTietRepository;
import com.example.datn.repository.SanPhamRepository;
import com.example.datn.security.PublicApi;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/chi-tiet-san-pham")
public class SanPhamChiTietController {

    @Autowired
    private SanPhamChiTietRepository repo;
    @Autowired
    private SanPhamRepository sanPhamRepo;
    @Autowired
    private MauSacRepository mauSacRepo;
    @Autowired
    private KichThuocRepository kichThuocRepo;
    @Autowired
    private com.example.datn.service.GiaService giaService;
    @Autowired
    private com.example.datn.repository.LichSuGiaRepository lichSuGiaRepo;
    @Autowired
    private com.example.datn.repository.HinhAnhRepository hinhAnhRepo;

    private boolean isAdmin(Authentication auth) {
        return auth != null && auth.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_ADMIN"));
    }
    @PublicApi
    @GetMapping("/san-pham/{sanPhamId}")
    @Transactional(readOnly = true)
    public ResponseEntity<List<SanPhamChiTietDTO>> getBySanPham(@PathVariable Long sanPhamId,
                                                                @RequestParam(defaultValue = "false") boolean tatCa,
                                                                Authentication auth) {
        boolean admin = isAdmin(auth);
        var sale = giaService.saleDangChay(sanPhamId).orElse(null);
        var list = admin && tatCa ? repo.findAllBySanPhamQuanTri(sanPhamId) : repo.findActiveBySanPham(sanPhamId);
        return ResponseEntity.ok(list.stream()
                .map(e -> toDTO(e, admin, sale)).toList());
    }

    private SanPhamChiTietDTO toDTO(SanPhamChiTietEntity e, boolean admin) {
        return toDTO(e, admin, giaService.saleDangChay(e.getSanPham().getId()).orElse(null));
    }

    /** giaBanHieuLuc = giá khách trả (sau sale); giaGocHieuLuc = giá bán gốc khi đang sale (giá gạch). */
    private SanPhamChiTietDTO toDTO(SanPhamChiTietEntity e, boolean admin, com.example.datn.entity.SaleSanPhamEntity sale) {
        BigDecimal hieuLuc = com.example.datn.service.GiaService.giaHieuLuc(e.getGiaBan(), sale);
        boolean dangSale = hieuLuc != null && e.getGiaBan() != null && hieuLuc.compareTo(e.getGiaBan()) < 0;
        SanPhamEntity sp = e.getSanPham();
        return SanPhamChiTietDTO.builder()
                .id(e.getId())
                .maChiTiet(e.getMaChiTiet())
                .sanPhamId(sp.getId())
                .mauSacId(e.getMauSac().getId())
                .tenMau(e.getMauSac().getTenMau())
                .maHex(e.getMauSac().getMaHex())
                .kichThuocId(e.getKichThuoc().getId())
                .tenKichThuoc(e.getKichThuoc().getTenKichThuoc())
                .soLuong(e.getSoLuong() == null ? 0 : e.getSoLuong())
                .giaBan(e.getGiaBan())
                .giaNhap(admin ? e.getGiaNhap() : null)      // không lộ giá nhập cho nhân viên
                .giaBanHieuLuc(hieuLuc)
                .giaGocHieuLuc(dangSale ? e.getGiaBan() : null)
                .trangThai(e.getTrangThai())
                .build();
    }
    private void checkGia(BigDecimal giaBan, BigDecimal giaNhap) {
        com.example.datn.service.GiaService.kiemTra(giaBan, giaNhap);
    }

    // ── Thêm nhiều size cho 1 màu ──
    @PostMapping("/bulk")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ResponseEntity<Map<String, Object>> createBulk(@Valid @RequestBody ChiTietBulkRequest req) {

        // 1. Tra cứu sản phẩm và màu
        SanPhamEntity sp = sanPhamRepo.findById(req.getSanPhamId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy sản phẩm"));

        MauSacEntity mau = mauSacRepo.findByIdAndTrangThaiTrue(req.getMauSacId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy màu"));

        // 2. Kiểm tra giá NGAY SAU KHI có sp (cần sp để lấy giá mặc định)
        //    Nếu giá sai thì dừng luôn, chưa lưu gì
        checkGia(req.getGiaBan(), req.getGiaNhap());

        List<SanPhamChiTietDTO> created = new ArrayList<>();
        List<String> skipped = new ArrayList<>();

        // 3. Tạo từng biến thể theo size
        for (ChiTietBulkRequest.Item it : req.getItems()) {
            KichThuocEntity size = kichThuocRepo.findByIdAndTrangThaiTrue(it.getKichThuocId())
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy size"));

            // Đã có biến thể (sản phẩm + màu + size) thì bỏ qua
            // Đã có (kể cả đang ngừng bán) thì bỏ qua — bật lại biến thể cũ thay vì tạo trùng
            if (repo.existsBySanPham_IdAndMauSac_IdAndKichThuoc_Id(
                    sp.getId(), mau.getId(), size.getId())) {
                skipped.add(size.getTenKichThuoc());
                continue;
            }

            String ma = sp.getMaSanPham() + "-" + mau.getMaMau() + "-" + size.getTenKichThuoc();
            if (ma.length() > 30) ma = ma.substring(0, 30);   // cột ma_chi_tiet tối đa 30 ký tự

            SanPhamChiTietEntity e = SanPhamChiTietEntity.builder()
                    .maChiTiet(ma)
                    .sanPham(sp)
                    .mauSac(mau)
                    .kichThuoc(size)
                    .soLuong(it.getSoLuong())
                    .giaBan(req.getGiaBan())     // null = theo giá sản phẩm
                    .giaNhap(req.getGiaNhap())
                    .trangThai(true)
                    .build();

            SanPhamChiTietEntity saved = repo.save(e);
            giaService.ghiGiaKhoiTao(saved);
            // true: người gọi là ADMIN (đã được @PreAuthorize chặn), nên trả luôn giá nhập
            created.add(toDTO(saved, true));
        }

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("created", created);
        body.put("skipped", skipped);
        return ResponseEntity.status(HttpStatus.CREATED).body(body);
    }
    // ── Sửa số lượng, giá ──
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ResponseEntity<SanPhamChiTietDTO> update(@PathVariable Long id,
                                                    @Valid @RequestBody ChiTietUpdateRequest req) {

        SanPhamChiTietEntity e = repo.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy biến thể"));

        // Kiểm tra giá trước khi gán, dùng sản phẩm của chính biến thể này
        checkGia(req.getGiaBan(), req.getGiaNhap());

        e.setSoLuong(req.getSoLuong());
        // Đổi giá qua GiaService → ghi LICH_SU_GIA (hoá đơn cũ đã chụp giá riêng, không bị ảnh hưởng)
        giaService.doiGia(e, req.getGiaBan(), req.getGiaNhap(), req.getLyDo());

        return ResponseEntity.ok(toDTO(repo.save(e), true));
    }

    // ── Đổi giá hàng loạt: mọi biến thể của sản phẩm (hoặc 1 màu) ──
    /**
     * PUT /chi-tiet-san-pham/doi-gia
     * { sanPhamId, mauSacId?, giaBan, giaNhap?, giuGiaNhap?, lyDo }
     * giuGiaNhap = true (mặc định) → không đổi giá nhập của từng biến thể.
     */
    @PutMapping("/doi-gia")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ResponseEntity<Map<String, Object>> doiGiaHangLoat(@RequestBody Map<String, Object> body) {
        Long sanPhamId = soLong(body.get("sanPhamId"));
        Long mauSacId = soLong(body.get("mauSacId"));
        BigDecimal giaBan = soTien(body.get("giaBan"));
        BigDecimal giaNhap = soTien(body.get("giaNhap"));
        boolean giuGiaNhap = !Boolean.FALSE.equals(body.get("giuGiaNhap"));
        String lyDo = body.get("lyDo") == null ? null : String.valueOf(body.get("lyDo"));
        if (sanPhamId == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Thiếu sanPhamId");
        if (giaBan == null || giaBan.signum() <= 0) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Giá bán phải lớn hơn 0");
        if (lyDo == null || lyDo.isBlank()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Vui lòng nhập lý do đổi giá");

        int doi = 0;
        for (SanPhamChiTietEntity e : repo.findActiveBySanPham(sanPhamId)) {
            if (mauSacId != null && !mauSacId.equals(e.getMauSac().getId())) continue;
            BigDecimal nhap = giuGiaNhap ? e.getGiaNhap() : giaNhap;
            if (nhap != null && nhap.compareTo(giaBan) > 0) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, String.format(
                        "Giá bán mới %sđ thấp hơn giá nhập %sđ của biến thể %s (màu %s, size %s) — không cho bán lỗ. Chưa đổi giá biến thể nào.",
                        vnd(giaBan), vnd(nhap), e.getMaChiTiet(), e.getMauSac().getTenMau(), e.getKichThuoc().getTenKichThuoc()));
            }
            if (giaService.doiGia(e, giaBan, nhap, lyDo)) {
                repo.save(e);
                doi++;
            }
        }
        return ResponseEntity.ok(Map.of("success", true, "soBienTheDaDoi", doi,
                "message", doi == 0 ? "Không có biến thể nào thay đổi giá" : "Đã đổi giá " + doi + " biến thể"));
    }

    // ── Màn "Quản lý biến thể": mọi biến thể, có lọc + phân trang ──
    private static final int NGUONG_SAP_HET = 5;

    /**
     * GET /chi-tiet-san-pham/quan-ly?q=&danhMucId=&thuongHieuId=&mauSacId=&kichThuocId=
     *     &tonKho=het|sap_het|con&giaMin=&giaMax=&chuaCoGia=&conBan=&sort=&page=&size=
     * sort: moi_nhat | ton_tang | ton_giam | gia_tang | gia_giam | ten
     */
    @GetMapping("/quan-ly")
    @PreAuthorize("hasAnyRole('ADMIN','NHAN_VIEN')")
    @Transactional(readOnly = true)
    public ResponseEntity<Map<String, Object>> quanLy(
            @RequestParam(defaultValue = "") String q,
            @RequestParam(required = false) Integer danhMucId,
            @RequestParam(required = false) Integer thuongHieuId,
            @RequestParam(required = false) Long mauSacId,
            @RequestParam(required = false) Long kichThuocId,
            @RequestParam(defaultValue = "") String tonKho,
            @RequestParam(required = false) BigDecimal giaMin,
            @RequestParam(required = false) BigDecimal giaMax,
            @RequestParam(defaultValue = "false") boolean chuaCoGia,
            @RequestParam(required = false) Boolean conBan,
            @RequestParam(defaultValue = "moi_nhat") String sort,
            @RequestParam(required = false) Long sanPhamId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            Authentication auth) {
        boolean admin = isAdmin(auth);
        size = Math.min(Math.max(size, 1), 100);
        page = Math.max(page, 0);
        if (!List.of("", "het", "sap_het", "con").contains(tonKho)) tonKho = "";
        org.springframework.data.domain.Sort order = switch (sort) {
            case "ton_tang" -> org.springframework.data.domain.Sort.by("soLuong").ascending().and(org.springframework.data.domain.Sort.by("id"));
            case "ton_giam" -> org.springframework.data.domain.Sort.by("soLuong").descending().and(org.springframework.data.domain.Sort.by("id"));
            case "gia_tang" -> org.springframework.data.domain.Sort.by("giaBan").ascending().and(org.springframework.data.domain.Sort.by("id"));
            case "gia_giam" -> org.springframework.data.domain.Sort.by("giaBan").descending().and(org.springframework.data.domain.Sort.by("id"));
            case "ten" -> org.springframework.data.domain.Sort.by("sanPham.tenSanPham", "mauSac.tenMau", "kichThuoc.tenKichThuoc");
            default -> org.springframework.data.domain.Sort.by("id").descending();
        };
        var result = repo.quanLy(q.trim(), conBan, danhMucId, thuongHieuId, mauSacId, kichThuocId, tonKho, NGUONG_SAP_HET,
                giaMin, giaMax, chuaCoGia, sanPhamId, org.springframework.data.domain.PageRequest.of(page, size, order));

        List<Long> spIds = result.getContent().stream().map(c -> c.getSanPham().getId()).distinct().toList();
        var saleMap = giaService.saleDangChay(spIds);
        Map<Integer, String> anhMap = new java.util.HashMap<>();
        if (!spIds.isEmpty()) {
            for (var h : hinhAnhRepo.findAnhDaiDien(spIds.stream().map(Long::intValue).toList())) {
                anhMap.putIfAbsent(h.getSanPhamId(), h.getUrlAnh());
            }
        }
        List<Map<String, Object>> rows = new ArrayList<>();
        for (SanPhamChiTietEntity c : result.getContent()) {
            SanPhamEntity sp = c.getSanPham();
            var sale = saleMap.get(sp.getId());
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", c.getId());
            m.put("maChiTiet", c.getMaChiTiet());
            m.put("sanPhamId", sp.getId());
            m.put("maSanPham", sp.getMaSanPham());
            m.put("tenSanPham", sp.getTenSanPham());
            m.put("sanPhamDangBan", Boolean.TRUE.equals(sp.getTrangThai()));
            m.put("danhMucId", sp.getDanhMucId());
            m.put("thuongHieuId", sp.getThuongHieuId());
            m.put("urlAnh", anhMap.get(sp.getId().intValue()));
            m.put("mauSacId", c.getMauSac().getId());
            m.put("tenMau", c.getMauSac().getTenMau());
            m.put("maHex", c.getMauSac().getMaHex());
            m.put("kichThuocId", c.getKichThuoc().getId());
            m.put("tenKichThuoc", c.getKichThuoc().getTenKichThuoc());
            m.put("soLuong", c.getSoLuong() == null ? 0 : c.getSoLuong());
            m.put("giaBan", c.getGiaBan());
            m.put("giaNhap", admin ? c.getGiaNhap() : null);
            m.put("giaSale", sale != null ? com.example.datn.service.GiaService.giaHieuLuc(c.getGiaBan(), sale) : null);
            m.put("tenSale", sale != null ? sale.getTenChuongTrinh() : null);
            rows.add(m);
        }

        List<Object[]> tq = repo.tongQuanKho(NGUONG_SAP_HET);
        Object[] t = tq.isEmpty() ? new Object[]{0, 0, 0, 0, 0} : tq.get(0);
        Map<String, Object> tongQuan = new LinkedHashMap<>();
        tongQuan.put("tongBienThe", t[0]);
        tongQuan.put("hetHang", t[1]);
        tongQuan.put("sapHet", t[2]);
        tongQuan.put("tongTon", t[3]);
        if (admin) tongQuan.put("giaTriTonTheoGiaNhap", t[4]);
        tongQuan.put("nguongSapHet", NGUONG_SAP_HET);

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("content", rows);
        body.put("page", result.getNumber());
        body.put("size", result.getSize());
        body.put("totalElements", result.getTotalElements());
        body.put("totalPages", result.getTotalPages());
        body.put("tongQuan", tongQuan);
        return ResponseEntity.ok(body);
    }

    /** GET /chi-tiet-san-pham/lich-su-gia?sanPhamId= — lịch sử đổi giá (ADMIN). */
    @GetMapping("/lich-su-gia")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional(readOnly = true)
    public ResponseEntity<List<Map<String, Object>>> lichSuGia(@RequestParam Long sanPhamId) {
        List<Map<String, Object>> list = new ArrayList<>();
        for (Object[] r : lichSuGiaRepo.theoSanPham(sanPhamId)) {
            com.example.datn.entity.LichSuGiaEntity l = (com.example.datn.entity.LichSuGiaEntity) r[0];
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", l.getId());
            m.put("chiTietSanPhamId", l.getChiTietSanPhamId());
            m.put("maChiTiet", r[1]);
            m.put("tenMau", r[2]);
            m.put("tenKichThuoc", r[3]);
            m.put("giaBanCu", l.getGiaBanCu());
            m.put("giaBanMoi", l.getGiaBanMoi());
            m.put("giaNhapCu", l.getGiaNhapCu());
            m.put("giaNhapMoi", l.getGiaNhapMoi());
            m.put("lyDo", l.getLyDo());
            m.put("nguoiThayDoi", l.getNguoiThayDoi());
            m.put("ngayThayDoi", l.getNgayThayDoi());
            list.add(m);
        }
        return ResponseEntity.ok(list);
    }

    /** 2390000 → "2.390.000" */
    private static String vnd(BigDecimal v) {
        return String.format("%,.0f", v).replace(',', '.');
    }

    private static Long soLong(Object v) {
        if (v == null || String.valueOf(v).isBlank()) return null;
        try { return Long.valueOf(String.valueOf(v).trim()); }
        catch (NumberFormatException e) { throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Giá trị không hợp lệ: " + v); }
    }

    private static BigDecimal soTien(Object v) {
        if (v == null || String.valueOf(v).isBlank()) return null;
        try { return new BigDecimal(String.valueOf(v).trim()); }
        catch (NumberFormatException e) { throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Số tiền không hợp lệ: " + v); }
    }

    /** Bật / tắt bán 1 biến thể (thay cho xóa — giữ lịch sử hoá đơn, tồn kho; bật lại được). body: { trangThai: true|false } */
    @PatchMapping("/{id}/trang-thai")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ResponseEntity<SanPhamChiTietDTO> doiTrangThai(@PathVariable Long id, @RequestBody Map<String, Object> body,
                                                          Authentication auth) {
        Object v = body == null ? null : body.get("trangThai");
        if (!(v instanceof Boolean bat)) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Thiếu trangThai (true / false)");
        SanPhamChiTietEntity e = repo.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy biến thể"));
        e.setTrangThai(bat);
        return ResponseEntity.ok(toDTO(repo.save(e), isAdmin(auth)));
    }

    // ── Xóa mềm (không còn nút trên giao diện — dùng bật / tắt bán) ──
    @DeleteMapping("/{id}")
    @Transactional
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        SanPhamChiTietEntity e = repo.findByIdAndTrangThaiTrue(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Không tìm thấy biến thể"));
        e.setTrangThai(false);
        repo.save(e);
        return ResponseEntity.noContent().build();
    }
}