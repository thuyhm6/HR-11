-- =====================================================================================
-- Import thông tin đào tạo nhân viên từ docs/đào tạo lần 2.xlsx
-- Tổng 311 dòng, 3 lớp đào tạo:
--   - Writing Skills | 30/11/2024 - 30/11/2024 | 114 NV
--   - Writing Skills | 13/12/2024 - 13/12/2024 | 115 NV
--   - Positive thinking and motivation Skills | 19/07/2025 - 19/07/2025 | 82 NV
-- Hiển thị tại:
--   + Hồ sơ nhân viên (/hrm/empinfo/viewPersonalInfo) > Tab "Thông tin năng lực" > "Thông tin đào tạo"
--   + ESS: Thông tin đào tạo cá nhân (/ess/empinfo/essViewEmpEdu)
-- Mỗi (khóa học + ngày bắt đầu + ngày kết thúc) = 1 lớp: EDU_PLAN_MANAGER + EDU_BASIC_INFORMATION,
-- cùng tên khóa học dùng chung 1 EDU_COURSE_MANAGER (các lớp là các "kỳ" 1, 2... của khóa).
--
-- Chạy lại nhiều lần an toàn: khóa học / kế hoạch / lớp đã có thì dùng lại, học viên đã có trong lớp thì bỏ qua.
-- Chạy bằng SQL Developer: Run Script (F5), bật DBMS Output để xem kết quả.
-- =====================================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    -- ───────────── CẤU HÌNH (sửa nếu cần) ─────────────
    c_class_hour   CONSTANT VARCHAR2(10)  := '1';          -- số lượng thời lượng mỗi lớp
    c_class_unit   CONSTANT VARCHAR2(10)  := '1';          -- đơn vị: 2 = Tiếng, 0 = Tháng, 1 = Ngày
    c_train_addr   CONSTANT VARCHAR2(200) := NULL;         -- địa điểm đào tạo (nếu có)
    c_admin        CONSTANT VARCHAR2(50)  := 'admin';
    c_ip           CONSTANT VARCHAR2(50)  := 'IMPORT_SCRIPT';
    v_cpny_id      VARCHAR2(20)  := NULL;        -- NULL = lấy CPNY_ID của nhân viên đầu tiên tìm thấy
    v_diff_code    VARCHAR2(20)  := '14014481';  -- Chương trình đào tạo (con của 14014478): 14014481=SVP, 14014482=SLP, 14014483=SEP, 14014484=SGP
    v_type_code_cfg VARCHAR2(20) := NULL;        -- Loại hình đào tạo (con của v_diff_code); NULL = lấy mã đầu tiên
    v_form_code    VARCHAR2(20)  := NULL;        -- Hình thức đào tạo (con của 14014493); NULL = lấy mã đầu tiên

    -- ───────────── DỮ LIỆU EXCEL ─────────────
    TYPE r_row IS RECORD (empid VARCHAR2(20), course VARCHAR2(200), sdate DATE, edate DATE);
    TYPE t_rows IS TABLE OF r_row;
    v_rows t_rows := t_rows();

    -- ───────────── BIẾN XỬ LÝ ─────────────
    v_sysmana_no   EDU_SYSTEM_MANAGER.SYSMANA_NO%TYPE;
    v_type_code    VARCHAR2(20);
    v_type_no      EDU_SYSTEM_MANAGER.TRAIN_TYPE_NO%TYPE;
    v_course_no    EDU_COURSE_MANAGER.COURSE_NO%TYPE;
    v_course_num   EDU_COURSE_MANAGER.COURSE_NUMBER%TYPE;
    v_plan_no      EDU_PLAN_MANAGER.PLAN_NO%TYPE;
    v_basic_no     EDU_BASIC_INFORMATION.BASIC_NO%TYPE;
    v_period       NUMBER;
    v_prefix       VARCHAR2(10);
    v_max          VARCHAR2(100);
    v_local_name   HR_EMPLOYEE.LOCAL_NAME%TYPE;
    v_cnt          NUMBER;
    v_total        NUMBER;
    v_class_count  NUMBER;          -- số NV của lớp đang xử lý (TRAIN_PERSON_COUNT)
    v_empid        VARCHAR2(20);    -- biến scalar dùng trong câu SQL (không dùng v_rows(i).xxx / .COUNT trực tiếp)
    v_course       VARCHAR2(200);
    v_sdate        DATE;
    v_edate        DATE;
    v_prev_key     VARCHAR2(400) := '#';
    v_added        NUMBER := 0;
    v_skipped      NUMBER := 0;
    v_missing      NUMBER := 0;

    PROCEDURE add_row(p_emp VARCHAR2, p_course VARCHAR2, p_s DATE, p_e DATE) IS
    BEGIN
        v_rows.EXTEND;
        v_rows(v_rows.LAST).empid  := p_emp;
        v_rows(v_rows.LAST).course := p_course;
        v_rows(v_rows.LAST).sdate  := p_s;
        v_rows(v_rows.LAST).edate  := p_e;
    END;

    /** Bảo đảm có khóa học / kế hoạch / lớp cho (v_course, v_sdate, v_edate) → set v_course_no, v_plan_no, v_basic_no. */
    PROCEDURE ensure_class IS
    BEGIN
        -- Khóa học (EDU_COURSE_MANAGER) - dùng lại nếu đã có tên khóa học này
        BEGIN
            SELECT C.COURSE_NO, C.COURSE_NUMBER, C.SYSMANA_NO, C.TRAIN_TYPE_CODE, C.TRAIN_TYPE_NO
              INTO v_course_no, v_course_num, v_sysmana_no, v_type_code, v_type_no
              FROM EDU_COURSE_MANAGER C
              JOIN EDU_SYSTEM_MANAGER S ON S.SYSMANA_NO = C.SYSMANA_NO
             WHERE C.CPNY_ID = v_cpny_id
               AND C.ACTIVITY = '1'
               AND UPPER(TRIM(C.COURSE_NAME_CODE)) = UPPER(v_course)
               AND ROWNUM = 1;
            DBMS_OUTPUT.PUT_LINE('  Dùng lại khóa học COURSE_NO = ' || v_course_no || ' (' || v_course_num || ')');
        EXCEPTION WHEN NO_DATA_FOUND THEN
            -- Loại hình đào tạo (EDU_SYSTEM_MANAGER)
            v_type_code := v_type_code_cfg;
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
                DBMS_OUTPUT.PUT_LINE('  Dùng lại hệ thống đào tạo SYSMANA_NO = ' || v_sysmana_no);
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
                DBMS_OUTPUT.PUT_LINE('  Tạo hệ thống đào tạo SYSMANA_NO = ' || v_sysmana_no || ' (' || v_type_no || ')');
            END;

            SELECT MAX(COURSE_NUMBER) INTO v_max FROM EDU_COURSE_MANAGER
             WHERE CPNY_ID = v_cpny_id AND COURSE_NUMBER LIKE v_type_no || '-%';
            v_course_num := v_type_no || '-' || LPAD(NVL(TO_NUMBER(REGEXP_SUBSTR(v_max, '\d+$')), 0) + 1, 4, '0');

            INSERT INTO EDU_COURSE_MANAGER
                   (COURSE_NO, TRAIN_TYPE_CODE, COURSE_NAME_CODE, COURSE_NUMBER, REMARK, ACTIVITY,
                    CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, TRAIN_TYPE_NO, SYSMANA_NO)
            VALUES (EDU_COUR_MANA_SEQ.NEXTVAL, v_type_code, v_course, v_course_num, 'Import Excel', '1',
                    SYSDATE, c_admin, c_ip, v_cpny_id, v_type_no, v_sysmana_no)
            RETURNING COURSE_NO INTO v_course_no;
            DBMS_OUTPUT.PUT_LINE('  Tạo khóa học COURSE_NO = ' || v_course_no || ' (' || v_course_num || ')');
        END;

        -- Kế hoạch đào tạo (EDU_PLAN_MANAGER) - dùng lại nếu cùng khóa học + cùng ngày
        BEGIN
            SELECT PLAN_NO INTO v_plan_no FROM EDU_PLAN_MANAGER
             WHERE CPNY_ID = v_cpny_id AND ACTIVITY <> 0 AND COURSE_NO = v_course_no
               AND TRUNC(PLAN_STARTDATE) = v_sdate AND TRUNC(PLAN_ENDDATE) = v_edate
               AND ROWNUM = 1;
            DBMS_OUTPUT.PUT_LINE('  Dùng lại kế hoạch PLAN_NO = ' || v_plan_no);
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
            VALUES (v_plan_no, SUBSTR(v_type_no, 1, 4), v_type_code, v_course, v_sdate, v_edate,
                    c_class_hour, c_class_unit, TO_CHAR(v_period), v_form_code, '0', '0',
                    2,          -- 2 = kế hoạch đã được dùng cho lớp đào tạo (markPlanUsed)
                    SYSDATE, c_admin, c_ip, v_cpny_id,
                    c_train_addr, v_class_count, '0', '0', '0',
                    v_course_num, 'Import Excel', v_course_no);
            DBMS_OUTPUT.PUT_LINE('  Tạo kế hoạch PLAN_NO = ' || v_plan_no || ', kỳ ' || v_period);
        END;

        -- Lớp đào tạo thực tế (EDU_BASIC_INFORMATION)
        BEGIN
            SELECT BASIC_NO INTO v_basic_no FROM EDU_BASIC_INFORMATION
             WHERE PLAN_NO = v_plan_no AND ACTIVITY = '1' AND ROWNUM = 1;
            DBMS_OUTPUT.PUT_LINE('  Dùng lại lớp đào tạo BASIC_NO = ' || v_basic_no);
        EXCEPTION WHEN NO_DATA_FOUND THEN
            SELECT EDU_BASIC_INFOR_SEQ.NEXTVAL INTO v_basic_no FROM DUAL;
            INSERT INTO EDU_BASIC_INFORMATION
                   (BASIC_NO, PLAN_NO, TRAIN_TYPE_CODE, COURSE_NAME_CODE, TRAIN_FORM_CODE, TRAIN_ADDRESS,
                    IMPLE_START_DATE, IMPLE_END_DATE, IMPLE_CLASS_HOUR, IMPLE_CLASS_UNIT, TRAIN_CONTENT,
                    ACTIVITY, CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, PERIOD_TIME)
            SELECT v_basic_no, P.PLAN_NO, P.TRAIN_TYPE_CODE, P.COURSE_NAME_CODE, P.TRAIN_FORM_CODE, P.TRAIN_ADDRESS,
                   v_sdate, v_edate, P.CLASS_HOUR, P.CLASS_UNIT, v_course,
                   '1', SYSDATE, c_admin, c_ip, v_cpny_id, P.PERIOD_TIME
              FROM EDU_PLAN_MANAGER P
             WHERE P.PLAN_NO = v_plan_no;
            DBMS_OUTPUT.PUT_LINE('  Tạo lớp đào tạo BASIC_NO = ' || v_basic_no);
        END;
    END ensure_class;
BEGIN
    add_row('43170018', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Mạnh Hiệp
    add_row('43240522', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Khuyên
    add_row('43170047', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Đạt
    add_row('43200119', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Tuyền
    add_row('43230001', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đặng Thanh Huyền
    add_row('43180051', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Tiến Mạnh
    add_row('43190347', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Thị Mỹ Linh
    add_row('43190652', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Thị Cúc
    add_row('43190769', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Mỹ Oanh
    add_row('43200392', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Thị Bích Đào
    add_row('43210510', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Hiền
    add_row('43220021', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Mai
    add_row('43220037', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Bùi Thị Tươi
    add_row('43220402', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Toan
    add_row('43220446', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hà Thị Thùy Linh
    add_row('43220501', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Phan Thị Thúy
    add_row('43220514', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Phan Thị Ngân
    add_row('43220592', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lù Thị Huệ
    add_row('43220621', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Thị Minh Khuê
    add_row('43230069', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nông Thị Tọng
    add_row('43230147', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Văn Hiếu
    add_row('43230182', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Hiền
    add_row('43230232', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Huy Thành
    add_row('43170068', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Phùng Thị Chiên
    add_row('43180653', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Thị Anh
    add_row('43180430', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Thu Điệp
    add_row('43190770', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Ngô Thị Lan Anh
    add_row('43200467', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Huệ
    add_row('43170001', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Vũ Thị Thanh Hường
    add_row('43230242', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đặng Thị Hiền
    add_row('43181131', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Đăng Hoàng
    add_row('43181189', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Sứ
    add_row('43190630', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Văn Cương
    add_row('43240447', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Hiếu
    add_row('43190100', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Tiến Mạnh
    add_row('43190494', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Tạ Văn Thương
    add_row('43210581', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Trọng Chinh
    add_row('43170026', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Hạnh
    add_row('43170041', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Tuyến
    add_row('43170076', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Nhàn
    add_row('43190493', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đinh Thị Bích
    add_row('43190664', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Thu Hằng
    add_row('43220271', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đào Thị Loan
    add_row('43170064', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Bàng Văn Thắng
    add_row('43180450', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Giáp Văn Miền
    add_row('43181093', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Tiên
    add_row('43200249', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Mai Đông Hải
    add_row('43190639', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Chính
    add_row('43210002', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Hồng Quân
    add_row('43210126', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Quang Duy
    add_row('43220493', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Quỳnh
    add_row('43170034', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Sỹ Chung
    add_row('43170084', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Xuân Ngà
    add_row('43180089', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Vũ Đình Đại
    add_row('43180098', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Văn Hay
    add_row('43180269', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Đức Quang
    add_row('43180439', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Ý
    add_row('43190117', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Vui
    add_row('43190283', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Vũ Thị Chi
    add_row('43190439', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Sáng
    add_row('43190521', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Đức Phúc
    add_row('43200165', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Hưng
    add_row('43200196', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Cà Văn Chương
    add_row('43181389', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Vi Văn Thiều
    add_row('43181460', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Hiếu
    add_row('43190459', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lương Ngọc Chi
    add_row('43200381', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Hồng
    add_row('43210281', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Linh Văn Thắng
    add_row('43220548', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Văn Đến
    add_row('43180606', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Kiều Văn Thái
    add_row('43180651', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Thành
    add_row('43180866', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Mạnh Linh
    add_row('43181176', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đỗ Anh Tuấn
    add_row('43190297', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Phạm Minh Tân
    add_row('43200010', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Trọng Phúc
    add_row('43220588', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Ngọc Thắng
    add_row('43220633', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Liên
    add_row('43230224', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đàm Thành Ninh
    add_row('43180625', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thái Hưng
    add_row('43200362', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Tô Văn Sơn
    add_row('43220432', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đỗ Thị Thủy
    add_row('43180270', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Tạ Đăng Đức
    add_row('43190449', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Hương
    add_row('43200189', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đặng Hữu Cương
    add_row('43200289', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Nhung
    add_row('43200307', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Xuân Thao
    add_row('43170030', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Đăng Mạnh
    add_row('43200006', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Bá Khoa
    add_row('43200132', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Đình Cường
    add_row('43200288', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Phạm Văn Mạnh
    add_row('43210180', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Thân Văn Độ
    add_row('43190414', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đào Diệu Hằng
    add_row('43190942', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trương Thị Mai Hồng
    add_row('43220639', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Huệ
    add_row('43170021', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Thị Thơm
    add_row('43190692', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Hường
    add_row('43200244', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Thị Ngừng
    add_row('43210500', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Việt Chinh
    add_row('43220411', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Trang
    add_row('43230110', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Huệ
    add_row('43200152', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Chu Thị Tươi
    add_row('43200211', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Lê Thị Thanh Thủy
    add_row('43210348', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Kim Dung
    add_row('43220635', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Vũ Thị Huyền
    add_row('43230197', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Thanh Hải
    add_row('43240711', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Thúy Quỳnh
    add_row('43190381', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Hoàng Thị Chinh
    add_row('43190457', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Thị Lý
    add_row('43220199', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đào Thị Hồng Nhung
    add_row('43220251', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Trần Thị Quyên
    add_row('43180327', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Tô Thị Kim Duyên
    add_row('43181122', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Đỗ Thị Hồng Thanh
    add_row('43181204', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Đình San
    add_row('43210052', 'Writing Skills', DATE '2024-11-30', DATE '2024-11-30'); -- Nguyễn Văn Khánh
    add_row('43170019', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Hồng Mai
    add_row('43220056', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đoàn Thị Phương
    add_row('43230098', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lương Thị Ninh
    add_row('43230172', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Bùi Huyền Trang
    add_row('43230207', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Hân
    add_row('43180088', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Văn Hiệp
    add_row('43200279', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Thị Nhài
    add_row('43210540', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Lệ Quyên
    add_row('43230003', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Hương Ly
    add_row('43230206', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Hà Giang
    add_row('43240562', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Dương Trí Dũng
    add_row('43230233', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Cấn Thị Thanh Xuân
    add_row('43230235', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lê Thị Như Quỳnh
    add_row('43240002', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phạm Thị Nguyên
    add_row('43240003', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lương Thị Ly
    add_row('43240178', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Thị Chinh
    add_row('43240179', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Mai Loan Anh
    add_row('43240180', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Văn Xây
    add_row('43240223', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Quách Thị Hường
    add_row('43240264', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Kim Ngân
    add_row('43240265', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hà Thị Tâm
    add_row('43240371', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Tú
    add_row('43240372', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Chu Thị Mỹ Linh
    add_row('43240373', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đinh Thị Hiền
    add_row('43240374', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Kim Hòa
    add_row('43240656', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hoàng Thị Hoa
    add_row('43240660', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hà Văn Quý
    add_row('43190482', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Hiên
    add_row('43220387', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trịnh Thị Thanh Hằng
    add_row('43200162', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Minh Phương Dung
    add_row('43230116', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Như Ngọc
    add_row('43180052', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Ngọc Mai
    add_row('43181012', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Khuyên
    add_row('43240504', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lê Thị Hường
    add_row('43180049', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Mạnh Cường
    add_row('43180432', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Văn Quảng
    add_row('43230173', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lê Trường Sinh
    add_row('43240528', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thành Đạt
    add_row('43181465', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Chu Thị Phượng
    add_row('43180006', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đỗ Thị Ly
    add_row('43200264', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Quyên
    add_row('43210377', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Huế
    add_row('43220631', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Mạnh Cường
    add_row('43180285', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Phương Mai
    add_row('43180790', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Dung
    add_row('43180488', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Dưỡng
    add_row('43180739', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Thanh Thủy
    add_row('43180955', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trương Thị Ngọc Chi
    add_row('43181390', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Kim Học
    add_row('43200235', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phạm Thị Hợi
    add_row('43200239', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Hữu Quang
    add_row('43200308', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Hoàng Hải
    add_row('43200363', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Ngô Thị Nhung
    add_row('43220385', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Lâm
    add_row('43220619', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Vũ Hải Hoàng
    add_row('43240558', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Đức Sơn
    add_row('43240669', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đỗ Tuấn Anh
    add_row('43190460', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phạm Văn Bình
    add_row('43200001', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Bùi Thị Thanh
    add_row('43230109', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Hữu Đại
    add_row('43180990', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Ngân
    add_row('43181151', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lương Thị Quế
    add_row('43181345', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phan Văn Dưỡng
    add_row('43190244', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hoàng Trung Hiếu
    add_row('43210372', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Ưng Thị Nghi
    add_row('43210373', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Bùi Văn Pháp
    add_row('43210526', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Tuấn
    add_row('43220448', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Lê Văn Dũng
    add_row('43220630', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Tuấn
    add_row('43230099', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phạm Thị Rịu
    add_row('43230107', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nghiêm Trọng Lương
    add_row('43170055', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Loan
    add_row('43200248', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Vũ Đăng Quang
    add_row('43220315', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trịnh Duy Hữu
    add_row('43170033', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Phạm Đức Tín
    add_row('43190443', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Thiệp
    add_row('43200097', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Ngô Văn Ngọc
    add_row('43200283', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Vĩ
    add_row('43210515', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Vũ Quang Phương
    add_row('43220625', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Dương Đình Đại
    add_row('43230223', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Bùi Quang Lương
    add_row('43170012', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đinh Văn Toàn
    add_row('43190194', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đinh Văn Hưng
    add_row('43210277', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đồng Tuấn Anh
    add_row('43220640', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Quang Long
    add_row('43230161', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Giáp Văn Sơn
    add_row('43170011', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Danh Hậu
    add_row('43180893', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Tiến
    add_row('43190641', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Vũ Văn Giáp
    add_row('43181008', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Mai Thị Hương
    add_row('43210237', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đặng Thị Hằng
    add_row('43220629', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Yến
    add_row('43230018', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trần Thị Thanh Liêm
    add_row('43230221', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Mai Linh
    add_row('43200222', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Nguyệt
    add_row('43200242', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Chi
    add_row('43200251', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Lan
    add_row('43210059', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Vân
    add_row('43181387', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Vui
    add_row('43200176', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Nhang
    add_row('43230220', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Minh Phượng
    add_row('43240448', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Ngô Thị Hồng
    add_row('43170024', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Trương Văn Kỷ
    add_row('43170025', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Đào Thị Thùy Linh
    add_row('43170045', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Ngà
    add_row('43180942', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Thúy
    add_row('43220547', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Kim Huấn
    add_row('43200007', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Bách
    add_row('43210378', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Huyền
    add_row('43230160', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Cù Lê Ngọc
    add_row('43180668', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Thị Ngọc Thoa
    add_row('43180748', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Đức Anh
    add_row('43180783', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hứa Thị Hương
    add_row('43210492', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Hoàng Anh
    add_row('43220392', 'Writing Skills', DATE '2024-12-13', DATE '2024-12-13'); -- Nguyễn Văn Hinh
    add_row('43220056', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đoàn Thị Phương
    add_row('43230098', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Lương Thị Ninh
    add_row('43230172', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Bùi Huyền Trang
    add_row('43230207', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Hân
    add_row('43240522', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Thị Khuyên
    add_row('43250001', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thùy Dung
    add_row('43240562', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Dương Trí Dũng
    add_row('43240644', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Mai Quỳnh
    add_row('43250033', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Thùy
    add_row('43250118', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Kim Hoàn
    add_row('43170060', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Nhị
    add_row('43220387', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trịnh Thị Thanh Hằng
    add_row('43200467', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Huệ
    add_row('43230116', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Như Ngọc
    add_row('43230242', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đặng Thị Hiền
    add_row('43240504', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Lê Thị Hường
    add_row('43181189', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Sứ
    add_row('43230173', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Lê Trường Sinh
    add_row('43240404', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Kim Bình
    add_row('43190493', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đinh Thị Bích
    add_row('43200264', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Quyên
    add_row('43180006', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đỗ Thị Ly
    add_row('43181093', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Tiên
    add_row('43190475', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Thị Nguyệt
    add_row('43210238', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Thanh Thúy
    add_row('43210377', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Huế
    add_row('43220631', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Mạnh Cường
    add_row('43250061', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đặng Thị Phương Thảo
    add_row('43240726', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Vũ
    add_row('43170084', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Thị Xuân Ngà
    add_row('43180098', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Hoàng Văn Hay
    add_row('43180269', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Đức Quang
    add_row('43180955', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trương Thị Ngọc Chi
    add_row('43181390', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Kim Học
    add_row('43181414', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Tiến Chiến
    add_row('43190117', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Vui
    add_row('43200165', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Hưng
    add_row('43200235', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Phạm Thị Hợi
    add_row('43220385', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Lâm
    add_row('43240558', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Đức Sơn
    add_row('43181389', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Vi Văn Thiều
    add_row('43190459', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Lương Ngọc Chi
    add_row('43200381', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Hồng
    add_row('43210373', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Bùi Văn Pháp
    add_row('43210502', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Viết Hải
    add_row('43220588', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Ngọc Thắng
    add_row('43220630', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Tuấn
    add_row('43170055', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Loan
    add_row('43220432', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đỗ Thị Thủy
    add_row('43190443', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Thiệp
    add_row('43190449', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Hương
    add_row('43230223', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Bùi Quang Lương
    add_row('43240735', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đào Nhật Minh
    add_row('43200289', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Nhung
    add_row('43190194', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đinh Văn Hưng
    add_row('43210277', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đồng Tuấn Anh
    add_row('43220640', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Quang Long
    add_row('43250003', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Bá Kiên
    add_row('43190414', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Đào Diệu Hằng
    add_row('43190641', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Vũ Văn Giáp
    add_row('43190942', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trương Thị Mai Hồng
    add_row('43220639', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Thị Huệ
    add_row('43220411', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Trang
    add_row('43220562', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Thùy
    add_row('43230110', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Huệ
    add_row('43230221', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Mai Linh
    add_row('43250002', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Huyền Trang
    add_row('43200152', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Chu Thị Tươi
    add_row('43200222', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Nguyệt
    add_row('43240711', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Thị Thúy Quỳnh
    add_row('43230197', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Thanh Hải
    add_row('43230220', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Minh Phượng
    add_row('43240448', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Ngô Thị Hồng
    add_row('43190457', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Lý
    add_row('43190569', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Trần Quang Mạnh
    add_row('43190680', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Hoàng Thị Hiếu
    add_row('43180668', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Ngọc Thoa
    add_row('43180783', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Hứa Thị Hương
    add_row('43181204', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Đình San
    add_row('43210052', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Văn Khánh
    add_row('43210492', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Hoàng Anh
    add_row('43250103', 'Positive thinking and motivation Skills', DATE '2025-07-19', DATE '2025-07-19'); -- Nguyễn Thị Liên

    v_total := v_rows.COUNT;

    -- 1. Công ty
    IF v_cpny_id IS NULL THEN
        FOR i IN 1 .. v_total LOOP
            v_empid := v_rows(i).empid;
            BEGIN
                SELECT CPNY_ID INTO v_cpny_id FROM HR_EMPLOYEE WHERE EMPID = v_empid AND ROWNUM = 1;
                EXIT;
            EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
            END;
        END LOOP;
        IF v_cpny_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'Không tìm thấy nhân viên nào trong HR_EMPLOYEE.');
        END IF;
    END IF;
    DBMS_OUTPUT.PUT_LINE('CPNY_ID = ' || v_cpny_id);

    -- 2. Hình thức đào tạo
    IF v_form_code IS NULL THEN
        SELECT MIN(TO_CHAR(CODE_NO)) KEEP (DENSE_RANK FIRST ORDER BY ORDERNO, CODE_NO)
          INTO v_form_code
          FROM SY_CODE
         WHERE PARENT_CODE_NO = '14014493' AND ACTIVITY = 1;
    END IF;

    -- 3. Từng dòng Excel: sang lớp mới thì tạo/dùng lại khóa học - kế hoạch - lớp, rồi thêm học viên
    FOR i IN 1 .. v_total LOOP
        v_empid  := v_rows(i).empid;
        v_course := v_rows(i).course;
        v_sdate  := v_rows(i).sdate;
        v_edate  := v_rows(i).edate;

        IF v_course || '|' || TO_CHAR(v_sdate, 'YYYYMMDD') || '|' || TO_CHAR(v_edate, 'YYYYMMDD') <> v_prev_key THEN
            v_prev_key := v_course || '|' || TO_CHAR(v_sdate, 'YYYYMMDD') || '|' || TO_CHAR(v_edate, 'YYYYMMDD');
            v_class_count := 0;
            FOR j IN 1 .. v_total LOOP
                IF v_rows(j).course = v_course AND v_rows(j).sdate = v_sdate AND v_rows(j).edate = v_edate THEN
                    v_class_count := v_class_count + 1;
                END IF;
            END LOOP;
            DBMS_OUTPUT.PUT_LINE('== Lớp: ' || v_course || ' | ' || TO_CHAR(v_sdate, 'DD/MM/YYYY')
                                 || ' - ' || TO_CHAR(v_edate, 'DD/MM/YYYY') || ' | ' || v_class_count || ' NV');
            ensure_class;
        END IF;

        BEGIN
            SELECT LOCAL_NAME INTO v_local_name FROM HR_EMPLOYEE WHERE EMPID = v_empid AND ROWNUM = 1;

            SELECT COUNT(1) INTO v_cnt FROM EDU_FREE_EMPLOYEE
             WHERE BASIC_NO = v_basic_no AND EMPID = v_empid AND ACTIVITY = '1';

            IF v_cnt = 0 THEN
                INSERT INTO EDU_FREE_EMPLOYEE
                       (FREE_NO, EMPID, LOCAL_NAME, BASIC_NO, ACTIVITY, CREATE_DATE, CREATED_BY, CREATED_IP, CPNY_ID, FLAG)
                VALUES (EDU_FREE_EMP_SEQ.NEXTVAL, v_empid, v_local_name, v_basic_no, '1',
                        SYSDATE, c_admin, c_ip, v_cpny_id, '1');
                v_added := v_added + 1;
            ELSE
                v_skipped := v_skipped + 1;
            END IF;
        EXCEPTION WHEN NO_DATA_FOUND THEN
            v_missing := v_missing + 1;
            DBMS_OUTPUT.PUT_LINE('  [BỎ QUA] Không tìm thấy EMPID ' || v_empid || ' trong HR_EMPLOYEE');
        END;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('HOÀN TẤT: thêm ' || v_added || ', đã có ' || v_skipped
                         || ', không tìm thấy NV ' || v_missing || ' / tổng ' || v_total);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('LỖI - đã rollback: ' || SQLERRM);
        RAISE;
END;
/

-- ───────────── KIỂM TRA ─────────────
-- Số học viên theo từng lớp vừa import
SELECT C.COURSE_NAME_CODE AS COURSE_NAME, C.COURSE_NUMBER, P.PERIOD_TIME,
       TO_CHAR(B.IMPLE_START_DATE, 'DD/MM/YYYY') AS IMPLE_START_DATE,
       TO_CHAR(B.IMPLE_END_DATE, 'DD/MM/YYYY')   AS IMPLE_END_DATE,
       COUNT(F.EMPID) AS SO_HOC_VIEN
  FROM EDU_FREE_EMPLOYEE F, EDU_BASIC_INFORMATION B, EDU_PLAN_MANAGER P, EDU_COURSE_MANAGER C, EDU_SYSTEM_MANAGER S
 WHERE F.ACTIVITY = 1
   AND F.BASIC_NO = B.BASIC_NO
   AND B.PLAN_NO = P.PLAN_NO(+)
   AND P.COURSE_NO = C.COURSE_NO
   AND C.SYSMANA_NO = S.SYSMANA_NO
   AND C.COURSE_NAME_CODE IN ('Writing Skills', 'Positive thinking and motivation Skills')
 GROUP BY C.COURSE_NAME_CODE, C.COURSE_NUMBER, P.PERIOD_TIME, B.IMPLE_START_DATE, B.IMPLE_END_DATE
 ORDER BY B.IMPLE_START_DATE;
