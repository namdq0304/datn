package com.example.datn.service;

import com.example.datn.entity.LichSuGiaEntity;
import com.example.datn.entity.SaleSanPhamEntity;
import com.example.datn.entity.SanPhamChiTietEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.repository.LichSuGiaRepository;
import com.example.datn.repository.SaleSanPhamRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Giá biến thể: chỉ có GIÁ NHẬP và GIÁ BÁN. Giảm giá làm bằng SALE THEO SẢN PHẨM (SALE_SAN_PHAM).
 *
 * Nguyên tắc giữ đơn cũ / thống kê cũ đúng khi đổi giá hoặc chạy sale:
 *  - HOA_DON_CHI_TIET chụp lại don_gia (giá khách trả), gia_goc (giá bán trước sale), gia_von lúc bán.
 *  - Thống kê doanh thu / lợi nhuận chỉ cộng từ HOA_DON / HOA_DON_CHI_TIET.
 *  - Đổi giá bán / giá nhập ghi LICH_SU_GIA (cũ → mới, ai, khi nào, lý do).
 *  - Mọi nơi lấy "giá khách trả" đều qua giaHieuLuc() → thẻ sản phẩm, giỏ, POS, đặt hàng cùng một số.
 */
@Service
@RequiredArgsConstructor
public class GiaService {

    private final LichSuGiaRepository lichSuRepo;
    private final SaleSanPhamRepository saleRepo;

    // ───────────────────────────── Sale ─────────────────────────────

    /** Sale đang chạy theo id sản phẩm. */
    public Map<Long, SaleSanPhamEntity> saleDangChay(Collection<Long> sanPhamIds) {
        if (sanPhamIds == null || sanPhamIds.isEmpty()) return Map.of();
        return saleRepo.dangChay(new HashSet<>(sanPhamIds), LocalDateTime.now()).stream()
                .collect(Collectors.toMap(SaleSanPhamEntity::getSanPhamId, s -> s, (a, b) -> a.getId() > b.getId() ? a : b));
    }

    public Optional<SaleSanPhamEntity> saleDangChay(Long sanPhamId) {
        return Optional.ofNullable(saleDangChay(List.of(sanPhamId)).get(sanPhamId));
    }

    /** Giá khách trả cho biến thể lúc này (đã trừ sale nếu có). */
    public BigDecimal giaHieuLuc(SanPhamChiTietEntity ct) {
        if (ct.getGiaBan() == null) return null;
        return saleDangChay(ct.getSanPham().getId()).map(s -> s.apDung(ct.getGiaBan())).orElse(ct.getGiaBan());
    }

    /** Như trên nhưng dùng map sale đã nạp sẵn (tránh query lặp khi xử lý nhiều biến thể). */
    public static BigDecimal giaHieuLuc(BigDecimal giaBan, SaleSanPhamEntity sale) {
        if (giaBan == null) return null;
        return sale == null ? giaBan : sale.apDung(giaBan);
    }

    // ───────────────────────────── Đổi giá ─────────────────────────────

    /** Giá bán ≥ 0 và không thấp hơn giá nhập. */
    public static void kiemTra(BigDecimal giaBan, BigDecimal giaNhap) {
        if (giaBan != null && giaBan.signum() < 0) throw new BadRequestException("Giá bán không được âm!");
        if (giaNhap != null && giaNhap.signum() < 0) throw new BadRequestException("Giá nhập không được âm!");
        if (giaNhap != null && giaBan != null && giaNhap.compareTo(giaBan) > 0) {
            throw new BadRequestException("Giá nhập không được lớn hơn giá bán!");
        }
    }

    /**
     * Gán giá mới cho biến thể (chưa save) và ghi lịch sử nếu có thay đổi.
     * @return true nếu có thay đổi
     */
    public boolean doiGia(SanPhamChiTietEntity ct, BigDecimal giaBan, BigDecimal giaNhap, String lyDo) {
        kiemTra(giaBan, giaNhap);
        boolean doi = !bang(ct.getGiaBan(), giaBan) || !bang(ct.getGiaNhap(), giaNhap);
        if (!doi) return false;
        LichSuGiaEntity ls = LichSuGiaEntity.builder()
                .giaBanCu(ct.getGiaBan()).giaBanMoi(giaBan)
                .giaNhapCu(ct.getGiaNhap()).giaNhapMoi(giaNhap)
                .lyDo(lyDo == null || lyDo.isBlank() ? null : lyDo.trim())
                .nguoiThayDoi(nguoiHienTai())
                .build();
        ct.setGiaBan(giaBan);
        ct.setGiaNhap(giaNhap);
        if (ct.getId() != null) {
            ls.setChiTietSanPhamId(ct.getId());
            lichSuRepo.save(ls);
        }
        return true;
    }

    /** Ghi lịch sử giá khởi tạo cho biến thể vừa tạo (đã có id). */
    public void ghiGiaKhoiTao(SanPhamChiTietEntity ct) {
        if (ct.getId() == null || (ct.getGiaBan() == null && ct.getGiaNhap() == null)) return;
        lichSuRepo.save(LichSuGiaEntity.builder()
                .chiTietSanPhamId(ct.getId())
                .giaBanMoi(ct.getGiaBan()).giaNhapMoi(ct.getGiaNhap())
                .lyDo("Tạo biến thể")
                .nguoiThayDoi(nguoiHienTai())
                .build());
    }

    private static boolean bang(BigDecimal a, BigDecimal b) {
        if (a == null || b == null) return Objects.equals(a, b);
        return a.compareTo(b) == 0;
    }

    public static String nguoiHienTai() {
        Authentication a = SecurityContextHolder.getContext().getAuthentication();
        return a == null || !a.isAuthenticated() ? null : a.getName();
    }
}
