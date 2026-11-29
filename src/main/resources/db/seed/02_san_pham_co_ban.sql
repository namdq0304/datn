/* =============================================================================
   02 — 12 SẢN PHẨM CƠ BẢN SP001..SP012 (từ insertProduct.sql mục 7)
   Đã áp sẵn kết quả của migration_the_thao.sql + seed_du_lieu_mau.sql mục 1:
   danh mục theo môn, chất liệu đúng mẫu thật, giới tính unisex.
   Bản cũ không có biến thể (không bán được) → thêm biến thể màu × size 38-44,
   giá nhập = 70% giá bán (giống migration cũ).
   ============================================================================= */
INSERT INTO SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id,
                      mo_ta, trang_thai, gioi_tinh, ngay_tao)
SELECT p.ma, p.ten, dm.id, th.id, xx.id, cl.id, p.mo_ta, 1, 2, SYSDATETIME()
FROM (VALUES
    ('SP001', N'Nike Air Force 1',               'SNEAKER',  'TH001', 'XX002', N'Da thật',        N'Giày sneaker phong cách cổ điển'),
    ('SP002', N'Nike Air Max Excee',             'SNEAKER',  'TH001', 'XX002', N'Da tổng hợp',    N'Giày thể thao đệm êm, thiết kế hiện đại'),
    ('SP003', N'Adidas Ultraboost',              'CHAY_BO',  'TH002', 'XX003', N'Primeknit',      N'Giày chạy bộ đệm êm, hỗ trợ vận động'),
    ('SP004', N'Adidas Superstar',               'SNEAKER',  'TH002', 'XX004', N'Da thật',        N'Giày sneaker mũi vỏ sò đặc trưng'),
    ('SP005', N'Puma Suede Classic',             'SNEAKER',  'TH003', 'XX004', N'Da lộn (Suede)', N'Giày sneaker phong cách cổ điển'),
    ('SP006', N'Converse Chuck Taylor All Star', 'SNEAKER',  'TH004', 'XX003', N'Vải Canvas',     N'Giày vải cổ điển, dễ phối đồ'),
    ('SP007', N'New Balance 574',                'SNEAKER',  'TH005', 'XX004', N'Da lộn (Suede)', N'Giày thể thao phong cách retro'),
    ('SP008', N'Vans Old Skool',                 'SNEAKER',  'TH006', 'XX004', N'Vải Canvas',     N'Giày vải phong cách đường phố'),
    ('SP009', N'Nike Revolution',                'CHAY_BO',  'TH001', 'XX001', N'Vải lưới Mesh',  N'Giày chạy bộ nhẹ, phù hợp tập luyện'),
    ('SP010', N'Adidas Predator',                'BONG_DA',  'TH002', 'XX003', N'Da tổng hợp',    N'Giày bóng đá dành cho sân cỏ'),
    ('SP011', N'Nike Metcon',                    'GYM',      'TH001', 'XX002', N'Vải lưới Mesh',  N'Giày tập luyện sức mạnh và gym'),
    ('SP012', N'Puma Flyer Runner',              'CHAY_BO',  'TH003', 'XX004', N'Vải lưới Mesh',  N'Giày chạy bộ nhẹ nhàng hằng ngày')
) p(ma, ten, dm_ma, th_ma, xx_ma, cl_ten, mo_ta)
JOIN DANH_MUC dm    ON dm.ma_danh_muc = p.dm_ma
JOIN THUONG_HIEU th ON th.ma_thuong_hieu = p.th_ma
JOIN XUAT_XU xx     ON xx.ma_xuat_xu = p.xx_ma
LEFT JOIN CHAT_LIEU cl ON cl.ten_chat_lieu = p.cl_ten
WHERE NOT EXISTS (SELECT 1 FROM SAN_PHAM s WHERE s.ma_san_pham = p.ma);

/* Biến thể: (mã SP, màu, giá bán) × size 38..44 */
INSERT INTO CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT v.ma + '-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, sp.id, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + sp.id)) % 16,
       v.gia, ROUND(v.gia * 0.7, -3), 1
FROM (VALUES
    ('SP001', N'Trắng', 2590000), ('SP001', N'Đen', 2590000),
    ('SP002', N'Đen', 2890000),   ('SP002', N'Xám', 2890000),
    ('SP003', N'Đen', 3990000),   ('SP003', N'Trắng', 3990000),
    ('SP004', N'Trắng đen', 2290000),
    ('SP005', N'Đỏ', 1890000),    ('SP005', N'Xanh navy', 1890000),
    ('SP006', N'Đen', 1450000),   ('SP006', N'Trắng', 1450000),
    ('SP007', N'Xám', 2490000),   ('SP007', N'Be', 2490000),
    ('SP008', N'Trắng đen', 1650000),
    ('SP009', N'Đen', 1790000),   ('SP009', N'Xanh dương', 1790000),
    ('SP010', N'Đỏ', 3190000),    ('SP010', N'Đen', 3190000),
    ('SP011', N'Đen', 3290000),   ('SP011', N'Xám', 3290000),
    ('SP012', N'Đen', 1290000),   ('SP012', N'Hồng', 1290000)
) v(ma, mau, gia)
JOIN SAN_PHAM sp   ON sp.ma_san_pham = v.ma
JOIN MAU_SAC ms    ON ms.ten_mau = v.mau
JOIN KICH_THUOC kt ON kt.ten_kich_thuoc IN (N'38', N'39', N'40', N'41', N'42', N'43', N'44')
WHERE NOT EXISTS (SELECT 1 FROM CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = v.ma + '-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
GO

/* ---------- Gán thuộc tính theo tên (từ migration_the_thao.sql mục 4) ---------- */
DECLARE @BONG_DA INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'BONG_DA');
DECLARE @CAU_LONG INT = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'CAU_LONG');
DECLARE @CHAY_BO INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'CHAY_BO');
DECLARE @GYM INT      = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'GYM');
DECLARE @SNEAKER INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'SNEAKER');
DECLARE @gan TABLE (san_pham_id INT, tt VARCHAR(30), ma VARCHAR(30));

INSERT @gan SELECT id, 'CO_GIAY', CASE
        WHEN ten_san_pham LIKE N'% High%' THEN 'CAO'
        WHEN ten_san_pham LIKE N'% Mid%'  THEN 'TRUNG'
        WHEN ten_san_pham LIKE N'% Low%' OR ten_san_pham LIKE N'%Old Skool%' OR ten_san_pham LIKE N'%Superstar%'
          OR ten_san_pham LIKE N'%Air Force 1%' OR ten_san_pham LIKE N'%Suede%' OR ten_san_pham LIKE N'%574%'
          OR danh_muc_id IN (@CHAY_BO, @GYM, @BONG_DA, @CAU_LONG) THEN 'THAP'
        END
  FROM dbo.SAN_PHAM;

INSERT @gan SELECT id, 'BD_MAT_SAN', CASE
        WHEN ten_san_pham LIKE N'% FG%' THEN 'FG'
        WHEN ten_san_pham LIKE N'% IC%' OR ten_san_pham LIKE N'%Futsal%' THEN 'IC'
        ELSE 'TF' END                                             -- phổ biến nhất ở VN
  FROM dbo.SAN_PHAM WHERE danh_muc_id = @BONG_DA;

INSERT @gan SELECT id, 'CB_MAT_DUONG', CASE WHEN ten_san_pham LIKE N'%Trail%' THEN 'TRAIL' ELSE 'ROAD' END
  FROM dbo.SAN_PHAM WHERE danh_muc_id = @CHAY_BO;

INSERT @gan SELECT id, 'GYM_BAI_TAP', CASE WHEN ten_san_pham LIKE N'%Metcon%' THEN 'CROSSFIT' ELSE 'HIIT' END
  FROM dbo.SAN_PHAM WHERE danh_muc_id = @GYM;

INSERT @gan SELECT id, 'SN_LOAI_DE', CASE
        WHEN ten_san_pham LIKE N'%Converse%' OR ten_san_pham LIKE N'%Chuck%' OR ten_san_pham LIKE N'%Vans%'
          OR ten_san_pham LIKE N'%Old Skool%' THEN 'VULCANIZED' ELSE 'CUPSOLE' END
  FROM dbo.SAN_PHAM WHERE danh_muc_id = @SNEAKER;

INSERT @gan SELECT id, 'SN_PHONG_CACH', CASE
        WHEN ten_san_pham LIKE N'%Jordan%' OR ten_san_pham LIKE N'%Air Force%' OR ten_san_pham LIKE N'%Dunk%' THEN 'BASKETBALL'
        WHEN ten_san_pham LIKE N'%Vans%' OR ten_san_pham LIKE N'%Old Skool%' THEN 'SKATE'
        WHEN ten_san_pham LIKE N'%Superstar%' OR ten_san_pham LIKE N'%Suede%' OR ten_san_pham LIKE N'%574%'
          OR ten_san_pham LIKE N'%Chuck%' THEN 'RETRO'
        END
  FROM dbo.SAN_PHAM WHERE danh_muc_id = @SNEAKER;

INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT DISTINCT a.san_pham_id, t.id, g.id
  FROM @gan a
  JOIN dbo.THUOC_TINH t ON t.ma_thuoc_tinh = a.tt
  JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id AND g.ma_gia_tri = a.ma
 WHERE a.ma IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = a.san_pham_id AND x.thuoc_tinh_id = t.id);

GO
