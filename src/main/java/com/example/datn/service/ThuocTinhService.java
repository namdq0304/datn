package com.example.datn.service;

import com.example.datn.dto.GiaTriThuocTinhDTO;
import com.example.datn.dto.SanPhamThuocTinhRequest;
import com.example.datn.dto.ThuocTinhDTO;
import com.example.datn.entity.GiaTriThuocTinhEntity;
import com.example.datn.entity.SanPhamEntity;
import com.example.datn.entity.SanPhamThuocTinhEntity;
import com.example.datn.entity.ThuocTinhEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.ConflictException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.DanhMucRepository;
import com.example.datn.repository.GiaTriThuocTinhRepository;
import com.example.datn.repository.SanPhamRepository;
import com.example.datn.repository.SanPhamThuocTinhRepository;
import com.example.datn.repository.ThuocTinhRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Thuộc tính theo môn (THUOC_TINH → GIA_TRI_THUOC_TINH) và thuộc tính của sản phẩm (SAN_PHAM_THUOC_TINH).
 */
@Service
@RequiredArgsConstructor
public class ThuocTinhService {

    private static final int THU_TU_MAC_DINH = 100;

    private final ThuocTinhRepository thuocTinhRepo;
    private final GiaTriThuocTinhRepository giaTriRepo;
    private final SanPhamThuocTinhRepository spttRepo;
    private final DanhMucRepository danhMucRepo;
    private final SanPhamRepository sanPhamRepo;

    // ───────────────────────────── Đọc ─────────────────────────────

    /**
     * Danh sách thuộc tính kèm giá trị.
     * @param danhMucId  môn (null = chỉ dùng chung, trừ khi tatCa)
     * @param tatCa      true = mọi môn (màn admin)
     * @param chiLoc     true = chỉ thuộc tính dùng để lọc (web khách)
     * @param conHoatDong true = bỏ thuộc tính / giá trị đã ngừng dùng
     */
    @Transactional(readOnly = true)
    public List<ThuocTinhDTO> danhSach(Integer danhMucId, boolean tatCa, boolean chiLoc, boolean conHoatDong) {
        List<ThuocTinhEntity> tts = thuocTinhRepo.timTheoDanhMuc(danhMucId, tatCa, conHoatDong).stream()
                .filter(t -> !chiLoc || Boolean.TRUE.equals(t.getDungDeLoc()))
                .toList();
        Map<Long, List<GiaTriThuocTinhDTO>> giaTriMap = giaTriTheoThuocTinh(
                tts.stream().map(ThuocTinhEntity::getId).toList(), conHoatDong);
        return tts.stream()
                .map(t -> toDTO(t, giaTriMap.getOrDefault(t.getId(), List.of())))
                .toList();
    }

    /** Thuộc tính đã gán cho 1 sản phẩm (chỉ những thuộc tính có giá trị). */
    @Transactional(readOnly = true)
    public List<ThuocTinhDTO> cuaSanPham(Integer sanPhamId) {
        List<SanPhamThuocTinhEntity> rows = spttRepo.findBySanPhamId(sanPhamId);
        if (rows.isEmpty()) return List.of();

        Set<Long> ttIds = rows.stream().map(SanPhamThuocTinhEntity::getThuocTinhId).collect(Collectors.toSet());
        Map<Long, ThuocTinhEntity> ttMap = thuocTinhRepo.findAllById(ttIds).stream()
                .filter(t -> !Boolean.FALSE.equals(t.getTrangThai()))
                .collect(Collectors.toMap(ThuocTinhEntity::getId, t -> t));
        Map<Long, GiaTriThuocTinhEntity> gtMap = giaTriRepo.findAllById(
                        rows.stream().map(SanPhamThuocTinhEntity::getGiaTriId).filter(Objects::nonNull).toList())
                .stream()
                // Giá trị đã ngừng dùng → không hiện (và form admin không gửi lại → lần lưu sau tự bỏ)
                .filter(g -> !Boolean.FALSE.equals(g.getTrangThai()))
                .collect(Collectors.toMap(GiaTriThuocTinhEntity::getId, g -> g));

        Map<Long, ThuocTinhDTO> kq = new LinkedHashMap<>();
        for (SanPhamThuocTinhEntity r : rows) {
            ThuocTinhEntity t = ttMap.get(r.getThuocTinhId());
            if (t == null) continue;
            ThuocTinhDTO dto = kq.computeIfAbsent(t.getId(), k -> toDTO(t, new ArrayList<>()));
            if (r.getGiaTriSo() != null) dto.setGiaTriSo(r.getGiaTriSo());
            GiaTriThuocTinhEntity g = r.getGiaTriId() == null ? null : gtMap.get(r.getGiaTriId());
            if (g != null) dto.getGiaTris().add(toDTO(g));
        }
        List<ThuocTinhDTO> list = new ArrayList<>(kq.values());
        list.removeIf(d -> d.getGiaTriSo() == null && d.getGiaTris().isEmpty());
        list.forEach(d -> d.getGiaTris().sort(Comparator.comparing(GiaTriThuocTinhDTO::getThuTu,
                Comparator.nullsLast(Integer::compareTo))));
        // Thuộc tính riêng của môn trước, dùng chung sau; rồi theo thứ tự
        list.sort(Comparator.comparing((ThuocTinhDTO d) -> d.getDanhMucId() == null ? 1 : 0)
                .thenComparing(ThuocTinhDTO::getThuTu, Comparator.nullsLast(Integer::compareTo)));
        return list;
    }

    // ───────────────────── Thuộc tính sản phẩm ─────────────────────

    /** Ghi đè toàn bộ thuộc tính của sản phẩm. Kiểm tra môn, kiểu, giá trị hợp lệ, bắt buộc. */
    @Transactional
    public List<ThuocTinhDTO> luuChoSanPham(Integer sanPhamId, List<SanPhamThuocTinhRequest> items) {
        SanPhamEntity sp = sanPhamRepo.findById(sanPhamId)
                .orElseThrow(() -> new NotFoundException("Không tìm thấy sản phẩm!"));
        Integer danhMucId = sp.getDanhMucId();

        // Thuộc tính áp dụng được cho môn của sản phẩm
        Map<Long, ThuocTinhEntity> apDung = thuocTinhRepo.timTheoDanhMuc(danhMucId, false, true).stream()
                .collect(Collectors.toMap(ThuocTinhEntity::getId, t -> t));
        Map<Long, List<GiaTriThuocTinhDTO>> giaTriHopLe = giaTriTheoThuocTinh(new ArrayList<>(apDung.keySet()), true);

        List<SanPhamThuocTinhEntity> moi = new ArrayList<>();
        Set<Long> daNhap = new HashSet<>();
        for (SanPhamThuocTinhRequest it : items == null ? List.<SanPhamThuocTinhRequest>of() : items) {
            if (it == null || it.getThuocTinhId() == null) continue;
            ThuocTinhEntity t = apDung.get(it.getThuocTinhId());
            if (t == null) throw new BadRequestException("Thuộc tính #" + it.getThuocTinhId()
                    + " không áp dụng cho danh mục của sản phẩm hoặc đã ngừng dùng!");
            if (!daNhap.add(t.getId())) throw new BadRequestException("Thuộc tính \"" + t.getTenThuocTinh() + "\" bị gửi trùng!");

            if (t.laKieuSo()) {
                BigDecimal so = it.getGiaTriSo();
                if (so == null) { daNhap.remove(t.getId()); continue; }
                if (so.signum() < 0) throw new BadRequestException("\"" + t.getTenThuocTinh() + "\" không được âm!");
                if (so.compareTo(new BigDecimal("99999999")) > 0) throw new BadRequestException("\"" + t.getTenThuocTinh() + "\" quá lớn!");
                moi.add(SanPhamThuocTinhEntity.builder().sanPhamId(sanPhamId).thuocTinhId(t.getId()).giaTriSo(so).build());
                continue;
            }

            List<Long> ids = it.getGiaTriIds() == null ? List.of()
                    : it.getGiaTriIds().stream().filter(Objects::nonNull).distinct().toList();
            if (ids.isEmpty()) { daNhap.remove(t.getId()); continue; }
            if (ThuocTinhEntity.CHON_1.equals(t.getKieu()) && ids.size() > 1) {
                throw new BadRequestException("\"" + t.getTenThuocTinh() + "\" chỉ được chọn 1 giá trị!");
            }
            Set<Long> hopLe = giaTriHopLe.getOrDefault(t.getId(), List.of()).stream()
                    .map(GiaTriThuocTinhDTO::getId).collect(Collectors.toSet());
            for (Long gid : ids) {
                if (!hopLe.contains(gid)) throw new BadRequestException("Giá trị #" + gid
                        + " không thuộc \"" + t.getTenThuocTinh() + "\" hoặc đã ngừng dùng!");
                moi.add(SanPhamThuocTinhEntity.builder().sanPhamId(sanPhamId).thuocTinhId(t.getId()).giaTriId(gid).build());
            }
        }

        List<String> thieu = apDung.values().stream()
                .filter(t -> Boolean.TRUE.equals(t.getBatBuoc()) && !daNhap.contains(t.getId()))
                .map(ThuocTinhEntity::getTenThuocTinh).toList();
        if (!thieu.isEmpty()) throw new BadRequestException("Vui lòng nhập: " + String.join(", ", thieu));

        spttRepo.xoaTheoSanPham(sanPhamId);
        spttRepo.flush();
        spttRepo.saveAll(moi);
        return cuaSanPham(sanPhamId);
    }

    /** Sản phẩm đổi môn → bỏ thuộc tính riêng của môn khác. */
    @Transactional
    public void donThuocTinhKhacMon(Integer sanPhamId, Integer danhMucId) {
        spttRepo.xoaThuocTinhKhacMon(sanPhamId, danhMucId);
    }

    /**
     * Lọc web khách: tập id sản phẩm khớp các giá trị đã chọn.
     * Cùng 1 thuộc tính → HOẶC (TF hoặc FG); khác thuộc tính → VÀ (TF và cổ thấp).
     * Trả null nếu không lọc.
     */
    @Transactional(readOnly = true)
    public Set<Integer> sanPhamKhopGiaTri(List<Long> giaTriIds) {
        if (giaTriIds == null || giaTriIds.isEmpty()) return null;
        Map<Long, Set<Integer>> theoThuocTinh = new HashMap<>();
        for (SanPhamThuocTinhEntity r : spttRepo.findByGiaTriIdIn(new HashSet<>(giaTriIds))) {
            theoThuocTinh.computeIfAbsent(r.getThuocTinhId(), k -> new HashSet<>()).add(r.getSanPhamId());
        }
        // Thuộc tính của các giá trị được chọn (kể cả giá trị chưa sản phẩm nào có → kết quả rỗng)
        Set<Long> ttCanKhop = giaTriRepo.findAllById(new HashSet<>(giaTriIds)).stream()
                .map(GiaTriThuocTinhEntity::getThuocTinhId).collect(Collectors.toSet());
        Set<Integer> kq = null;
        for (Long ttId : ttCanKhop) {
            Set<Integer> s = theoThuocTinh.getOrDefault(ttId, Set.of());
            if (kq == null) kq = new HashSet<>(s); else kq.retainAll(s);
            if (kq.isEmpty()) break;
        }
        return kq == null ? Set.of() : kq;
    }

    // ───────────────────── Quản trị thuộc tính ─────────────────────

    @Transactional
    public ThuocTinhDTO taoThuocTinh(ThuocTinhDTO dto) {
        String ma = chuanMa(dto.getMaThuocTinh());
        if (thuocTinhRepo.existsByMaThuocTinh(ma)) throw new ConflictException("Mã thuộc tính đã tồn tại!");
        ThuocTinhEntity t = ThuocTinhEntity.builder().maThuocTinh(ma).trangThai(true).build();
        ganThuocTinh(t, dto, true);
        return toDTO(thuocTinhRepo.save(t), List.of());
    }

    @Transactional
    public ThuocTinhDTO suaThuocTinh(Long id, ThuocTinhDTO dto) {
        ThuocTinhEntity t = timThuocTinh(id);
        String ma = chuanMa(dto.getMaThuocTinh());
        if (thuocTinhRepo.existsByMaThuocTinhAndIdNot(ma, id)) throw new ConflictException("Mã thuộc tính đã tồn tại!");
        t.setMaThuocTinh(ma);
        ganThuocTinh(t, dto, false);
        return toDTO(thuocTinhRepo.save(t), giaTriTheoThuocTinh(List.of(id), false).getOrDefault(id, List.of()));
    }

    @Transactional
    public ThuocTinhDTO doiTrangThaiThuocTinh(Long id, boolean trangThai) {
        ThuocTinhEntity t = timThuocTinh(id);
        t.setTrangThai(trangThai);
        return toDTO(thuocTinhRepo.save(t), giaTriTheoThuocTinh(List.of(id), false).getOrDefault(id, List.of()));
    }

    @Transactional
    public GiaTriThuocTinhDTO taoGiaTri(Long thuocTinhId, GiaTriThuocTinhDTO dto) {
        ThuocTinhEntity t = timThuocTinh(thuocTinhId);
        if (t.laKieuSo()) throw new BadRequestException("Thuộc tính kiểu số không có danh sách giá trị!");
        String gt = dto.getGiaTri().trim();
        if (giaTriRepo.existsByThuocTinhIdAndGiaTri(thuocTinhId, gt)) throw new ConflictException("Giá trị đã tồn tại!");
        GiaTriThuocTinhEntity g = GiaTriThuocTinhEntity.builder()
                .thuocTinhId(thuocTinhId)
                .maGiaTri(blankToNull(dto.getMaGiaTri()) == null ? null : chuanMa(dto.getMaGiaTri()))
                .giaTri(gt)
                .moTa(blankToNull(dto.getMoTa()))
                .thuTu(dto.getThuTu() != null ? dto.getThuTu() : THU_TU_MAC_DINH)
                .trangThai(true)
                .build();
        return toDTO(giaTriRepo.save(g));
    }

    @Transactional
    public GiaTriThuocTinhDTO suaGiaTri(Long id, GiaTriThuocTinhDTO dto) {
        GiaTriThuocTinhEntity g = giaTriRepo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy giá trị!"));
        String gt = dto.getGiaTri().trim();
        if (giaTriRepo.existsByThuocTinhIdAndGiaTriAndIdNot(g.getThuocTinhId(), gt, id)) throw new ConflictException("Giá trị đã tồn tại!");
        g.setGiaTri(gt);
        g.setMaGiaTri(blankToNull(dto.getMaGiaTri()) == null ? null : chuanMa(dto.getMaGiaTri()));
        g.setMoTa(blankToNull(dto.getMoTa()));
        if (dto.getThuTu() != null) g.setThuTu(dto.getThuTu());
        return toDTO(giaTriRepo.save(g));
    }

    @Transactional
    public GiaTriThuocTinhDTO doiTrangThaiGiaTri(Long id, boolean trangThai) {
        GiaTriThuocTinhEntity g = giaTriRepo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy giá trị!"));
        g.setTrangThai(trangThai);
        return toDTO(giaTriRepo.save(g));
    }

    // ───────────────────────────── Helper ─────────────────────────────

    private void ganThuocTinh(ThuocTinhEntity t, ThuocTinhDTO dto, boolean taoMoi) {
        String kieu = dto.getKieu() == null ? "" : dto.getKieu().trim().toUpperCase();
        if (!ThuocTinhEntity.KIEU_HOP_LE.contains(kieu)) throw new BadRequestException("Kiểu thuộc tính không hợp lệ (CHON_1, CHON_NHIEU, SO)!");
        // Đổi kiểu khi đã có sản phẩm dùng → dữ liệu cũ sai nghĩa
        if (!taoMoi && !kieu.equals(t.getKieu()) && spttRepo.existsByThuocTinhId(t.getId())) {
            throw new BadRequestException("Thuộc tính đã được sản phẩm sử dụng, không thể đổi kiểu!");
        }
        if (dto.getDanhMucId() != null && !danhMucRepo.existsById(dto.getDanhMucId().longValue())) {
            throw new BadRequestException("Danh mục áp dụng không tồn tại!");
        }
        if (!taoMoi && !Objects.equals(dto.getDanhMucId(), t.getDanhMucId()) && spttRepo.existsByThuocTinhId(t.getId())) {
            throw new BadRequestException("Thuộc tính đã được sản phẩm sử dụng, không thể đổi môn áp dụng!");
        }
        t.setTenThuocTinh(dto.getTenThuocTinh().trim());
        t.setDanhMucId(dto.getDanhMucId());
        t.setKieu(kieu);
        t.setDonVi(ThuocTinhEntity.SO.equals(kieu) ? blankToNull(dto.getDonVi()) : null);
        t.setDungDeLoc(ThuocTinhEntity.SO.equals(kieu) ? Boolean.FALSE : Boolean.TRUE.equals(dto.getDungDeLoc()));
        t.setBatBuoc(Boolean.TRUE.equals(dto.getBatBuoc()));
        if (dto.getThuTu() != null) t.setThuTu(dto.getThuTu());
        else if (taoMoi) t.setThuTu(THU_TU_MAC_DINH);
    }

    private Map<Long, List<GiaTriThuocTinhDTO>> giaTriTheoThuocTinh(List<Long> ttIds, boolean conHoatDong) {
        if (ttIds.isEmpty()) return Map.of();
        return giaTriRepo.findByThuocTinhIdInOrderByThuTuAscIdAsc(ttIds).stream()
                .filter(g -> !conHoatDong || !Boolean.FALSE.equals(g.getTrangThai()))
                .map(this::toDTO)
                .collect(Collectors.groupingBy(GiaTriThuocTinhDTO::getThuocTinhId, LinkedHashMap::new, Collectors.toList()));
    }

    private ThuocTinhEntity timThuocTinh(Long id) {
        return thuocTinhRepo.findById(id).orElseThrow(() -> new NotFoundException("Không tìm thấy thuộc tính!"));
    }

    private static String chuanMa(String ma) {
        String s = ma == null ? "" : ma.trim().toUpperCase().replaceAll("\\s+", "_");
        if (s.isEmpty()) throw new BadRequestException("Mã không được để trống!");
        if (s.length() > 30) throw new BadRequestException("Mã tối đa 30 ký tự!");
        return s;
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }

    private ThuocTinhDTO toDTO(ThuocTinhEntity t, List<GiaTriThuocTinhDTO> giaTris) {
        return ThuocTinhDTO.builder()
                .id(t.getId())
                .maThuocTinh(t.getMaThuocTinh())
                .tenThuocTinh(t.getTenThuocTinh())
                .danhMucId(t.getDanhMucId())
                .kieu(t.getKieu())
                .donVi(t.getDonVi())
                .dungDeLoc(t.getDungDeLoc())
                .batBuoc(t.getBatBuoc())
                .thuTu(t.getThuTu())
                .trangThai(t.getTrangThai())
                .giaTris(giaTris)
                .build();
    }

    private GiaTriThuocTinhDTO toDTO(GiaTriThuocTinhEntity g) {
        return GiaTriThuocTinhDTO.builder()
                .id(g.getId())
                .thuocTinhId(g.getThuocTinhId())
                .maGiaTri(g.getMaGiaTri())
                .giaTri(g.getGiaTri())
                .moTa(g.getMoTa())
                .thuTu(g.getThuTu())
                .trangThai(g.getTrangThai())
                .build();
    }
}
