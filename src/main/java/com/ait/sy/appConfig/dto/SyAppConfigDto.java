package com.ait.sy.appConfig.dto;

import lombok.Data;

import java.util.Date;

/**
 * 1 dòng cấu hình SY_APP_CONFIG + thông tin runtime hiển thị trên màn hình /view-app-config.
 */
@Data
public class SyAppConfigDto {
    // ── Cột bảng SY_APP_CONFIG ──
    private String configKey;
    /** NULL = không ghi đè, dùng giá trị application.properties / biến môi trường */
    private String configValue;
    private String configGroup;
    /** TEXT, NUMBER, FLAG, BOOLEAN, LOG_LEVEL, CRON, SECRET */
    private String valueType;
    private String envName;
    private String description;
    private String useYn;
    private Integer sortNo;
    private Date createDate;
    private String createdBy;
    private Date updateDate;
    private String updatedBy;

    // ── Thông tin runtime (không lưu DB) ──
    /** Giá trị từ application.properties / biến môi trường (khi không có giá trị DB) */
    private String defaultValue;
    /** Giá trị ứng dụng đang dùng (đã tính cả DB) */
    private String effectiveValue;
    /** true = đổi là áp dụng ngay, false = cần khởi động lại */
    private boolean hotReload;
    /** true = giá trị DB đã đổi nhưng chưa khởi động lại nên chưa có hiệu lực */
    private boolean pendingRestart;
    /** Với SECRET: DB có giá trị hay không (giá trị thật không trả về client) */
    private boolean hasValue;

    // ── Tham số lưu ──
    /** true = thêm mới, false = cập nhật */
    private boolean newRecord;
    /** Với SECRET: true = xóa giá trị (configValue trống mặc định nghĩa là giữ nguyên) */
    private boolean clearValue;
}
