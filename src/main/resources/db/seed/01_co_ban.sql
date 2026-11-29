/* =============================================================================
   01 — DỮ LIỆU CƠ BẢN (tự chạy khi khởi động nếu DB trống — xem config/DuLieuMauSeeder.java)
   Bảng do Hibernate (ddl-auto=update) tạo từ entity, file này CHỈ chèn dữ liệu.
   Gộp từ: insertData.sql, insertProduct.sql (mục 1-6), migration_the_thao.sql (mục 2, 3, 6, 7).
   Mỗi lệnh đều kiểm tra NOT EXISTS → chạy lại không bị trùng.
   Batch tách nhau bằng dòng "GO" (giống SSMS).
   ============================================================================= */

/* ---------- Vai trò + tài khoản ---------- */
INSERT INTO VAI_TRO (ma_vai_tro, ten_vai_tro, mo_ta, trang_thai)
SELECT v.ma, v.ten, v.mo_ta, 1 FROM (VALUES
    ('ADMIN',      N'Quản trị viên', N'Tài khoản quản trị hệ thống'),
    ('NHAN_VIEN',  N'Nhân viên',     N'Tài khoản nhân viên bán hàng / quản lý'),
    ('KHACH_HANG', N'Khách hàng',    N'Tài khoản khách hàng mua hàng')
) v(ma, ten, mo_ta)
WHERE NOT EXISTS (SELECT 1 FROM VAI_TRO x WHERE x.ma_vai_tro = v.ma);

INSERT INTO NHAN_VIEN (ma_nhan_vien, ho_ten, sdt, email, mat_khau, vai_tro_id, trang_thai)
SELECT v.ma, v.ten, v.sdt, v.email, '$2a$12$X.RO2ZcEnew4bh4jAJoX/ezz1YWl.rMRIZGs1DYASB6wEK5jD1dMm',
       (SELECT TOP 1 id FROM VAI_TRO WHERE ma_vai_tro = v.vai_tro), 1
FROM (VALUES
    ('NV001', N'Nguyễn Văn Admin',   '0550000888', 'admin@vibeflow.com',      'ADMIN'),
    ('NV002', N'Trần Thị Nhân Viên', '0550000156', 'nhanvien01@vibeflow.com', 'NHAN_VIEN')
) v(ma, ten, sdt, email, vai_tro)
WHERE NOT EXISTS (SELECT 1 FROM NHAN_VIEN x WHERE x.ma_nhan_vien = v.ma);

IF NOT EXISTS (SELECT 1 FROM KHACH_HANG WHERE ma_khach_hang = 'KH001')
    INSERT INTO KHACH_HANG (ma_khach_hang, ho_ten, sdt, email, ngay_sinh, gioi_tinh, trang_thai, mat_khau, ngay_tao)
    VALUES ('KH001', N'Nguyễn Văn An', '0912345678', 'nguyenvanan@gmail.com', '1998-05-20', 1, 1,
            '$2a$12$X.RO2ZcEnew4bh4jAJoX/ezz1YWl.rMRIZGs1DYASB6wEK5jD1dMm', SYSDATETIME());

/* ---------- Danh mục: 6 môn ---------- */
INSERT INTO DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu, trang_thai)
SELECT v.ma, v.ten, v.mo_ta, v.thu_tu, 1 FROM (VALUES
    ('BONG_DA',  N'Giày bóng đá',  N'Giày đá bóng sân cỏ nhân tạo (TF), cỏ tự nhiên (FG/AG/SG) và futsal (IC)', 1),
    ('BONG_RO',  N'Giày bóng rổ',  N'Cổ cao/trung ôm cổ chân, đệm chống chấn khi bật nhảy', 2),
    ('CAU_LONG', N'Giày cầu lông', N'Đế cao su non-marking bám sân, hỗ trợ di chuyển ngang', 3),
    ('CHAY_BO',  N'Giày chạy bộ',  N'Giày chạy đường nhựa, máy chạy và chạy địa hình (trail)', 4),
    ('GYM',      N'Giày tập gym',  N'Giày training: đế phẳng, vững khi nâng tạ, tập HIIT, cardio', 5),
    ('SNEAKER',  N'Giày sneaker',  N'Sneaker thời trang, đi hằng ngày (lifestyle)', 6)
) v(ma, ten, mo_ta, thu_tu)
WHERE NOT EXISTS (SELECT 1 FROM DANH_MUC x WHERE x.ma_danh_muc = v.ma);

/* ---------- Thương hiệu ---------- */
INSERT INTO THUONG_HIEU (ma_thuong_hieu, ten_thuong_hieu, mo_ta, trang_thai)
SELECT v.ma, v.ten, v.mo_ta, 1 FROM (VALUES
    ('TH001',   N'Nike',         N'Thương hiệu giày thể thao'),
    ('TH002',   N'Adidas',       N'Thương hiệu thể thao'),
    ('TH003',   N'Puma',         N'Thương hiệu thể thao'),
    ('TH004',   N'Converse',     N'Giày sneaker thời trang'),
    ('TH005',   N'New Balance',  N'Giày thể thao và chạy bộ'),
    ('TH006',   N'Vans',         N'Giày phong cách đường phố'),
    ('MIZUNO',  N'Mizuno',       N'Nhật Bản — mạnh về giày bóng đá, chạy bộ, cầu lông'),
    ('ASICS',   N'Asics',        N'Nhật Bản — giày chạy bộ, cầu lông, bóng chuyền'),
    ('YONEX',   N'Yonex',        N'Nhật Bản — chuyên cầu lông'),
    ('LINING',  N'Li-Ning',      N'Trung Quốc — cầu lông, bóng rổ'),
    ('VICTOR',  N'Victor',       N'Đài Loan — chuyên cầu lông'),
    ('KAMITO',  N'Kamito',       N'Việt Nam — giày bóng đá sân cỏ nhân tạo'),
    ('UA',      N'Under Armour', N'Mỹ — bóng rổ, training'),
    ('AND1',    N'AND1',         N'Mỹ — giày và trang phục bóng rổ đường phố'),
    ('SALOMON', N'Salomon',      N'Pháp — chuyên giày chạy địa hình (trail)'),
    ('DIADORA', N'Diadora',      N'Ý — giày bóng đá cổ điển')
) v(ma, ten, mo_ta)
WHERE NOT EXISTS (SELECT 1 FROM THUONG_HIEU x WHERE x.ma_thuong_hieu = v.ma OR x.ten_thuong_hieu = v.ten);

/* ---------- Xuất xứ ---------- */
INSERT INTO XUAT_XU (ma_xuat_xu, ten_xuat_xu, mo_ta, trang_thai)
SELECT v.ma, v.ten, v.mo_ta, 1 FROM (VALUES
    ('XX001', N'Việt Nam',           N'Sản xuất tại Việt Nam'),
    ('XX002', N'Indonesia',          N'Sản xuất tại Indonesia'),
    ('XX003', N'Việt Nam/Indonesia', N'Xuất xứ tùy lô sản xuất'),
    ('XX004', N'Trung Quốc',         N'Sản xuất tại Trung Quốc'),
    ('XX005', N'Ấn Độ',              N'Sản xuất tại Ấn Độ')
) v(ma, ten, mo_ta)
WHERE NOT EXISTS (SELECT 1 FROM XUAT_XU x WHERE x.ma_xuat_xu = v.ma);

/* ---------- Chất liệu (đã gộp 2 bộ trùng mã CL001..CL007 trong insertProduct.sql) ---------- */
INSERT INTO CHAT_LIEU (ma_chat_lieu, ten_chat_lieu, mo_ta, trang_thai)
SELECT v.ma, v.ten, v.mo_ta, 1 FROM (VALUES
    ('CL001', N'Vải lưới Mesh',  N'Thoáng khí, nhẹ, phù hợp chạy bộ và tập luyện'),
    ('CL002', N'Da tổng hợp',    N'Da PU/PVC nhân tạo, giá mềm, dễ vệ sinh, nhiều màu'),
    ('CL003', N'Da thật',        N'Da bò thật, bền, form giữ dáng tốt, càng dùng càng đẹp'),
    ('CL004', N'Vải Canvas',     N'Vải bố dày, bền, phong cách casual và streetwear'),
    ('CL005', N'Primeknit',      N'Công nghệ dệt của Adidas, mềm, ôm chân, thoáng khí'),
    ('CL006', N'Flyknit',        N'Sợi dệt liền khối, ôm chân, nhẹ và co giãn tốt'),
    ('CL007', N'Vải dệt kim',    N'Mềm mại, thoáng khí'),
    ('CL008', N'Da lộn (Suede)', N'Bề mặt nhung mịn, phong cách retro, cần giữ gìn kỹ'),
    ('CL009', N'Da Nubuck',      N'Da mài mịn, bền hơn da lộn, chịu mài mòn tốt'),
    ('CL010', N'Da microfiber',  N'Sợi siêu mịn, mỏng nhẹ, bền và dễ vệ sinh'),
    ('CL011', N'Cao su',         N'Dùng cho đế ngoài, chống trượt và bám đường tốt'),
    ('CL012', N'EVA',            N'Xốp nhẹ, êm, giảm chấn, thường dùng làm đế giữa'),
    ('CL013', N'Phylon',         N'Xốp EVA ép nhiệt, nhẹ và đàn hồi tốt'),
    ('CL014', N'TPU',            N'Nhựa dẻo, bền, chống nước, dùng làm khung và chi tiết'),
    ('CL015', N'Gore-Tex',       N'Chống nước, thoáng khí, phù hợp giày chạy trail'),
    ('CL016', N'Vải Polyester',  N'Nhẹ, nhanh khô, bền màu, dùng cho lớp lót và thân giày'),
    ('CL_KANGAROO', N'Da Kangaroo', N'Da mỏng, mềm, cảm giác bóng tốt — giày bóng đá cao cấp')
) v(ma, ten, mo_ta)
WHERE NOT EXISTS (SELECT 1 FROM CHAT_LIEU x WHERE x.ma_chat_lieu = v.ma OR x.ten_chat_lieu = v.ten);

/* ---------- Màu sắc ---------- */
INSERT INTO MAU_SAC (ma_mau, ten_mau, ma_hex, trang_thai)
SELECT v.ma, v.ten, v.hex, 1 FROM (VALUES
    ('MS001', N'Trắng', '#FFFFFF'),
    ('MS002', N'Đen', '#000000'),
    ('MS003', N'Đỏ', '#FF0000'),
    ('MS004', N'Xanh dương', '#0000FF'),
    ('MS005', N'Xám', '#808080'),
    ('MS006', N'Xanh lá', '#008000'),
    ('MS007', N'Be', '#F5F5DC'),
    ('MS008', N'Hồng', '#FFC0CB'),
    ('MS009', N'Trắng đen', '#808080'),
    ('MS010', N'Nâu', '#8B4513'),
    ('MS_CAM', N'Cam', '#F97316'),
    ('MS_VANG_NEON', N'Vàng neon', '#D9F99D'),
    ('MS_VANG', N'Vàng', '#EAB308'),
    ('MS_DO_DO', N'Đỏ đô', '#7F1D1D'),
    ('MS_NAVY', N'Xanh navy', '#1E3A8A'),
    ('MS_DEN_CAM', N'Đen cam', '#1F2937'),
    ('MS_DEN_XNGOC', N'Đen xanh ngọc', '#0F766E')
) v(ma, ten, hex)
WHERE NOT EXISTS (SELECT 1 FROM MAU_SAC x WHERE x.ma_mau = v.ma OR x.ten_mau = v.ten);

/* ---------- Kích thước EU 35 → 47 ---------- */
INSERT INTO KICH_THUOC (ma_kich_thuoc, ten_kich_thuoc, trang_thai)
SELECT v.ma, v.ten, 1 FROM (VALUES
    ('EU035', N'35'), ('EU036', N'36'), ('EU037', N'37'), ('EU038', N'38'), ('EU039', N'39'),
    ('EU040', N'40'), ('EU041', N'41'), ('EU042', N'42'), ('EU043', N'43'), ('EU044', N'44'),
    ('EU045', N'45'), ('EU046', N'46'), ('EU047', N'47')
) v(ma, ten)
WHERE NOT EXISTS (SELECT 1 FROM KICH_THUOC x WHERE x.ma_kich_thuoc = v.ma OR x.ten_kich_thuoc = v.ten);
GO

/* ---------- Thuộc tính theo môn (từ migration_the_thao.sql mục 3) ---------- */
DECLARE @BONG_DA INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'BONG_DA');
DECLARE @BONG_RO INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'BONG_RO');
DECLARE @CAU_LONG INT = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'CAU_LONG');
DECLARE @CHAY_BO INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'CHAY_BO');
DECLARE @GYM INT      = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'GYM');
DECLARE @SNEAKER INT  = (SELECT TOP 1 id FROM DANH_MUC WHERE ma_danh_muc = 'SNEAKER');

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
GO
