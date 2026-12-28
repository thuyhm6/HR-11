-- Đổi đồng phục: thêm cờ "Vẫn cho đổi" (người quản lý cho phép dù vượt Số lượng tối đa trong 6 tháng).
-- Phải chạy TRƯỚC khi deploy bản code có HR_UNIFORM_CHANGE.FORCE_ALLOW.
ALTER TABLE HR_UNIFORM_CHANGE ADD (FORCE_ALLOW CHAR(1) DEFAULT 'N');
COMMENT ON COLUMN HR_UNIFORM_CHANGE.FORCE_ALLOW IS 'Y = người quản lý vẫn cho đổi dù vượt số lượng tối đa trong 6 tháng';
