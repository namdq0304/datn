package com.example.datn.controller;

import com.example.datn.security.PublicApi;
import com.example.datn.service.ThanhToanOnlineService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * GET /api/thanh-toan/cau-hinh — public: web khách biết đang ở chế độ thử nghiệm (sandbox) hay thật,
 * VNPay có cấu hình chưa, thẻ test VNPay (chỉ khi dùng sandbox). Không trả khoá bí mật.
 */
@RestController
@RequestMapping("/thanh-toan")
@RequiredArgsConstructor
public class ThanhToanCauHinhController {

    private final ThanhToanOnlineService thanhToanOnline;

    @PublicApi
    @GetMapping("/cau-hinh")
    public Map<String, Object> cauHinh() {
        return thanhToanOnline.cauHinhCongKhai();
    }
}
