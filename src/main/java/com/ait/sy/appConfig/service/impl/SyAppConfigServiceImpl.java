package com.ait.sy.appConfig.service.impl;

import com.ait.exception.BusinessException;
import com.ait.sy.appConfig.dto.SyAppConfigDto;
import com.ait.sy.appConfig.mapper.SyAppConfigMapper;
import com.ait.sy.appConfig.service.SyAppConfigService;
import com.ait.sy.appConfig.support.AppConfigRuntime;
import com.ait.sy.appConfig.support.AppConfigRules;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.util.StringUtils;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Service
public class SyAppConfigServiceImpl implements SyAppConfigService {

    private static final Logger log = LoggerFactory.getLogger(SyAppConfigServiceImpl.class);

    private static final String TYPE_SECRET = "SECRET";
    private static final Set<String> VALUE_TYPES = Set.of("TEXT", "NUMBER", "FLAG", "BOOLEAN", "LOG_LEVEL", "CRON", TYPE_SECRET);
    private static final Set<String> LOG_LEVELS = Set.of("TRACE", "DEBUG", "INFO", "WARN", "ERROR", "OFF");

    @Autowired
    private SyAppConfigMapper mapper;

    @Autowired
    private AppConfigRuntime runtime;

    @Override
    public List<SyAppConfigDto> getList(String keyword, String configGroup) {
        try {
            List<SyAppConfigDto> list = mapper.selectList(trimToNull(keyword), trimToNull(configGroup));
            for (SyAppConfigDto row : list) {
                String key = row.getConfigKey();
                row.setHotReload(AppConfigRules.isHotReload(key));
                row.setPendingRestart(runtime.isPendingRestart(key));
                row.setHasValue(StringUtils.hasText(row.getConfigValue()));
                row.setDefaultValue(runtime.defaultValue(key));
                row.setEffectiveValue(runtime.effectiveValue(key));
                if (TYPE_SECRET.equals(row.getValueType())) {
                    // Không trả giá trị bí mật về trình duyệt
                    row.setConfigValue(null);
                    row.setDefaultValue(mask(row.getDefaultValue()));
                    row.setEffectiveValue(mask(row.getEffectiveValue()));
                }
            }
            return list;
        } catch (Exception e) {
            log.error("[AppConfig] Lỗi lấy danh sách cấu hình: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(SyAppConfigDto dto) throws BusinessException {
        String key = dto.getConfigKey() == null ? "" : dto.getConfigKey().trim();
        try {
            validate(key, dto);
            dto.setConfigKey(key);
            dto.setValueType(StringUtils.hasText(dto.getValueType()) ? dto.getValueType().trim().toUpperCase(Locale.ROOT) : "TEXT");
            dto.setConfigGroup(StringUtils.hasText(dto.getConfigGroup()) ? dto.getConfigGroup().trim().toUpperCase(Locale.ROOT) : "OTHER");
            dto.setUseYn("N".equals(dto.getUseYn()) ? "N" : "Y");
            if (dto.getSortNo() == null) {
                dto.setSortNo(0);
            }

            SyAppConfigDto existing = mapper.selectByKey(key);
            String value = normalizeValue(dto);
            if (TYPE_SECRET.equals(dto.getValueType()) && value == null && !dto.isClearValue() && existing != null) {
                value = existing.getConfigValue(); // ô trống = giữ nguyên bí mật cũ
            }
            dto.setConfigValue(value);

            if (dto.isNewRecord()) {
                if (existing != null) {
                    throw new BusinessException("APP_CONFIG", "Key cấu hình đã tồn tại: " + key);
                }
                mapper.insert(dto);
            } else {
                if (existing == null) {
                    throw new BusinessException("APP_CONFIG", "Không tìm thấy cấu hình: " + key);
                }
                mapper.update(dto);
            }
            log.info("[AppConfig] Lưu cấu hình {} (useYn={}, hasValue={})", key, dto.getUseYn(), value != null);

            String runtimeValue = "Y".equals(dto.getUseYn()) ? value : null;
            afterCommit(() -> runtime.apply(key, runtimeValue));
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("[AppConfig] Lỗi lưu cấu hình {}: {}", key, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(String configKey) throws BusinessException {
        try {
            if (!StringUtils.hasText(configKey)) {
                throw new BusinessException("APP_CONFIG", "Thiếu key cấu hình");
            }
            String key = configKey.trim();
            mapper.deleteByKey(key);
            log.info("[AppConfig] Xóa cấu hình {}", key);
            afterCommit(() -> runtime.apply(key, null));
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("[AppConfig] Lỗi xóa cấu hình {}: {}", configKey, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public int reload() {
        try {
            Map<String, String> values = new LinkedHashMap<>();
            for (SyAppConfigDto row : mapper.selectActiveValues()) {
                if (!AppConfigRules.isBlockedKey(row.getConfigKey())) {
                    values.put(row.getConfigKey(), row.getConfigValue());
                }
            }
            runtime.replaceAll(values);
            log.info("[AppConfig] Tải lại {} cấu hình từ SY_APP_CONFIG", values.size());
            return values.size();
        } catch (Exception e) {
            log.error("[AppConfig] Lỗi tải lại cấu hình: {}", e.getMessage(), e);
            throw e;
        }
    }

    private void validate(String key, SyAppConfigDto dto) throws BusinessException {
        if (!AppConfigRules.KEY_PATTERN.matcher(key).matches()) {
            throw new BusinessException("APP_CONFIG", "Key cấu hình không hợp lệ (chỉ gồm chữ, số, dấu . _ - [ ]): " + key);
        }
        if (AppConfigRules.isBlockedKey(key)) {
            throw new BusinessException("APP_CONFIG", "Không được cấu hình '" + key + "' qua màn hình (kết nối DB phải đặt bằng biến môi trường)");
        }
        String type = StringUtils.hasText(dto.getValueType()) ? dto.getValueType().trim().toUpperCase(Locale.ROOT) : "TEXT";
        if (!VALUE_TYPES.contains(type)) {
            throw new BusinessException("APP_CONFIG", "Kiểu giá trị không hợp lệ: " + dto.getValueType());
        }
        String v = trimToNull(dto.getConfigValue());
        if (v == null) {
            return;
        }
        if (v.length() > 2000) {
            throw new BusinessException("APP_CONFIG", "Giá trị vượt quá 2000 ký tự");
        }
        switch (type) {
            case "NUMBER" -> {
                if (!v.matches("^-?\\d+$")) throw new BusinessException("APP_CONFIG", "Giá trị phải là số nguyên: " + key);
            }
            case "FLAG" -> {
                if (!"1".equals(v) && !"0".equals(v)) throw new BusinessException("APP_CONFIG", "Giá trị phải là 1 hoặc 0: " + key);
            }
            case "BOOLEAN" -> {
                if (!"true".equalsIgnoreCase(v) && !"false".equalsIgnoreCase(v))
                    throw new BusinessException("APP_CONFIG", "Giá trị phải là true hoặc false: " + key);
            }
            case "LOG_LEVEL" -> {
                if (!LOG_LEVELS.contains(v.toUpperCase(Locale.ROOT)))
                    throw new BusinessException("APP_CONFIG", "Log level không hợp lệ (TRACE/DEBUG/INFO/WARN/ERROR/OFF): " + key);
            }
            case "CRON" -> {
                if (!org.springframework.scheduling.support.CronExpression.isValidExpression(v))
                    throw new BusinessException("APP_CONFIG", "Biểu thức cron không hợp lệ (6 trường: giây phút giờ ngày tháng thứ): " + key);
            }
            default -> {
                // TEXT / SECRET: không kiểm tra thêm
            }
        }
    }

    private String normalizeValue(SyAppConfigDto dto) {
        String v = trimToNull(dto.getConfigValue());
        if (v == null) {
            return null;
        }
        return switch (dto.getValueType()) {
            case "BOOLEAN" -> v.toLowerCase(Locale.ROOT);
            case "LOG_LEVEL" -> v.toUpperCase(Locale.ROOT);
            default -> v;
        };
    }

    /** Chỉ cập nhật runtime khi DB đã commit thành công. */
    private void afterCommit(Runnable action) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    action.run();
                }
            });
        } else {
            action.run();
        }
    }

    private static String mask(String value) {
        return StringUtils.hasText(value) ? "******" : value;
    }

    private static String trimToNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}
