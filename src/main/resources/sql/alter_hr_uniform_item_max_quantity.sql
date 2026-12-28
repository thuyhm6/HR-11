-- Danh mục đồng phục: thêm "Số lượng tối đa" 1 nhân viên được đổi trong 6 tháng cho từng loại.
-- NULL = không giới hạn. Phải chạy TRƯỚC khi deploy bản code có HR_UNIFORM_ITEM.MAX_QUANTITY.
ALTER TABLE HR_UNIFORM_ITEM ADD (MAX_QUANTITY NUMBER(5));
COMMENT ON COLUMN HR_UNIFORM_ITEM.MAX_QUANTITY IS 'Số lượng tối đa 1 nhân viên được đổi trong 6 tháng (NULL = không giới hạn)';
