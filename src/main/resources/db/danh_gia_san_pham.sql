-- =============================================================================
-- ĐÁNH GIÁ SẢN PHẨM — sao + bình luận + ảnh (tuỳ chọn), shop phản hồi
-- Hibernate (ddl-auto=update) TỰ TẠO 2 bảng này từ entity khi khởi động backend.
-- File này chỉ để tham khảo / chạy tay trên DB khác (KHÔNG nằm trong db/seed nên không tự chạy).
-- =============================================================================

-- 1. Đánh giá: mỗi dòng hoá đơn (HOA_DON_CHI_TIET) đánh giá 1 lần
CREATE TABLE DANH_GIA_SAN_PHAM (
    id                     INT IDENTITY(1,1) PRIMARY KEY,
    hoa_don_chi_tiet_id    INT            NOT NULL,          -- FK HOA_DON_CHI_TIET.id
    hoa_don_id             INT            NOT NULL,          -- FK HOA_DON.id
    san_pham_id            BIGINT         NOT NULL,          -- FK SAN_PHAM.id
    chi_tiet_san_pham_id   BIGINT         NULL,              -- FK CHI_TIET_SAN_PHAM.id (biến thể đã mua)
    khach_hang_id          BIGINT         NOT NULL,          -- FK KHACH_HANG.id
    so_sao                 INT            NOT NULL,          -- 1..5
    noi_dung               NVARCHAR(2000) NULL,              -- bình luận
    phan_loai              NVARCHAR(200)  NULL,              -- "Đen · Size 42" lúc mua
    phan_hoi_shop          NVARCHAR(1000) NULL,
    ngay_phan_hoi          DATETIME2      NULL,
    nhan_vien_phan_hoi_id  BIGINT         NULL,              -- FK NHAN_VIEN.id
    ngay_tao               DATETIME2      NULL,
    CONSTRAINT UK_DANH_GIA_HDCT UNIQUE (hoa_don_chi_tiet_id),
    CONSTRAINT CK_DANH_GIA_SO_SAO CHECK (so_sao BETWEEN 1 AND 5)
);
CREATE INDEX IX_DANH_GIA_SP ON DANH_GIA_SAN_PHAM (san_pham_id, so_sao);
CREATE INDEX IX_DANH_GIA_KH ON DANH_GIA_SAN_PHAM (khach_hang_id);

-- 2. Ảnh đính kèm (tối đa 5 / đánh giá)
CREATE TABLE DANH_GIA_HINH_ANH (
    id           INT IDENTITY(1,1) PRIMARY KEY,
    danh_gia_id  INT          NOT NULL,                      -- FK DANH_GIA_SAN_PHAM.id
    url_anh      VARCHAR(255) NOT NULL,                      -- /api/hinh-anh/file/danhgia_<uuid>.jpg
    thu_tu       INT          NULL
);
CREATE INDEX IX_DGHA_DANH_GIA ON DANH_GIA_HINH_ANH (danh_gia_id);

-- -----------------------------------------------------------------------------
-- DỌN BẢN CŨ (chỉ chạy nếu DB đã có phiên bản đánh giá trước: ẩn danh / hữu ích / ẩn-hiện)
-- Hibernate không tự xoá cột / bảng thừa. Các cột này đều cho phép NULL nên để nguyên cũng không lỗi.
-- -----------------------------------------------------------------------------
-- DROP TABLE IF EXISTS DANH_GIA_HUU_ICH;
-- DROP INDEX IF EXISTS IX_DANH_GIA_SP ON DANH_GIA_SAN_PHAM;
-- ALTER TABLE DANH_GIA_SAN_PHAM DROP COLUMN IF EXISTS an_danh, da_sua, luot_huu_ich, trang_thai, ngay_cap_nhat;
-- CREATE INDEX IX_DANH_GIA_SP ON DANH_GIA_SAN_PHAM (san_pham_id, so_sao);
