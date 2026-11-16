package com.example.datn.service;

import com.example.datn.dto.diachi.DiaChiRequest;
import com.example.datn.dto.diachi.DiaChiResponse;
import com.example.datn.entity.DiaChiKhachHangEntity;
import com.example.datn.exception.BadRequestException;
import com.example.datn.exception.NotFoundException;
import com.example.datn.repository.DiaChiKhachHangRepository;
import com.example.datn.repository.KhachHangRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/** Sổ địa chỉ của khách hàng đang đăng nhập (mỗi khách chỉ thấy / sửa địa chỉ của mình). */
@Service
@RequiredArgsConstructor
public class DiaChiService {

    public static final int TOI_DA = 10;

    private final DiaChiKhachHangRepository repo;
    private final KhachHangRepository khachHangRepo;

    private Long khachHangId() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return khachHangRepo.findByEmail(email)
                .map(k -> k.getId())
                .orElseThrow(() -> new AccessDeniedException("Tài khoản không phải khách hàng"));
    }

    @Transactional(readOnly = true)
    public List<DiaChiResponse> danhSach() {
        return repo.findByKhachHangIdOrderByMacDinhDescIdDesc(khachHangId()).stream().map(DiaChiResponse::of).toList();
    }

    @Transactional
    public DiaChiResponse them(DiaChiRequest req) {
        Long khId = khachHangId();
        long soLuong = repo.countByKhachHangId(khId);
        if (soLuong >= TOI_DA) throw new BadRequestException("Mỗi tài khoản lưu tối đa " + TOI_DA + " địa chỉ!");

        // Địa chỉ đầu tiên luôn là mặc định
        boolean macDinh = soLuong == 0 || Boolean.TRUE.equals(req.macDinh());
        if (macDinh) repo.boMacDinh(khId);

        DiaChiKhachHangEntity e = DiaChiKhachHangEntity.builder().khachHangId(khId).build();
        apDung(e, req);
        e.setMacDinh(macDinh);
        return DiaChiResponse.of(repo.save(e));
    }

    @Transactional
    public DiaChiResponse capNhat(Integer id, DiaChiRequest req) {
        Long khId = khachHangId();
        DiaChiKhachHangEntity e = tim(id, khId);
        boolean datMacDinh = Boolean.TRUE.equals(req.macDinh()) && !Boolean.TRUE.equals(e.getMacDinh());
        if (datMacDinh) {
            repo.boMacDinh(khId);      // clearAutomatically → phải tải lại bản ghi
            e = tim(id, khId);
            e.setMacDinh(true);
        }
        apDung(e, req);
        return DiaChiResponse.of(repo.save(e));
    }

    @Transactional
    public DiaChiResponse datMacDinh(Integer id) {
        Long khId = khachHangId();
        tim(id, khId);
        repo.boMacDinh(khId);
        DiaChiKhachHangEntity e = tim(id, khId);
        e.setMacDinh(true);
        return DiaChiResponse.of(repo.save(e));
    }

    @Transactional
    public void xoa(Integer id) {
        Long khId = khachHangId();
        DiaChiKhachHangEntity e = tim(id, khId);
        boolean laMacDinh = Boolean.TRUE.equals(e.getMacDinh());
        repo.delete(e);
        repo.flush();
        // Xóa địa chỉ mặc định → chuyển mặc định sang địa chỉ mới nhất còn lại
        if (laMacDinh) {
            repo.findFirstByKhachHangIdOrderByIdDesc(khId).ifPresent(next -> {
                next.setMacDinh(true);
                repo.save(next);
            });
        }
    }

    private DiaChiKhachHangEntity tim(Integer id, Long khId) {
        return repo.findByIdAndKhachHangId(id, khId)
                .orElseThrow(() -> new NotFoundException("Không tìm thấy địa chỉ!"));
    }

    private static void apDung(DiaChiKhachHangEntity e, DiaChiRequest r) {
        e.setNguoiNhan(gon(r.nguoiNhan()));
        e.setSdt(r.sdt().trim());
        e.setTinhThanh(gon(r.tinhThanh()));
        String qh = gon(r.quanHuyen());
        e.setQuanHuyen(qh == null || qh.isEmpty() ? null : qh);
        e.setPhuongXa(gon(r.phuongXa()));
        e.setDiaChiChiTiet(gon(r.diaChiChiTiet()));
    }

    private static String gon(String s) {
        return s == null ? null : s.trim().replaceAll("\\s+", " ");
    }
}
