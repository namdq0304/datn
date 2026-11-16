/* =============================================================================
   DỮ LIỆU MẪU + SỬA TAG — cửa hàng giày thể thao
   Chạy SAU migration_the_thao.sql → migration_gia.sql → migration_sale.sql. Chạy lại nhiều lần vẫn an toàn.

   1. Sửa tag sai của sản phẩm có sẵn: chất liệu, giới tính, giá lỗi, ẩn sản phẩm test
   2. Thêm màu còn thiếu (Trắng đang bị tắt, thêm Cam / Vàng neon)
   3. Thêm sản phẩm mẫu cho môn đang trống / ít hàng (bóng rổ, cầu lông, bóng đá)
      + biến thể size/màu/tồn kho + ảnh + thuộc tính theo môn
   4. Gán ảnh cho sản phẩm có sẵn chưa có ảnh

   Ảnh: Wikimedia Commons (giấy phép tự do CC BY / CC BY-SA / CC0), đã copy sẵn vào
   datn/uploads/images/mau-*.jpg. Nguồn + tác giả + giấy phép: uploads/images/NGUON_ANH_MAU.md
   (CC BY / BY-SA bắt buộc ghi công tác giả khi dùng công khai).

   Chạy:  sqlcmd -S localhost -U sa -P <mk> -d VibeFlowDB -C -f 65001 -i seed_du_lieu_mau.sql
   ============================================================================= */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;   -- sqlcmd mặc định OFF; cần ON khi bảng có filtered index
SET XACT_ABORT ON;

IF OBJECT_ID('dbo.THUOC_TINH') IS NULL
BEGIN
    RAISERROR(N'Chưa chạy migration_the_thao.sql (thiếu bảng THUOC_TINH) — dừng.', 16, 1);
    SET NOEXEC ON;
END
GO

/* Sao lưu trước khi sửa (chỉ lần đầu) */
IF OBJECT_ID('dbo.SAN_PHAM_BAK_SEED') IS NULL SELECT * INTO dbo.SAN_PHAM_BAK_SEED FROM dbo.SAN_PHAM;
IF OBJECT_ID('dbo.CHI_TIET_SAN_PHAM_BAK_SEED') IS NULL SELECT * INTO dbo.CHI_TIET_SAN_PHAM_BAK_SEED FROM dbo.CHI_TIET_SAN_PHAM;
GO

BEGIN TRAN;

DECLARE @MESH INT    = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1);
DECLARE @DA_TH INT   = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1);
DECLARE @DA_THAT INT = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1);
DECLARE @CANVAS INT  = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải Canvas' AND trang_thai = 1);
DECLARE @PRIME INT   = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Primeknit' AND trang_thai = 1);
DECLARE @FLY INT     = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Flyknit' AND trang_thai = 1);
DECLARE @KNIT INT    = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải dệt kim' AND trang_thai = 1);
DECLARE @SUEDE INT   = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu LIKE N'Da lộn%' AND trang_thai = 1);
DECLARE @MICRO INT   = (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da microfiber' AND trang_thai = 1);

/* ---------- 1a. Chất liệu thân giày sai so với mẫu thật ---------- */
-- Chỉ sửa những sản phẩm có tên khớp mẫu đã biết; sản phẩm admin tự tạo khác không đụng tới
UPDATE dbo.SAN_PHAM SET chat_lieu_id = CASE
        WHEN ten_san_pham LIKE N'%Air Force 1%' OR ten_san_pham LIKE N'%Superstar%'
          OR ten_san_pham LIKE N'%Jordan 1%' THEN @DA_THAT
        WHEN ten_san_pham LIKE N'%Suede%' OR ten_san_pham LIKE N'%New Balance 574%' THEN @SUEDE
        WHEN ten_san_pham LIKE N'%Ultraboost%' THEN @PRIME
        WHEN ten_san_pham LIKE N'%Chuck Taylor%' OR ten_san_pham LIKE N'%Old Skool%' THEN @CANVAS
        WHEN ten_san_pham LIKE N'%Free 2025%' THEN @KNIT
        WHEN ten_san_pham LIKE N'%Air Trainer 1%' THEN @DA_TH
        WHEN ten_san_pham LIKE N'%Revolution%' OR ten_san_pham LIKE N'%Metcon%' OR ten_san_pham LIKE N'%Flyer Runner%'
          OR ten_san_pham LIKE N'%Adizero%' OR ten_san_pham LIKE N'%Adistar%' OR ten_san_pham LIKE N'%Duramo%'
          OR ten_san_pham LIKE N'%Runfalcon%' OR ten_san_pham LIKE N'%Pegasus%' OR ten_san_pham LIKE N'%Journey Run%'
          OR ten_san_pham LIKE N'%MC Trainer%' OR ten_san_pham LIKE N'%Alpha Trainer%' THEN @MESH
        ELSE chat_lieu_id END
 WHERE ten_san_pham LIKE N'%Air Force 1%' OR ten_san_pham LIKE N'%Superstar%' OR ten_san_pham LIKE N'%Jordan 1%'
    OR ten_san_pham LIKE N'%Suede%' OR ten_san_pham LIKE N'%New Balance 574%' OR ten_san_pham LIKE N'%Ultraboost%'
    OR ten_san_pham LIKE N'%Chuck Taylor%' OR ten_san_pham LIKE N'%Old Skool%' OR ten_san_pham LIKE N'%Free 2025%'
    OR ten_san_pham LIKE N'%Air Trainer 1%' OR ten_san_pham LIKE N'%Revolution%' OR ten_san_pham LIKE N'%Metcon%'
    OR ten_san_pham LIKE N'%Flyer Runner%' OR ten_san_pham LIKE N'%Adizero%' OR ten_san_pham LIKE N'%Adistar%'
    OR ten_san_pham LIKE N'%Duramo%' OR ten_san_pham LIKE N'%Runfalcon%' OR ten_san_pham LIKE N'%Pegasus%'
    OR ten_san_pham LIKE N'%Journey Run%' OR ten_san_pham LIKE N'%MC Trainer%' OR ten_san_pham LIKE N'%Alpha Trainer%';
-- Giày trẻ em (GS) dùng da tổng hợp
UPDATE dbo.SAN_PHAM SET chat_lieu_id = @DA_TH WHERE ten_san_pham LIKE N'%(GS)%';

/* ---------- 1b. Giới tính: các mẫu unisex kinh điển đang gắn "Nam" ---------- */
UPDATE dbo.SAN_PHAM SET gioi_tinh = 2
 WHERE gioi_tinh = 0
   AND (ten_san_pham LIKE N'%Air Force 1%' OR ten_san_pham LIKE N'%Chuck Taylor%' OR ten_san_pham LIKE N'%Superstar%'
     OR ten_san_pham LIKE N'%Suede%' OR ten_san_pham LIKE N'%574%' OR ten_san_pham LIKE N'%Old Skool%'
     OR ten_san_pham LIKE N'%Ultraboost%' OR ten_san_pham LIKE N'%Air Max%' OR ten_san_pham LIKE N'%Revolution%');

/* ---------- 1c. Giá lỗi: biến thể giá < 1.000đ (vd 3,19đ — nhập thiếu "000.000") ---------- */
UPDATE dbo.CHI_TIET_SAN_PHAM SET gia_ban = gia_ban * 1000000
 WHERE gia_ban IS NOT NULL AND gia_ban > 0 AND gia_ban < 1000;
UPDATE dbo.CHI_TIET_SAN_PHAM SET gia_nhap = gia_nhap * 1000000
 WHERE gia_nhap IS NOT NULL AND gia_nhap > 0 AND gia_nhap < 1000;

/* ---------- 1d. Ẩn sản phẩm test khỏi web khách (không xoá — vẫn thấy trong admin, đơn cũ không ảnh hưởng) ---------- */
UPDATE dbo.SAN_PHAM SET trang_thai = 0
 WHERE trang_thai = 1
   AND (ten_san_pham LIKE N'Test %' OR ten_san_pham IN (N'Nice 1111', N'LFNSfrwq', N'nike kkk', N'MAPM', N'MDVL'));

/* ---------- 2. Màu ---------- */
UPDATE dbo.MAU_SAC SET trang_thai = 1, ma_hex = '#FFFFFF' WHERE ten_mau = N'Trắng' AND ISNULL(trang_thai, 0) = 0;
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Cam')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_CAM', N'Cam', '#F97316', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Vàng neon')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_VANG_NEON', N'Vàng neon', '#D9F99D', 1);

COMMIT;
GO

/* ---------- 3. Sản phẩm mẫu cho môn còn trống / ít hàng ---------- */
BEGIN TRAN;
DECLARE @sp INT;
IF NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'AND1')
    INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai) VALUES ('AND1', N'AND1', N'Mỹ — giày và trang phục bóng rổ đường phố', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Salomon')
    INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai) VALUES ('SALOMON', N'Salomon', N'Pháp — chuyên giày chạy địa hình (trail)', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Diadora')
    INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai) VALUES ('DIADORA', N'Diadora', N'Ý — giày bóng đá cổ điển', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Vàng')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_VANG', N'Vàng', '#EAB308', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Đỏ đô')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_DO_DO', N'Đỏ đô', '#7F1D1D', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Xanh navy')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_NAVY', N'Xanh navy', '#1E3A8A', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Đen cam')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_DEN_CAM', N'Đen cam', '#1F2937', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.MAU_SAC WHERE ten_mau = N'Đen xanh ngọc')
    INSERT dbo.MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai) VALUES ('MS_DEN_XNGOC', N'Đen xanh ngọc', '#0F766E', 1);

-- MAU_CL01: Giày cầu lông Yonex Skill 2
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CL01', N'Giày cầu lông Yonex Skill 2',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Yonex'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày cầu lông Yonex dòng Skill 2: thân lưới thoáng khí, mũi giày gia cố chống mài khi lết sân, đế cao su non-marking bám tốt trên thảm và sàn gỗ. Hai phối màu đen cam và đen xanh ngọc.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CL01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 2190000, 1170000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đen cam', N'Đen xanh ngọc') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CL01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
-- Sale theo sản phẩm: giá bán 2190000 → khách trả 1890000
IF NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM WHERE san_pham_id = @sp)
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    VALUES (@sp, N'Sale khai trương', 2, 300000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, 'seed', SYSDATETIME());
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_skill2_cam.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_skill2_cam.jpg', '/api/hinh-anh/file/mau-cl_skill2_cam.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_skill2_xanh2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_skill2_xanh2.jpg', '/api/hinh-anh/file/mau-cl_skill2_xanh2.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 0 END, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_skill2_xanh.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_skill2_xanh.jpg', '/api/hinh-anh/file/mau-cl_skill2_xanh.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 0 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_MAT_SAN' AND g.ma_gia_tri IN ('THAM', 'GO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_LOI_CHOI' AND g.ma_gia_tri IN ('TOAN_DIEN')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CL02: Giày cầu lông Yonex – Xanh chuối
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CL02', N'Giày cầu lông Yonex – Xanh chuối',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Yonex'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày cầu lông Yonex màu xanh chuối nổi bật, nhẹ và linh hoạt cho lối chơi tấn công, đế non-marking cho sân thảm / sàn gỗ.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CL02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1590000, 990000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Vàng neon') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CL02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_xanhchuoi.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_xanhchuoi.jpg', '/api/hinh-anh/file/mau-cl_xanhchuoi.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_MAT_SAN' AND g.ma_gia_tri IN ('THAM', 'GO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_LOI_CHOI' AND g.ma_gia_tri IN ('TAN_CONG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CL03: Giày cầu lông Yonex – Xám dây vàng
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CL03', N'Giày cầu lông Yonex – Xám dây vàng',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Yonex'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày cầu lông Yonex phối xám đen, dây vàng; thân da tổng hợp kết hợp lưới, ôm chân và ổn định khi di chuyển ngang, phù hợp lối chơi phòng thủ.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CL03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1750000, 1090000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xám') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CL03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_xam.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_xam.jpg', '/api/hinh-anh/file/mau-cl_xam.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_MAT_SAN' AND g.ma_gia_tri IN ('THAM', 'GO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_LOI_CHOI' AND g.ma_gia_tri IN ('PHONG_THU')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CL04: Giày cầu lông Yonex – Vàng ánh kim
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CL04', N'Giày cầu lông Yonex – Vàng ánh kim',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Yonex'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày cầu lông Yonex màu vàng ánh kim, lót xanh ngọc; đế non-marking, đệm gót êm cho các pha bật nhảy đập cầu.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CL04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1990000, 1050000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Vàng') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CL04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
-- Sale theo sản phẩm: giá bán 1990000 → khách trả 1690000
IF NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM WHERE san_pham_id = @sp)
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    VALUES (@sp, N'Sale khai trương', 2, 300000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, 'seed', SYSDATETIME());
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_vang.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_vang.jpg', '/api/hinh-anh/file/mau-cl_vang.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_MAT_SAN' AND g.ma_gia_tri IN ('THAM', 'GO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_LOI_CHOI' AND g.ma_gia_tri IN ('TOAN_DIEN')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CL05: Giày cầu lông Yonex – Đỏ đô
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL05')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CL05', N'Giày cầu lông Yonex – Đỏ đô',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Yonex'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày cầu lông Yonex màu đỏ đô, thân lưới nhẹ thoáng, đế cao su non-marking. Phù hợp người chơi phong trào.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CL05');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CL05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1650000, 1020000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đỏ đô') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CL05-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-cl_doddo.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-cl_doddo.jpg', '/api/hinh-anh/file/mau-cl_doddo.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_MAT_SAN' AND g.ma_gia_tri IN ('THAM', 'GO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CL_LOI_CHOI' AND g.ma_gia_tri IN ('TAN_CONG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BR01: Giày bóng rổ Adidas cổ cao – Trắng
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BR01', N'Giày bóng rổ Adidas cổ cao – Trắng',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải dệt kim' AND trang_thai = 1),
            N'Giày bóng rổ Adidas cổ cao màu trắng, thân dệt ôm cổ chân, đệm cân bằng giữa êm và cảm giác sân. Phù hợp sân trong nhà.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BR01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 3500000, 1850000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Trắng') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('40', '41', '42', '43', '44', '45', '46')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BR01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
-- Sale theo sản phẩm: giá bán 3500000 → khách trả 2990000
IF NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM WHERE san_pham_id = @sp)
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    VALUES (@sp, N'Sale khai trương', 2, 510000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, 'seed', SYSDATETIME());
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_br_2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-wm_br_2.jpg', '/api/hinh-anh/file/mau-wm_br_2.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_SAN' AND g.ma_gia_tri IN ('TRONG_NHA')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_VI_TRI' AND g.ma_gia_tri IN ('FORWARD')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_DEM' AND g.ma_gia_tri IN ('VUA')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('CAO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BR02: Giày bóng rổ Adidas cổ cao – Xanh tím than
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BR02', N'Giày bóng rổ Adidas cổ cao – Xanh tím than',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày bóng rổ Adidas cổ cao phối xanh tím than, thân da tổng hợp bền, đệm mỏng phản hồi nhanh cho hậu vệ cần tốc độ.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BR02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 2690000, 1670000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xanh navy') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('40', '41', '42', '43', '44', '45')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BR02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_br3_1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-wm_br3_1.jpg', '/api/hinh-anh/file/mau-wm_br3_1.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_SAN' AND g.ma_gia_tri IN ('TRONG_NHA', 'NGOAI_TROI')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_VI_TRI' AND g.ma_gia_tri IN ('GUARD')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_DEM' AND g.ma_gia_tri IN ('MONG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('CAO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BR03: Giày bóng rổ AND1 – Đen đỏ
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BR03', N'Giày bóng rổ AND1 – Đen đỏ',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'AND1'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Trung Quốc'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày bóng rổ AND1 màu đen đế đỏ, thân da tổng hợp dễ vệ sinh, đế cao su gai sâu chịu mài cho sân xi măng ngoài trời.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BR03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1890000, 1170000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đen') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('40', '41', '42', '43', '44', '45', '46')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BR03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_br_3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-wm_br_3.jpg', '/api/hinh-anh/file/mau-wm_br_3.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_SAN' AND g.ma_gia_tri IN ('NGOAI_TROI')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_VI_TRI' AND g.ma_gia_tri IN ('FORWARD')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_DEM' AND g.ma_gia_tri IN ('DAY')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('TRUNG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BR04: Giày bóng rổ Nike Air Flight cổ cao – Trắng tím
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR04')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BR04', N'Giày bóng rổ Nike Air Flight cổ cao – Trắng tím',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày bóng rổ Nike dòng Air Flight phong cách thập niên 90, cổ cao có quai cố định, đệm Air dày chống chấn khi tiếp đất.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BR04');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BR04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 3290000, 2040000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Trắng') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('40', '41', '42', '43', '44', '45')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BR04-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_oaf1_1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_oaf1_1.jpg', '/api/hinh-anh/file/mau-ov_oaf1_1.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_SAN' AND g.ma_gia_tri IN ('TRONG_NHA')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_VI_TRI' AND g.ma_gia_tri IN ('CENTER')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BR_DEM' AND g.ma_gia_tri IN ('DAY')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('CAO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BD01: Giày đá bóng Adidas X sân cỏ tự nhiên – Xanh dương
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BD01', N'Giày đá bóng Adidas X sân cỏ tự nhiên – Xanh dương',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày đá bóng Adidas dòng X: nhẹ, ôm chân cho cầu thủ tốc độ; đinh FG cho sân cỏ tự nhiên khô.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BD01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 2890000, 1540000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xanh dương') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43', '44', '45')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BD01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
-- Sale theo sản phẩm: giá bán 2890000 → khách trả 2490000
IF NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM WHERE san_pham_id = @sp)
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    VALUES (@sp, N'Sale khai trương', 2, 400000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, 'seed', SYSDATETIME());
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_okid_2.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_okid_2.jpg', '/api/hinh-anh/file/mau-ov_okid_2.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_MAT_SAN' AND g.ma_gia_tri IN ('FG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_DONG_GIAY' AND g.ma_gia_tri IN ('TOC_DO')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BD02: Giày futsal Adidas – Đen viền xanh
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BD02', N'Giày futsal Adidas – Đen viền xanh',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Adidas'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da tổng hợp' AND trang_thai = 1),
            N'Giày futsal Adidas màu đen, 3 sọc trắng, đế bằng cao su (IC) bám tốt trên sân gỗ / sân xi măng trong nhà.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BD02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1790000, 1110000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đen') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BD02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_obd2_0.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_obd2_0.jpg', '/api/hinh-anh/file/mau-ov_obd2_0.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_MAT_SAN' AND g.ma_gia_tri IN ('IC')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_DONG_GIAY' AND g.ma_gia_tri IN ('KIEM_SOAT')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_BD03: Giày đá bóng Diadora – Đen đỏ
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD03')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_BD03', N'Giày đá bóng Diadora – Đen đỏ',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Diadora'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Indonesia'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da thật' AND trang_thai = 1),
            N'Giày đá bóng Diadora phong cách cổ điển, thân da mềm êm chân, đinh FG cho sân cỏ tự nhiên.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_BD03');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_BD03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 2290000, 1420000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đen') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_BD03-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_bd_3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-wm_bd_3.jpg', '/api/hinh-anh/file/mau-wm_bd_3.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_MAT_SAN' AND g.ma_gia_tri IN ('FG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'BD_DONG_GIAY' AND g.ma_gia_tri IN ('CO_DIEN')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CB01: Giày chạy trail Nike – Xám cam
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CB01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CB01', N'Giày chạy trail Nike – Xám cam',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy trail Nike thân lưới đục lỗ thoáng khí, dây cam nổi bật, đế gai bám đường đất – vẫn êm khi chạy đường nhựa.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CB01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CB01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 3190000, 1980000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xám') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44', '45')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CB01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_orun2_1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_orun2_1.jpg', '/api/hinh-anh/file/mau-ov_orun2_1.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_MAT_DUONG' AND g.ma_gia_tri IN ('TRAIL', 'ROAD')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_DEM' AND g.ma_gia_tri IN ('VUA')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_BAN_CHAN' AND g.ma_gia_tri IN ('TRUNG_TINH')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_MUC_DICH' AND g.ma_gia_tri IN ('HANG_NGAY', 'DUONG_DAI')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_CARBON' AND g.ma_gia_tri IN ('KHONG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_CB02: Giày chạy trail Salomon – Xanh navy
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CB02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_CB02', N'Giày chạy trail Salomon – Xanh navy',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Salomon'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải lưới Mesh' AND trang_thai = 1),
            N'Giày chạy trail Salomon: gai đế sâu chống trượt trên bùn đất, mũi giày bọc bảo vệ, dây thắt nhanh. Dành cho chạy địa hình đường dài.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_CB02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_CB02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 3990000, 2230000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xanh navy') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('39', '40', '41', '42', '43', '44', '45')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_CB02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);
-- Sale theo sản phẩm: giá bán 3990000 → khách trả 3590000
IF NOT EXISTS (SELECT 1 FROM dbo.SALE_SAN_PHAM WHERE san_pham_id = @sp)
    INSERT dbo.SALE_SAN_PHAM (san_pham_id, ten_chuong_trinh, loai_giam, gia_tri_giam, ngay_bat_dau, ngay_ket_thuc, trang_thai, nguoi_tao, ngay_tao)
    VALUES (@sp, N'Sale khai trương', 2, 400000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 1, 'seed', SYSDATETIME());
IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_orun2_0.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_orun2_0.jpg', '/api/hinh-anh/file/mau-ov_orun2_0.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_MAT_DUONG' AND g.ma_gia_tri IN ('TRAIL')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_DEM' AND g.ma_gia_tri IN ('VUA')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_BAN_CHAN' AND g.ma_gia_tri IN ('TRUNG_TINH')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_MUC_DICH' AND g.ma_gia_tri IN ('DUONG_DAI')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CB_CARBON' AND g.ma_gia_tri IN ('KHONG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_SN01: Nike Blazer Mid Vintage – Xanh navy da lộn
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_SN01')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_SN01', N'Nike Blazer Mid Vintage – Xanh navy da lộn',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Nike'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da lộn (Suede)' AND trang_thai = 1),
            N'Nike Blazer Mid Vintage thân da lộn xanh navy, swoosh trắng, đế lưu hoá viền ngà cổ điển – dễ phối đồ hằng ngày.', 1, 2, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_SN01');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_SN01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 2390000, 1480000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Xanh navy') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('38', '39', '40', '41', '42', '43', '44')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_SN01-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_br2_3.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-wm_br2_3.jpg', '/api/hinh-anh/file/mau-wm_br2_3.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'SN_PHONG_CACH' AND g.ma_gia_tri IN ('BASKETBALL')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'SN_LOAI_DE' AND g.ma_gia_tri IN ('VULCANIZED')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('TRUNG')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

-- MAU_SN02: Vans Old Skool trẻ em – Hoạ tiết
IF NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_SN02')
    INSERT dbo.SAN_PHAM (ma_san_pham, ten_san_pham, danh_muc_id, thuong_hieu_id, xuat_xu_id, chat_lieu_id, mo_ta, trang_thai, gioi_tinh, ngay_tao)
    VALUES ('MAU_SN02', N'Vans Old Skool trẻ em – Hoạ tiết',
            (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER'),
            (SELECT TOP 1 id FROM dbo.THUONG_HIEU WHERE ten_thuong_hieu = N'Vans'),
            (SELECT TOP 1 id FROM dbo.XUAT_XU WHERE ten_xuat_xu = N'Việt Nam'),
            (SELECT TOP 1 id FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Vải Canvas' AND trang_thai = 1),
            N'Vans Old Skool cho bé: thân canvas in hoạ tiết nhiều màu, sọc jazz trắng, đế waffle bám tốt và bền.', 1, 3, GETDATE());
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'MAU_SN02');
INSERT dbo.CHI_TIET_SAN_PHAM (ma_chi_tiet, san_pham_id, mau_sac_id, kich_thuoc_id, so_luong, gia_ban, gia_nhap, trang_thai)
SELECT 'MAU_SN02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc, @sp, ms.id, kt.id,
       5 + ABS(CHECKSUM(ms.id * 31 + kt.id + @sp)) % 16, 1290000, 800000, 1
  FROM dbo.MAU_SAC ms CROSS JOIN dbo.KICH_THUOC kt
 WHERE ms.ten_mau IN (N'Đen') AND ms.trang_thai = 1
   AND kt.ten_kich_thuoc IN ('35', '36', '37', '38')
   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_SAN_PHAM c WHERE c.ma_chi_tiet = 'MAU_SN02-' + ms.ma_mau + '-' + kt.ten_kich_thuoc);

IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_okid_1.jpg')
    INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
    VALUES (@sp, 'mau-ov_okid_1.jpg', '/api/hinh-anh/file/mau-ov_okid_1.jpg',
            CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'SN_PHONG_CACH' AND g.ma_gia_tri IN ('SKATE')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'SN_LOAI_DE' AND g.ma_gia_tri IN ('VULCANIZED')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);
INSERT dbo.SAN_PHAM_THUOC_TINH (san_pham_id, thuoc_tinh_id, gia_tri_id)
SELECT @sp, t.id, g.id FROM dbo.THUOC_TINH t JOIN dbo.GIA_TRI_THUOC_TINH g ON g.thuoc_tinh_id = t.id
 WHERE t.ma_thuoc_tinh = 'CO_GIAY' AND g.ma_gia_tri IN ('THAP')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM_THUOC_TINH x WHERE x.san_pham_id = @sp AND x.thuoc_tinh_id = t.id);

COMMIT;
GO

/* ---------- 4. Ảnh cho sản phẩm có sẵn đang chưa có ảnh (khớp theo mã sản phẩm) ---------- */
BEGIN TRAN;
DECLARE @sp INT;

-- SP001: Nike Air Force 1
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'SP001');
IF @sp IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_oaf1_0.jpg')
        INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
        VALUES (@sp, 'mau-ov_oaf1_0.jpg', '/api/hinh-anh/file/mau-ov_oaf1_0.jpg',
                CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
END

-- SP004: Adidas Superstar
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'SP004');
IF @sp IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_osup_0.jpg')
        INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
        VALUES (@sp, 'mau-ov_osup_0.jpg', '/api/hinh-anh/file/mau-ov_osup_0.jpg',
                CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_br3_2.jpg')
        INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
        VALUES (@sp, 'mau-wm_br3_2.jpg', '/api/hinh-anh/file/mau-wm_br3_2.jpg',
                CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 0 END, 1);
END

-- SP008: Vans Old Skool
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'SP008');
IF @sp IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-ov_ovans_0.jpg')
        INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
        VALUES (@sp, 'mau-ov_ovans_0.jpg', '/api/hinh-anh/file/mau-ov_ovans_0.jpg',
                CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
END

-- SP010: Adidas Predator
SET @sp = (SELECT id FROM dbo.SAN_PHAM WHERE ma_san_pham = 'SP010');
IF @sp IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND url_anh = '/api/hinh-anh/file/mau-wm_bd_0.jpg')
        INSERT dbo.HINH_ANH (san_pham_id, ten_anh, url_anh, anh_chinh, trang_thai)
        VALUES (@sp, 'mau-wm_bd_0.jpg', '/api/hinh-anh/file/mau-wm_bd_0.jpg',
                CASE WHEN EXISTS (SELECT 1 FROM dbo.HINH_ANH WHERE san_pham_id = @sp AND anh_chinh = 1 AND trang_thai = 1) THEN 0 ELSE 1 END, 1);
END

COMMIT;
GO

/* ---------- Kết quả ---------- */
SELECT dm.thu_tu, dm.ten_danh_muc,
       (SELECT COUNT(*) FROM dbo.SAN_PHAM sp WHERE sp.danh_muc_id = dm.id AND sp.trang_thai = 1) AS dang_ban,
       (SELECT COUNT(*) FROM dbo.SAN_PHAM sp WHERE sp.danh_muc_id = dm.id AND sp.trang_thai = 1
           AND NOT EXISTS (SELECT 1 FROM dbo.HINH_ANH h WHERE h.san_pham_id = sp.id AND h.trang_thai = 1)) AS chua_co_anh
  FROM dbo.DANH_MUC dm WHERE dm.trang_thai = 1 ORDER BY dm.thu_tu;
