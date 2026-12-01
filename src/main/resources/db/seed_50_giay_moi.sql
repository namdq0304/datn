/* 50 mẫu giày mới (mã MOI_*) — sinh tự động. Xoá lại: xem cuối file. */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
BEGIN TRAN;
IF NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Umbro')
    INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai) VALUES ('UMBRO', N'Umbro', N'Anh — thương hiệu bóng đá lâu đời', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Altra')
    INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai) VALUES ('ALTRA', N'Altra', N'Mỹ — giày zero-drop mũi rộng', 1);
DECLARE @sp BIGINT;

-- MOI_SNK01: Air Jordan 1 Mid "Ice Blue"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK01', N'Air Jordan 1 Mid "Ice Blue"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Phối xanh băng nhạt trên nền trắng, cổ mid ôm chân, da trơn mềm, đế Air êm cho đi chơi hằng ngày.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3890000, 2180000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS004') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk01-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk01-1.jpg', '/api/hinh-anh/file/moi-moi_snk01-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk01-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk01-2.jpg', '/api/hinh-anh/file/moi-moi_snk01-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk01-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk01-3.jpg', '/api/hinh-anh/file/moi-moi_snk01-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk01-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk01-4.jpg', '/api/hinh-anh/file/moi-moi_snk01-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk01-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk01-5.jpg', '/api/hinh-anh/file/moi-moi_snk01-5.jpg', 0, 1);

-- MOI_SNK02: Air Jordan 1 Low "Lucky Green"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK02', N'Air Jordan 1 Low "Lucky Green"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Phiên bản Low phối xanh lá – đen – trắng, đế gum vàng cổ điển, dây xanh đi kèm.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3990000, 2230000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS006', 'MS001') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk02-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk02-1.jpg', '/api/hinh-anh/file/moi-moi_snk02-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk02-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk02-2.jpg', '/api/hinh-anh/file/moi-moi_snk02-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk02-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk02-3.jpg', '/api/hinh-anh/file/moi-moi_snk02-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk02-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk02-4.jpg', '/api/hinh-anh/file/moi-moi_snk02-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk02-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk02-5.jpg', '/api/hinh-anh/file/moi-moi_snk02-5.jpg', 0, 1);

-- MOI_SNK03: Air Jordan 1 Low "Bred"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK03', N'Air Jordan 1 Low "Bred"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Phối đen đỏ huyền thoại, da trơn bóng nhẹ, đế cao su bám tốt, dễ phối đồ streetwear.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3690000, 2070000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk03-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk03-1.jpg', '/api/hinh-anh/file/moi-moi_snk03-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk03-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk03-2.jpg', '/api/hinh-anh/file/moi-moi_snk03-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk03-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk03-3.jpg', '/api/hinh-anh/file/moi-moi_snk03-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk03-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk03-4.jpg', '/api/hinh-anh/file/moi-moi_snk03-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk03-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk03-5.jpg', '/api/hinh-anh/file/moi-moi_snk03-5.jpg', 0, 1);

-- MOI_SNK04: Air Jordan 1 Low OG "Paisley"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK04', N'Air Jordan 1 Low OG "Paisley"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da lộn (Suede)' AND trang_thai = 1),
            N'Thân họa tiết paisley nâu vàng kết hợp da đen, logo Wings đỏ ở gót, bản OG giới hạn.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 4590000, 2570000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS010') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk04-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk04-1.jpg', '/api/hinh-anh/file/moi-moi_snk04-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk04-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk04-2.jpg', '/api/hinh-anh/file/moi-moi_snk04-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk04-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk04-3.jpg', '/api/hinh-anh/file/moi-moi_snk04-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk04-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk04-4.jpg', '/api/hinh-anh/file/moi-moi_snk04-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk04-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk04-5.jpg', '/api/hinh-anh/file/moi-moi_snk04-5.jpg', 0, 1);

-- MOI_SNK05: Air Jordan 1 Low SE "Mocha Brown"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK05')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK05', N'Air Jordan 1 Low SE "Mocha Brown"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Tông nâu mocha – trắng – đen ấm áp, chất da cao cấp, form Low dễ mang cả ngày.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK05');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3790000, 2120000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS010', 'MS001') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk05-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk05-1.jpg', '/api/hinh-anh/file/moi-moi_snk05-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk05-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk05-2.jpg', '/api/hinh-anh/file/moi-moi_snk05-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk05-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk05-3.jpg', '/api/hinh-anh/file/moi-moi_snk05-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk05-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk05-4.jpg', '/api/hinh-anh/file/moi-moi_snk05-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk05-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk05-5.jpg', '/api/hinh-anh/file/moi-moi_snk05-5.jpg', 0, 1);

-- MOI_SNK06: Air Jordan 1 Low "Black Denim"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK06')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK06', N'Air Jordan 1 Low "Black Denim"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải Canvas' AND trang_thai = 1),
            N'Thân phối vải denim đen, swoosh xanh wash nhạt, đế trắng ngà vintage.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK06');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3590000, 2010000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS001') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk06-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk06-1.jpg', '/api/hinh-anh/file/moi-moi_snk06-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk06-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk06-2.jpg', '/api/hinh-anh/file/moi-moi_snk06-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk06-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk06-3.jpg', '/api/hinh-anh/file/moi-moi_snk06-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk06-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk06-4.jpg', '/api/hinh-anh/file/moi-moi_snk06-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk06-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk06-5.jpg', '/api/hinh-anh/file/moi-moi_snk06-5.jpg', 0, 1);

-- MOI_SNK07: Air Jordan 1 Mid "Midnight Navy"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK07')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK07', N'Air Jordan 1 Mid "Midnight Navy"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Phối navy đậm và trắng sạch sẽ, cổ mid đệm dày, logo Wings dập nổi cổ giày.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK07');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3690000, 2070000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_NAVY', 'MS001') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk07-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk07-1.jpg', '/api/hinh-anh/file/moi-moi_snk07-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk07-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk07-2.jpg', '/api/hinh-anh/file/moi-moi_snk07-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk07-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk07-3.jpg', '/api/hinh-anh/file/moi-moi_snk07-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk07-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk07-4.jpg', '/api/hinh-anh/file/moi-moi_snk07-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk07-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk07-5.jpg', '/api/hinh-anh/file/moi-moi_snk07-5.jpg', 0, 1);

-- MOI_SNK08: Air Jordan 1 High OG "Mocha"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK08')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK08', N'Air Jordan 1 High OG "Mocha"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da lộn (Suede)' AND trang_thai = 1),
            N'Cổ cao OG, da lộn nâu mocha kết hợp da đen trắng, đế đỏ đô đặc trưng.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK08');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 5290000, 2960000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS010', 'MS002') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk08-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk08-1.jpg', '/api/hinh-anh/file/moi-moi_snk08-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk08-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk08-2.jpg', '/api/hinh-anh/file/moi-moi_snk08-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk08-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk08-3.jpg', '/api/hinh-anh/file/moi-moi_snk08-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk08-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk08-4.jpg', '/api/hinh-anh/file/moi-moi_snk08-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk08-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk08-5.jpg', '/api/hinh-anh/file/moi-moi_snk08-5.jpg', 0, 1);

-- MOI_SNK09: Air Jordan 1 Low "Red Paisley"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK09')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK09', N'Air Jordan 1 Low "Red Paisley"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Họa tiết paisley đỏ nổi bật trên nền trắng – đen, nhãn lưỡi gà đặc biệt.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK09');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK09-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 4190000, 2350000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003', 'MS001') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK09-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk09-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk09-1.jpg', '/api/hinh-anh/file/moi-moi_snk09-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk09-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk09-2.jpg', '/api/hinh-anh/file/moi-moi_snk09-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk09-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk09-3.jpg', '/api/hinh-anh/file/moi-moi_snk09-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk09-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk09-4.jpg', '/api/hinh-anh/file/moi-moi_snk09-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk09-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk09-5.jpg', '/api/hinh-anh/file/moi-moi_snk09-5.jpg', 0, 1);

-- MOI_SNK10: Air Jordan 1 Low "Panda Cement"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK10')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK10', N'Air Jordan 1 Low "Panda Cement"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Phối panda đen trắng kèm mảng vân cement xám nhạt ở gót, dễ phối mọi outfit.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK10');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK10-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3590000, 2010000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS009') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK10-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk10-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk10-1.jpg', '/api/hinh-anh/file/moi-moi_snk10-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk10-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk10-2.jpg', '/api/hinh-anh/file/moi-moi_snk10-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk10-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk10-3.jpg', '/api/hinh-anh/file/moi-moi_snk10-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk10-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk10-4.jpg', '/api/hinh-anh/file/moi-moi_snk10-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk10-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk10-5.jpg', '/api/hinh-anh/file/moi-moi_snk10-5.jpg', 0, 1);

-- MOI_CB01: Nike Journey Run "Pink Foam"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB01', N'Nike Journey Run "Pink Foam"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy hằng ngày, đệm foam dày êm, thân lưới thoáng khí, tông hồng phấn nữ tính.', 1, 1, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2690000, 1510000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS008', 'MS001') AND kt.ten_kich_thuoc IN ('36', '37', '38', '39', '40')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb01-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb01-1.jpg', '/api/hinh-anh/file/moi-moi_cb01-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb01-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb01-2.jpg', '/api/hinh-anh/file/moi-moi_cb01-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb01-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb01-3.jpg', '/api/hinh-anh/file/moi-moi_cb01-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb01-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb01-4.jpg', '/api/hinh-anh/file/moi-moi_cb01-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb01-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb01-5.jpg', '/api/hinh-anh/file/moi-moi_cb01-5.jpg', 0, 1);

-- MOI_CB02: Adidas Adizero Evo SL "Linen"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB02', N'Adidas Adizero Evo SL "Linen"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đệm Lightstrike Pro bật nảy, nhẹ cho chạy tempo, phối kem – xám tinh tế.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3800000, 2130000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS007', 'MS005') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb02-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb02-1.jpg', '/api/hinh-anh/file/moi-moi_cb02-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb02-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb02-2.jpg', '/api/hinh-anh/file/moi-moi_cb02-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb02-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb02-3.jpg', '/api/hinh-anh/file/moi-moi_cb02-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb02-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb02-4.jpg', '/api/hinh-anh/file/moi-moi_cb02-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb02-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb02-5.jpg', '/api/hinh-anh/file/moi-moi_cb02-5.jpg', 0, 1);

-- MOI_CB03: Adidas Adizero Evo SL "Cloud White"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB03', N'Adidas Adizero Evo SL "Cloud White"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Bản trắng sọc đen cổ điển của Evo SL, đệm Lightstrike Pro, đế Continental bám đường.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3800000, 2130000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS009') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb03-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb03-1.jpg', '/api/hinh-anh/file/moi-moi_cb03-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb03-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb03-2.jpg', '/api/hinh-anh/file/moi-moi_cb03-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb03-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb03-3.jpg', '/api/hinh-anh/file/moi-moi_cb03-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb03-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb03-4.jpg', '/api/hinh-anh/file/moi-moi_cb03-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb03-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb03-5.jpg', '/api/hinh-anh/file/moi-moi_cb03-5.jpg', 0, 1);

-- MOI_CB04: Adidas Adizero Boston "Blue Stripe"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB04', N'Adidas Adizero Boston "Blue Stripe"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày tập luyện tốc độ, sọc xanh dương nổi bật, thanh EnergyRods hỗ trợ đẩy.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3500000, 1960000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS004') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb04-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb04-1.jpg', '/api/hinh-anh/file/moi-moi_cb04-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb04-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb04-2.jpg', '/api/hinh-anh/file/moi-moi_cb04-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb04-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb04-3.jpg', '/api/hinh-anh/file/moi-moi_cb04-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb04-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb04-4.jpg', '/api/hinh-anh/file/moi-moi_cb04-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb04-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb04-5.jpg', '/api/hinh-anh/file/moi-moi_cb04-5.jpg', 0, 1);

-- MOI_CB05: Adidas Duramo SL "Triple Black"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB05')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB05', N'Adidas Duramo SL "Triple Black"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đen toàn bộ dễ giữ sạch, đệm Lightmotion êm, phù hợp chạy nhẹ và đi bộ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB05');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1690000, 950000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb05-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb05-1.jpg', '/api/hinh-anh/file/moi-moi_cb05-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb05-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb05-2.jpg', '/api/hinh-anh/file/moi-moi_cb05-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb05-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb05-3.jpg', '/api/hinh-anh/file/moi-moi_cb05-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb05-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb05-4.jpg', '/api/hinh-anh/file/moi-moi_cb05-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb05-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb05-5.jpg', '/api/hinh-anh/file/moi-moi_cb05-5.jpg', 0, 1);

-- MOI_CB06: Adidas Supernova Rise "Solar Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB06')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB06', N'Adidas Supernova Rise "Solar Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đỏ rực, đệm Dreamstrike+ cho những buổi chạy dài, thân lưới kỹ thuật thoáng mát.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB06');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2900000, 1620000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb06-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb06-1.jpg', '/api/hinh-anh/file/moi-moi_cb06-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb06-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb06-2.jpg', '/api/hinh-anh/file/moi-moi_cb06-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb06-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb06-3.jpg', '/api/hinh-anh/file/moi-moi_cb06-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb06-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb06-4.jpg', '/api/hinh-anh/file/moi-moi_cb06-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb06-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb06-5.jpg', '/api/hinh-anh/file/moi-moi_cb06-5.jpg', 0, 1);

-- MOI_CB07: Adidas Adistar 3 "Camo Volt"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB07')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB07', N'Adidas Adistar 3 "Camo Volt"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Họa tiết camo xám nâu điểm xuyết xanh neon, đế rocker giúp chuyển động mượt.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB07');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3300000, 1850000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS_VANG_NEON') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb07-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb07-1.jpg', '/api/hinh-anh/file/moi-moi_cb07-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb07-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb07-2.jpg', '/api/hinh-anh/file/moi-moi_cb07-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb07-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb07-3.jpg', '/api/hinh-anh/file/moi-moi_cb07-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb07-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb07-4.jpg', '/api/hinh-anh/file/moi-moi_cb07-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb07-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb07-5.jpg', '/api/hinh-anh/file/moi-moi_cb07-5.jpg', 0, 1);

-- MOI_CB08: Adidas Adizero Adios Pro "Pink Spark"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB08')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB08', N'Adidas Adizero Adios Pro "Pink Spark"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày đua carbon cao cấp, đệm Lightstrike Pro dày, phối hồng bạc nổi bật.', 1, 1, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB08');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 5500000, 3080000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS008', 'MS005') AND kt.ten_kich_thuoc IN ('36', '37', '38', '39', '40')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb08-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb08-1.jpg', '/api/hinh-anh/file/moi-moi_cb08-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb08-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb08-2.jpg', '/api/hinh-anh/file/moi-moi_cb08-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb08-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb08-3.jpg', '/api/hinh-anh/file/moi-moi_cb08-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb08-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb08-4.jpg', '/api/hinh-anh/file/moi-moi_cb08-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb08-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb08-5.jpg', '/api/hinh-anh/file/moi-moi_cb08-5.jpg', 0, 1);

-- MOI_CB09: Adidas Duramo Speed "Collegiate Green"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB09')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB09', N'Adidas Duramo Speed "Collegiate Green"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Xanh lá đậm phối sọc cam, đệm Lightstrike nhẹ cho chạy tốc độ và tập luyện.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB09');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB09-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2400000, 1340000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS006', 'MS_CAM') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB09-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb09-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb09-1.jpg', '/api/hinh-anh/file/moi-moi_cb09-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb09-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb09-2.jpg', '/api/hinh-anh/file/moi-moi_cb09-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb09-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb09-3.jpg', '/api/hinh-anh/file/moi-moi_cb09-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb09-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb09-4.jpg', '/api/hinh-anh/file/moi-moi_cb09-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb09-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb09-5.jpg', '/api/hinh-anh/file/moi-moi_cb09-5.jpg', 0, 1);

-- MOI_CB10: Nike Air Zoom Pegasus 40 "Black Gold"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB10')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB10', N'Nike Air Zoom Pegasus 40 "Black Gold"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Pegasus 40 đen phối vàng đồng, đệm React + Zoom Air, bền bỉ cho mọi cự ly.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB10');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB10-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3290000, 1840000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS_VANG') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB10-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb10-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb10-1.jpg', '/api/hinh-anh/file/moi-moi_cb10-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb10-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb10-2.jpg', '/api/hinh-anh/file/moi-moi_cb10-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb10-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb10-3.jpg', '/api/hinh-anh/file/moi-moi_cb10-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb10-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb10-4.jpg', '/api/hinh-anh/file/moi-moi_cb10-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb10-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb10-5.jpg', '/api/hinh-anh/file/moi-moi_cb10-5.jpg', 0, 1);

-- MOI_CB11: Nike Revolution 7 "Black White"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB11')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB11', N'Nike Revolution 7 "Black White"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy nhập môn giá tốt, đệm foam mềm, đen trắng đơn giản dễ mang đi học, đi làm.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB11');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB11-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1690000, 950000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS009') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB11-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb11-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb11-1.jpg', '/api/hinh-anh/file/moi-moi_cb11-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb11-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb11-2.jpg', '/api/hinh-anh/file/moi-moi_cb11-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb11-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb11-3.jpg', '/api/hinh-anh/file/moi-moi_cb11-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb11-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb11-4.jpg', '/api/hinh-anh/file/moi-moi_cb11-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb11-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb11-5.jpg', '/api/hinh-anh/file/moi-moi_cb11-5.jpg', 0, 1);

-- MOI_GYM01: Nike Free RN "University Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_GYM01', N'Nike Free RN "University Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải dệt kim' AND trang_thai = 1),
            N'Đế rãnh flex uốn cong tự nhiên theo bàn chân, thân dệt kim ôm, đỏ rực năng động.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_GYM01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2790000, 1560000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_GYM01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym01-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym01-1.jpg', '/api/hinh-anh/file/moi-moi_gym01-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym01-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym01-2.jpg', '/api/hinh-anh/file/moi-moi_gym01-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym01-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym01-3.jpg', '/api/hinh-anh/file/moi-moi_gym01-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym01-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym01-4.jpg', '/api/hinh-anh/file/moi-moi_gym01-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym01-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym01-5.jpg', '/api/hinh-anh/file/moi-moi_gym01-5.jpg', 0, 1);

-- MOI_GYM02: Nike MC Trainer 3 "Black"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_GYM02', N'Nike MC Trainer 3 "Black"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày tập đa năng, đế phẳng vững cho bài tạ, gót có tab kéo tiện xỏ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_GYM02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1990000, 1110000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS001') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_GYM02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym02-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym02-1.jpg', '/api/hinh-anh/file/moi-moi_gym02-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym02-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym02-2.jpg', '/api/hinh-anh/file/moi-moi_gym02-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym02-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym02-3.jpg', '/api/hinh-anh/file/moi-moi_gym02-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym02-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym02-4.jpg', '/api/hinh-anh/file/moi-moi_gym02-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym02-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym02-5.jpg', '/api/hinh-anh/file/moi-moi_gym02-5.jpg', 0, 1);

-- MOI_GYM03: Nike Air Max Alpha Trainer 5 "Navy Royal"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_GYM03', N'Nike Air Max Alpha Trainer 5 "Navy Royal"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Túi khí Max Air ở gót giảm chấn khi nhảy, đế rộng ổn định cho HIIT và tạ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_GYM03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2590000, 1450000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_NAVY', 'MS004') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_GYM03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym03-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym03-1.jpg', '/api/hinh-anh/file/moi-moi_gym03-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym03-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym03-2.jpg', '/api/hinh-anh/file/moi-moi_gym03-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym03-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym03-3.jpg', '/api/hinh-anh/file/moi-moi_gym03-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym03-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym03-4.jpg', '/api/hinh-anh/file/moi-moi_gym03-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym03-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym03-5.jpg', '/api/hinh-anh/file/moi-moi_gym03-5.jpg', 0, 1);

-- MOI_BD01: Nike Total 90 III FG "Red White"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD01', N'Nike Total 90 III FG "Red White"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày đá sân cỏ tự nhiên, vùng sút Total 90 đặc trưng, da tổng hợp bóng nhẹ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2190000, 1230000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003', 'MS001') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd01-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd01-1.jpg', '/api/hinh-anh/file/moi-moi_bd01-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd01-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd01-2.jpg', '/api/hinh-anh/file/moi-moi_bd01-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd01-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd01-3.jpg', '/api/hinh-anh/file/moi-moi_bd01-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd01-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd01-4.jpg', '/api/hinh-anh/file/moi-moi_bd01-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd01-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd01-5.jpg', '/api/hinh-anh/file/moi-moi_bd01-5.jpg', 0, 1);

-- MOI_BD02: Umbro Speciali Pro FG "Silver"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD02', N'Umbro Speciali Pro FG "Silver"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Umbro'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Trung Quốc'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da Kangaroo' AND trang_thai = 1),
            N'Da kangaroo mềm cảm giác bóng tốt, tông bạc sang trọng, đinh FG cho sân cỏ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2490000, 1390000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd02-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd02-1.jpg', '/api/hinh-anh/file/moi-moi_bd02-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd02-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd02-2.jpg', '/api/hinh-anh/file/moi-moi_bd02-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd02-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd02-3.jpg', '/api/hinh-anh/file/moi-moi_bd02-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd02-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd02-4.jpg', '/api/hinh-anh/file/moi-moi_bd02-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd02-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd02-5.jpg', '/api/hinh-anh/file/moi-moi_bd02-5.jpg', 0, 1);

-- MOI_BD03: Nike Mercurial Vapor FG "Silver Blue"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD03', N'Nike Mercurial Vapor FG "Silver Blue"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Dòng tốc độ Mercurial, thân mỏng nhẹ, đinh nhọn bứt tốc, phối bạc xanh.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2890000, 1620000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS004') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd03-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd03-1.jpg', '/api/hinh-anh/file/moi-moi_bd03-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd03-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd03-2.jpg', '/api/hinh-anh/file/moi-moi_bd03-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd03-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd03-3.jpg', '/api/hinh-anh/file/moi-moi_bd03-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd03-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd03-4.jpg', '/api/hinh-anh/file/moi-moi_bd03-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd03-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd03-5.jpg', '/api/hinh-anh/file/moi-moi_bd03-5.jpg', 0, 1);

-- MOI_BD04: Puma v1.10 FG "Red Black"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD04', N'Puma v1.10 FG "Red Black"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Puma'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Siêu nhẹ cho cầu thủ tốc độ, phối đỏ đen trắng mạnh mẽ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1890000, 1060000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003', 'MS002') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd04-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd04-1.jpg', '/api/hinh-anh/file/moi-moi_bd04-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd04-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd04-2.jpg', '/api/hinh-anh/file/moi-moi_bd04-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd04-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd04-3.jpg', '/api/hinh-anh/file/moi-moi_bd04-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd04-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd04-4.jpg', '/api/hinh-anh/file/moi-moi_bd04-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd04-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd04-5.jpg', '/api/hinh-anh/file/moi-moi_bd04-5.jpg', 0, 1);

-- MOI_BD05: Adidas adiPure 11Pro FG "Gold"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD05')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD05', N'Adidas adiPure 11Pro FG "Gold"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da Kangaroo' AND trang_thai = 1),
            N'Phiên bản vàng đặc biệt, da kangaroo cao cấp, form ôm chân cho kiểm soát bóng.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD05');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3290000, 1840000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_VANG') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd05-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd05-1.jpg', '/api/hinh-anh/file/moi-moi_bd05-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd05-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd05-2.jpg', '/api/hinh-anh/file/moi-moi_bd05-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd05-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd05-3.jpg', '/api/hinh-anh/file/moi-moi_bd05-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd05-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd05-4.jpg', '/api/hinh-anh/file/moi-moi_bd05-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd05-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd05-5.jpg', '/api/hinh-anh/file/moi-moi_bd05-5.jpg', 0, 1);

-- MOI_BD06: Nike Mercurial Superfly FG "White Blue"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD06')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD06', N'Nike Mercurial Superfly FG "White Blue"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Trắng phối swoosh xanh dương, thân siêu mỏng, đinh FG bứt tốc trên sân cỏ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD06');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3190000, 1790000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS004') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd06-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd06-1.jpg', '/api/hinh-anh/file/moi-moi_bd06-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd06-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd06-2.jpg', '/api/hinh-anh/file/moi-moi_bd06-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd06-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd06-3.jpg', '/api/hinh-anh/file/moi-moi_bd06-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd06-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd06-4.jpg', '/api/hinh-anh/file/moi-moi_bd06-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd06-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd06-5.jpg', '/api/hinh-anh/file/moi-moi_bd06-5.jpg', 0, 1);

-- MOI_BD07: Adidas Predator FG "Red Core"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD07')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BD07', N'Adidas Predator FG "Red Core"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Vùng vân Predator tăng xoáy bóng, cổ thun ôm cổ chân, đỏ đen cá tính.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BD07');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BD07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2790000, 1560000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003', 'MS002') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BD07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd07-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd07-1.jpg', '/api/hinh-anh/file/moi-moi_bd07-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd07-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd07-2.jpg', '/api/hinh-anh/file/moi-moi_bd07-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd07-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd07-3.jpg', '/api/hinh-anh/file/moi-moi_bd07-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd07-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd07-4.jpg', '/api/hinh-anh/file/moi-moi_bd07-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_bd07-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_bd07-5.jpg', '/api/hinh-anh/file/moi-moi_bd07-5.jpg', 0, 1);

-- MOI_BR08: Nike Air Hoop Hi "White Grey"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR08')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BR08', N'Nike Air Hoop Hi "White Grey"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày bóng rổ cổ cao trắng phối xám, đệm Air ở gót, cổ đệm dày giữ cổ chân chắc.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR08');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BR08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2490000, 1390000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS005') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BR08-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br08-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br08-1.jpg', '/api/hinh-anh/file/moi-moi_br08-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br08-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br08-2.jpg', '/api/hinh-anh/file/moi-moi_br08-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br08-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br08-3.jpg', '/api/hinh-anh/file/moi-moi_br08-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br08-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br08-4.jpg', '/api/hinh-anh/file/moi-moi_br08-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br08-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br08-5.jpg', '/api/hinh-anh/file/moi-moi_br08-5.jpg', 0, 1);

-- MOI_SNK11: Adidas Superstar "Core Black"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK11')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK11', N'Adidas Superstar "Core Black"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Mũi vỏ sò kinh điển, ba sọc đen trên da trắng, đế cao su vân xương cá.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK11');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK11-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2500000, 1400000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS009') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK11-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk11-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk11-1.jpg', '/api/hinh-anh/file/moi-moi_snk11-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk11-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk11-2.jpg', '/api/hinh-anh/file/moi-moi_snk11-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk11-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk11-3.jpg', '/api/hinh-anh/file/moi-moi_snk11-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk11-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk11-4.jpg', '/api/hinh-anh/file/moi-moi_snk11-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk11-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk11-5.jpg', '/api/hinh-anh/file/moi-moi_snk11-5.jpg', 0, 1);

-- MOI_SNK12: Converse Chuck Taylor All Star Ox "Red Print"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK12')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK12', N'Converse Chuck Taylor All Star Ox "Red Print"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Converse'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải Canvas' AND trang_thai = 1),
            N'Chuck Taylor cổ thấp, vải canvas đỏ in họa tiết, mũi cao su trắng viền xanh cổ điển.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK12');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK12-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1650000, 920000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK12-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk12-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk12-1.jpg', '/api/hinh-anh/file/moi-moi_snk12-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk12-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk12-2.jpg', '/api/hinh-anh/file/moi-moi_snk12-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk12-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk12-3.jpg', '/api/hinh-anh/file/moi-moi_snk12-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk12-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk12-4.jpg', '/api/hinh-anh/file/moi-moi_snk12-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk12-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk12-5.jpg', '/api/hinh-anh/file/moi-moi_snk12-5.jpg', 0, 1);

-- MOI_CB18: Nike Free 5.0 "Grey Pink"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB18')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB18', N'Nike Free 5.0 "Grey Pink"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đế Free chia rãnh uốn tự nhiên như chân trần, thân lưới xám điểm hồng, siêu nhẹ.', 1, 1, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB18');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB18-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2490000, 1390000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS008') AND kt.ten_kich_thuoc IN ('36', '37', '38', '39', '40')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB18-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb18-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb18-1.jpg', '/api/hinh-anh/file/moi-moi_cb18-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb18-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb18-2.jpg', '/api/hinh-anh/file/moi-moi_cb18-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb18-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb18-3.jpg', '/api/hinh-anh/file/moi-moi_cb18-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb18-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb18-4.jpg', '/api/hinh-anh/file/moi-moi_cb18-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb18-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb18-5.jpg', '/api/hinh-anh/file/moi-moi_cb18-5.jpg', 0, 1);

-- MOI_SNK13: Nike Shox NZ "White Pink"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK13')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_SNK13', N'Nike Shox NZ "White Pink"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Cột Shox đàn hồi ở gót đặc trưng, thân trắng điểm hồng, phong cách Y2K.', 1, 1, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_SNK13');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_SNK13-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3190000, 1790000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS008') AND kt.ten_kich_thuoc IN ('36', '37', '38', '39', '40')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_SNK13-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk13-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk13-1.jpg', '/api/hinh-anh/file/moi-moi_snk13-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk13-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk13-2.jpg', '/api/hinh-anh/file/moi-moi_snk13-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk13-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk13-3.jpg', '/api/hinh-anh/file/moi-moi_snk13-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk13-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk13-4.jpg', '/api/hinh-anh/file/moi-moi_snk13-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_snk13-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_snk13-5.jpg', '/api/hinh-anh/file/moi-moi_snk13-5.jpg', 0, 1);

-- MOI_BR06: Nike KD V "Black Blue"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR06')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BR06', N'Nike KD V "Black Blue"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Signature Kevin Durant, Zoom Air ở gót, quai giữ cổ chân, phối đen xanh cam.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR06');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BR06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3590000, 2010000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS004') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BR06-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br06-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br06-1.jpg', '/api/hinh-anh/file/moi-moi_br06-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br06-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br06-2.jpg', '/api/hinh-anh/file/moi-moi_br06-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br06-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br06-3.jpg', '/api/hinh-anh/file/moi-moi_br06-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br06-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br06-4.jpg', '/api/hinh-anh/file/moi-moi_br06-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br06-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br06-5.jpg', '/api/hinh-anh/file/moi-moi_br06-5.jpg', 0, 1);

-- MOI_BR07: Nike LeBron 9 "Black Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR07')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_BR07', N'Nike LeBron 9 "Black Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Signature LeBron James, đệm Max Air, thân Flywire ôm chắc, đen đỏ mạnh mẽ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_BR07');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_BR07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3990000, 2230000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002', 'MS003') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_BR07-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br07-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br07-1.jpg', '/api/hinh-anh/file/moi-moi_br07-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br07-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br07-2.jpg', '/api/hinh-anh/file/moi-moi_br07-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br07-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br07-3.jpg', '/api/hinh-anh/file/moi-moi_br07-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br07-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br07-4.jpg', '/api/hinh-anh/file/moi-moi_br07-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_br07-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_br07-5.jpg', '/api/hinh-anh/file/moi-moi_br07-5.jpg', 0, 1);

-- MOI_CL01: Li-Ning Saga Lite "Yellow"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CL01', N'Li-Ning Saga Lite "Yellow"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Li-Ning'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Trung Quốc'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày cầu lông vàng nổi bật, đế non-marking bám sân thảm, thân lưới thoáng.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CL01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1890000, 1060000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_VANG') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CL01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl01-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl01-1.jpg', '/api/hinh-anh/file/moi-moi_cl01-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl01-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl01-2.jpg', '/api/hinh-anh/file/moi-moi_cl01-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl01-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl01-3.jpg', '/api/hinh-anh/file/moi-moi_cl01-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl01-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl01-4.jpg', '/api/hinh-anh/file/moi-moi_cl01-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl01-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl01-5.jpg', '/api/hinh-anh/file/moi-moi_cl01-5.jpg', 0, 1);

-- MOI_CL02: Li-Ning Ranger "White Blue"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CL02', N'Li-Ning Ranger "White Blue"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Li-Ning'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Trung Quốc'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Mũi giày gia cố chống mài khi lết sân, đế cao su đỏ – xanh, trắng chủ đạo.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CL02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2190000, 1230000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS004') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CL02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl02-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl02-1.jpg', '/api/hinh-anh/file/moi-moi_cl02-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl02-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl02-2.jpg', '/api/hinh-anh/file/moi-moi_cl02-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl02-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl02-3.jpg', '/api/hinh-anh/file/moi-moi_cl02-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl02-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl02-4.jpg', '/api/hinh-anh/file/moi-moi_cl02-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl02-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl02-5.jpg', '/api/hinh-anh/file/moi-moi_cl02-5.jpg', 0, 1);

-- MOI_CL03: Mizuno Wave Lightning "White Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CL03', N'Mizuno Wave Lightning "White Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Mizuno'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đế Wave ổn định khi di chuyển ngang, dòng giày sân trong nhà cho cầu lông, bóng chuyền.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CL03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2490000, 1390000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS_DO_DO') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CL03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl03-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl03-1.jpg', '/api/hinh-anh/file/moi-moi_cl03-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl03-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl03-2.jpg', '/api/hinh-anh/file/moi-moi_cl03-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl03-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl03-3.jpg', '/api/hinh-anh/file/moi-moi_cl03-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl03-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl03-4.jpg', '/api/hinh-anh/file/moi-moi_cl03-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl03-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl03-5.jpg', '/api/hinh-anh/file/moi-moi_cl03-5.jpg', 0, 1);

-- MOI_CL04: Asics Gel Rocket "White Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CL04', N'Asics Gel Rocket "White Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Asics'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đệm Gel ở gót, đế cao su bám sân trong nhà, trọng lượng nhẹ cho người mới chơi.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CL04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CL04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1690000, 950000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CL04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl04-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl04-1.jpg', '/api/hinh-anh/file/moi-moi_cl04-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl04-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl04-2.jpg', '/api/hinh-anh/file/moi-moi_cl04-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl04-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl04-3.jpg', '/api/hinh-anh/file/moi-moi_cl04-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl04-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl04-4.jpg', '/api/hinh-anh/file/moi-moi_cl04-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cl04-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cl04-5.jpg', '/api/hinh-anh/file/moi-moi_cl04-5.jpg', 0, 1);

-- MOI_CB12: Puma Jago Zig Zag "White Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB12')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB12', N'Puma Jago Zig Zag "White Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Puma'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Đế zig-zag giảm chấn ở gót, thân da tổng hợp trắng phối đỏ, logo Puma nổi bật.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB12');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB12-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 1990000, 1110000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS001', 'MS003') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB12-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb12-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb12-1.jpg', '/api/hinh-anh/file/moi-moi_cb12-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb12-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb12-2.jpg', '/api/hinh-anh/file/moi-moi_cb12-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb12-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb12-3.jpg', '/api/hinh-anh/file/moi-moi_cb12-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb12-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb12-4.jpg', '/api/hinh-anh/file/moi-moi_cb12-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb12-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb12-5.jpg', '/api/hinh-anh/file/moi-moi_cb12-5.jpg', 0, 1);

-- MOI_CB13: Mizuno Wave Idaten 2 "Orange"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB13')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB13', N'Mizuno Wave Idaten 2 "Orange"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Mizuno'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy racing nhẹ của Nhật, đế Wave, cam rực rỡ dễ nhận diện.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB13');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB13-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2290000, 1280000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_CAM') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB13-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb13-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb13-1.jpg', '/api/hinh-anh/file/moi-moi_cb13-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb13-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb13-2.jpg', '/api/hinh-anh/file/moi-moi_cb13-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb13-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb13-3.jpg', '/api/hinh-anh/file/moi-moi_cb13-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb13-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb13-4.jpg', '/api/hinh-anh/file/moi-moi_cb13-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb13-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb13-5.jpg', '/api/hinh-anh/file/moi-moi_cb13-5.jpg', 0, 1);

-- MOI_CB14: Mizuno Wave Creation 5 "Silver Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB14')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB14', N'Mizuno Wave Creation 5 "Silver Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Mizuno'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đế Infinity Wave giảm chấn tối đa, ổn định cho chạy cự ly dài.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB14');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB14-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2890000, 1620000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS003') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB14-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb14-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb14-1.jpg', '/api/hinh-anh/file/moi-moi_cb14-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb14-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb14-2.jpg', '/api/hinh-anh/file/moi-moi_cb14-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb14-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb14-3.jpg', '/api/hinh-anh/file/moi-moi_cb14-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb14-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb14-4.jpg', '/api/hinh-anh/file/moi-moi_cb14-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb14-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb14-5.jpg', '/api/hinh-anh/file/moi-moi_cb14-5.jpg', 0, 1);

-- MOI_CB15: Asics Gel Kayano "Navy Lime"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB15')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB15', N'Asics Gel Kayano "Navy Lime"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Asics'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Hỗ trợ ổn định cho bàn chân lật trong, đệm Gel gót và mũi, navy phối lime.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB15');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB15-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3490000, 1950000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_NAVY', 'MS_VANG_NEON') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB15-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb15-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb15-1.jpg', '/api/hinh-anh/file/moi-moi_cb15-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb15-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb15-2.jpg', '/api/hinh-anh/file/moi-moi_cb15-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb15-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb15-3.jpg', '/api/hinh-anh/file/moi-moi_cb15-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb15-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb15-4.jpg', '/api/hinh-anh/file/moi-moi_cb15-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb15-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb15-5.jpg', '/api/hinh-anh/file/moi-moi_cb15-5.jpg', 0, 1);

-- MOI_CB19: Nike Wildhorse Trail "Grey Red"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB19')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB19', N'Nike Wildhorse Trail "Grey Red"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy địa hình, đế bám đá – bùn, tấm chống đá ở mũi, xám phối dây đỏ.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB19');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB19-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 3290000, 1840000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS003') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB19-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb19-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb19-1.jpg', '/api/hinh-anh/file/moi-moi_cb19-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb19-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb19-2.jpg', '/api/hinh-anh/file/moi-moi_cb19-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb19-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb19-3.jpg', '/api/hinh-anh/file/moi-moi_cb19-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb19-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb19-4.jpg', '/api/hinh-anh/file/moi-moi_cb19-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb19-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb19-5.jpg', '/api/hinh-anh/file/moi-moi_cb19-5.jpg', 0, 1);

-- MOI_CB17: Nike LunarGlide "Wolf Grey"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB17')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_CB17', N'Nike LunarGlide "Wolf Grey"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đệm Lunarlon êm ái, hỗ trợ vòm chân động, xám phối đỏ trẻ trung.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_CB17');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_CB17-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2790000, 1560000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS005', 'MS003') AND kt.ten_kich_thuoc IN ('37', '38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_CB17-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb17-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb17-1.jpg', '/api/hinh-anh/file/moi-moi_cb17-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb17-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb17-2.jpg', '/api/hinh-anh/file/moi-moi_cb17-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb17-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb17-3.jpg', '/api/hinh-anh/file/moi-moi_cb17-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb17-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb17-4.jpg', '/api/hinh-anh/file/moi-moi_cb17-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_cb17-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_cb17-5.jpg', '/api/hinh-anh/file/moi-moi_cb17-5.jpg', 0, 1);

-- MOI_GYM04: Nike Free TR Fit "Navy Teal"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_GYM04', N'Nike Free TR Fit "Navy Teal"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày tập nữ linh hoạt, đế rãnh Free, thân lưới thoáng, navy phối xanh ngọc.', 1, 1, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_GYM04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2290000, 1280000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS_NAVY', 'MS_DEN_XNGOC') AND kt.ten_kich_thuoc IN ('36', '37', '38', '39', '40')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_GYM04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym04-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym04-1.jpg', '/api/hinh-anh/file/moi-moi_gym04-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym04-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym04-2.jpg', '/api/hinh-anh/file/moi-moi_gym04-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym04-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym04-3.jpg', '/api/hinh-anh/file/moi-moi_gym04-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym04-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym04-4.jpg', '/api/hinh-anh/file/moi-moi_gym04-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym04-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym04-5.jpg', '/api/hinh-anh/file/moi-moi_gym04-5.jpg', 0, 1);

-- MOI_GYM05: Altra Solstice XT "Black"
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM05')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MOI_GYM05', N'Altra Solstice XT "Black"',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Altra'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Đế zero-drop phẳng, mũi rộng cho ngón chân xoè tự nhiên khi tập tạ, cross-training.', 1, 0, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MOI_GYM05');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MOI_GYM05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       4 + ABS(CHECKSUM(ms.id * 31 + kt.id * 7 + @sp)) % 22, 2590000, 1450000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ma_mau IN ('MS002') AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MOI_GYM05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym05-1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym05-1.jpg', '/api/hinh-anh/file/moi-moi_gym05-1.jpg', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym05-2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym05-2.jpg', '/api/hinh-anh/file/moi-moi_gym05-2.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym05-3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym05-3.jpg', '/api/hinh-anh/file/moi-moi_gym05-3.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym05-4.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym05-4.jpg', '/api/hinh-anh/file/moi-moi_gym05-4.jpg', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/moi-moi_gym05-5.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai) VALUES (@sp, 'moi-moi_gym05-5.jpg', '/api/hinh-anh/file/moi-moi_gym05-5.jpg', 0, 1);

COMMIT;
SELECT COUNT(*) AS so_san_pham_moi FROM dbo.SAN_PHAM WHERE ma_san_pham LIKE 'MOI[_]%';
/* Xoá lại toàn bộ dữ liệu mẫu này:
DELETE h FROM dbo.HINH_ANH h JOIN dbo.SAN_PHAM s ON s.id = h.san_pham_id WHERE s.ma_san_pham LIKE 'MOI[_]%';
DELETE c FROM dbo.CHI_TIET_SAN_PHAM c JOIN dbo.SAN_PHAM s ON s.id = c.san_pham_id WHERE s.ma_san_pham LIKE 'MOI[_]%';
DELETE FROM dbo.SAN_PHAM WHERE ma_san_pham LIKE 'MOI[_]%';
*/
