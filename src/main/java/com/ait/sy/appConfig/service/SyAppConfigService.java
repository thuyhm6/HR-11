package com.ait.sy.appConfig.service;

import com.ait.exception.BusinessException;
import com.ait.sy.appConfig.dto.SyAppConfigDto;

import java.util.List;

/** Cấu hình hệ thống lưu DB (SY_APP_CONFIG) - thay cho biến môi trường / application.properties. */
public interface SyAppConfigService {

    /** Danh sách kèm giá trị mặc định, giá trị đang dùng, trạng thái chờ restart (SECRET bị ẩn). */
    List<SyAppConfigDto> getList(String keyword, String configGroup);

    /** Thêm mới / cập nhật; key hỗ trợ cập nhật nóng được áp dụng ngay sau commit. */
    void save(SyAppConfigDto dto) throws BusinessException;

    void delete(String configKey) throws BusinessException;

    /** Đọc lại toàn bộ SY_APP_CONFIG vào runtime (khi sửa trực tiếp bằng SQL). Trả về số key đã nạp. */
    int reload();
}
