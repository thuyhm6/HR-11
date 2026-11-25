package com.ait.sy.appConfig.support;

import java.util.Set;
import java.util.regex.Pattern;

/** Quy tắc chung cho key cấu hình SY_APP_CONFIG (dùng ở cả lúc khởi động và màn hình). */
public final class AppConfigRules {

    /** Định dạng key hợp lệ (giống tên property Spring). */
    public static final Pattern KEY_PATTERN = Pattern.compile("^[A-Za-z0-9][A-Za-z0-9._\\-\\[\\]]{0,199}$");

    /**
     * Các key được code đọc lại từ Environment mỗi lần dùng => đổi trên màn hình là áp dụng ngay.
     * Ngoài ra mọi logging.level.* cũng áp dụng ngay (LoggingSystem). Key khác cần khởi động lại.
     */
    public static final Set<String> HOT_RELOAD_KEYS = Set.of(
            "ar.device.import-flag",
            "cleverse.approval.sync-flag",
            "cleverse.approval.send-flag",
            "cleverse.mail.send-flag");

    public static final String LOGGING_LEVEL_PREFIX = "logging.level.";

    private AppConfigRules() {
    }

    /**
     * Không cho cấu hình kết nối DB qua DB (cần kết nối mới đọc được bảng - cấu hình sai sẽ không
     * khởi động được) và không cho tự tắt cơ chế này.
     */
    public static boolean isBlockedKey(String key) {
        String k = key.trim().toLowerCase();
        return k.startsWith("spring.datasource.") || k.startsWith("app.config.db.");
    }

    public static boolean isHotReload(String key) {
        return key.startsWith(LOGGING_LEVEL_PREFIX) || HOT_RELOAD_KEYS.contains(key);
    }
}
