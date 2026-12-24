CREATE OR REPLACE PROCEDURE PR_CALC_DAILY_ATTENDANCE(
    p_ar_month IN VARCHAR2 -- Tham số đầu vào: Tháng chấm công (VD: '202412')
)
IS
    v_sql_pivot      CLOB;           -- Chứa câu lệnh PIVOT động
    v_sql_insert     CLOB;           -- Chứa câu lệnh INSERT động
    v_col_list       CLOB;           -- Danh sách các cột ITEM_ID để insert
    v_pivot_clause   CLOB;           -- Mệnh đề FOR ... IN (...)
    v_count          NUMBER;         -- Biến đếm kiểm tra tồn tại cột
    v_item_col_name  VARCHAR2(50);   -- Tên cột sẽ tạo (ITEM_ID)
BEGIN
    -- =========================================================================
    -- BƯỚC 1: ĐỒNG BỘ CẤU TRÚC BẢNG (AUTO ADD COLUMN)
    -- =========================================================================
    -- Duyệt qua tất cả các loại công trong ar_item
    FOR r_item IN (SELECT DISTINCT ITEM_NO, ITEM_ID FROM ar_item WHERE ITEM_ID IS NOT NULL AND ACTIVITY = 1)
    LOOP
        -- Giả sử ITEM_ID là tên cột (VD: 'COL_DI_MUON').
        -- Nếu ITEM_ID là số, cần cẩn thận, nên ép kiểu hoặc thêm prefix.
        -- Ở đây tôi dùng trực tiếp ITEM_ID và bọc dấu "" để an toàn.
        v_item_col_name := r_item.ITEM_ID;

        -- Kiểm tra xem cột này đã tồn tại trong bảng ar_emp_day_total chưa
        SELECT COUNT(*)
        INTO v_count
        FROM user_tab_columns
        WHERE table_name = UPPER('ar_emp_day_total')
          AND column_name = UPPER(v_item_col_name);

        -- Nếu chưa tồn tại thì ALTER TABLE để thêm cột
        IF v_count = 0 THEN
            EXECUTE IMMEDIATE 'ALTER TABLE ar_emp_day_total ADD ("' || v_item_col_name || '" NUMBER(18, 2) DEFAULT 0)';
            DBMS_OUTPUT.PUT_LINE('Da them cot: ' || v_item_col_name);
        END IF;
    END LOOP;

    -- =========================================================================
    -- BƯỚC 2: CHUẨN BỊ DỮ LIỆU (DYNAMIC SQL GENERATION)
    -- =========================================================================

    -- 2.1 Xóa dữ liệu cũ của tháng này để tính toán lại
    DELETE FROM ar_emp_day_total WHERE AR_MONTH = p_ar_month;

    -- 2.2 Tạo danh sách cột cho mệnh đề INSERT và PIVOT
    -- Logic: PIVOT map ITEM_NO -> ITEM_ID (tên cột)
    SELECT
        LISTAGG('"' || ITEM_ID || '"', ',') WITHIN GROUP (ORDER BY ITEM_ID),
        LISTAGG('''' || ITEM_NO || ''' AS "' || ITEM_ID || '"', ',') WITHIN GROUP (ORDER BY ITEM_ID)
    INTO v_col_list, v_pivot_clause
    FROM ar_item
    WHERE ITEM_ID IS NOT NULL
      AND ACTIVITY = 1;

    -- =========================================================================
    -- BƯỚC 3: XÂY DỰNG VÀ THỰC THI CÂU LỆNH INSERT
    -- =========================================================================

    v_sql_insert := 'INSERT INTO ar_emp_day_total (
                        PERSON_ID,
                        EMPID,
                        CPNY_ID,
                        DATE_STR,
                        AR_MONTH,
                        DEPT_NO,
                        SHIFT_NO,
                        SHIFT_LENGTH,
                        STATUS_CODE, ' || v_col_list || '
                    )
                    SELECT
                        PERSON_ID,
                        EMPID,
                        CPNY_ID,
                        DATE_STR,
                        AR_MONTH_STR,
                        DEPTNO,
                        SHIFT_NO,
                        SHIFT_LENGTH,
                        STATUS_CODE, ' || v_col_list || '
                    FROM (
                        SELECT
                            H.PERSON_ID,
                            H.EMPID,
                            H.CPNY_ID,
                            H.DATE_STR,
                            D.AR_MONTH_STR,
                            H.DEPTNO,
                            MAX(D.SHIFT_NO) AS SHIFT_NO,
                            MAX(S.SHIFT_LENGTH) AS SHIFT_LENGTH,
                            MAX(D.STATUS_CODE) AS STATUS_CODE,
                            D.ITEM_NO,
                            NVL(CAST(D.QUANTITY AS NUMBER(18, 2)),0) AS QUANTITY
                        FROM hr_emp_history_status H
                        LEFT JOIN ar_detail_htsv D
                            ON H.PERSON_ID = D.PERSON_ID
                            AND H.DATE_STR = D.AR_DATE_STR
                        LEFT JOIN ar_shift010 S
                            ON D.SHIFT_NO = S.SHIFT_NO
                        WHERE D.AR_MONTH_STR = :p_month
                        GROUP BY H.PERSON_ID, H.EMPID, H.CPNY_ID, H.DATE_STR, D.AR_MONTH_STR, H.DEPTNO, D.ITEM_NO, D.QUANTITY
                    )
                    PIVOT (
                        -- [QUAN TRỌNG 2]: Dùng 0.00 thay vì 0 để Oracle hiểu là số thực
                        SUM(NVL(QUANTITY, 0.00))
                        FOR ITEM_NO IN (' || v_pivot_clause || ')
                    )';

    -- Debug: In câu lệnh ra để kiểm tra nếu cần
    -- DBMS_OUTPUT.PUT_LINE(SUBSTR(v_sql_insert, 1, 3000));

    -- 2.3 Thực thi
    EXECUTE IMMEDIATE v_sql_insert USING p_ar_month;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Tong hop du lieu thanh cong cho thang: ' || p_ar_month);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi xay ra: ' || SQLERRM);
        RAISE;
END;
/

