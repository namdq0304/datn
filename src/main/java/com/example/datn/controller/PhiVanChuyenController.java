package com.example.datn.controller;

import com.example.datn.entity.DiaChiKhachHangEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.DiaChiKhachHangRepository;
import com.example.datn.repository.KhachHangRepository;
import com.example.datn.service.GioHangService;
import com.example.datn.service.PhiVanChuyenService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * GET /phi-van-chuyen/uoc-tinh?diaChiId=            (địa chỉ trong sổ)
 * GET /phi-van-chuyen/uoc-tinh?tinhThanh=&phuongXa=  (địa chỉ đang nhập)
 *     &theoGio=true  → tính theo giỏ hàng trên server (cân nặng + freeship theo tiền hàng sau sale)
 *     &theoGio=false → phí cơ bản cho 1 đôi (xem trước ở sổ địa chỉ)
 */
@RestController
@RequestMapping("/phi-van-chuyen")
@RequiredArgsConstructor
@PreAuthorize("hasRole('KHACH_HANG')")
public class PhiVanChuyenController {

    private final PhiVanChuyenService phiService;
    private final GioHangService gioHangService;
    private final DiaChiKhachHangRepository diaChiRepo;
    private final KhachHangRepository khachHangRepo;

    @GetMapping("/uoc-tinh")
    public PhiVanChuyenService.KetQua uocTinh(@RequestParam(required = false) Integer diaChiId,
                                             @RequestParam(required = false) String tinhThanh,
                                             @RequestParam(required = false) String phuongXa,
                                             @RequestParam(defaultValue = "true") boolean theoGio) {
        if (diaChiId != null) {
            Long khId = khachHangRepo.findByEmail(SecurityContextHolder.getContext().getAuthentication().getName())
                    .orElseThrow(() -> new NotFoundException("Không tìm thấy khách hàng")).getId();
            DiaChiKhachHangEntity dc = diaChiRepo.findByIdAndKhachHangId(diaChiId, khId)
                    .orElseThrow(() -> new NotFoundException("Không tìm thấy địa chỉ"));
            tinhThanh = dc.getTinhThanh();
            phuongXa = dc.getPhuongXa();
        }
        if (tinhThanh == null || tinhThanh.isBlank()) throw new BadRequestException("Vui lòng chọn tỉnh / thành phố");

        BigDecimal tienHang = null;
        int soDoi = 1;
        if (theoGio) {
            List<Map<String, Object>> gio = gioHangService.xemGioHang();
            tienHang = BigDecimal.ZERO;
            soDoi = 0;
            for (Map<String, Object> r : gio) {
                int sl = ((Number) r.get("soLuong")).intValue();
                BigDecimal gia = (BigDecimal) r.get("donGia");
                if (gia != null) tienHang = tienHang.add(gia.multiply(BigDecimal.valueOf(sl)));
                soDoi += sl;
            }
        }
        return phiService.tinh(tinhThanh.trim(), phuongXa == null ? null : phuongXa.trim(), tienHang, Math.max(1, soDoi));
    }
}
