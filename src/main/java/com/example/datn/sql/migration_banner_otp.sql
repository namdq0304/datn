/* =====================================================================
   Tạo bảng BANNER (quản lý banner trang chủ) và MA_OTP (OTP email
   đăng ký / quên mật khẩu). Chạy trong SSMS trên VibeFlowDB.
   Chạy lại nhiều lần cũng được (chỉ tạo khi chưa có).
   (ddl-auto=update cũng tự tạo — file này để có cấu trúc chuẩn NVARCHAR.)
   Bảng DIA_CHI_KHACH_HANG đã có sẵn trong db.sql, không cần tạo thêm.
   ===================================================================== */
USE VibeFlowDB;
GO

IF OBJECT_ID('BANNER', 'U') IS NULL
CREATE TABLE BANNER (
    id                INT IDENTITY(1,1) PRIMARY KEY,
    tieu_de           NVARCHAR(150) NOT NULL,
    mo_ta             NVARCHAR(500) NULL,
    nhan              NVARCHAR(60)  NULL,            -- nhãn nhỏ phía trên tiêu đề
    chu_nut           NVARCHAR(60)  NULL,            -- chữ trên nút bấm
    url_anh           VARCHAR(500)  NOT NULL,
    kieu_hien_thi     INT           NOT NULL DEFAULT 1,   -- 1 = ảnh sản phẩm + nền màu, 2 = ảnh phủ toàn banner
    mau_nen           VARCHAR(30)   NULL,            -- preset gradient: indigo, rose, pink, emerald, amber, slate
    loai_lien_ket     VARCHAR(20)   NOT NULL DEFAULT 'NONE', -- NONE | ALL | BRAND | SALE | GENDER | PRODUCT | URL
    gia_tri_lien_ket  NVARCHAR(500) NULL,
    thu_tu            INT           NOT NULL DEFAULT 0,
    ngay_bat_dau      DATETIME2     NULL,
    ngay_ket_thuc     DATETIME2     NULL,
    trang_thai        BIT           NOT NULL DEFAULT 1,
    ngay_tao          DATETIME2     NULL DEFAULT SYSDATETIME(),
    ngay_cap_nhat     DATETIME2     NULL
);
GO

IF OBJECT_ID('MA_OTP', 'U') IS NULL
BEGIN
    CREATE TABLE MA_OTP (
        id          BIGINT IDENTITY(1,1) PRIMARY KEY,
        email       VARCHAR(100) NOT NULL,
        loai        VARCHAR(20)  NOT NULL,           -- DANG_KY | QUEN_MAT_KHAU
        ma_hash     VARCHAR(64)  NOT NULL,           -- SHA-256, không lưu mã gốc
        het_han     DATETIME2    NOT NULL,
        so_lan_sai  INT          NOT NULL DEFAULT 0,
        da_dung     BIT          NOT NULL DEFAULT 0,
        ngay_tao    DATETIME2    NULL DEFAULT SYSDATETIME()
    );
    CREATE INDEX IX_MA_OTP_EMAIL_LOAI ON MA_OTP(email, loai);
END
GO

/* ---------------------------------------------------------------------
   Dữ liệu banner mẫu — chuyển từ HERO_SLIDES cũ (shoe-store/src/components/customer/constants.js).
   Ảnh nằm ở datn/uploads/images/seed_banner_*.jpg, phục vụ qua GET /api/hinh-anh/file/{tên}.
   Tên file KHÔNG bắt đầu bằng "banner_" nên xóa / đổi ảnh banner trong trang admin
   sẽ không xóa mất ảnh mẫu (chạy lại script vẫn có ảnh).
   Chỉ chèn khi chưa có banner dùng ảnh đó → chạy lại nhiều lần không bị trùng.
   --------------------------------------------------------------------- */
IF NOT EXISTS (SELECT 1 FROM BANNER WHERE url_anh = '/api/hinh-anh/file/seed_banner_jordan.jpg')
INSERT INTO BANNER (tieu_de, mo_ta, nhan, chu_nut, url_anh, kieu_hien_thi, mau_nen,
                    loai_lien_ket, gia_tri_lien_ket, thu_tu, ngay_bat_dau, ngay_ket_thuc, trang_thai, ngay_tao)
VALUES (N'Air Jordan',
        N'Huyền thoại sân bóng rổ, chuẩn phong cách đường phố.',
        N'⚡ Hàng mới về',
        N'Khám phá Jordan',
        '/api/hinh-anh/file/seed_banner_jordan.jpg',
        1, 'indigo', 'BRAND', N'Jordan', 0, NULL, NULL, 1, SYSDATETIME());

IF NOT EXISTS (SELECT 1 FROM BANNER WHERE url_anh = '/api/hinh-anh/file/seed_banner_sale.jpg')
INSERT INTO BANNER (tieu_de, mo_ta, nhan, chu_nut, url_anh, kieu_hien_thi, mau_nen,
                    loai_lien_ket, gia_tri_lien_ket, thu_tu, ngay_bat_dau, ngay_ket_thuc, trang_thai, ngay_tao)
VALUES (N'Giảm đến 40%',
        N'Nhập mã KICKS100K để giảm thêm 100.000₫ cho đơn đủ điều kiện.',
        N'🔥 Siêu hội sneaker',
        N'Săn sale ngay',
        '/api/hinh-anh/file/seed_banner_sale.jpg',
        1, 'rose', 'SALE', NULL, 1, NULL, NULL, 1, SYSDATETIME());

IF NOT EXISTS (SELECT 1 FROM BANNER WHERE url_anh = '/api/hinh-anh/file/seed_banner_women.jpg')
INSERT INTO BANNER (tieu_de, mo_ta, nhan, chu_nut, url_anh, kieu_hien_thi, mau_nen,
                    loai_lien_ket, gia_tri_lien_ket, thu_tu, ngay_bat_dau, ngay_ket_thuc, trang_thai, ngay_tao)
VALUES (N'Sneaker Nữ',
        N'Nhẹ, êm, dễ phối đồ. Đổi size tận nơi trong 7 ngày.',
        N'💖 Bộ sưu tập mới',
        N'Xem giày nữ',
        '/api/hinh-anh/file/seed_banner_women.jpg',
        1, 'pink', 'GENDER', N'nu', 2, NULL, NULL, 1, SYSDATETIME());
GO

-- Kiểm tra
SELECT id, thu_tu, tieu_de, loai_lien_ket, gia_tri_lien_ket, url_anh, trang_thai FROM BANNER ORDER BY thu_tu;
GO
