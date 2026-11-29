/* =============================================================================
   05 — MỐC GIÁ BAN ĐẦU + RÀNG BUỘC Hibernate không tự tạo
   - LICH_SU_GIA: mỗi biến thể có 1 mốc "giá ban đầu" (từ migration_gia.sql)
   - Index duy nhất từ db.sql / migration_khuyen_mai.sql (entity không khai báo unique)
   ============================================================================= */
INSERT INTO LICH_SU_GIA (chi_tiet_san_pham_id, gia_ban_moi, gia_nhap_moi, ly_do, nguoi_thay_doi, ngay_thay_doi)
SELECT c.id, c.gia_ban, c.gia_nhap, N'Giá ban đầu (dữ liệu mẫu)', 'seed', SYSDATETIME()
  FROM CHI_TIET_SAN_PHAM c
 WHERE NOT EXISTS (SELECT 1 FROM LICH_SU_GIA l WHERE l.chi_tiet_san_pham_id = c.id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LICH_SU_GIA_CTSP')
    CREATE INDEX IX_LICH_SU_GIA_CTSP ON LICH_SU_GIA (chi_tiet_san_pham_id, ngay_thay_doi DESC);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SALE_SAN_PHAM_SP')
    CREATE INDEX IX_SALE_SAN_PHAM_SP ON SALE_SAN_PHAM (san_pham_id, ngay_bat_dau, ngay_ket_thuc);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SPTT_SAN_PHAM')
    CREATE INDEX IX_SPTT_SAN_PHAM ON SAN_PHAM_THUOC_TINH (san_pham_id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_KHUYEN_MAI_MA')
    CREATE UNIQUE INDEX UQ_KHUYEN_MAI_MA ON KHUYEN_MAI (ma_khuyen_mai);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_HOA_DON_MA')
    CREATE UNIQUE INDEX UQ_HOA_DON_MA ON HOA_DON (ma_hoa_don);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_THUOC_TINH_MA')
    CREATE UNIQUE INDEX UQ_THUOC_TINH_MA ON THUOC_TINH (ma_thuoc_tinh);
-- 1 sản phẩm không có 2 biến thể đang bán trùng màu + size
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UQ_CTSP')
    CREATE UNIQUE INDEX UQ_CTSP ON CHI_TIET_SAN_PHAM (san_pham_id, mau_sac_id, kich_thuoc_id) WHERE trang_thai = 1;
GO
