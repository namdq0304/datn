/* =============================================================================
   MIGRATION: Bỏ "giá niêm yết" theo biến thể → SALE THEO SẢN PHẨM
   - Giá biến thể chỉ còn GIÁ NHẬP + GIÁ BÁN.
   - Giảm giá = bảng SALE_SAN_PHAM (mỗi sản phẩm, có thời gian bắt đầu / kết thúc, giảm % hoặc số tiền).
   - Biến thể đang có gia_goc > gia_ban (giảm giá kiểu cũ) được chuyển thành 1 sale "giảm số tiền"
     đúng bằng mức chênh cũ, chạy 30 ngày; gia_ban trả về giá gốc → khách vẫn trả đúng số tiền như trước.
   - Hoá đơn cũ không đụng tới (đã chụp giá lúc bán).

   Idempotent. Chạy SAU migration_gia.sql:
     sqlcmd -S localhost -U sa -P <mk> -d VibeFlowDB -C -f 65001 -i migration_sale.sql
   ============================================================================= */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;   -- sqlcmd mặc định OFF; cần ON khi bảng có filtered index
SET XACT_ABORT ON;

IF OBJECT_ID('dbo.SALE_SAN_PHAM') IS NULL
CREATE TABLE dbo.SALE_SAN_PHAM (
    id               BIGINT IDENTITY(1,1) PRIMARY KEY,
    san_pham_id      BIGINT         NOT NULL,
    ten_chuong_trinh NVARCHAR(150)  NOT NULL,
    loai_giam        INT            NOT NULL,      -- 1 = %, 2 = số tiền
    gia_tri_giam     DECIMAL(12,2)  NOT NULL,
    ngay_bat_dau     DATETIME2      NOT NULL,
    ngay_ket_thuc    DATETIME2      NOT NULL,
    trang_thai       BIT            NOT NULL,
    nguoi_tao        VARCHAR(100)   NULL,
    ngay_tao         DATETIME2      NULL
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SALE_SAN_PHAM_SP')
    CREATE INDEX IX_SALE_SAN_PHAM_SP ON dbo.SALE_SAN_PHAM (san_pham_id, ngay_bat_dau, ngay_ket_thuc);
GO

IF COL_LENGTH('dbo.CHI_TIET_SAN_PHAM', 'gia_goc') IS NOT NULL
BEGIN
    BEGIN TRAN;
    DECLARE @now DATETIME2 = SYSDATETIME();

    -- 1) Mỗi sản phẩm có biến thể đang "giảm kiểu cũ" → 1 sale giảm số tiền = mức chênh nhỏ nhất
    --    (bỏ qua nếu sản phẩm đã có sale đang bật trùng thời gian)
    EXEC(N'
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    SELECT c.san_pham_id, N''Giảm giá (chuyển từ giá niêm yết cũ)'', 2, MIN(c.gia_goc - c.gia_ban),
           SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, ''migration'', SYSDATETIME()
      FROM dbo.CHI_TIET_SAN_PHAM c
     WHERE c.trang_thai = 1 AND c.gia_goc > c.gia_ban
       AND NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM s WHERE s.san_pham_id = c.san_pham_id
                          AND s.trang_thai = 1 AND s.ngay_ket_thuc > SYSDATETIME())
     GROUP BY c.san_pham_id;');

    -- 2) Ghi lịch sử + trả giá bán về giá gốc cho các biến thể đó
    EXEC(N'
    INSERT dbo.LICH_SU_GIA (chi_tiet_san_pham_id, gia_ban_cu, gia_ban_moi, gia_nhap_cu, gia_nhap_moi, ly_do, nguoi_thay_doi, ngay_thay_doi)
    SELECT c.id, c.gia_ban, c.gia_goc, c.gia_nhap, c.gia_nhap,
           N''Chuyển giá niêm yết sang sale theo sản phẩm (giá khách trả không đổi)'', ''migration'', SYSDATETIME()
      FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.gia_goc > c.gia_ban;
    UPDATE dbo.CHI_TIET_SAN_PHAM SET gia_ban = gia_goc WHERE gia_goc > gia_ban;
    UPDATE dbo.CHI_TIET_SAN_PHAM SET gia_goc = NULL WHERE gia_goc IS NOT NULL;');
    COMMIT;
END
GO

SELECT s.id, LEFT(sp.ten_san_pham, 45) AS san_pham, s.loai_giam, s.gia_tri_giam, s.ngay_ket_thuc
  FROM dbo.SALE_SAN_PHAM s JOIN dbo.SAN_PHAM sp ON sp.id = s.san_pham_id
 WHERE s.trang_thai = 1 AND s.ngay_ket_thuc > SYSDATETIME();
