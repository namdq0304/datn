package com.example.datn.dto;

import jakarta.validation.constraints.NotNull;
import lombok.*;

import java.math.BigDecimal;
import java.util.List;

/** 1 thuộc tính của sản phẩm khi lưu: chọn giá trị (giaTriIds) hoặc nhập số (giaTriSo). */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class SanPhamThuocTinhRequest {
    @NotNull(message = "Thiếu thuocTinhId")
    private Long thuocTinhId;
    private List<Long> giaTriIds;
    private BigDecimal giaTriSo;
}
