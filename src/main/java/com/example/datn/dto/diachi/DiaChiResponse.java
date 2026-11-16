package com.example.datn.dto.diachi;

import com.example.datn.entity.DiaChiKhachHangEntity;

import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public record DiaChiResponse(
        Integer id,
        String nguoiNhan,
        String sdt,
        String tinhThanh,
        String quanHuyen,
        String phuongXa,
        String diaChiChiTiet,
        boolean macDinh,
        /** Chuỗi đầy đủ để hiển thị / ghi vào đơn: "12 Lê Lợi, P. Bến Nghé, TP. HCM". */
        String diaChiDayDu
) {
    public static DiaChiResponse of(DiaChiKhachHangEntity e) {
        String full = Stream.of(e.getDiaChiChiTiet(), e.getPhuongXa(), e.getQuanHuyen(), e.getTinhThanh())
                .filter(Objects::nonNull).map(String::trim).filter(s -> !s.isEmpty())
                .collect(Collectors.joining(", "));
        return new DiaChiResponse(e.getId(), e.getNguoiNhan(), e.getSdt(), e.getTinhThanh(), e.getQuanHuyen(),
                e.getPhuongXa(), e.getDiaChiChiTiet(), Boolean.TRUE.equals(e.getMacDinh()), full);
    }
}
