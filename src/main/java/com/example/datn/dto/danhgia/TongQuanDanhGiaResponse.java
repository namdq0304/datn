package com.example.datn.dto.danhgia;

import java.util.Map;

/** Tổng quan đánh giá của sản phẩm. theoSao: {5: 120, 4: 10, 3: 2, 2: 0, 1: 1} */
public record TongQuanDanhGiaResponse(
        Long sanPhamId,
        double diemTrungBinh,
        long tongSo,
        Map<Integer, Long> theoSao
) {}
