package com.ait.ar.attendanceMintenance.service.impl;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Kết nối SQL Server máy chấm công (WiseNet ACS - DB WACS) dùng chung cho
 * đọc dữ liệu quẹt thẻ / quẹt thẻ tự phục vụ / suất ăn.
 * URL, user, password cấu hình ở application.properties (ar.device.db.*).
 */
@Component
public class ArDeviceDbConnector {

    private static final Logger log = LoggerFactory.getLogger(ArDeviceDbConnector.class);
    private static final String DRIVER = "com.microsoft.sqlserver.jdbc.SQLServerDriver";

    @Value("${ar.device.db.url}")
    private String url;

    @Value("${ar.device.db.username}")
    private String username;

    @Value("${ar.device.db.password}")
    private String password;

    public Connection getConnection() throws SQLException {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            log.error("[ArDeviceDbConnector] Không tìm thấy driver SQL Server: {}", e.getMessage(), e);
            throw new SQLException("Không tìm thấy driver kết nối SQL Server.", e);
        }
        log.info("[ArDeviceDbConnector] Kết nối máy chủ quẹt thẻ: {}", url);
        try {
            return DriverManager.getConnection(url, username, password);
        } catch (SQLException e) {
            log.error("[ArDeviceDbConnector] Lỗi kết nối {}: {}", url, e.getMessage(), e);
            throw e;
        }
    }
}
