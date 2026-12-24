-- ============================================================================
-- Trang "Cam kết tuân thủ" (Angular route /compliance-info, xem ComplianceInfoComponent + HrComplianceController)
--   Phần 1: tạo bảng HR_COMPLIANCE + sequence (chỉ chạy 1 lần).
--   Phần 2: thêm menu /hrm/empinfo/ComplianceSearch ngay sau menu /hrm/empinfo/punishmentSearch, gán công ty và
--           cấp quyền cho các role đang vào được menu Kỷ luật (chạy lại an toàn, chỉ bổ sung phần còn thiếu).
-- ============================================================================
CREATE TABLE HR_COMPLIANCE (
    COMPLIANCE_NO       NUMBER              NOT NULL,
    PERSON_ID           VARCHAR2(30)        NOT NULL,
    COMPLIANCE_CONTENT  VARCHAR2(500)       NOT NULL,   -- nội dung cam kết
    SIGNED_DATE         DATE                NOT NULL,   -- ngày xác nhận
    REMARKS             VARCHAR2(1000),
    ACTIVITY            NUMBER DEFAULT 1    NOT NULL,   -- 1: đang dùng, 0: đã xóa
    CREATE_DATE         DATE,
    CREATED_BY          VARCHAR2(30),
    CREATED_IP          VARCHAR2(60),
    UPDATE_DATE         DATE,
    UPDATED_BY          VARCHAR2(30),
    UPDATED_IP          VARCHAR2(60),
    CONSTRAINT PK_HR_COMPLIANCE PRIMARY KEY (COMPLIANCE_NO)
);
CREATE INDEX IDX_HR_COMPLIANCE_PERSON ON HR_COMPLIANCE (PERSON_ID);
CREATE SEQUENCE HR_COMPLIANCE_SEQ START WITH 1 INCREMENT BY 1 NOCACHE;
COMMENT ON TABLE HR_COMPLIANCE IS 'Cam kết tuân thủ của nhân viên';

-- ===== Phần 2: menu =====
SET SERVEROUTPUT ON;

DECLARE
    c_url      CONSTANT VARCHAR2(200) := '/hrm/empinfo/ComplianceSearch';
    c_ref_url  CONSTANT VARCHAR2(200) := '/hrm/empinfo/punishmentSearch';
    v_ref_no   VARCHAR2(20);
    v_parent   VARCHAR2(20);
    v_depth    NUMBER;
    v_order    NUMBER;
    v_menu_no  VARCHAR2(20);
    v_code     VARCHAR2(50) := 'HR_COMPLIANCE';

    PROCEDURE add_name(p_lang VARCHAR2, p_content VARCHAR2) IS
    BEGIN
        INSERT INTO SY_GLOBAL_NAME (SEQ, NO, LANGUAGE, CONTENT, CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO)
        SELECT SY_GLOBAL_SEQ.NEXTVAL, v_menu_no, p_lang, p_content, SYSDATE, 'admin', SYSDATE, 'admin', 1, 0
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1 FROM SY_GLOBAL_NAME G WHERE G.NO = v_menu_no AND G.LANGUAGE = p_lang);
    END;
BEGIN
    -- 1. Menu tham chiếu (ngang hàng)
    BEGIN
        SELECT MENU_NO, MENU_PARENT_NO, DEPTH, ORDERNO
          INTO v_ref_no, v_parent, v_depth, v_order
          FROM (SELECT MENU_NO, MENU_PARENT_NO, DEPTH, ORDERNO FROM SY_MENU
                 WHERE MENU_URL LIKE c_ref_url || '%' AND ACTIVITY = 1 ORDER BY MENU_NO)
         WHERE ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'Không tìm thấy menu ' || c_ref_url);
    END;

    -- 2. Menu đã tồn tại thì dùng lại, chuẩn hóa URL
    BEGIN
        SELECT MENU_NO INTO v_menu_no
          FROM (SELECT MENU_NO FROM SY_MENU WHERE MENU_URL LIKE c_url || '%' ORDER BY MENU_NO)
         WHERE ROWNUM = 1;
        UPDATE SY_MENU
           SET ACTIVITY = 1, MENU_URL = c_url, UPDATE_DATE = SYSDATE, UPDATED_BY = 'admin'
         WHERE MENU_NO = v_menu_no;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN

            -- Chèn ngay sau menu tham chiếu: đẩy các menu cùng cấp phía sau xuống 1
            v_order := NVL(v_order, 0) + 1;
            UPDATE SY_MENU
               SET ORDERNO = ORDERNO + 1
             WHERE (MENU_PARENT_NO = v_parent OR (v_parent IS NULL AND MENU_PARENT_NO IS NULL))
               AND ORDERNO >= v_order;

            SELECT TO_CHAR(SY_GLOBAL_NO_SEQ.NEXTVAL) INTO v_menu_no FROM DUAL;
            INSERT INTO SY_MENU (MENU_NO, MENU_PARENT_NO, MENU_CODE, MENU_IMG, DEPTH, MENU_URL,
                                 CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
            VALUES (v_menu_no, v_parent, v_code, NULL, v_depth, c_url,
                    SYSDATE, 'admin', SYSDATE, 'admin', v_order, 1);
    END;

    -- 3. Tên đa ngôn ngữ (GET_GLOBAL_NAME(MENU_NO, lang))
    add_name('vi', 'Cam kết tuân thủ');
    add_name('en', 'Compliance');
    add_name('ko', '준수 서약');
    add_name('zh', '合规承诺');

    -- 4. Gán menu cho các công ty đang dùng menu tham chiếu
    INSERT INTO SY_MENU_PARAM (PARAM_NO, MENU_NO, CPNY_ID, IS_CAN_BE_BUILD,
                               CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
    SELECT SY_MENU_PARAM_SEQ.NEXTVAL, v_menu_no, P.CPNY_ID, '0',
           SYSDATE, 'admin', SYSDATE, 'admin', 0, 1
      FROM (SELECT DISTINCT CPNY_ID FROM SY_MENU_PARAM WHERE MENU_NO = v_ref_no) P
     WHERE NOT EXISTS (SELECT 1 FROM SY_MENU_PARAM X WHERE X.MENU_NO = v_menu_no AND X.CPNY_ID = P.CPNY_ID);

    -- 5. Phân quyền: các role đang vào được menu tham chiếu (giữ nguyên quyền thêm/sửa/xóa của role đó)
    INSERT INTO SY_ROLE_RELATION (ROLE_NO, MENU_NO, SELECTR, INSERTR, UPDATER, DELETER,
                                  CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ORDERNO, ACTIVITY)
    SELECT R.ROLE_NO, v_menu_no, 1, R.INSERTR, R.UPDATER, R.DELETER,
           SYSDATE, 'admin', SYSDATE, 'admin', 0, 1
      FROM (SELECT ROLE_NO, MAX(INSERTR) INSERTR, MAX(UPDATER) UPDATER, MAX(DELETER) DELETER
              FROM SY_ROLE_RELATION
             WHERE MENU_NO = v_ref_no AND ACTIVITY = 1 AND SELECTR = 1
             GROUP BY ROLE_NO) R
     WHERE NOT EXISTS (SELECT 1 FROM SY_ROLE_RELATION X WHERE X.ROLE_NO = R.ROLE_NO AND X.MENU_NO = v_menu_no);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Menu Cam kết tuân thủ: MENU_NO = ' || v_menu_no || ', MENU_CODE = ' || v_code
        || ', cha = ' || v_parent || ', DEPTH = ' || v_depth || ', ORDERNO = ' || v_order);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Kiểm tra sau khi chạy
SELECT M.MENU_NO, M.MENU_PARENT_NO, M.MENU_CODE, M.DEPTH, M.ORDERNO, M.MENU_URL,
       GET_GLOBAL_NAME(M.MENU_NO, 'vi') AS MENU_NAME
  FROM SY_MENU M
 WHERE M.MENU_URL IN ('/hrm/empinfo/ComplianceSearch',
                      '/hrm/empinfo/punishmentSearch');

SELECT RR.ROLE_NO, RR.SELECTR, RR.INSERTR, RR.UPDATER, RR.DELETER
  FROM SY_ROLE_RELATION RR
 WHERE RR.MENU_NO = (SELECT MENU_NO FROM SY_MENU WHERE MENU_URL = '/hrm/empinfo/ComplianceSearch' AND ROWNUM = 1);
