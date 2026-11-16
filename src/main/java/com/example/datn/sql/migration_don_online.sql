-- Đơn hàng online: thêm thông tin giao hàng vào HOA_DON (21/11/2026).
-- Máy dev có spring.jpa.hibernate.ddl-auto=update sẽ tự thêm cột; máy mới chạy file này.
-- Chạy lại nhiều lần không lỗi.

IF COL_LENGTH('HOA_DON', 'loai_hoa_don') IS NULL
    ALTER TABLE HOA_DON ADD loai_hoa_don VARCHAR(20) NULL;          -- ONLINE | TAI_QUAY | NULL (dữ liệu cũ = tại quầy)
IF COL_LENGTH('HOA_DON', 'ten_nguoi_nhan') IS NULL
    ALTER TABLE HOA_DON ADD ten_nguoi_nhan NVARCHAR(100) NULL;
IF COL_LENGTH('HOA_DON', 'sdt_nguoi_nhan') IS NULL
    ALTER TABLE HOA_DON ADD sdt_nguoi_nhan VARCHAR(15) NULL;
IF COL_LENGTH('HOA_DON', 'dia_chi_giao') IS NULL
    ALTER TABLE HOA_DON ADD dia_chi_giao NVARCHAR(500) NULL;
IF COL_LENGTH('HOA_DON', 'ghi_chu') IS NULL
    ALTER TABLE HOA_DON ADD ghi_chu NVARCHAR(255) NULL;
IF COL_LENGTH('HOA_DON', 'phi_van_chuyen') IS NULL
    ALTER TABLE HOA_DON ADD phi_van_chuyen DECIMAL(12,2) NULL;
IF COL_LENGTH('HOA_DON', 'phuong_thuc_thanh_toan') IS NULL
    ALTER TABLE HOA_DON ADD phuong_thuc_thanh_toan NVARCHAR(100) NULL;
GO

-- Trạng thái mới: 7 = Chờ xác nhận (đơn online vừa đặt, chưa được nhân viên xác nhận)
