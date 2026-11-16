/* =============================================================================
   MIGRATION: Chuẩn hoá DB cho cửa hàng GIÀY THỂ THAO
   - 6 danh mục theo môn: Bóng đá, Bóng rổ, Cầu lông, Chạy bộ, Gym, Sneaker (+ thứ tự hiển thị)
   - Thuộc tính RIÊNG THEO MÔN, admin tự thêm được (không phải sửa cấu trúc DB):
        THUOC_TINH          thuộc tính (gắn danh mục; NULL = dùng chung mọi môn)
        GIA_TRI_THUOC_TINH  giá trị chọn được của thuộc tính
        SAN_PHAM_THUOC_TINH giá trị thuộc tính của từng sản phẩm
     Vd: Bóng đá → Loại đinh / mặt sân (TF, FG, IC...); Chạy bộ → Mặt đường, Độ đệm, Drop (mm)...
   - SAN_PHAM.gioi_tinh: 0 nam, 1 nữ, 2 unisex, 3 trẻ em
   - Dọn dữ liệu: chất liệu trùng mã, danh mục chung chung / rác, thêm size 35-47, thương hiệu thể thao

   Chạy lại nhiều lần vẫn an toàn (idempotent). Không xoá dòng dữ liệu nghiệp vụ nào — chỉ ngừng dùng (trang_thai = 0).
   Lần chạy đầu sao lưu DANH_MUC, SAN_PHAM, CHAT_LIEU sang bảng *_BAK_THE_THAO.
   Nếu DB đã chạy bản nháp trước (bảng LOAI_DE, cột SAN_PHAM.loai_de_id / co_giay) → script tự bỏ chúng (mục 8).

   Chạy:  sqlcmd -S localhost -U sa -P <mk> -d VibeFlowDB -C -f 65001 -i migration_the_thao.sql
   ============================================================================= */
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;   -- sqlcmd mặc định OFF; cần ON khi bảng có filtered index
SET XACT_ABORT ON;

/* ---------- 0. Sao lưu (chỉ lần đầu) ---------- */
IF OBJECT_ID('dbo.DANH_MUC_BAK_THE_THAO') IS NULL SELECT * INTO dbo.DANH_MUC_BAK_THE_THAO FROM dbo.DANH_MUC;
IF OBJECT_ID('dbo.SAN_PHAM_BAK_THE_THAO') IS NULL SELECT * INTO dbo.SAN_PHAM_BAK_THE_THAO FROM dbo.SAN_PHAM;
IF OBJECT_ID('dbo.CHAT_LIEU_BAK_THE_THAO') IS NULL SELECT * INTO dbo.CHAT_LIEU_BAK_THE_THAO FROM dbo.CHAT_LIEU;
GO

/* ---------- 1. Cấu trúc ---------- */
IF COL_LENGTH('dbo.DANH_MUC', 'thu_tu') IS NULL ALTER TABLE dbo.DANH_MUC ADD thu_tu INT NULL;

IF OBJECT_ID('dbo.THUOC_TINH') IS NULL
CREATE TABLE dbo.THUOC_TINH (
    id             BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_thuoc_tinh  VARCHAR(30)   NOT NULL CONSTRAINT UQ_THUOC_TINH_MA UNIQUE,
    ten_thuoc_tinh NVARCHAR(100) NOT NULL,
    danh_muc_id    INT           NULL,             -- môn áp dụng; NULL = dùng chung
    kieu           VARCHAR(20)   NOT NULL,         -- CHON_1 | CHON_NHIEU | SO
    don_vi         NVARCHAR(20)  NULL,             -- cho kiểu SO: mm, g
    dung_de_loc    BIT           NULL,             -- hiện trong bộ lọc web khách
    bat_buoc       BIT           NULL,
    thu_tu         INT           NULL,
    trang_thai     BIT           NULL,
    CONSTRAINT CK_THUOC_TINH_KIEU CHECK (kieu IN ('CHON_1', 'CHON_NHIEU', 'SO'))
);

IF OBJECT_ID('dbo.GIA_TRI_THUOC_TINH') IS NULL
CREATE TABLE dbo.GIA_TRI_THUOC_TINH (
    id            BIGINT IDENTITY(1,1) PRIMARY KEY,
    thuoc_tinh_id BIGINT        NOT NULL CONSTRAINT FK_GTTT_THUOC_TINH REFERENCES dbo.THUOC_TINH(id),
    ma_gia_tri    VARCHAR(30)   NULL,
    gia_tri       NVARCHAR(100) NOT NULL,
    mo_ta         NVARCHAR(255) NULL,
    thu_tu        INT           NULL,
    trang_thai    BIT           NULL,
    CONSTRAINT UQ_GTTT UNIQUE (thuoc_tinh_id, gia_tri)
);

IF OBJECT_ID('dbo.SAN_PHAM_THUOC_TINH') IS NULL
CREATE TABLE dbo.SAN_PHAM_THUOC_TINH (
    id            BIGINT IDENTITY(1,1) PRIMARY KEY,
    san_pham_id   INT           NOT NULL,
    thuoc_tinh_id BIGINT        NOT NULL CONSTRAINT FK_SPTT_THUOC_TINH REFERENCES dbo.THUOC_TINH(id),
    gia_tri_id    BIGINT        NULL     CONSTRAINT FK_SPTT_GIA_TRI REFERENCES dbo.GIA_TRI_THUOC_TINH(id),
    gia_tri_so    DECIMAL(10,2) NULL,
    CONSTRAINT CK_SPTT_CO_GIA_TRI CHECK (gia_tri_id IS NOT NULL OR gia_tri_so IS NOT NULL)
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SPTT_SAN_PHAM')
    CREATE INDEX IX_SPTT_SAN_PHAM ON dbo.SAN_PHAM_THUOC_TINH (san_pham_id);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_SPTT_GIA_TRI')
    CREATE INDEX IX_SPTT_GIA_TRI ON dbo.SAN_PHAM_THUOC_TINH (gia_tri_id) INCLUDE (san_pham_id, thuoc_tinh_id);
GO

/* ---------- 2. Danh mục: 6 môn chính ---------- */
BEGIN TRAN;

UPDATE dbo.DANH_MUC SET ma_danh_muc = 'BONG_DA',  ten_danh_muc = N'Giày bóng đá',
       mo_ta = N'Giày đá bóng sân cỏ nhân tạo (TF), cỏ tự nhiên (FG/AG/SG) và futsal (IC)', thu_tu = 1, trang_thai = 1
 WHERE ma_danh_muc IN ('DM003', 'BONG_DA');
UPDATE dbo.DANH_MUC SET ma_danh_muc = 'CHAY_BO',  ten_danh_muc = N'Giày chạy bộ',
       mo_ta = N'Giày chạy đường nhựa, máy chạy và chạy địa hình (trail)', thu_tu = 4, trang_thai = 1
 WHERE ma_danh_muc IN ('DM002', 'CHAY_BO');
UPDATE dbo.DANH_MUC SET ma_danh_muc = 'SNEAKER',  ten_danh_muc = N'Giày sneaker',
       mo_ta = N'Sneaker thời trang, đi hằng ngày (lifestyle)', thu_tu = 6, trang_thai = 1
 WHERE ma_danh_muc IN ('DM004', 'SNEAKER');
UPDATE dbo.DANH_MUC SET ma_danh_muc = 'GYM',      ten_danh_muc = N'Giày tập gym',
       mo_ta = N'Giày training: đế phẳng, vững khi nâng tạ, tập HIIT, cardio', thu_tu = 5, trang_thai = 1
 WHERE ma_danh_muc IN ('DM005', 'GYM');
IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO')
    INSERT dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu, trang_thai)
    VALUES ('BONG_RO', N'Giày bóng rổ', N'Cổ cao/trung ôm cổ chân, đệm chống chấn khi bật nhảy', 2, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG')
    INSERT dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu, trang_thai)
    VALUES ('CAU_LONG', N'Giày cầu lông', N'Đế cao su non-marking bám sân, hỗ trợ di chuyển ngang', 3, 1);

DECLARE @BONG_DA INT  = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_DA');
DECLARE @BONG_RO INT  = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'BONG_RO');
DECLARE @CAU_LONG INT = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CAU_LONG');
DECLARE @CHAY_BO INT  = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'CHAY_BO');
DECLARE @GYM INT      = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'GYM');
DECLARE @SNEAKER INT  = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'SNEAKER');
DECLARE @CU_CHUNG INT = (SELECT TOP 1 id FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM001');  -- "Giày thể thao" chung chung

-- Sản phẩm thuộc danh mục chung chung / đã ngừng → xếp lại theo tên
UPDATE sp SET danh_muc_id = CASE
        WHEN sp.ten_san_pham LIKE N'%Predator%' OR sp.ten_san_pham LIKE N'%Mercurial%' OR sp.ten_san_pham LIKE N'%Phantom%'
          OR sp.ten_san_pham LIKE N'%Copa%' OR sp.ten_san_pham LIKE N'%Futsal%' OR sp.ten_san_pham LIKE N'% TF%'
          OR sp.ten_san_pham LIKE N'% FG%' OR sp.ten_san_pham LIKE N'%Kamito%' THEN @BONG_DA
        WHEN sp.ten_san_pham LIKE N'%Adizero%' OR sp.ten_san_pham LIKE N'%Runfalcon%' OR sp.ten_san_pham LIKE N'%Pegasus%'
          OR sp.ten_san_pham LIKE N'%Duramo%' OR sp.ten_san_pham LIKE N'%Run %' OR sp.ten_san_pham LIKE N'%Runner%' THEN @CHAY_BO
        WHEN sp.ten_san_pham LIKE N'%Metcon%' OR sp.ten_san_pham LIKE N'%Trainer%' THEN @GYM
        ELSE @SNEAKER END
  FROM dbo.SAN_PHAM sp
 WHERE sp.danh_muc_id IS NULL
    OR sp.danh_muc_id = @CU_CHUNG
    OR sp.danh_muc_id IN (SELECT id FROM dbo.DANH_MUC WHERE trang_thai = 0);

UPDATE dbo.DANH_MUC SET trang_thai = 0
 WHERE ma_danh_muc NOT IN ('BONG_DA', 'BONG_RO', 'CAU_LONG', 'CHAY_BO', 'GYM', 'SNEAKER')
   AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.danh_muc_id = DANH_MUC.id);

/* ---------- 3. Thuộc tính theo môn ---------- */
DECLARE @tt TABLE (ma VARCHAR(30), ten NVARCHAR(100), dm INT, kieu VARCHAR(20), don_vi NVARCHAR(20), loc BIT, bat_buoc BIT, thu_tu INT);
INSERT @tt VALUES
 -- Dùng chung mọi môn
 ('CO_GIAY',       N'Cổ giày',                    NULL,      'CHON_1',     NULL, 1, 0, 90),
 ('FORM_CHAN',     N'Form chân',                  NULL,      'CHON_1',     NULL, 1, 0, 91),
 ('TRONG_LUONG',   N'Trọng lượng (1 chiếc)',      NULL,      'SO',         N'g', 0, 0, 92),
 -- Bóng đá
 ('BD_MAT_SAN',    N'Loại đinh / mặt sân',        @BONG_DA,  'CHON_1',     NULL, 1, 1, 1),
 ('BD_DONG_GIAY',  N'Dòng giày',                  @BONG_DA,  'CHON_1',     NULL, 1, 0, 2),
 -- Bóng rổ
 ('BR_SAN',        N'Sân thi đấu',                @BONG_RO,  'CHON_NHIEU', NULL, 1, 1, 1),
 ('BR_VI_TRI',     N'Vị trí / lối chơi',          @BONG_RO,  'CHON_1',     NULL, 1, 0, 2),
 ('BR_DEM',        N'Độ đệm',                     @BONG_RO,  'CHON_1',     NULL, 1, 0, 3),
 -- Cầu lông
 ('CL_MAT_SAN',    N'Mặt sân',                    @CAU_LONG, 'CHON_NHIEU', NULL, 1, 1, 1),
 ('CL_LOI_CHOI',   N'Lối chơi',                   @CAU_LONG, 'CHON_1',     NULL, 1, 0, 2),
 -- Chạy bộ
 ('CB_MAT_DUONG',  N'Mặt đường',                  @CHAY_BO,  'CHON_NHIEU', NULL, 1, 1, 1),
 ('CB_DEM',        N'Độ đệm',                     @CHAY_BO,  'CHON_1',     NULL, 1, 0, 2),
 ('CB_BAN_CHAN',   N'Loại bàn chân',              @CHAY_BO,  'CHON_1',     NULL, 1, 0, 3),
 ('CB_MUC_DICH',   N'Mục đích chạy',              @CHAY_BO,  'CHON_NHIEU', NULL, 1, 0, 4),
 ('CB_CARBON',     N'Tấm carbon',                 @CHAY_BO,  'CHON_1',     NULL, 1, 0, 5),
 ('CB_DROP',       N'Độ chênh gót – mũi (drop)',  @CHAY_BO,  'SO',         N'mm', 0, 0, 6),
 -- Gym
 ('GYM_BAI_TAP',   N'Bài tập phù hợp',            @GYM,      'CHON_NHIEU', NULL, 1, 0, 1),
 ('GYM_DO_VUNG',   N'Độ vững đế',                 @GYM,      'CHON_1',     NULL, 1, 0, 2),
 ('GYM_DROP',      N'Độ chênh gót – mũi (drop)',  @GYM,      'SO',         N'mm', 0, 0, 3),
 -- Sneaker
 ('SN_PHONG_CACH', N'Phong cách',                 @SNEAKER,  'CHON_1',     NULL, 1, 0, 1),
 ('SN_LOAI_DE',    N'Loại đế',                    @SNEAKER,  'CHON_1',     NULL, 1, 0, 2);

INSERT dbo.THUOC_TINH (ma_thuoc_tinh, ten_thuoc_tinh, danh_muc_id, kieu, don_vi, dung_de_loc, bat_buoc, thu_tu, trang_thai)
SELECT t.ma, t.ten, t.dm, t.kieu, t.don_vi, t.loc, t.bat_buoc, t.thu_tu, 1 FROM @tt t
 WHERE NOT EXISTS (SELECT 1 FROM dbo.THUOC_TINH x WHERE x.ma_thuoc_tinh = t.ma);

DECLARE @gt TABLE (tt VARCHAR(30), ma VARCHAR(30), gia_tri NVARCHAR(100), mo_ta NVARCHAR(255), thu_tu INT);
INSERT @gt VALUES
 ('CO_GIAY', 'THAP',  N'Cổ thấp', N'Linh hoạt cổ chân, nhẹ', 1),
 ('CO_GIAY', 'TRUNG', N'Cổ trung (mid)', N'Cân bằng giữa linh hoạt và hỗ trợ', 2),
 ('CO_GIAY', 'CAO',   N'Cổ cao', N'Ôm và bảo vệ cổ chân tốt nhất', 3),
 ('FORM_CHAN', 'THON',       N'Thon (chân hẹp)', NULL, 1),
 ('FORM_CHAN', 'TIEU_CHUAN', N'Tiêu chuẩn', NULL, 2),
 ('FORM_CHAN', 'BE',         N'Bè (chân rộng)', N'Phù hợp bàn chân bè của nhiều người Việt', 3),

 ('BD_MAT_SAN', 'TF', N'TF – Sân cỏ nhân tạo', N'Đinh dăm cao su, phổ biến nhất cho sân 5-7 người', 1),
 ('BD_MAT_SAN', 'FG', N'FG – Sân cỏ tự nhiên', N'Đinh cao su/nhựa đúc liền, sân cỏ tự nhiên khô', 2),
 ('BD_MAT_SAN', 'AG', N'AG – Cỏ nhân tạo sợi dài', N'Đinh ngắn và dày hơn FG, sân cỏ nhân tạo 11 người', 3),
 ('BD_MAT_SAN', 'MG', N'MG – Đa mặt sân', N'Dùng được cả cỏ tự nhiên và cỏ nhân tạo', 4),
 ('BD_MAT_SAN', 'SG', N'SG – Cỏ tự nhiên mềm/ướt', N'Đinh kim loại vặn, sân trơn ướt', 5),
 ('BD_MAT_SAN', 'IC', N'IC – Futsal / sân trong nhà', N'Đế bằng cao su, sân gỗ hoặc xi măng trong nhà', 6),
 ('BD_DONG_GIAY', 'TOC_DO',     N'Tốc độ', N'Nhẹ, ôm chân, cho tiền đạo / chạy cánh', 1),
 ('BD_DONG_GIAY', 'KIEM_SOAT',  N'Kiểm soát bóng', N'Bề mặt có vân bám bóng, cho tiền vệ', 2),
 ('BD_DONG_GIAY', 'CO_DIEN',    N'Cổ điển / êm', N'Da mềm, form rộng, đi lâu không đau', 3),

 ('BR_SAN', 'TRONG_NHA',  N'Sân trong nhà (gỗ/thảm)', N'Đế cao su mềm, bám tốt trên sàn gỗ', 1),
 ('BR_SAN', 'NGOAI_TROI', N'Sân ngoài trời (xi măng)', N'Đế cao su cứng, gai sâu, chịu mài mòn', 2),
 ('BR_VI_TRI', 'GUARD',   N'Hậu vệ – nhẹ, tốc độ', NULL, 1),
 ('BR_VI_TRI', 'FORWARD', N'Tiền phong – cân bằng', NULL, 2),
 ('BR_VI_TRI', 'CENTER',  N'Trung phong – chắc, đệm dày', NULL, 3),
 ('BR_DEM', 'MONG', N'Mỏng – cảm giác sân', NULL, 1),
 ('BR_DEM', 'VUA',  N'Vừa', NULL, 2),
 ('BR_DEM', 'DAY',  N'Dày – êm, chống chấn', NULL, 3),

 ('CL_MAT_SAN', 'THAM',    N'Thảm PVC', NULL, 1),
 ('CL_MAT_SAN', 'GO',      N'Sàn gỗ', NULL, 2),
 ('CL_MAT_SAN', 'XI_MANG', N'Sân xi măng', N'Cần đế cao su bền hơn', 3),
 ('CL_LOI_CHOI', 'TAN_CONG',  N'Tấn công – nhẹ, linh hoạt', NULL, 1),
 ('CL_LOI_CHOI', 'PHONG_THU', N'Phòng thủ – ổn định, ôm chân', NULL, 2),
 ('CL_LOI_CHOI', 'TOAN_DIEN', N'Toàn diện', NULL, 3),

 ('CB_MAT_DUONG', 'ROAD',      N'Đường nhựa', NULL, 1),
 ('CB_MAT_DUONG', 'TREADMILL', N'Máy chạy bộ', NULL, 2),
 ('CB_MAT_DUONG', 'TRAIL',     N'Địa hình (trail)', N'Gai sâu, chống trượt cho đường đất, đá, đồi núi', 3),
 ('CB_DEM', 'MONG', N'Mỏng – phản hồi nhanh', NULL, 1),
 ('CB_DEM', 'VUA',  N'Vừa – cân bằng', NULL, 2),
 ('CB_DEM', 'DAY',  N'Dày – êm tối đa', NULL, 3),
 ('CB_BAN_CHAN', 'TRUNG_TINH', N'Trung tính', N'Bàn chân bình thường', 1),
 ('CB_BAN_CHAN', 'HO_TRO',     N'Hỗ trợ / ổn định', N'Bàn chân bẹt, hay lật vào trong khi chạy', 2),
 ('CB_MUC_DICH', 'HANG_NGAY', N'Tập luyện hằng ngày', NULL, 1),
 ('CB_MUC_DICH', 'TOC_DO',    N'Chạy tốc độ / interval', NULL, 2),
 ('CB_MUC_DICH', 'DUONG_DAI', N'Chạy đường dài', NULL, 3),
 ('CB_MUC_DICH', 'THI_DAU',   N'Thi đấu (race)', NULL, 4),
 ('CB_CARBON', 'CO',    N'Có', N'Tấm carbon tăng lực đẩy, dành cho thi đấu', 1),
 ('CB_CARBON', 'KHONG', N'Không', NULL, 2),

 ('GYM_BAI_TAP', 'NANG_TA',  N'Nâng tạ (squat, deadlift)', NULL, 1),
 ('GYM_BAI_TAP', 'HIIT',     N'HIIT / Cardio', NULL, 2),
 ('GYM_BAI_TAP', 'CROSSFIT', N'CrossFit / đa năng', NULL, 3),
 ('GYM_DO_VUNG', 'PHANG',    N'Đế phẳng, cứng – vững nhất', NULL, 1),
 ('GYM_DO_VUNG', 'CAN_BANG', N'Cân bằng', NULL, 2),
 ('GYM_DO_VUNG', 'EM',       N'Đế êm – linh hoạt', NULL, 3),

 ('SN_PHONG_CACH', 'RETRO',      N'Retro / cổ điển', NULL, 1),
 ('SN_PHONG_CACH', 'BASKETBALL', N'Bóng rổ cổ điển (Jordan, AF1, Dunk)', NULL, 2),
 ('SN_PHONG_CACH', 'CHUNKY',     N'Chunky / đế dày', NULL, 3),
 ('SN_PHONG_CACH', 'TOI_GIAN',   N'Tối giản', NULL, 4),
 ('SN_PHONG_CACH', 'SKATE',      N'Skate', NULL, 5),
 ('SN_LOAI_DE', 'CUPSOLE',    N'Đế cupsole', N'Đế liền khối dày, êm (AF1, Jordan 1, Superstar)', 1),
 ('SN_LOAI_DE', 'VULCANIZED', N'Đế vulcanized', N'Đế lưu hoá mỏng, dẻo (Converse, Vans)', 2);

INSERT dbo.GIA_TRI_THUOC_TINH (thuoc_tinh_id, ma_gia_tri, gia_tri, mo_ta, thu_tu, trang_thai)
SELECT t.id, g.ma, g.gia_tri, g.mo_ta, g.thu_tu, 1
  FROM @gt g JOIN dbo.THUOC_TINH t ON t.ma_thuoc_tinh = g.tt
 WHERE NOT EXISTS (SELECT 1 FROM dbo.GIA_TRI_THUOC_TINH x WHERE x.thuoc_tinh_id = t.id AND x.ma_gia_tri = g.ma);

/* ---------- 4. Gán thuộc tính cho sản phẩm có sẵn (đoán theo tên — admin nên kiểm tra lại) ----------
   Chỉ gán khi sản phẩm CHƯA có giá trị cho thuộc tính đó (chạy lại không ghi đè dữ liệu admin đã sửa). */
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

/* ---------- 5. Giới tính: 0 nam, 1 nữ, 2 unisex, 3 trẻ em ---------- */
UPDATE dbo.SAN_PHAM SET gioi_tinh = 3 WHERE ten_san_pham LIKE N'%(GS)%' OR ten_san_pham LIKE N'%(PS)%' OR ten_san_pham LIKE N'%(TD)%';
UPDATE dbo.SAN_PHAM SET gioi_tinh = 1 WHERE gioi_tinh IS NULL AND (ten_san_pham LIKE N'%(WMNS)%' OR ten_san_pham LIKE N'%Women%');
UPDATE dbo.SAN_PHAM SET gioi_tinh = 2 WHERE gioi_tinh IS NULL;   -- chưa rõ → unisex

/* ---------- 6. Chất liệu: gộp bản trùng, mã không trùng ---------- */
DECLARE @gop TABLE (tu INT, ve INT);
INSERT @gop
SELECT c2.id, MIN(c1.id)
  FROM dbo.CHAT_LIEU c2
  JOIN dbo.CHAT_LIEU c1 ON c1.id < c2.id
   AND REPLACE(REPLACE(REPLACE(LOWER(c1.ten_chat_lieu), N' ', N''), N'(', N''), N')', N'')
     = REPLACE(REPLACE(REPLACE(LOWER(c2.ten_chat_lieu), N' ', N''), N'(', N''), N')', N'')
 GROUP BY c2.id;
UPDATE sp SET chat_lieu_id = g.ve FROM dbo.SAN_PHAM sp JOIN @gop g ON g.tu = sp.chat_lieu_id;
UPDATE c SET trang_thai = 0 FROM dbo.CHAT_LIEU c JOIN @gop g ON g.tu = c.id;
UPDATE dbo.CHAT_LIEU SET trang_thai = 0
 WHERE ten_chat_lieu LIKE N'Vải dệt (Knit)%' AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.chat_lieu_id = CHAT_LIEU.id);
IF EXISTS (SELECT ma_chat_lieu FROM dbo.CHAT_LIEU GROUP BY ma_chat_lieu HAVING COUNT(*) > 1)
    UPDATE dbo.CHAT_LIEU SET ma_chat_lieu = 'CL' + RIGHT('000' + CAST(id AS VARCHAR(10)), 3)
     WHERE ma_chat_lieu LIKE 'CL[0-9][0-9][0-9]';
IF NOT EXISTS (SELECT 1 FROM dbo.CHAT_LIEU WHERE ten_chat_lieu = N'Da Kangaroo')
    INSERT dbo.CHAT_LIEU (ma_chat_lieu, ten_chat_lieu, mo_ta, trang_thai)
    VALUES ('CL_KANGAROO', N'Da Kangaroo', N'Da mỏng, mềm, cảm giác bóng tốt — giày bóng đá cao cấp', 1);

/* ---------- 7. Size + thương hiệu thể thao ---------- */
INSERT dbo.KICH_THUOC (ma_kich_thuoc, ten_kich_thuoc, trang_thai)
SELECT s.ma, s.ten, 1 FROM (VALUES ('EU035', '35'), ('EU046', '46'), ('EU047', '47')) s(ma, ten)
 WHERE NOT EXISTS (SELECT 1 FROM dbo.KICH_THUOC k WHERE k.ten_kich_thuoc = s.ten);

INSERT dbo.THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai)
SELECT t.ma, t.ten, t.mo_ta, 1 FROM (VALUES
    ('MIZUNO',  N'Mizuno',       N'Nhật Bản — mạnh về giày bóng đá, chạy bộ, cầu lông'),
    ('ASICS',   N'Asics',        N'Nhật Bản — giày chạy bộ, cầu lông, bóng chuyền'),
    ('YONEX',   N'Yonex',        N'Nhật Bản — chuyên cầu lông'),
    ('LINING',  N'Li-Ning',      N'Trung Quốc — cầu lông, bóng rổ'),
    ('VICTOR',  N'Victor',       N'Đài Loan — chuyên cầu lông'),
    ('KAMITO',  N'Kamito',       N'Việt Nam — giày bóng đá sân cỏ nhân tạo'),
    ('UA',      N'Under Armour', N'Mỹ — bóng rổ, training')
) t(ma, ten, mo_ta)
 WHERE NOT EXISTS (SELECT 1 FROM dbo.THUONG_HIEU x WHERE x.ma_thuong_hieu = t.ma OR x.ten_thuong_hieu = t.ten);
UPDATE dbo.THUONG_HIEU SET trang_thai = 0
 WHERE ma_thuong_hieu = 'MAN' AND NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.thuong_hieu_id = THUONG_HIEU.id);

COMMIT;
GO

/* ---------- 8. Bỏ thiết kế nháp trước (LOAI_DE, SAN_PHAM.loai_de_id / co_giay) nếu có ---------- */
IF COL_LENGTH('dbo.SAN_PHAM', 'loai_de_id') IS NOT NULL EXEC('ALTER TABLE dbo.SAN_PHAM DROP COLUMN loai_de_id');
IF COL_LENGTH('dbo.SAN_PHAM', 'co_giay') IS NOT NULL EXEC('ALTER TABLE dbo.SAN_PHAM DROP COLUMN co_giay');
IF OBJECT_ID('dbo.LOAI_DE') IS NOT NULL DROP TABLE dbo.LOAI_DE;
GO

/* ---------- Kết quả ---------- */
SELECT dm.thu_tu, dm.ten_danh_muc,
       (SELECT COUNT(*) FROM dbo.SAN_PHAM sp WHERE sp.danh_muc_id = dm.id) AS so_san_pham,
       (SELECT COUNT(*) FROM dbo.THUOC_TINH t WHERE t.danh_muc_id = dm.id) AS so_thuoc_tinh_rieng
  FROM dbo.DANH_MUC dm
 WHERE dm.trang_thai = 1
 ORDER BY dm.thu_tu;
