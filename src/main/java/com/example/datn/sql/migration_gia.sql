/* =============================================================================
   MIGRATION: Quản lý giá cũ / giá mới (kiểu Shopee) mà không làm sai đơn & thống kê cũ
   - CHI_TIET_SAN_PHAM.gia_goc   : giá niêm yết (giá gạch). > gia_ban → web hiện "-x%"
   - HOA_DON_CHI_TIET.gia_goc    : giá niêm yết LÚC BÁN
   - HOA_DON_CHI_TIET.gia_von    : giá vốn (giá nhập) LÚC BÁN → lợi nhuận gộp không đổi khi đổi giá nhập
     (don_gia, thanh_tien vốn đã là giá lúc bán)
   - GIO_HANG.gia_luc_them       : giá lúc khách thêm vào giỏ → báo "giá đã thay đổi"
   - Bảng LICH_SU_GIA            : mọi lần đổi giá (cũ → mới, ai, khi nào, lý do)

   Idempotent. Chạy:  sqlcmd -S localhost -U sa -P <mk> -d VibeFlowDB -C -f 65001 -i migration_gia.sql
   (Không chạy thì Hibernate ddl-auto=update cũng tự thêm cột/bảng khi khởi động, nhưng KHÔNG điền dữ liệu cũ.)
   ============================================================================= */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;   -- sqlcmd mặc định OFF; cần ON khi bảng có filtered index
SET XACT_ABORT ON;

IF COL_LENGTH('dbo.CHI_TIET_SAN_PHAM', 'gia_goc') IS NULL ALTER TABLE dbo.CHI_TIET_SAN_PHAM ADD gia_goc DECIMAL(12,2) NULL;
IF COL_LENGTH('dbo.HOA_DON_CHI_TIET', 'gia_goc') IS NULL ALTER TABLE dbo.HOA_DON_CHI_TIET ADD gia_goc DECIMAL(12,2) NULL;
IF COL_LENGTH('dbo.HOA_DON_CHI_TIET', 'gia_von') IS NULL ALTER TABLE dbo.HOA_DON_CHI_TIET ADD gia_von DECIMAL(12,2) NULL;
IF COL_LENGTH('dbo.GIO_HANG', 'gia_luc_them') IS NULL ALTER TABLE dbo.GIO_HANG ADD gia_luc_them DECIMAL(12,2) NULL;

IF OBJECT_ID('dbo.LICH_SU_GIA') IS NULL
CREATE TABLE dbo.LICH_SU_GIA (
    id                   BIGINT IDENTITY(1,1) PRIMARY KEY,
    chi_tiet_san_pham_id BIGINT        NOT NULL,
    gia_ban_cu           DECIMAL(12,2) NULL,
    gia_ban_moi          DECIMAL(12,2) NULL,
    gia_goc_cu           DECIMAL(12,2) NULL,
    gia_goc_moi          DECIMAL(12,2) NULL,
    gia_nhap_cu          DECIMAL(12,2) NULL,
    gia_nhap_moi         DECIMAL(12,2) NULL,
    ly_do                NVARCHAR(255) NULL,
    nguoi_thay_doi       VARCHAR(100)  NULL,
    ngay_thay_doi        DATETIME2     NULL CONSTRAINT DF_LICH_SU_GIA_NGAY DEFAULT SYSDATETIME()
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LICH_SU_GIA_CTSP')
    CREATE INDEX IX_LICH_SU_GIA_CTSP ON dbo.LICH_SU_GIA (chi_tiet_san_pham_id, ngay_thay_doi DESC);
GO

BEGIN TRAN;
-- Hoá đơn cũ chưa có giá vốn: điền bằng giá nhập HIỆN TẠI (tốt nhất có thể — trước đây không lưu giá vốn lúc bán).
-- Từ giờ mỗi dòng hoá đơn mới tự chụp giá vốn lúc bán.
UPDATE ct SET gia_von = spct.gia_nhap
  FROM dbo.HOA_DON_CHI_TIET ct JOIN dbo.CHI_TIET_SAN_PHAM spct ON spct.id = ct.chi_tiet_san_pham_id
 WHERE ct.gia_von IS NULL AND spct.gia_nhap IS NOT NULL;

-- Giỏ hàng hiện có: coi giá hiện tại là giá lúc thêm (không báo "đã đổi giá" nhầm)
UPDATE gh SET gia_luc_them = spct.gia_ban
  FROM dbo.GIO_HANG gh JOIN dbo.CHI_TIET_SAN_PHAM spct ON spct.id = gh.chi_tiet_san_pham_id
 WHERE gh.gia_luc_them IS NULL;

-- Ghi mốc giá khởi đầu cho biến thể chưa có lịch sử (để lịch sử giá có điểm xuất phát)
INSERT dbo.LICH_SU_GIA (chi_tiet_san_pham_id, gia_ban_moi, gia_goc_moi, gia_nhap_moi, ly_do, nguoi_thay_doi, ngay_thay_doi)
SELECT c.id, c.gia_ban, c.gia_goc, c.gia_nhap, N'Giá ban đầu (trước khi có lịch sử giá)', 'migration', SYSDATETIME()
  FROM dbo.CHI_TIET_SAN_PHAM c
 WHERE NOT EXISTS (SELECT 1 FROM dbo.LICH_SU_GIA l WHERE l.chi_tiet_san_pham_id = c.id);
COMMIT;
GO

SELECT (SELECT COUNT(*) FROM dbo.LICH_SU_GIA) AS lich_su_gia,
       (SELECT COUNT(*) FROM dbo.HOA_DON_CHI_TIET WHERE gia_von IS NULL) AS dong_hd_thieu_gia_von;
