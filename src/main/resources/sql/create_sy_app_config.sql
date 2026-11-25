-- ============================================================================
-- Màn hình "Cấu hình hệ thống" (Angular route /view-app-config,
-- xem ViewAppConfigComponent + SyAppConfigController).
-- Lưu các cấu hình trước đây đặt bằng biến môi trường / application.properties.
-- Khi khởi động, DbAppConfigEnvironmentPostProcessor đọc bảng này và ĐÈ lên
-- application.properties + biến môi trường (CONFIG_VALUE NULL = dùng mặc định).
-- KHÔNG lưu spring.datasource.* (cần kết nối DB mới đọc được bảng này).
-- Chạy script 1 lần trên Oracle (chạy lại an toàn: MERGE không ghi đè giá trị đã nhập).
-- ============================================================================

CREATE TABLE SY_APP_CONFIG (
    CONFIG_KEY    VARCHAR2(200)  NOT NULL,
    CONFIG_VALUE  VARCHAR2(2000),
    CONFIG_GROUP  VARCHAR2(50)   DEFAULT 'OTHER' NOT NULL,
    VALUE_TYPE    VARCHAR2(20)   DEFAULT 'TEXT' NOT NULL,   -- TEXT, NUMBER, FLAG(1/0), BOOLEAN(true/false), LOG_LEVEL, CRON, SECRET
    ENV_NAME      VARCHAR2(100),                            -- tên biến môi trường cũ (tham khảo)
    DESCRIPTION   VARCHAR2(1000),
    USE_YN        VARCHAR2(1)    DEFAULT 'Y' NOT NULL,
    SORT_NO       NUMBER(5)      DEFAULT 0,
    CREATE_DATE   DATE,
    CREATED_BY    VARCHAR2(50),
    CREATE_IP     VARCHAR2(50),
    UPDATE_DATE   DATE,
    UPDATED_BY    VARCHAR2(50),
    UPDATE_IP     VARCHAR2(50),
    CONSTRAINT PK_SY_APP_CONFIG PRIMARY KEY (CONFIG_KEY)
);

-- Dữ liệu khởi tạo: CONFIG_VALUE để NULL => vẫn dùng giá trị trong application.properties / biến môi trường.
-- Nhập giá trị trên màn hình để ghi đè.
MERGE INTO SY_APP_CONFIG T
USING (
    SELECT 'server.port' K, 'SERVER' G, 'NUMBER' VT, 'SERVER_PORT' E, 'Cổng HTTP khi chạy Spring Boot nhúng (không áp dụng khi deploy WAR lên Tomcat/JEUS)' D, 10 S FROM DUAL UNION ALL
    SELECT 'server.servlet.session.timeout', 'SERVER', 'TEXT', NULL, 'Thời gian hết hạn phiên đăng nhập (vd. 30m)', 20 FROM DUAL UNION ALL
    SELECT 'server.servlet.session.cookie.secure', 'SERVER', 'BOOLEAN', 'SESSION_COOKIE_SECURE', 'Cookie phiên chỉ gửi qua HTTPS (true/false)', 30 FROM DUAL UNION ALL
    SELECT 'cors.allowed-origins', 'SERVER', 'TEXT', NULL, 'Danh sách origin được phép CORS (phân cách dấu phẩy)', 40 FROM DUAL UNION ALL

    SELECT 'app.photo.upload.path', 'FILE', 'TEXT', 'PHOTO_UPLOAD_PATH', 'Thư mục lưu ảnh nhân viên (đường dẫn tuyệt đối)', 10 FROM DUAL UNION ALL
    SELECT 'app.file.upload.path', 'FILE', 'TEXT', 'FILE_UPLOAD_PATH', 'Thư mục lưu file đính kèm (đường dẫn tuyệt đối)', 20 FROM DUAL UNION ALL

    SELECT 'ar.device.import-flag', 'ATTENDANCE', 'FLAG', 'CARD_DEVICE_IMPORT_FLAG', 'Tự động đọc dữ liệu quẹt thẻ / suất ăn từ máy chấm công (1 = chạy, 0 = tắt)', 10 FROM DUAL UNION ALL

    SELECT 'cleverse.attendance.endpoint', 'CLEVERSE', 'TEXT', 'CLEVERSE_ENDPOINT', 'Endpoint SOAP chấm công tổ chức (neoHrWs)', 10 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.send-flag', 'CLEVERSE', 'FLAG', 'CLEVERSE_APPROVAL_SEND_FLAG', 'Gửi đơn sang hộp phê duyệt Cleverse (1 = gửi, 0 = không gửi)', 20 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.endpoint', 'CLEVERSE', 'TEXT', 'CLEVERSE_APPROVAL_ENDPOINT', 'Endpoint ApprovalService', 30 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.org-endpoint', 'CLEVERSE', 'TEXT', 'CLEVERSE_ORG_ENDPOINT', 'Endpoint NeoOrgWs (kiểm tra kết nối trước khi gửi)', 40 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.system-id', 'CLEVERSE', 'TEXT', NULL, 'System ID gửi sang Cleverse', 50 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.company-id', 'CLEVERSE', 'TEXT', 'CLEVERSE_APPROVAL_COMPANY_ID', 'Company ID trên Cleverse', 60 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.form-code', 'CLEVERSE', 'TEXT', 'CLEVERSE_APPROVAL_FORM_CODE', 'Mã form phê duyệt', 70 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.mis-doc-id-prefix', 'CLEVERSE', 'TEXT', NULL, 'Tiền tố MIS Doc ID', 80 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.health-check-empid', 'CLEVERSE', 'TEXT', NULL, 'Mã NV dùng kiểm tra kết nối NeoOrgWs', 90 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.trust-all', 'CLEVERSE', 'BOOLEAN', NULL, 'Dùng TLSv1.2 + bỏ qua kiểm tra chứng chỉ (true/false)', 100 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.sync-flag', 'CLEVERSE', 'FLAG', 'CLEVERSE_APPROVAL_SYNC_FLAG', 'Đồng bộ trạng thái phê duyệt / gửi lại đơn chờ (1 = chạy, 0 = tắt)', 110 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.sync-cron', 'CLEVERSE', 'CRON', NULL, 'Lịch đồng bộ trạng thái phê duyệt (cron 6 trường)', 120 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.resend-cron', 'CLEVERSE', 'CRON', NULL, 'Lịch gửi lại đơn chờ (cron 6 trường)', 130 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.cpny-id', 'CLEVERSE', 'TEXT', 'CLEVERSE_APPROVAL_CPNY_ID', 'Mã công ty khi chạy từ scheduler (không có session)', 140 FROM DUAL UNION ALL
    SELECT 'cleverse.approval.sync-admin-ip', 'CLEVERSE', 'TEXT', NULL, 'adminIP ghi nhận khi duyệt từ Cleverse', 150 FROM DUAL UNION ALL
    SELECT 'cleverse.mail.send-flag', 'CLEVERSE', 'FLAG', 'CLEVERSE_MAIL_SEND_FLAG', 'Gửi mail báo bảo vệ qua Cleverse MailService (1 = gửi, 0 = không gửi)', 160 FROM DUAL UNION ALL
    SELECT 'cleverse.mail.endpoint', 'CLEVERSE', 'TEXT', 'CLEVERSE_MAIL_ENDPOINT', 'Endpoint MailService', 170 FROM DUAL UNION ALL
    SELECT 'cleverse.mail.from', 'CLEVERSE', 'TEXT', NULL, 'Địa chỉ mail gửi đi', 180 FROM DUAL UNION ALL
    SELECT 'cleverse.mail.security-email', 'CLEVERSE', 'TEXT', NULL, 'Địa chỉ mail bảo vệ', 190 FROM DUAL UNION ALL

    SELECT 'logging.level.com.ait.config.SqlOnlyInterceptor', 'LOGGING', 'LOG_LEVEL', 'SQL_LOG_LEVEL', 'Log SQL (INFO in mọi câu SQL kèm tham số - chỉ dùng khi điều tra lỗi)', 10 FROM DUAL UNION ALL
    SELECT 'logging.level.com.ait.cleverse', 'LOGGING', 'LOG_LEVEL', 'CLEVERSE_LOG_LEVEL', 'Log tích hợp Cleverse', 20 FROM DUAL UNION ALL
    SELECT 'logging.level.org.apache.axis', 'LOGGING', 'LOG_LEVEL', 'AXIS_LOG_LEVEL', 'Log SOAP request/response của Axis (DEBUG khi điều tra)', 30 FROM DUAL UNION ALL

    SELECT 'mobile.jwt.secret', 'MOBILE', 'SECRET', 'MOBILE_JWT_SECRET', 'Secret HS256 (>= 32 ký tự); trống = tự sinh khi khởi động', 10 FROM DUAL UNION ALL
    SELECT 'mobile.jwt.access-token-minutes', 'MOBILE', 'NUMBER', 'MOBILE_JWT_ACCESS_MINUTES', 'Thời hạn access token (phút)', 20 FROM DUAL UNION ALL
    SELECT 'mobile.jwt.refresh-token-days', 'MOBILE', 'NUMBER', 'MOBILE_JWT_REFRESH_DAYS', 'Thời hạn refresh token (ngày)', 30 FROM DUAL UNION ALL
    SELECT 'mobile.login.max-failed-per-user', 'MOBILE', 'NUMBER', 'MOBILE_LOGIN_MAX_FAILED_USER', 'Số lần đăng nhập sai tối đa / tài khoản (15 phút)', 40 FROM DUAL UNION ALL
    SELECT 'mobile.login.max-failed-per-ip', 'MOBILE', 'NUMBER', 'MOBILE_LOGIN_MAX_FAILED_IP', 'Số lần đăng nhập sai tối đa / IP (15 phút)', 50 FROM DUAL UNION ALL
    SELECT 'mobile.login.trust-forwarded-for', 'MOBILE', 'BOOLEAN', 'MOBILE_TRUST_FORWARDED_FOR', 'Tin header X-Forwarded-For (chỉ bật khi có reverse proxy)', 60 FROM DUAL UNION ALL
    SELECT 'mobile.notification.scan-enabled', 'MOBILE', 'BOOLEAN', 'MOBILE_NOTI_SCAN_ENABLED', 'Quét định kỳ tạo thông báo cho app', 70 FROM DUAL UNION ALL
    SELECT 'mobile.notification.scan-delay-ms', 'MOBILE', 'NUMBER', 'MOBILE_NOTI_SCAN_DELAY_MS', 'Chu kỳ quét thông báo (ms)', 80 FROM DUAL UNION ALL
    SELECT 'mobile.notification.lookback-days', 'MOBILE', 'NUMBER', 'MOBILE_NOTI_LOOKBACK_DAYS', 'Chỉ xét đơn tạo trong N ngày gần đây', 90 FROM DUAL UNION ALL
    SELECT 'mobile.fcm.enabled', 'MOBILE', 'BOOLEAN', 'MOBILE_FCM_ENABLED', 'Bật push Firebase Cloud Messaging', 100 FROM DUAL UNION ALL
    SELECT 'mobile.fcm.project-id', 'MOBILE', 'TEXT', 'MOBILE_FCM_PROJECT_ID', 'Firebase project id', 110 FROM DUAL UNION ALL
    SELECT 'mobile.fcm.credentials-path', 'MOBILE', 'TEXT', 'MOBILE_FCM_CREDENTIALS', 'Đường dẫn file JSON service account Firebase', 120 FROM DUAL UNION ALL
    SELECT 'mobile.cors.allowed-origins', 'MOBILE', 'TEXT', 'MOBILE_CORS_ORIGINS', 'Origin được phép gọi /mobile/api (phân cách dấu phẩy)', 130 FROM DUAL
) S
ON (T.CONFIG_KEY = S.K)
WHEN MATCHED THEN UPDATE SET
    T.CONFIG_GROUP = S.G, T.VALUE_TYPE = S.VT, T.ENV_NAME = S.E,
    T.DESCRIPTION = NVL(T.DESCRIPTION, S.D), T.SORT_NO = S.S
WHEN NOT MATCHED THEN INSERT (
    CONFIG_KEY, CONFIG_VALUE, CONFIG_GROUP, VALUE_TYPE, ENV_NAME, DESCRIPTION, USE_YN, SORT_NO,
    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY
) VALUES (
    S.K, NULL, S.G, S.VT, S.E, S.D, 'Y', S.S, SYSDATE, 'SYSTEM', SYSDATE, 'SYSTEM'
);

COMMIT;

-- ============================================================================
-- MENU "Cấu hình hệ thống"
--   MENU_URL = /sys/appConfig/viewAppConfig  -> được map sang route Angular /view-app-config
--   trong MIGRATED_ROUTES (shell/app-shell.component.ts).
--   - Đặt cùng cấp (cùng menu cha, cùng DEPTH) với menu "Quản lý Menu" (/sys/menu/viewMenuList).
--   - SY_MENU_PARAM: tạo cho mọi công ty đang có menu "Quản lý Menu".
--   - SY_ROLE_RELATION: cấp quyền cho các role đang vào được "Quản lý Menu" (sau đó chỉnh ở màn hình Phân quyền nếu cần).
--   - Chạy lại an toàn: menu đã có (theo MENU_URL) thì chỉ bổ sung phần còn thiếu.
--   Lưu ý: API /sys/api/** chỉ ADMIN/SYS gọi được (SecurityConfig), role khác thấy menu cũng không tải được dữ liệu.
-- ============================================================================
DECLARE
    c_url      CONSTANT VARCHAR2(200) := '/sys/appConfig/viewAppConfig';
    c_ref_url  CONSTANT VARCHAR2(200) := '/sys/menu/viewMenuList';
    v_ref_no   VARCHAR2(20);
    v_parent   VARCHAR2(20);
    v_depth    NUMBER;
    v_order    NUMBER;
    v_menu_no  VARCHAR2(20);

    PROCEDURE add_name(p_lang VARCHAR2, p_content VARCHAR2) IS
    BEGIN
        INSERT INTO SY_GLOBAL_NAME (SEQ, NO, LANGUAGE, CONTENT, CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO)
        SELECT SY_GLOBAL_SEQ.NEXTVAL, v_menu_no, p_lang, p_content, SYSDATE, 'admin', SYSDATE, 'admin', 1, 0
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1 FROM SY_GLOBAL_NAME G WHERE G.NO = v_menu_no AND G.LANGUAGE = p_lang);
    END;
BEGIN
    -- Menu tham chiếu "Quản lý Menu"
    BEGIN
        SELECT MENU_NO, MENU_PARENT_NO, DEPTH
          INTO v_ref_no, v_parent, v_depth
          FROM (SELECT MENU_NO, MENU_PARENT_NO, DEPTH FROM SY_MENU
                 WHERE MENU_URL = c_ref_url AND ACTIVITY = 1 ORDER BY MENU_NO)
         WHERE ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Không tìm thấy menu ' || c_ref_url
                || ' - hãy tạo menu Cấu hình hệ thống bằng màn hình Quản lý Menu với URL ' || c_url);
    END;

    -- Menu đã tồn tại thì dùng lại
    BEGIN
        SELECT MENU_NO INTO v_menu_no
          FROM (SELECT MENU_NO FROM SY_MENU WHERE MENU_URL = c_url ORDER BY MENU_NO)
         WHERE ROWNUM = 1;
        UPDATE SY_MENU SET ACTIVITY = 1, UPDATE_DATE = SYSDATE, UPDATED_BY = 'admin' WHERE MENU_NO = v_menu_no;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            SELECT NVL(MAX(ORDERNO), 0) + 1 INTO v_order
              FROM SY_MENU
             WHERE (MENU_PARENT_NO = v_parent OR (v_parent IS NULL AND MENU_PARENT_NO IS NULL));
            SELECT TO_CHAR(SY_GLOBAL_NO_SEQ.NEXTVAL) INTO v_menu_no FROM DUAL;
            INSERT INTO SY_MENU (MENU_NO, MENU_PARENT_NO, MENU_CODE, MENU_IMG, DEPTH, MENU_URL,
                                 CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
            VALUES (v_menu_no, v_parent, 'SY_APP_CONFIG', 'bx bx-slider-alt', v_depth, c_url,
                    SYSDATE, 'admin', SYSDATE, 'admin', v_order, 1);
    END;

    -- Tên đa ngôn ngữ (GET_GLOBAL_NAME(MENU_NO, lang))
    add_name('vi', 'Cấu hình hệ thống');
    add_name('en', 'System Configuration');
    add_name('ko', '시스템 설정');
    add_name('zh', '系统配置');

    -- Gán menu cho các công ty đang dùng menu "Quản lý Menu"
    INSERT INTO SY_MENU_PARAM (PARAM_NO, MENU_NO, CPNY_ID, IS_CAN_BE_BUILD,
                               CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
    SELECT SY_MENU_PARAM_SEQ.NEXTVAL, v_menu_no, P.CPNY_ID, '0',
           SYSDATE, 'admin', SYSDATE, 'admin', 0, 1
      FROM (SELECT DISTINCT CPNY_ID FROM SY_MENU_PARAM WHERE MENU_NO = v_ref_no) P
     WHERE NOT EXISTS (SELECT 1 FROM SY_MENU_PARAM X WHERE X.MENU_NO = v_menu_no AND X.CPNY_ID = P.CPNY_ID);

    -- Cấp quyền cho các role đang vào được "Quản lý Menu"
    INSERT INTO SY_ROLE_RELATION (ROLE_NO, MENU_NO, SELECTR, INSERTR, UPDATER, DELETER,
                                  CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
    SELECT R.ROLE_NO, v_menu_no, 1, 1, 1, 1, SYSDATE, 'admin', SYSDATE, 'admin', 0, 1
      FROM (SELECT DISTINCT ROLE_NO FROM SY_ROLE_RELATION
             WHERE MENU_NO = v_ref_no AND ACTIVITY = 1 AND SELECTR = 1) R
     WHERE NOT EXISTS (SELECT 1 FROM SY_ROLE_RELATION X WHERE X.ROLE_NO = R.ROLE_NO AND X.MENU_NO = v_menu_no);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Menu Cấu hình hệ thống: MENU_NO = ' || v_menu_no || ', cha = ' || v_parent);
END;
/
