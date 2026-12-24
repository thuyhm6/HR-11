CREATE OR REPLACE PROCEDURE AR_DETAIL_MEAL_SPLIT_OT (
    P_PERSON_ID   IN VARCHAR2,   -- Bắt buộc: nhân viên cần xử lý
    P_AR_DATE_STR IN VARCHAR2    -- Bắt buộc: ngày cần xử lý
)
IS
    -- Mỗi dòng cấu hình = 1 "khối" quy tắc tách bữa ăn ca từ dữ liệu tăng ca.
    -- Muốn thêm/sửa quy tắc mới: chỉ cần thêm/sửa 1 dòng V_RULES(n) := ..., không cần đụng vào phần logic xử lý bên dưới.
    TYPE T_RULE IS RECORD (
        ITEM_NO_GOC        VARCHAR2(30),  -- ITEM_NO tăng ca gốc cần kiểm tra
        FROM_OP            VARCHAR2(2),   -- Toán tử so sánh FROM_TIME: '=' hoặc '<='
        FROM_TIME_STR      VARCHAR2(5),   -- Giá trị so sánh FROM_TIME, định dạng HH24:MI
        TO_TIME_STR        VARCHAR2(5),   -- Ngưỡng dưới TO_TIME (>=), định dạng HH24:MI
        QTY_MIN            NUMBER,        -- QUANTITY tối thiểu của dòng gốc
        ITEM_NO_MOI        VARCHAR2(30),  -- ITEM_NO của dòng mới (bữa ăn ca) cần thêm
        NEW_FROM_TIME_STR  VARCHAR2(5),   -- FROM_TIME của dòng mới, định dạng HH24:MI
        NEW_TO_TIME_STR    VARCHAR2(5),   -- TO_TIME của dòng mới, định dạng HH24:MI
        UPDATE_ORIGIN_FROM VARCHAR2(1)    -- 'Y' = dời FROM_TIME dòng gốc theo NEW_TO_TIME_STR; 'N' = chỉ trừ QUANTITY
    );
    TYPE T_RULE_TAB IS TABLE OF T_RULE INDEX BY PLS_INTEGER;
    V_RULES T_RULE_TAB;

    V_NEW_FROM_TIME DATE;
    V_NEW_TO_TIME   DATE;
    V_DUP_CNT       NUMBER;  -- Đếm số dòng trùng, dùng để tránh insert trùng

    -- Chuyển chuỗi 'HH24:MI' thành phân số ngày (fraction of day), giữ nguyên phần DATE của P_BASE_DATE
    FUNCTION F_TIME_ON_DATE(P_BASE_DATE DATE, P_HHMI VARCHAR2) RETURN DATE IS
    BEGIN
        RETURN TRUNC(P_BASE_DATE)
             + (TO_DATE(P_HHMI, 'HH24:MI') - TRUNC(TO_DATE(P_HHMI, 'HH24:MI')));
    END;

BEGIN
    -- ============================================================
    -- BẢNG CẤU HÌNH 7 QUY TẮC TÁCH BỮA ĂN CA
    -- ============================================================
    V_RULES(1) := T_RULE('90000295', '=',  '17:30', '20:00', 2, '80000237', '17:30', '18:00', 'Y');
    V_RULES(2) := T_RULE('90000298', '<=', '13:00', '20:00', 4, '14013804', '17:30', '18:00', 'N');
    V_RULES(3) := T_RULE('90000300', '<=', '13:00', '20:00', 4, '14013805', '17:30', '18:00', 'N');
    V_RULES(4) := T_RULE('90000296', '<=', '13:00', '20:00', 4, '14013804', '17:30', '18:00', 'N');
    V_RULES(5) := T_RULE('90000299', '<=', '05:30', '06:00', 0.5, '218126',   '05:30', '06:00', 'N');
    V_RULES(6) := T_RULE('90000296', '<=', '05:30', '06:00', 0.5, '14013804', '05:30', '06:00', 'N');
    V_RULES(7) := T_RULE('90000301', '<=', '05:30', '06:00', 0.5, '14013803', '05:30', '06:00', 'N');

    -- ============================================================
    -- VÒNG LẶP XỬ LÝ CHUNG CHO TẤT CẢ QUY TẮC
    -- ============================================================
    FOR I IN V_RULES.FIRST .. V_RULES.LAST LOOP

        FOR REC IN (
            SELECT *
            FROM AR_DETAIL_TEMP
            WHERE ITEM_NO      = V_RULES(I).ITEM_NO_GOC
              AND PERSON_ID    = P_PERSON_ID
              AND AR_DATE_STR  = P_AR_DATE_STR
              AND QUANTITY    >= V_RULES(I).QTY_MIN
              AND TO_CHAR(TO_TIME, 'HH24:MI') >= V_RULES(I).TO_TIME_STR
              AND (
                    (V_RULES(I).FROM_OP = '='  AND TO_CHAR(FROM_TIME, 'HH24:MI') =  V_RULES(I).FROM_TIME_STR)
                 OR (V_RULES(I).FROM_OP = '<=' AND TO_CHAR(FROM_TIME, 'HH24:MI') <= V_RULES(I).FROM_TIME_STR)
                  )
        ) LOOP

            V_NEW_FROM_TIME := F_TIME_ON_DATE(REC.FROM_TIME, V_RULES(I).NEW_FROM_TIME_STR);
            V_NEW_TO_TIME   := F_TIME_ON_DATE(REC.FROM_TIME, V_RULES(I).NEW_TO_TIME_STR);

            -- Tránh insert trùng nếu procedure được chạy nhiều lần
            -- (Oracle PL/SQL không hỗ trợ "IF NOT EXISTS(...)" trực tiếp như T-SQL,
            --  nên phải đếm số dòng rồi kiểm tra = 0)
            SELECT COUNT(*)
            INTO V_DUP_CNT
            FROM AR_DETAIL_TEMP
            WHERE PERSON_ID   = REC.PERSON_ID
              AND ITEM_NO     = V_RULES(I).ITEM_NO_MOI
              AND AR_DATE_STR = REC.AR_DATE_STR
              AND FROM_TIME   = V_NEW_FROM_TIME
              AND TO_TIME     = V_NEW_TO_TIME;

            IF V_DUP_CNT = 0 THEN

                -- 1. Thêm dòng mới (bữa ăn ca), QUANTITY cố định 0.5
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME,
                    SHIFT_NO, AR_DATE_STR, AR_MONTH_STR, QUANTITY,
                    LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE,
                    STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY,
                    ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL,
                    REC.PERSON_ID, V_RULES(I).ITEM_NO_MOI, V_NEW_FROM_TIME, V_NEW_TO_TIME,
                    REC.SHIFT_NO, REC.AR_DATE_STR, REC.AR_MONTH_STR, 0.5,
                    REC.LOCK_YN, REC.DATE_TYPE, REC.UNIT, REC.ITEM_TYPE,
                    REC.STATUS_CODE, REC.STATUS_NAME, REC.TEMP_QUANTITY,
                    SYSDATE, REC.CREATED_BY, SYSDATE, REC.UPDATED_BY,
                    REC.ACTIVITY, REC.ORDERNO, REC.DETAIL_TYPE, REC.DATE_TYPE_REAL
                );

                -- 2. Cập nhật dòng gốc: luôn trừ QUANTITY - 0.5;
                --    nếu UPDATE_ORIGIN_FROM = 'Y' thì dời thêm FROM_TIME sang NEW_TO_TIME_STR (như khối 1)
                UPDATE AR_DETAIL_TEMP
                SET QUANTITY    = REC.QUANTITY - 0.5,
                    FROM_TIME   = CASE WHEN V_RULES(I).UPDATE_ORIGIN_FROM = 'Y'
                                       THEN V_NEW_TO_TIME
                                       ELSE FROM_TIME END,
                    UPDATE_DATE = SYSDATE
                WHERE NO = REC.NO;

            END IF;

        END LOOP;

    END LOOP;

    -- Không COMMIT / ROLLBACK ở đây, để procedure gọi (cha) tự quản lý transaction.
    -- Nếu có lỗi, để lỗi tự động propagate ra ngoài cho procedure cha xử lý.

END AR_DETAIL_MEAL_SPLIT_OT;
/

