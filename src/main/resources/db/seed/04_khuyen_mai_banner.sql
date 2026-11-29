/* =============================================================================
   04 — MÃ KHUYẾN MÃI + BANNER TRANG CHỦ
   Từ migration_khuyen_mai.sql mục 6 (bỏ phần DROP/CREATE bảng — Hibernate tạo bảng)
   và migration_banner_otp.sql (bỏ CREATE TABLE BANNER / MA_OTP).
   KICKS100K: banner "Giảm đến 40%" nhắc tới mã này nhưng SQL cũ chưa tạo → thêm ở đây.
   ============================================================================= */
INSERT INTO KHUYEN_MAI (ma_khuyen_mai, ten_khuyen_mai, mo_ta, loai_giam, gia_tri_giam, giam_toi_da,
                        don_toi_thieu, so_luong, so_luong_da_dung, ngay_bat_dau, ngay_ket_thuc, trang_thai, ngay_tao, ngay_cap_nhat)
SELECT v.ma, v.ten, v.mo_ta, v.loai, v.gia_tri, v.toi_da, v.don_min, v.so_luong, 0,
       GETDATE(), DATEADD(MONTH, 3, GETDATE()), 1, GETDATE(), GETDATE()
FROM (VALUES
    ('GIAM10',    N'Giảm 10% tối đa 100K', N'Giảm 10%, tối đa 100.000đ, đơn từ 500.000đ',  1, 10,     100000, 500000,  100),
    ('GIAM50K',   N'Giảm thẳng 50.000đ',   N'Giảm 50.000đ cho đơn từ 300.000đ',           2, 50000,  NULL,   300000,  NULL),
    ('KICKS100K', N'Giảm 100.000đ',        N'Giảm 100.000đ cho đơn từ 1.500.000đ',        2, 100000, NULL,   1500000, 200)
) v(ma, ten, mo_ta, loai, gia_tri, toi_da, don_min, so_luong)
WHERE NOT EXISTS (SELECT 1 FROM KHUYEN_MAI x WHERE x.ma_khuyen_mai = v.ma);

/* Ảnh banner nằm ở uploads/images/seed_banner_*.jpg */
INSERT INTO BANNER (tieu_de, mo_ta, nhan, chu_nut, url_anh, kieu_hien_thi, mau_nen,
                    loai_lien_ket, gia_tri_lien_ket, thu_tu, ngay_bat_dau, ngay_ket_thuc, trang_thai, ngay_tao, ngay_cap_nhat)
SELECT v.tieu_de, v.mo_ta, v.nhan, v.chu_nut, v.url_anh, 1, v.mau_nen, v.loai_lk, v.gia_tri_lk, v.thu_tu,
       NULL, NULL, 1, SYSDATETIME(), SYSDATETIME()
FROM (VALUES
    (N'Air Jordan', N'Huyền thoại sân bóng rổ, chuẩn phong cách đường phố.', N'⚡ Hàng mới về', N'Khám phá Jordan',
     '/api/hinh-anh/file/seed_banner_jordan.jpg', 'indigo', 'BRAND', N'Jordan', 0),
    (N'Giảm đến 40%', N'Nhập mã KICKS100K để giảm thêm 100.000₫ cho đơn đủ điều kiện.', N'🔥 Siêu hội sneaker', N'Săn sale ngay',
     '/api/hinh-anh/file/seed_banner_sale.jpg', 'rose', 'SALE', NULL, 1),
    (N'Sneaker Nữ', N'Nhẹ, êm, dễ phối đồ. Đổi size tận nơi trong 7 ngày.', N'💖 Bộ sưu tập mới', N'Xem giày nữ',
     '/api/hinh-anh/file/seed_banner_women.jpg', 'pink', 'GENDER', N'nu', 2)
) v(tieu_de, mo_ta, nhan, chu_nut, url_anh, mau_nen, loai_lk, gia_tri_lk, thu_tu)
WHERE NOT EXISTS (SELECT 1 FROM BANNER b WHERE b.url_anh = v.url_anh);
GO
