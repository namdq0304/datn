package com.example.datn.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.text.Normalizer;
import java.time.Duration;
import java.util.*;

/**
 * Phí vận chuyển đơn online.
 *
 * 1. Mặc định: BẢNG PHÍ NỘI BỘ theo vùng (nội tỉnh / nội vùng / cận vùng / liên vùng Bắc–Nam) + phụ phí cân nặng,
 *    áp dụng địa chỉ mới 34 tỉnh (có nhận cả tên tỉnh cũ trước sáp nhập 2025). Không phụ thuộc bên ngoài.
 * 2. Tuỳ chọn: GHN (Giao Hàng Nhanh) — bật khi cấu hình van-chuyen.ghn.token + shop-id (tài khoản developer GHN).
 *    Gửi địa chỉ mới (tỉnh + phường, is_new_to_address). GHN lỗi / không hỗ trợ → tự quay về bảng nội bộ.
 * 3. Freeship (tuỳ chọn, mặc định TẮT): đặt van-chuyen.mien-phi-tu > 0 → tiền hàng ≥ ngưỡng thì khách không trả phí.
 *
 * Server luôn tự tính lại khi tạo đơn — không tin số phí FE gửi lên.
 */
@Slf4j
@Service
public class PhiVanChuyenService {

    public static final String NGUON_NOI_BO = "NOI_BO", NGUON_GHN = "GHN";

    @Value("${van-chuyen.kho.tinh:Hà Nội}") String khoTinh;
    @Value("${van-chuyen.kho.phuong:}") String khoPhuong;
    @Value("${van-chuyen.khoi-luong-moi-doi-gram:800}") int gramMoiDoi;
    @Value("${van-chuyen.mien-phi-tu:0}") BigDecimal mienPhiTu;   // 0 = không freeship
    @Value("${van-chuyen.phi.noi-tinh:22000}") BigDecimal phiNoiTinh;
    @Value("${van-chuyen.phi.noi-vung:30000}") BigDecimal phiNoiVung;
    @Value("${van-chuyen.phi.can-vung:35000}") BigDecimal phiCanVung;
    @Value("${van-chuyen.phi.lien-vung:40000}") BigDecimal phiLienVung;
    @Value("${van-chuyen.phi.moi-500g-them:5000}") BigDecimal phiMoi500g;
    @Value("${van-chuyen.khoi-luong-co-ban-gram:1000}") int gramCoBan;

    @Value("${van-chuyen.ghn.token:}") String ghnToken;
    @Value("${van-chuyen.ghn.shop-id:}") String ghnShopId;
    @Value("${van-chuyen.ghn.base-url:https://dev-online-gateway.ghn.vn/shiip/public-api}") String ghnBaseUrl;

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();

    /** Kết quả tính phí trả cho FE / dùng khi tạo đơn. */
    public record KetQua(
            BigDecimal phiVanChuyen,     // khách phải trả (0 nếu được freeship)
            BigDecimal phiGoc,           // phí vận chuyển thật
            boolean mienPhi,
            String nguon,                // NOI_BO | GHN
            String vung,                 // NOI_TINH | NOI_VUNG | CAN_VUNG | LIEN_VUNG
            String moTa,
            String thoiGianDuKien,
            int khoiLuongGram,
            BigDecimal nguongMienPhi,
            BigDecimal canMuaThem        // còn thiếu bao nhiêu để freeship (0 nếu đã đủ)
    ) {}

    /**
     * @param tinhThanh tên tỉnh/thành người nhận (mới hoặc cũ)
     * @param phuongXa  tên phường/xã (dùng cho GHN)
     * @param tienHang  tổng tiền hàng (sau sale) — null = không xét freeship (vd xem trước ở sổ địa chỉ)
     * @param soDoi     tổng số đôi (tính cân nặng)
     */
    public KetQua tinh(String tinhThanh, String phuongXa, BigDecimal tienHang, int soDoi) {
        int gram = Math.max(1, soDoi) * gramMoiDoi;
        String vungNhan = vungCua(tinhThanh), vungKho = vungCua(khoTinh);
        String loai;
        if (tinhThanh != null && chuan(tinhThanh).equals(chuan(khoTinh))) loai = "NOI_TINH";
        else if (vungNhan == null) loai = "LIEN_VUNG";                       // không nhận ra tỉnh → tính mức xa nhất
        else if (vungNhan.equals(vungKho)) loai = "NOI_VUNG";
        else if ("TRUNG".equals(vungNhan) || "TRUNG".equals(vungKho)) loai = "CAN_VUNG";
        else loai = "LIEN_VUNG";

        BigDecimal phi = null;
        String nguon = NGUON_NOI_BO;
        if (ghnBat() && tinhThanh != null && phuongXa != null && !phuongXa.isBlank()) {
            phi = phiGhn(tinhThanh, phuongXa, gram, tienHang);
            if (phi != null) nguon = NGUON_GHN;
        }
        if (phi == null) phi = phiNoiBo(loai, gram);

        boolean mienPhi = tienHang != null && mienPhiTu.signum() > 0 && tienHang.compareTo(mienPhiTu) >= 0;
        BigDecimal canThem = tienHang == null || mienPhi ? BigDecimal.ZERO : mienPhiTu.subtract(tienHang).max(BigDecimal.ZERO);
        String tg = switch (loai) {
            case "NOI_TINH" -> "1–2 ngày";
            case "NOI_VUNG" -> "2–3 ngày";
            case "CAN_VUNG" -> "3–4 ngày";
            default -> "3–5 ngày";
        };
        String moTa = switch (loai) {
            case "NOI_TINH" -> "Nội tỉnh";
            case "NOI_VUNG" -> "Nội vùng";
            case "CAN_VUNG" -> "Cận vùng";
            default -> "Liên vùng";
        } + (NGUON_GHN.equals(nguon) ? " · báo giá GHN" : "");
        return new KetQua(mienPhi ? BigDecimal.ZERO : phi, phi, mienPhi, nguon, loai, moTa, tg, gram, mienPhiTu, canThem);
    }

    /** Lấy tỉnh từ chuỗi địa chỉ "số nhà, phường, tỉnh" (phần cuối) — dùng khi đơn nhập địa chỉ tay. */
    public static String[] tachTinhPhuong(String diaChi) {
        if (diaChi == null) return new String[]{null, null};
        String[] p = diaChi.split(",");
        String tinh = p.length >= 1 ? p[p.length - 1].trim() : null;
        String phuong = p.length >= 2 ? p[p.length - 2].trim() : null;
        return new String[]{tinh, phuong};
    }

    public boolean ghnBat() {
        return ghnToken != null && !ghnToken.isBlank() && ghnShopId != null && !ghnShopId.isBlank();
    }

    // ───────────────────────────── Bảng phí nội bộ ─────────────────────────────

    private BigDecimal phiNoiBo(String loai, int gram) {
        BigDecimal co = switch (loai) {
            case "NOI_TINH" -> phiNoiTinh;
            case "NOI_VUNG" -> phiNoiVung;
            case "CAN_VUNG" -> phiCanVung;
            default -> phiLienVung;
        };
        int du = Math.max(0, gram - gramCoBan);
        int buoc = (du + 499) / 500;                                   // mỗi 500g vượt mức cơ bản
        return co.add(phiMoi500g.multiply(BigDecimal.valueOf(buoc)));
    }

    // ───────────────────────────── GHN (tuỳ chọn) ─────────────────────────────

    /** Báo giá GHN; null nếu lỗi (→ dùng bảng nội bộ). */
    private BigDecimal phiGhn(String tinh, String phuong, int gram, BigDecimal tienHang) {
        try {
            String body = String.format(Locale.ROOT,
                    "{\"service_type_id\":2,\"weight\":%d,\"length\":33,\"width\":22,\"height\":12,"
                            + "\"insurance_value\":%d,\"to_province_name\":\"%s\",\"to_ward_name\":\"%s\",\"is_new_to_address\":true%s}",
                    gram, tienHang == null ? 0 : Math.min(tienHang.longValue(), 5_000_000L), json(tinh), json(phuong),
                    khoPhuong == null || khoPhuong.isBlank() ? ""
                            : String.format(",\"from_province_name\":\"%s\",\"from_ward_name\":\"%s\",\"is_new_from_address\":true", json(khoTinh), json(khoPhuong)));
            HttpRequest req = HttpRequest.newBuilder(URI.create(ghnBaseUrl + "/v2/shipping-order/fee"))
                    .timeout(Duration.ofSeconds(5))
                    .header("Content-Type", "application/json")
                    .header("Token", ghnToken)
                    .header("ShopId", ghnShopId)
                    .POST(HttpRequest.BodyPublishers.ofString(body))
                    .build();
            HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString());
            if (res.statusCode() != 200) {
                log.warn("GHN fee HTTP {}: {}", res.statusCode(), res.body().length() > 300 ? res.body().substring(0, 300) : res.body());
                return null;
            }
            // Lấy data.total (không thêm thư viện JSON)
            var m = java.util.regex.Pattern.compile("\"total\"\\s*:\\s*(\\d+)").matcher(res.body());
            return m.find() ? new BigDecimal(m.group(1)) : null;
        } catch (Exception e) {
            log.warn("GHN fee lỗi, dùng bảng phí nội bộ: {}", e.getMessage());
            return null;
        }
    }

    private static String json(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    // ───────────────────────────── Vùng miền ─────────────────────────────

    /** Bắc / Trung / Nam theo 34 tỉnh mới (2025) + tên tỉnh cũ trước sáp nhập. */
    private static final Map<String, String> VUNG = new HashMap<>();
    static {
        String bac = "ha noi|lai chau|dien bien|son la|lang son|quang ninh|cao bang|tuyen quang|lao cai|thai nguyen|phu tho|bac ninh|hung yen|hai phong|ninh binh"
                + "|ha giang|yen bai|bac kan|vinh phuc|hoa binh|bac giang|hai duong|thai binh|nam dinh|ha nam";
        String trung = "thanh hoa|nghe an|ha tinh|quang tri|hue|thua thien hue|da nang|quang ngai|gia lai|khanh hoa|dak lak|lam dong"
                + "|quang binh|quang nam|kon tum|binh dinh|phu yen|ninh thuan|dak nong|binh thuan";
        String nam = "ho chi minh|dong nai|tay ninh|can tho|vinh long|dong thap|ca mau|an giang"
                + "|binh duong|ba ria vung tau|binh phuoc|long an|tien giang|ben tre|tra vinh|hau giang|soc trang|bac lieu|kien giang";
        for (String t : bac.split("\\|")) VUNG.put(t, "BAC");
        for (String t : trung.split("\\|")) VUNG.put(t, "TRUNG");
        for (String t : nam.split("\\|")) VUNG.put(t, "NAM");
    }

    static String vungCua(String tinh) {
        return tinh == null ? null : VUNG.get(chuan(tinh));
    }

    /** "Thành phố Hồ Chí Minh" / "TP. HCM" / "Tỉnh Đắk Lắk" → "ho chi minh" / "dak lak" */
    static String chuan(String s) {
        if (s == null) return "";
        String x = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}", "")
                .replace('đ', 'd').replace('Đ', 'D').toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9 ]", " ").replaceAll("\\s+", " ").trim();
        x = x.replaceFirst("^(thanh pho|tinh|tp)\\s+", "");
        if (x.equals("hcm") || x.equals("sai gon") || x.equals("tphcm")) x = "ho chi minh";
        if (x.equals("dac lac") || x.equals("daklak")) x = "dak lak";
        return x;
    }
}
