-- =====================================================================================
-- Import thông tin đào tạo nhân viên từ docs/đào tạo.xlsx
--   Khóa học : Problem-Solving Skills | Ngày: 18/07/2026 - 18/07/2026 | Số NV: 103
-- Hiển thị tại: Hồ sơ nhân viên (/hrm/empinfo/viewPersonalInfo) > Tab "Thông tin năng lực" > "Thông tin đào tạo"
--   (HrPersonalInfoViewMapper.selectTrainingList:
--    EDU_FREE_EMPLOYEE -> EDU_BASIC_INFORMATION -> EDU_PLAN_MANAGER -> EDU_COURSE_MANAGER -> EDU_SYSTEM_MANAGER)
--
-- Script chạy lại nhiều lần an toàn: bảng danh mục nào đã có thì dùng lại, nhân viên đã có trong lớp thì bỏ qua.
-- Chạy bằng SQL Developer / SQL*Plus (F5 - Run Script), xem kết quả ở DBMS Output.
-- =====================================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    -- ───────────── CẤU HÌNH (sửa nếu cần) ─────────────
    c_course_name  CONSTANT VARCHAR2(200) := 'Problem-Solving Skills';
    c_start_date   CONSTANT DATE          := DATE '2026-07-18';
    c_end_date     CONSTANT DATE          := DATE '2026-07-18';
    c_class_hour   CONSTANT VARCHAR2(10)  := '1';          -- số lượng thời lượng
    c_class_unit   CONSTANT VARCHAR2(10)  := '1';          -- đơn vị: 2 = Tiếng, 0 = Tháng, 1 = Ngày
    c_train_addr   CONSTANT VARCHAR2(200) := NULL;         -- địa điểm đào tạo (nếu có)
    c_admin        CONSTANT VARCHAR2(50)  := 'admin';
    c_ip           CONSTANT VARCHAR2(50)  := 'IMPORT_SCRIPT';
    v_cpny_id      VARCHAR2(20)  := NULL;        -- NULL = lấy CPNY_ID của nhân viên đầu tiên tìm thấy
    v_diff_code    VARCHAR2(20)  := '14014481';  -- Chương trình đào tạo (con của 14014478): 14014481=SVP, 14014482=SLP, 14014483=SEP, 14014484=SGP
    v_type_code    VARCHAR2(20)  := NULL;        -- Loại hình đào tạo (con của v_diff_code); NULL = lấy mã đầu tiên
    v_form_code    VARCHAR2(20)  := NULL;        -- Hình thức đào tạo (con của 14014493); NULL = lấy mã đầu tiên

    TYPE t_emp_list IS TABLE OF VARCHAR2(20);
    v_emps t_emp_list := t_emp_list(
    '43170019', -- Nguyễn Thị Hồng Mai
    '43230098', -- Lương Thị Ninh
    '43230172', -- Bùi Huyền Trang
    '43220056', -- Đoàn Thị Phương
    '43230207', -- Nguyễn Thị Hân
    '43240522', -- Trần Thị Khuyên
    '43200119', -- Nguyễn Thị Tuyền
    '43180574', -- Trịnh Thu Hà
    '43230206', -- Nguyễn Hà Giang
    '43240644', -- Nguyễn Thị Mai Quỳnh
    '43250118', -- Trần Kim Hoàn
    '43250297', -- Đinh Ngọc Ánh
    '43180653', -- Hoàng Thị Anh
    '43170060', -- Nguyễn Thị Nhị
    '43220387', -- Trịnh Thị Thanh Hằng
    '43180430', -- Trần Thị Thu Điệp
    '43190770', -- Ngô Thị Lan Anh
    '43260777', -- Vũ Thị Hồng
    '43180052', -- Nguyễn Ngọc Mai
    '43181012', -- Nguyễn Thị Khuyên
    '43240504', -- Lê Thị Hường
    '43181131', -- Nguyễn Đăng Hoàng
    '43190630', -- Hoàng Văn Cương
    '43250154', -- Nguyễn Văn Sáng
    '43170076', -- Nguyễn Thị Nhàn
    '43181465', -- Chu Thị Phượng
    '43190493', -- Đinh Thị Bích
    '43190664', -- Nguyễn Thị Thu Hằng
    '43200264', -- Nguyễn Thị Quyên
    '43210493', -- Trần Thị Linh
    '43220271', -- Đào Thị Loan
    '43180006', -- Đỗ Thị Ly
    '43190439', -- Nguyễn Văn Sáng
    '43190475', -- Trần Thị Nguyệt
    '43210238', -- Nguyễn Thị Thanh Thúy
    '43180285', -- Nguyễn Thị Phương Mai
    '43180790', -- Nguyễn Thị Dung
    '43190639', -- Nguyễn Thị Chính
    '43210002', -- Nguyễn Hồng Quân
    '43240726', -- Nguyễn Văn Vũ
    '43180089', -- Vũ Đình Đại
    '43180098', -- Hoàng Văn Hay
    '43180739', -- Nguyễn Thị Thanh Thủy
    '43200239', -- Nguyễn Hữu Quang
    '43220619', -- Vũ Hải Hoàng
    '43200165', -- Nguyễn Văn Hưng
    '43250142', -- Nguyễn Văn Mừng
    '43181389', -- Vi Văn Thiều
    '43210281', -- Linh Văn Thắng
    '43220548', -- Trần Văn Đến
    '43180606', -- Kiều Văn Thái
    '43180990', -- Nguyễn Thị Ngân
    '43181176', -- Đỗ Anh Tuấn
    '43210526', -- Nguyễn Văn Tuấn
    '43220588', -- Nguyễn Ngọc Thắng
    '43181345', -- Phan Văn Dưỡng
    '43200010', -- Trần Trọng Phúc
    '43210372', -- Ưng Thị Nghi
    '43220630', -- Nguyễn Văn Tuấn
    '43230099', -- Phạm Thị Rịu
    '43200097', -- Ngô Văn Ngọc
    '43200283', -- Nguyễn Văn Vĩ
    '43220625', -- Dương Đình Đại
    '43190449', -- Nguyễn Thị Hương
    '43200189', -- Đặng Hữu Cương
    '43200289', -- Nguyễn Thị Nhung
    '43200307', -- Trần Xuân Thao
    '43200132', -- Lê Đình Cường
    '43200288', -- Phạm Văn Mạnh
    '43210180', -- Thân Văn Độ
    '43190194', -- Đinh Văn Hưng
    '43220640', -- Trần Quang Long
    '43230161', -- Giáp Văn Sơn
    '43190641', -- Vũ Văn Giáp
    '43180893', -- Nguyễn Thị Tiến
    '43190414', -- Đào Diệu Hằng
    '43190942', -- Trương Thị Mai Hồng
    '43220639', -- Trần Thị Huệ
    '43181008', -- Mai Thị Hương
    '43200174', -- Nguyễn Thị Kim
    '43210237', -- Đặng Thị Hằng
    '43210500', -- Nguyễn Thị Việt Chinh
    '43230221', -- Nguyễn Mai Linh
    '43250002', -- Nguyễn Huyền Trang
    '43250329', -- Ong Thị Hằng
    '43190692', -- Nguyễn Thị Hường
    '43200242', -- Nguyễn Thị Chi
    '43220635', -- Vũ Thị Huyền
    '43230220', -- Nguyễn Thị Minh Phượng
    '43200176', -- Nguyễn Thị Nhang
    '43220534', -- Nguyễn Thị Tĩnh
    '43240448', -- Ngô Thị Hồng
    '43170025', -- Đào Thị Thùy Linh
    '43220547', -- Nguyễn Kim Huấn
    '43190457', -- Nguyễn Thị Lý
    '43181122', -- Đỗ Thị Hồng Thanh
    '43210378', -- Nguyễn Thị Huyền
    '43230160', -- Cù Lê Ngọc
    '43180748', -- Nguyễn Đức Anh
    '43181204', -- Nguyễn Đình San
    '43210492', -- Hoàng Anh
    '43250103', -- Nguyễn Thị Liên
    '43190443'  -- Nguyễn Thị Thiệp
    );

    -- ───────────── BIẾN XỬ LÝ ─────────────
    v_sysmana_no   EDU_SYSTEM_MANAGER.SYSMANA_NO%TYPE;
    v_type_no      EDU_SYSTEM_MANAGER.TRAIN_TYPE_NO%TYPE;
    v_course_no    EDU_COURSE_MANAGER.COURSE_NO%TYPE;
    v_course_num   EDU_COURSE_MANAGER.COURSE_NUMBER%TYPE;
    v_plan_no      EDU_PLAN_MANAGER.PLAN_NO%TYPE;
    v_period       NUMBER;
    v_basic_no     EDU_BASIC_INFORMATION.BASIC_NO%TYPE;
    v_prefix       VARCHAR2(10);
    v_max          VARCHAR2(100);
    v_local_name   HR_EMPLOYEE.LOCAL_NAME%TYPE;
    v_cnt          NUMBER;
    v_emp_count    NUMBER;
    v_added        NUMBER := 0;
    v_skipped      NUMBER := 0;
    v_missing      NUMBER := 0;
BEGIN
    v_emp_count := v_emps.COUNT;   -- .COUNT không dùng trực tiếp trong câu SQL được (ORA-00984)

    -- 1. Công ty
    IF v_cpny_id IS NULL THEN
        FOR i IN 1 .. v_emps.COUNT LOOP
            BEGIN
                SELECT CPNY_ID INTO v_cpny_id FROM HR_EMPLOYEE WHERE EMPID = v_emps(i) AND ROWNUM = 1;
                EXIT;
            EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
            END;
        END LOOP;
        IF v_cpny_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'Không tìm thấy nhân viên nào trong HR_EMPLOYEE.');
        END IF;
    END IF;
    DBMS_OUTPUT.PUT_LINE('CPNY_ID = ' || v_cpny_id);

    -- 2. Khóa học (EDU_COURSE_MANAGER) - dùng lại nếu đã có tên khóa học này
    BEGIN
        SELECT C.COURSE_NO, C.COURSE_NUMBER, C.SYSMANA_NO, C.TRAIN_TYPE_CODE, C.TRAIN_TYPE_NO
          INTO v_course_no, v_course_num, v_sysmana_no, v_type_code, v_type_no
          FROM EDU_COURSE_MANAGER C
          JOIN EDU_SYSTEM_MANAGER S ON S.SYSMANA_NO = C.SYSMANA_NO
         WHERE C.CPNY_ID = v_cpny_id
           AND C.ACTIVITY = '1'
           AND UPPER(TRIM(C.COURSE_NAME_CODE)) = UPPER(c_course_name)
           AND ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('Dùng lại khóa học COURSE_NO = ' || v_course_no || ' (' || v_course_num || ')');
    EXCEPTION WHEN NO_DATA_FOUND THEN
        -- 2a. Loại hình đào tạo (EDU_SYSTEM_MANAGER)
        IF v_type_code IS NULL THEN
            SELECT MIN(TO_CHAR(CODE_NO)) KEEP (DENSE_RANK FIRST ORDER BY ORDERNO, CODE_NO)
              INTO v_type_code
              FROM SY_CODE
             WHERE PARENT_CODE_NO = v_diff_code AND ACTIVITY = 1;
            IF v_type_code IS NULL THEN
                RAISE_APPLICATION_ERROR(-20002, 'Chương trình đào tạo ' || v_diff_code || ' chưa có loại hình con trong SY_CODE.');
            END IF;
        END IF;

        BEGIN
            SELECT SYSMANA_NO, TRAIN_TYPE_NO INTO v_sysmana_no, v_type_no
              FROM EDU_SYSTEM_MANAGER
             WHERE CPNY_ID = v_cpny_id AND ACTIVITY = '1'
               AND TRAIN_DIFF_CODE = v_diff_code AND TRAIN_TYPE_CODE = v_type_code
               AND ROWNUM = 1;
            DBMS_OUTPUT.PUT_LINE('Dùng lại hệ thống đào tạo SYSMANA_NO = ' || v_sysmana_no);
        EXCEPTION WHEN NO_DATA_FOUND THEN
            v_prefix := CASE v_diff_code WHEN '14014481' THEN 'SVP' WHEN '14014482' THEN 'SLP'
                                         WHEN '14014483' THEN 'SEP' WHEN '14014484' THEN 'SGP' ELSE '' END;
            SELECT MAX(TRAIN_TYPE_NO) INTO v_max FROM EDU_SYSTEM_MANAGER
             WHERE CPNY_ID = v_cpny_id AND TRAIN_DIFF_CODE = v_diff_code;
            v_type_no := v_prefix || LPAD(NVL(TO_NUMBER(REGEXP_SUBSTR(v_max, '\d+$')), 0) + 1, 6, '0');

            INSERT INTO EDU_SYSTEM_MANAGER
                   (SYSMANA_NO, TRAIN_DIFF_CODE, TRAIN_TYPE_CODE, TRAIN_TYPE_NO, REMARK, ACTIVITY,
                    CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID)
            VALUES (EDU_SYS_MANA_SEQ.NEXTVAL, v_diff_code, v_type_code, v_type_no, 'Import Excel', '1',
                    SYSDATE, c_admin, c_ip, v_cpny_id)
            RETURNING SYSMANA_NO INTO v_sysmana_no;
            DBMS_OUTPUT.PUT_LINE('Tạo hệ thống đào tạo SYSMANA_NO = ' || v_sysmana_no || ' (' || v_type_no || ')');
        END;

        -- 2b. Tạo khóa học
        SELECT MAX(COURSE_NUMBER) INTO v_max FROM EDU_COURSE_MANAGER
         WHERE CPNY_ID = v_cpny_id AND COURSE_NUMBER LIKE v_type_no || '-%';
        v_course_num := v_type_no || '-' || LPAD(NVL(TO_NUMBER(REGEXP_SUBSTR(v_max, '\d+$')), 0) + 1, 4, '0');

        INSERT INTO EDU_COURSE_MANAGER
               (COURSE_NO, TRAIN_TYPE_CODE, COURSE_NAME_CODE, COURSE_NUMBER, REMARK, ACTIVITY,
                CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, TRAIN_TYPE_NO, SYSMANA_NO)
        VALUES (EDU_COUR_MANA_SEQ.NEXTVAL, v_type_code, c_course_name, v_course_num, 'Import Excel', '1',
                SYSDATE, c_admin, c_ip, v_cpny_id, v_type_no, v_sysmana_no)
        RETURNING COURSE_NO INTO v_course_no;
        DBMS_OUTPUT.PUT_LINE('Tạo khóa học COURSE_NO = ' || v_course_no || ' (' || v_course_num || ')');
    END;

    -- 3. Hình thức đào tạo
    IF v_form_code IS NULL THEN
        SELECT MIN(TO_CHAR(CODE_NO)) KEEP (DENSE_RANK FIRST ORDER BY ORDERNO, CODE_NO)
          INTO v_form_code
          FROM SY_CODE
         WHERE PARENT_CODE_NO = '14014493' AND ACTIVITY = 1;
    END IF;

    -- 4. Kế hoạch đào tạo (EDU_PLAN_MANAGER) - dùng lại nếu cùng khóa học + cùng ngày
    BEGIN
        SELECT PLAN_NO INTO v_plan_no FROM EDU_PLAN_MANAGER
         WHERE CPNY_ID = v_cpny_id AND ACTIVITY <> 0 AND COURSE_NO = v_course_no
           AND TRUNC(PLAN_STARTDATE) = c_start_date AND TRUNC(PLAN_ENDDATE) = c_end_date
           AND ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('Dùng lại kế hoạch PLAN_NO = ' || v_plan_no);
    EXCEPTION WHEN NO_DATA_FOUND THEN
        SELECT NVL(MAX(TO_NUMBER(PERIOD_TIME)), 0) + 1 INTO v_period FROM EDU_PLAN_MANAGER
         WHERE CPNY_ID = v_cpny_id AND ACTIVITY <> 0 AND COURSE_NUMBER = v_course_num;
        SELECT EDU_PLAN_MANA_SEQ.NEXTVAL INTO v_plan_no FROM DUAL;

        INSERT INTO EDU_PLAN_MANAGER
               (PLAN_NO, TRAIN_DIFF_CODE, TRAIN_TYPE_CODE, COURSE_NAME_CODE, PLAN_STARTDATE, PLAN_ENDDATE,
                CLASS_HOUR, CLASS_UNIT, PERIOD_TIME, TRAIN_FORM_CODE, ISNOT_TEST, ISNOT_APPLY,
                ACTIVITY, CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID,
                TRAIN_ADDRESS, TRAIN_PERSON_COUNT, ISNOT_EVALUATE, ISNOT_REPORT, ISNOT_AGREEMENT,
                COURSE_NUMBER, TRAIN_PERSON_REMARK, COURSE_NO)
        VALUES (v_plan_no, SUBSTR(v_type_no, 1, 4), v_type_code, c_course_name, c_start_date, c_end_date,
                c_class_hour, c_class_unit, TO_CHAR(v_period), v_form_code, '0', '0',
                2,          -- 2 = kế hoạch đã được dùng cho lớp đào tạo (markPlanUsed)
                SYSDATE, c_admin, c_ip, v_cpny_id,
                c_train_addr, v_emp_count, '0', '0', '0',
                v_course_num, 'Import Excel', v_course_no);
        DBMS_OUTPUT.PUT_LINE('Tạo kế hoạch PLAN_NO = ' || v_plan_no || ', kỳ ' || v_period);
    END;

    -- 5. Thông tin lớp đào tạo thực tế (EDU_BASIC_INFORMATION)
    BEGIN
        SELECT BASIC_NO INTO v_basic_no FROM EDU_BASIC_INFORMATION
         WHERE PLAN_NO = v_plan_no AND ACTIVITY = '1' AND ROWNUM = 1;
        DBMS_OUTPUT.PUT_LINE('Dùng lại lớp đào tạo BASIC_NO = ' || v_basic_no);
    EXCEPTION WHEN NO_DATA_FOUND THEN
        SELECT EDU_BASIC_INFOR_SEQ.NEXTVAL INTO v_basic_no FROM DUAL;
        INSERT INTO EDU_BASIC_INFORMATION
               (BASIC_NO, PLAN_NO, TRAIN_TYPE_CODE, COURSE_NAME_CODE, TRAIN_FORM_CODE, TRAIN_ADDRESS,
                IMPLE_START_DATE, IMPLE_END_DATE, IMPLE_CLASS_HOUR, IMPLE_CLASS_UNIT, TRAIN_CONTENT,
                ACTIVITY, CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, PERIOD_TIME)
        SELECT v_basic_no, P.PLAN_NO, P.TRAIN_TYPE_CODE, P.COURSE_NAME_CODE, P.TRAIN_FORM_CODE, P.TRAIN_ADDRESS,
               c_start_date, c_end_date, P.CLASS_HOUR, P.CLASS_UNIT, c_course_name,
               '1', SYSDATE, c_admin, c_ip, v_cpny_id, P.PERIOD_TIME
          FROM EDU_PLAN_MANAGER P
         WHERE P.PLAN_NO = v_plan_no;
        DBMS_OUTPUT.PUT_LINE('Tạo lớp đào tạo BASIC_NO = ' || v_basic_no);
    END;

    -- 6. Học viên (EDU_FREE_EMPLOYEE) - FLAG 1 = học viên tham gia
    FOR i IN 1 .. v_emps.COUNT LOOP
        BEGIN
            SELECT LOCAL_NAME INTO v_local_name FROM HR_EMPLOYEE WHERE EMPID = v_emps(i) AND ROWNUM = 1;

            SELECT COUNT(1) INTO v_cnt FROM EDU_FREE_EMPLOYEE
             WHERE BASIC_NO = v_basic_no AND EMPID = v_emps(i) AND ACTIVITY = '1';

            IF v_cnt = 0 THEN
                INSERT INTO EDU_FREE_EMPLOYEE
                       (FREE_NO, EMPID, LOCAL_NAME, BASIC_NO, ACTIVITY, CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, FLAG)
                VALUES (EDU_FREE_EMP_SEQ.NEXTVAL, v_emps(i), v_local_name, v_basic_no, '1',
                        SYSDATE, c_admin, c_ip, v_cpny_id, '1');
                v_added := v_added + 1;
            ELSE
                v_skipped := v_skipped + 1;
            END IF;
        EXCEPTION WHEN NO_DATA_FOUND THEN
            v_missing := v_missing + 1;
            DBMS_OUTPUT.PUT_LINE('  [BỎ QUA] Không tìm thấy EMPID ' || v_emps(i) || ' trong HR_EMPLOYEE');
        END;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('HOÀN TẤT: thêm ' || v_added || ', đã có ' || v_skipped
                         || ', không tìm thấy NV ' || v_missing || ' / tổng ' || v_emps.COUNT);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('LỖI - đã rollback: ' || SQLERRM);
        RAISE;
END;
/

-- ───────────── KIỂM TRA ─────────────
-- Danh sách đã import (đúng query của tab "Thông tin đào tạo")
SELECT F.EMPID, F.LOCAL_NAME, C.COURSE_NAME_CODE AS COURSE_NAME,
       TO_CHAR(B.IMPLE_START_DATE, 'DD/MM/YYYY') AS IMPLE_START_DATE,
       TO_CHAR(B.IMPLE_END_DATE, 'DD/MM/YYYY')   AS IMPLE_END_DATE
  FROM EDU_FREE_EMPLOYEE F, EDU_BASIC_INFORMATION B, EDU_PLAN_MANAGER P, EDU_COURSE_MANAGER C, EDU_SYSTEM_MANAGER S
 WHERE F.ACTIVITY = 1
   AND F.BASIC_NO = B.BASIC_NO
   AND B.PLAN_NO = P.PLAN_NO(+)
   AND P.COURSE_NO = C.COURSE_NO
   AND C.SYSMANA_NO = S.SYSMANA_NO
   AND C.COURSE_NAME_CODE = 'Problem-Solving Skills'
   AND B.IMPLE_START_DATE = DATE '2026-07-18'
 ORDER BY F.EMPID;
