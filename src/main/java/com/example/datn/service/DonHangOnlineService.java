package com.example.datn.service;

import com.example.datn.dto.diachi.DiaChiResponse;
import com.example.datn.dto.hoadon.DatHangOnlineRequest;
import com.example.datn.dto.hoadon.HoaDonResponse;
import com.example.datn.entity.*;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Đơn hàng online của khách đang đăng nhập (DonHangController, /api/don-hang).
 *
 * Đặt hàng: lấy giỏ hàng trên server → khóa + kiểm tồn kho → tạo HOA_DON (loai_hoa_don = ONLINE,
 * trang_thai = 7 Chờ xác nhận) + HOA_DON_CHI_TIET → trừ kho → xóa giỏ. Thanh toán COD: nhân viên ghi nhận
 * tiền ở màn Quản lý hóa đơn khi giao xong. Hủy (khách hoặc admin) đi qua HoaDonService.huyHoaDon → hoàn kho.
 */
@Service
@RequiredArgsConstructor
public class DonHangOnlineService {

    public static final String PHUONG_THUC_COD = "Thanh toán khi nhận hàng (COD)";
    private static final BigDecimal PHI_VAN_CHUYEN = BigDecimal.ZERO; // đang freeship toàn bộ

    private final HoaDonRepository hoaDonRepo;
    private final HoaDonChiTietRepository chiTietRepo;
    private final SanPhamChiTietRepository sanPhamChiTietRepo;
    private final GioHangRepository gioHangRepo;
    private final KhachHangRepository khachHangRepo;
    private final DiaChiKhachHangRepository diaChiRepo;
    private final LichSuHoaDonRepository lichSuRepo;
    private final MaHoaDonGenerator maHoaDonGenerator;
    private final HoaDonService hoaDonService;
    private final GiaService giaService;

    @Transactional
    public HoaDonResponse datHang(DatHangOnlineRequest req) {
        KhachHangEntity kh = khachHangHienTai();

        // ── Người nhận / địa chỉ
        String ten, sdt, diaChi;
        if (req.diaChiId() != null) {
            DiaChiKhachHangEntity dc = diaChiRepo.findById(req.diaChiId())
                    .filter(d -> Objects.equals(d.getKhachHangId(), kh.getId()))
                    .orElseThrow(() -> new NotFoundException("Không tìm thấy địa chỉ nhận hàng"));
            ten = dc.getNguoiNhan();
            sdt = dc.getSdt();
            diaChi = DiaChiResponse.of(dc).diaChiDayDu();
        } else {
            ten = trim(req.tenNguoiNhan());
            sdt = trim(req.sdtNguoiNhan());
            diaChi = trim(req.diaChiGiao());
            if (ten.isEmpty() || sdt.isEmpty() || diaChi.isEmpty())
                throw new BadRequestException("Vui lòng nhập đủ tên người nhận, số điện thoại và địa chỉ giao hàng");
        }

        String phuongThuc = trim(req.phuongThucThanhToan());
        if (!phuongThuc.isEmpty() && !PHUONG_THUC_COD.equals(phuongThuc))
            throw new BadRequestException("Hiện chỉ hỗ trợ thanh toán khi nhận hàng (COD)");

        // ── Giỏ hàng trên server (gộp theo biến thể; TreeMap = khóa theo id tăng dần, tránh deadlock)
        Integer khIdInt = kh.getId().intValue();
        List<GioHangEntity> gio = gioHangRepo.findByKhachHangIdAndTrangThaiTrue(khIdInt);
        if (gio.isEmpty()) throw new BadRequestException("Giỏ hàng của bạn đang trống");
        Map<Long, Integer> soLuongTheoId = new TreeMap<>();
        for (GioHangEntity g : gio) {
            if (g.getChiTietSanPhamId() == null || g.getSoLuong() == null || g.getSoLuong() <= 0) continue;
            soLuongTheoId.merge(g.getChiTietSanPhamId().longValue(), g.getSoLuong(), Integer::sum);
        }
        if (soLuongTheoId.isEmpty()) throw new BadRequestException("Giỏ hàng của bạn đang trống");

        BigDecimal tong = BigDecimal.ZERO;
        List<SanPhamChiTietEntity> variants = new ArrayList<>();
        for (var e : soLuongTheoId.entrySet()) {
            SanPhamChiTietEntity spct = sanPhamChiTietRepo.findDangBanForUpdate(e.getKey())
                    .orElseThrow(() -> new BadRequestException(
                            "Có sản phẩm trong giỏ đã ngừng bán, vui lòng xóa khỏi giỏ hàng"));
            int ton = spct.getSoLuong() == null ? 0 : spct.getSoLuong();
            if (ton < e.getValue())
                throw new BadRequestException("Sản phẩm " + tenBienThe(spct) + " chỉ còn " + ton + " đôi trong kho");
            if (spct.getGiaBan() == null)
                throw new BadRequestException("Sản phẩm " + tenBienThe(spct) + " chưa có giá bán");
            tong = tong.add(giaService.giaHieuLuc(spct).multiply(BigDecimal.valueOf(e.getValue())));
            variants.add(spct);
        }

        // Giá vừa đổi trong lúc khách đang xem giỏ → không tự tính tiền mới, báo khách kiểm tra lại (như Shopee)
        if (req.tongTienDuKien() != null && req.tongTienDuKien().compareTo(tong) != 0) {
            throw new com.example.datn.exception.ConflictException("Giá một số sản phẩm vừa thay đổi (tổng mới: "
                    + String.format("%,.0f", tong).replace(',', '.') + "đ). Vui lòng kiểm tra lại giỏ hàng trước khi đặt.");
        }

        HoaDonEntity hd = hoaDonRepo.save(HoaDonEntity.builder()
                .maHoaDon(maHoaDonGenerator.sinh(MaHoaDonGenerator.PREFIX_ONLINE))
                .khachHangId(kh.getId())
                .tongTien(tong)
                .tienGiam(BigDecimal.ZERO)
                .phiVanChuyen(PHI_VAN_CHUYEN)
                .thanhTien(tong.add(PHI_VAN_CHUYEN))
                .trangThai(HoaDonService.CHO_XAC_NHAN)
                .loaiHoaDon(HoaDonEntity.LOAI_ONLINE)
                .tenNguoiNhan(ten)
                .sdtNguoiNhan(sdt)
                .diaChiGiao(diaChi)
                .ghiChu(trim(req.ghiChu()).isEmpty() ? null : trim(req.ghiChu()))
                .phuongThucThanhToan(PHUONG_THUC_COD)
                .build());

        for (SanPhamChiTietEntity spct : variants) {
            int sl = soLuongTheoId.get(spct.getId());
            chiTietRepo.save(HoaDonChiTietEntity.chupGia(hd, spct, sl, giaService.giaHieuLuc(spct)));
            spct.setSoLuong(spct.getSoLuong() - sl);
            sanPhamChiTietRepo.save(spct);
        }
        gioHangRepo.clearByKhachHang(khIdInt);
        lichSuRepo.save(LichSuHoaDonEntity.builder().hoaDon(hd).trangThaiCu(null)
                .trangThaiMoi(HoaDonService.CHO_XAC_NHAN).lyDo("Khách đặt hàng online")
                .thoiGian(LocalDateTime.now()).build());

        return hoaDonService.chiTiet(hd.getId());
    }

    @Transactional(readOnly = true)
    public List<HoaDonResponse> donCuaToi() {
        KhachHangEntity kh = khachHangHienTai();
        return hoaDonRepo.findByKhachHangIdAndLoaiHoaDonOrderByNgayTaoDesc(kh.getId(), HoaDonEntity.LOAI_ONLINE)
                .stream().map(hd -> hoaDonService.chiTiet(hd.getId())).toList();
    }

    /** Khách chỉ tự hủy được khi shop chưa xác nhận (trạng thái 7). */
    @Transactional
    public HoaDonResponse huyDon(Integer id, String lyDo) {
        KhachHangEntity kh = khachHangHienTai();
        HoaDonEntity hd = hoaDonRepo.findByIdForUpdate(id)
                .filter(h -> Objects.equals(h.getKhachHangId(), kh.getId()) && h.laDonOnline())
                .orElseThrow(() -> new NotFoundException("Không tìm thấy đơn hàng"));
        if (!Objects.equals(hd.getTrangThai(), HoaDonService.CHO_XAC_NHAN))
            throw new BadRequestException("Shop đã xác nhận đơn, bạn không thể tự hủy. Vui lòng liên hệ cửa hàng.");
        String lyDoHuy = "Khách hủy đơn" + (trim(lyDo).isEmpty() ? "" : ": " + trim(lyDo));
        return hoaDonService.huyHoaDon(id, null, lyDoHuy.length() > 255 ? lyDoHuy.substring(0, 255) : lyDoHuy);
    }

    // ─────────────────────────────────────────────── helpers

    private KhachHangEntity khachHangHienTai() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return khachHangRepo.findByEmail(email)
                .orElseThrow(() -> new AccessDeniedException("Tài khoản không phải khách hàng"));
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String tenBienThe(SanPhamChiTietEntity x) {
        String ten = x.getSanPham() == null ? x.getMaChiTiet() : x.getSanPham().getTenSanPham();
        String size = x.getKichThuoc() == null ? "" : " size " + x.getKichThuoc().getTenKichThuoc();
        return "\"" + ten + size + "\"";
    }
}
