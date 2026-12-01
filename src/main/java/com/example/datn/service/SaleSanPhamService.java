package com.example.datn.service;

import com.example.datn.entity.SaleSanPhamEntity;
import com.example.datn.entity.SanPhamChiTietEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.SaleSanPhamRepository;
import com.example.datn.repository.SanPhamChiTietRepository;
import com.example.datn.repository.SanPhamRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Sale theo từng sản phẩm: tạo / sửa / bật-tắt / kết thúc sớm, kèm kiểm tra không bán lỗ.
 * Quy tắc chặt: mỗi sản phẩm chỉ có TỐI ĐA 1 sale chưa kết thúc (đang chạy, sắp diễn ra, hoặc đang tắt nhưng chưa hết hạn).
 * Muốn tạo sale mới phải "Kết thúc ngay" sale cũ — sale đã kết thúc giữ lại làm lịch sử.
 */
@Service
@RequiredArgsConstructor
public class SaleSanPhamService {

    public static final String DANG_CHAY = "DANG_CHAY", SAP_DIEN_RA = "SAP_DIEN_RA", DA_KET_THUC = "DA_KET_THUC", DA_TAT = "DA_TAT";

    private final SaleSanPhamRepository repo;
    private final SanPhamRepository sanPhamRepo;
    private final SanPhamChiTietRepository chiTietRepo;

    @Transactional(readOnly = true)
    public List<Map<String, Object>> theoSanPham(Long sanPhamId) {
        List<BigDecimal> gia = giaBanCacBienThe(sanPhamId);
        return repo.findBySanPhamIdOrderByNgayBatDauDescIdDesc(sanPhamId).stream().map(s -> toMap(s, gia)).toList();
    }

    /** Sale đang chạy của mọi sản phẩm: { sanPhamId → {id, ten, loaiGiam, giaTriGiam, ngayKetThuc} } */
    @Transactional(readOnly = true)
    public Map<Long, Map<String, Object>> dangChay() {
        Map<Long, Map<String, Object>> kq = new LinkedHashMap<>();
        for (SaleSanPhamEntity s : repo.tatCaDangChay(LocalDateTime.now())) {
            kq.put(s.getSanPhamId(), toMap(s, null));
        }
        return kq;
    }

    @Transactional
    public Map<String, Object> tao(Map<String, Object> body) {
        Long sanPhamId = soLong(body.get("sanPhamId"));
        if (sanPhamId == null || !sanPhamRepo.existsById(sanPhamId.intValue())) throw new NotFoundException("Không tìm thấy sản phẩm!");
        khoaSanPham(sanPhamId);
        SaleSanPhamEntity s = SaleSanPhamEntity.builder().sanPhamId(sanPhamId).trangThai(true)
                .nguoiTao(GiaService.nguoiHienTai()).build();
        gan(s, body);
        kiemTra(s);
        return toMap(repo.save(s), giaBanCacBienThe(sanPhamId));
    }

    @Transactional
    public Map<String, Object> sua(Long id, Map<String, Object> body) {
        SaleSanPhamEntity s = tim(id);
        khoaSanPham(s.getSanPhamId());
        if (!s.getNgayKetThuc().isAfter(LocalDateTime.now())) throw new BadRequestException("Sale đã kết thúc, không sửa được — hãy tạo sale mới.");
        gan(s, body);
        kiemTra(s);
        return toMap(repo.save(s), giaBanCacBienThe(s.getSanPhamId()));
    }

    @Transactional
    public Map<String, Object> doiTrangThai(Long id, boolean bat) {
        SaleSanPhamEntity s = tim(id);
        if (bat) khoaSanPham(s.getSanPhamId());
        s.setTrangThai(bat);
        if (bat) kiemTra(s);
        return toMap(repo.save(s), giaBanCacBienThe(s.getSanPhamId()));
    }

    /** Kết thúc ngay (giữ lại lịch sử, hoá đơn đã bán trong lúc sale không đổi). */
    @Transactional
    public Map<String, Object> ketThucNgay(Long id) {
        SaleSanPhamEntity s = tim(id);
        LocalDateTime now = LocalDateTime.now();
        if (s.getNgayKetThuc().isAfter(now)) {
            s.setNgayKetThuc(now.isBefore(s.getNgayBatDau()) ? s.getNgayBatDau() : now);
        }
        return toMap(repo.save(s), giaBanCacBienThe(s.getSanPhamId()));
    }

    // ───────────────────────────── helper ─────────────────────────────

    private void gan(SaleSanPhamEntity s, Map<String, Object> b) {
        String ten = b.get("tenChuongTrinh") == null ? "" : String.valueOf(b.get("tenChuongTrinh")).trim();
        if (ten.isEmpty()) throw new BadRequestException("Vui lòng nhập tên chương trình sale!");
        if (ten.length() > 150) throw new BadRequestException("Tên chương trình tối đa 150 ký tự!");
        Integer loai = soLong(b.get("loaiGiam")) == null ? null : soLong(b.get("loaiGiam")).intValue();
        if (loai == null || (loai != SaleSanPhamEntity.LOAI_PHAN_TRAM && loai != SaleSanPhamEntity.LOAI_SO_TIEN)) {
            throw new BadRequestException("Loại giảm không hợp lệ (1 = %, 2 = số tiền)!");
        }
        BigDecimal giaTri = soTien(b.get("giaTriGiam"));
        if (giaTri == null || giaTri.signum() <= 0) throw new BadRequestException("Giá trị giảm phải lớn hơn 0!");
        if (loai == SaleSanPhamEntity.LOAI_PHAN_TRAM && giaTri.compareTo(BigDecimal.valueOf(90)) > 0) {
            throw new BadRequestException("Giảm tối đa 90%!");
        }
        LocalDateTime tu = ngay(b.get("ngayBatDau"), "ngày bắt đầu");
        LocalDateTime den = ngay(b.get("ngayKetThuc"), "ngày kết thúc");
        if (!den.isAfter(tu)) throw new BadRequestException("Ngày kết thúc phải sau ngày bắt đầu!");
        if (!den.isAfter(LocalDateTime.now())) throw new BadRequestException("Ngày kết thúc phải ở tương lai!");
        s.setTenChuongTrinh(ten);
        s.setLoaiGiam(loai);
        s.setGiaTriGiam(giaTri);
        s.setNgayBatDau(tu);
        s.setNgayKetThuc(den);
    }

    private void khoaSanPham(Long sanPhamId) {
        sanPhamRepo.khoaDeGhi(sanPhamId).orElseThrow(() -> new NotFoundException("Không tìm thấy sản phẩm!"));
    }

    /** Mỗi sản phẩm tối đa 1 sale chưa kết thúc; giá sau sale không thấp hơn giá nhập của biến thể nào. */
    private void kiemTra(SaleSanPhamEntity s) {
        if (repo.conSaleChuaKetThuc(s.getSanPhamId(), LocalDateTime.now(), s.getId() == null ? -1L : s.getId())) {
            throw new BadRequestException("Sản phẩm đã có 1 chương trình sale chưa kết thúc — mỗi sản phẩm chỉ được 1 sale. "
                    + "Hãy \"Kết thúc ngay\" sale cũ trước khi tạo sale mới.");
        }
        List<SanPhamChiTietEntity> bienThe = chiTietRepo.findActiveBySanPham(s.getSanPhamId());
        if (bienThe.isEmpty()) throw new BadRequestException("Sản phẩm chưa có biến thể nào để sale!");
        for (SanPhamChiTietEntity ct : bienThe) {
            if (ct.getGiaBan() == null) continue;
            if (s.getLoaiGiam() == SaleSanPhamEntity.LOAI_SO_TIEN && s.getGiaTriGiam().compareTo(ct.getGiaBan()) >= 0) {
                throw new BadRequestException("Số tiền giảm phải nhỏ hơn giá bán của mọi biến thể (thấp nhất " + vnd(ct.getGiaBan()) + "đ)!");
            }
            BigDecimal sau = s.apDung(ct.getGiaBan());
            if (ct.getGiaNhap() != null && sau.compareTo(ct.getGiaNhap()) < 0) {
                throw new BadRequestException(String.format(
                        "Giá sau sale của biến thể %s (màu %s, size %s) là %sđ, thấp hơn giá nhập %sđ — không cho bán lỗ.",
                        ct.getMaChiTiet(), ct.getMauSac().getTenMau(), ct.getKichThuoc().getTenKichThuoc(), vnd(sau), vnd(ct.getGiaNhap())));
            }
        }
    }

    private List<BigDecimal> giaBanCacBienThe(Long sanPhamId) {
        return chiTietRepo.findActiveBySanPham(sanPhamId).stream().map(SanPhamChiTietEntity::getGiaBan)
                .filter(Objects::nonNull).sorted().toList();
    }

    private Map<String, Object> toMap(SaleSanPhamEntity s, List<BigDecimal> giaBan) {
        LocalDateTime now = LocalDateTime.now();
        String tt = !Boolean.TRUE.equals(s.getTrangThai()) ? DA_TAT
                : now.isBefore(s.getNgayBatDau()) ? SAP_DIEN_RA
                : now.isBefore(s.getNgayKetThuc()) ? DANG_CHAY : DA_KET_THUC;
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", s.getId());
        m.put("sanPhamId", s.getSanPhamId());
        m.put("tenChuongTrinh", s.getTenChuongTrinh());
        m.put("loaiGiam", s.getLoaiGiam());
        m.put("giaTriGiam", s.getGiaTriGiam());
        m.put("ngayBatDau", s.getNgayBatDau());
        m.put("ngayKetThuc", s.getNgayKetThuc());
        m.put("trangThai", s.getTrangThai());
        m.put("tinhTrang", tt);
        m.put("nguoiTao", s.getNguoiTao());
        if (giaBan != null && !giaBan.isEmpty()) {
            // Xem trước: khoảng giá trước / sau sale
            BigDecimal min = giaBan.get(0), max = giaBan.get(giaBan.size() - 1);
            m.put("giaTruocMin", min);
            m.put("giaTruocMax", max);
            m.put("giaSauMin", s.apDung(min));
            m.put("giaSauMax", s.apDung(max));
            m.put("phanTram", s.phanTram(max));
        }
        return m;
    }

    private SaleSanPhamEntity tim(Long id) {
        return repo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy chương trình sale!"));
    }

    private static Long soLong(Object v) {
        if (v == null || String.valueOf(v).isBlank()) return null;
        try { return new BigDecimal(String.valueOf(v).trim()).longValueExact(); }
        catch (Exception e) { throw new BadRequestException("Giá trị không hợp lệ: " + v); }
    }

    private static BigDecimal soTien(Object v) {
        if (v == null || String.valueOf(v).isBlank()) return null;
        try { return new BigDecimal(String.valueOf(v).trim()); }
        catch (NumberFormatException e) { throw new BadRequestException("Số không hợp lệ: " + v); }
    }

    private static LocalDateTime ngay(Object v, String ten) {
        if (v == null || String.valueOf(v).isBlank()) throw new BadRequestException("Vui lòng chọn " + ten + "!");
        String s = String.valueOf(v).trim();
        try {
            // "2026-11-22T08:00" (input datetime-local) hoặc có giây
            return LocalDateTime.parse(s.length() == 16 ? s + ":00" : s.substring(0, Math.min(19, s.length())));
        } catch (Exception e) {
            throw new BadRequestException("Định dạng " + ten + " không hợp lệ: " + s);
        }
    }

    private static String vnd(BigDecimal v) {
        return String.format("%,.0f", v).replace(',', '.');
    }
}
