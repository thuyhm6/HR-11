package com.ait.sy.appConfig.support;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.logging.LogLevel;
import org.springframework.boot.logging.LoggingSystem;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.MapPropertySource;
import org.springframework.core.env.MutablePropertySources;
import org.springframework.core.env.PropertySource;
import org.springframework.core.env.PropertySourcesPropertyResolver;
import org.springframework.stereotype.Component;

import java.util.Collections;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;

/**
 * Quản lý property source "dbAppConfig" (do DbAppConfigEnvironmentPostProcessor tạo lúc khởi động):
 * cập nhật nóng khi lưu trên màn hình, áp dụng ngay logging.level.*, và cho biết giá trị nào
 * đang chờ khởi động lại mới có hiệu lực.
 */
@Component
public class AppConfigRuntime {

    private static final Logger log = LoggerFactory.getLogger(AppConfigRuntime.class);

    @Autowired
    private ConfigurableEnvironment environment;

    @Autowired(required = false)
    private LoggingSystem loggingSystem;

    /** Bản chụp giá trị DB lúc khởi động - so sánh để biết key nào đang chờ restart. */
    private Map<String, Object> startupValues = Collections.emptyMap();

    @PostConstruct
    public void init() {
        startupValues = Map.copyOf(source().getSource());
    }

    /** Property source dbAppConfig; tạo mới nếu lúc khởi động không tạo được. */
    private synchronized MapPropertySource source() {
        PropertySource<?> ps = environment.getPropertySources().get(DbAppConfigEnvironmentPostProcessor.PROPERTY_SOURCE_NAME);
        if (ps instanceof MapPropertySource mps) {
            return mps;
        }
        MapPropertySource created = new MapPropertySource(
                DbAppConfigEnvironmentPostProcessor.PROPERTY_SOURCE_NAME, new HashMap<>());
        environment.getPropertySources().addFirst(created);
        return created;
    }

    /** Cập nhật 1 key (value null = bỏ ghi đè, quay về application.properties / biến môi trường). */
    public synchronized void apply(String key, String value) {
        Map<String, Object> map = source().getSource();
        if (value == null) {
            map.remove(key);
        } else {
            map.put(key, value);
        }
        applyLogLevel(key);
    }

    /** Thay toàn bộ bằng dữ liệu mới đọc từ DB (nút "Tải lại từ DB"). */
    public synchronized void replaceAll(Map<String, String> values) {
        Map<String, Object> map = source().getSource();
        java.util.Set<String> keys = new java.util.HashSet<>(map.keySet());
        keys.addAll(values.keySet());
        map.clear();
        map.putAll(values);
        keys.stream().filter(k -> k.startsWith(AppConfigRules.LOGGING_LEVEL_PREFIX)).forEach(this::applyLogLevel);
    }

    /** Giá trị ứng dụng đang dùng (đã tính DB). */
    public String effectiveValue(String key) {
        return environment.getProperty(key);
    }

    /** Giá trị khi không có DB: application*.properties / biến môi trường / JVM option. */
    public String defaultValue(String key) {
        MutablePropertySources sources = new MutablePropertySources(environment.getPropertySources());
        sources.remove(DbAppConfigEnvironmentPostProcessor.PROPERTY_SOURCE_NAME);
        PropertySourcesPropertyResolver resolver = new PropertySourcesPropertyResolver(sources);
        resolver.setIgnoreUnresolvableNestedPlaceholders(true);
        try {
            return resolver.getProperty(key);
        } catch (Exception e) {
            return null;
        }
    }

    /** Key cần restart và giá trị DB hiện tại khác lúc khởi động. */
    public boolean isPendingRestart(String key) {
        if (AppConfigRules.isHotReload(key)) {
            return false;
        }
        return !Objects.equals(startupValues.get(key), source().getSource().get(key));
    }

    private void applyLogLevel(String key) {
        if (loggingSystem == null || !key.startsWith(AppConfigRules.LOGGING_LEVEL_PREFIX)) {
            return;
        }
        String loggerName = key.substring(AppConfigRules.LOGGING_LEVEL_PREFIX.length());
        if ("root".equalsIgnoreCase(loggerName)) {
            loggerName = LoggingSystem.ROOT_LOGGER_NAME;
        }
        String level = environment.getProperty(key);
        try {
            LogLevel logLevel = level == null || level.isBlank() ? null : LogLevel.valueOf(level.trim().toUpperCase(Locale.ROOT));
            loggingSystem.setLogLevel(loggerName, logLevel);
            log.info("[AppConfig] Đổi log level {} = {}", loggerName, logLevel);
        } catch (IllegalArgumentException e) {
            log.warn("[AppConfig] Log level không hợp lệ cho {}: {}", key, level);
        }
    }
}
