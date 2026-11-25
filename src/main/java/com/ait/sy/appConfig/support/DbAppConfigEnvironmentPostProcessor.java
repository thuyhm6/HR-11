package com.ait.sy.appConfig.support;

import org.apache.commons.logging.Log;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.context.config.ConfigDataEnvironmentPostProcessor;
import org.springframework.boot.env.EnvironmentPostProcessor;
import org.springframework.boot.logging.DeferredLogFactory;
import org.springframework.core.Ordered;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.MapPropertySource;
import org.springframework.util.StringUtils;

import java.sql.Connection;
import java.sql.Driver;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Properties;

/**
 * Nạp cấu hình từ bảng SY_APP_CONFIG (màn hình /view-app-config) vào Spring Environment NGAY LÚC
 * KHỞI ĐỘNG, trước khi tạo bean và trước khi khởi tạo logging - nên mọi @Value, @Scheduled,
 * logging.level.*, server.* ... đều nhận giá trị trong DB.
 * <p>
 * Giá trị DB được đặt ưu tiên CAO NHẤT (đè lên application*.properties và biến môi trường).
 * Dùng JDBC thuần với spring.datasource.* (lấy từ file/biến môi trường) vì lúc này chưa có DataSource bean.
 * Lỗi kết nối / chưa có bảng => chỉ ghi cảnh báo, ứng dụng vẫn chạy với cấu hình file như cũ.
 * Tắt hẳn bằng app.config.db.enabled=false.
 * <p>
 * Đăng ký trong META-INF/spring.factories.
 */
public class DbAppConfigEnvironmentPostProcessor implements EnvironmentPostProcessor, Ordered {

    public static final String PROPERTY_SOURCE_NAME = "dbAppConfig";

    private static final String SQL = "SELECT CONFIG_KEY, CONFIG_VALUE FROM SY_APP_CONFIG "
            + "WHERE USE_YN = 'Y' AND CONFIG_VALUE IS NOT NULL";

    private final Log log;

    public DbAppConfigEnvironmentPostProcessor(DeferredLogFactory logFactory) {
        this.log = logFactory.getLog(DbAppConfigEnvironmentPostProcessor.class);
    }

    /** Chạy sau khi Spring Boot đã đọc application*.properties (cần spring.datasource.* đã resolve). */
    @Override
    public int getOrder() {
        return ConfigDataEnvironmentPostProcessor.ORDER + 1;
    }

    @Override
    public void postProcessEnvironment(ConfigurableEnvironment environment, SpringApplication application) {
        if (!environment.getProperty("app.config.db.enabled", Boolean.class, true)) {
            log.info("[AppConfig] app.config.db.enabled=false - bỏ qua nạp cấu hình từ SY_APP_CONFIG");
            return;
        }
        if (environment.getPropertySources().contains(PROPERTY_SOURCE_NAME)) {
            return; // đã nạp (vd. context con)
        }
        String url = environment.getProperty("spring.datasource.url");
        if (!StringUtils.hasText(url)) {
            log.warn("[AppConfig] Không có spring.datasource.url - bỏ qua nạp cấu hình từ DB");
            return;
        }
        Map<String, Object> values = new LinkedHashMap<>();
        try {
            values.putAll(loadFromDb(environment, url));
        } catch (Exception e) {
            log.warn("[AppConfig] Không đọc được SY_APP_CONFIG (dùng cấu hình application.properties): " + e.getMessage());
        }
        // Luôn đăng ký property source (kể cả rỗng) để màn hình cấu hình cập nhật nóng được
        environment.getPropertySources().addFirst(new MapPropertySource(PROPERTY_SOURCE_NAME, values));
        log.info("[AppConfig] Đã nạp " + values.size() + " cấu hình từ SY_APP_CONFIG");
    }

    static Map<String, Object> loadFromDb(ConfigurableEnvironment env, String url) throws Exception {
        String driverClass = env.getProperty("spring.datasource.driver-class-name", "oracle.jdbc.OracleDriver");
        ClassLoader cl = Thread.currentThread().getContextClassLoader();
        if (cl == null) {
            cl = DbAppConfigEnvironmentPostProcessor.class.getClassLoader();
        }
        // Dùng trực tiếp Driver (không qua DriverManager) để tránh lỗi classloader khi chạy trong WAR
        Driver driver = (Driver) Class.forName(driverClass, true, cl).getDeclaredConstructor().newInstance();
        Properties props = new Properties();
        String user = env.getProperty("spring.datasource.username");
        String password = env.getProperty("spring.datasource.password");
        if (user != null) props.setProperty("user", user);
        if (password != null) props.setProperty("password", password);
        props.setProperty("oracle.net.CONNECT_TIMEOUT", "10000");
        props.setProperty("oracle.jdbc.ReadTimeout", "30000");

        Map<String, Object> result = new LinkedHashMap<>();
        try (Connection conn = driver.connect(url, props)) {
            if (conn == null) {
                throw new SQLException("Driver " + driverClass + " không nhận URL " + url);
            }
            try (PreparedStatement ps = conn.prepareStatement(SQL);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = rs.getString(1);
                    if (key != null && !AppConfigRules.isBlockedKey(key)) {
                        result.put(key.trim(), rs.getString(2));
                    }
                }
            }
        }
        return result;
    }
}
