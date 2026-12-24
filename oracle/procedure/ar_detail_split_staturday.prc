CREATE OR REPLACE PROCEDURE AR_DETAIL_SPLIT_STATURDAY (
    IN_PERSON_ID    IN VARCHAR2,
    IN_AR_DATE_STR  IN VARCHAR2,
    IN_IN_TIME      IN DATE,
    IN_OUT_TIME     IN DATE
) IS

    -- Rule 1 (8h - 13:30, trừ giờ ăn trưa 12:10-13:00)
    c_start_h    CONSTANT NUMBER := 8/24;
    c_limit_h    CONSTANT NUMBER := 13.5/24;
    c_lunch_from CONSTANT NUMBER := (12*60+10)/1440;
    c_lunch_to   CONSTANT NUMBER := 13/24;

    -- Rule 2 (20h - 22h)
    c_start_h2   CONSTANT NUMBER := 20/24;
    c_end_h2     CONSTANT NUMBER := 22/24;
    c_r2_resume_night CONSTANT NUMBER := 1 + 6/24;   -- 06:00 (+1 ngày)

    -- Rule 3 (22h -> 0h10(+1), nghỉ, 1h(+1) -> 1h30(+1))
    c_start_h3       CONSTANT NUMBER := 22/24;
    c_splitA_end3    CONSTANT NUMBER := 1 + 10/1440;
    c_splitB_from3   CONSTANT NUMBER := 1 + 1/24;
    c_splitB_end3    CONSTANT NUMBER := 1 + 1.5/24;

    -- Rule 4 (bổ sung 0.5h khoảng 13:00-13:30)
    c_r4_from_min  CONSTANT NUMBER := (12*60+10)/1440;   -- 12:10
    c_r4_to_min    CONSTANT NUMBER := 17.5/24;             -- 17:30
    c_r4_ins_from  CONSTANT NUMBER := 13/24;                -- 13:00
    c_r4_ins_to    CONSTANT NUMBER := 13.5/24;               -- 13:30

    -- Rule 5 (bổ sung 0.5h khoảng 01:00-01:30 (+1 ngày))
    c_r5_from_min  CONSTANT NUMBER := 1 + 10/1440;          -- 00:10 (+1 ngày)
    c_r5_to_min    CONSTANT NUMBER := 1 + 5.5/24;            -- 05:30 (+1 ngày)
    c_r5_ins_from  CONSTANT NUMBER := 1 + 1/24;               -- 01:00 (+1 ngày)
    c_r5_ins_to    CONSTANT NUMBER := 1 + 1.5/24;              -- 01:30 (+1 ngày)

    -- Bước 0.5: Gate windows (check muộn/sớm dùng IN_IN_TIME/IN_OUT_TIME)
    c_w1_late  CONSTANT NUMBER := 8/24;
    c_w1_early CONSTANT NUMBER := (12*60+10)/1440;
    c_w1_excl_from CONSTANT NUMBER := 8/24;
    c_w1_excl_to   CONSTANT NUMBER := (12*60+10)/1440;

    c_w2_late  CONSTANT NUMBER := 13/24;
    c_w2_early CONSTANT NUMBER := 17.5/24;
    c_w2_excl_from CONSTANT NUMBER := 13/24;
    c_w2_excl_to   CONSTANT NUMBER := 20/24;

    c_w3_late  CONSTANT NUMBER := 20/24;
    c_w3_early CONSTANT NUMBER := 1 + 10/1440;
    c_w3_excl_from CONSTANT NUMBER := 20/24;
    c_w3_excl_to   CONSTANT NUMBER := 1 + 10/1440;

    c_w4_late  CONSTANT NUMBER := 1 + 1/24;
    c_w4_early CONSTANT NUMBER := 1 + 5.5/24;
    c_w4_excl_from CONSTANT NUMBER := 1 + 1/24;
    c_w4_excl_to   CONSTANT NUMBER := 1 + 8/24;

    CURSOR c_ot4 IS
        SELECT t.NO, t.PERSON_ID, t.ITEM_NO, t.FROM_TIME, t.TO_TIME,
               t.SHIFT_NO, t.AR_DATE_STR, t.AR_MONTH_STR,
               t.LOCK_YN, t.DATE_TYPE, t.UNIT, t.ITEM_TYPE, t.STATUS_CODE,
               t.STATUS_NAME, t.TEMP_QUANTITY, t.CREATED_BY, t.UPDATED_BY,
               t.ACTIVITY, t.ORDERNO, t.DETAIL_TYPE, t.DATE_TYPE_REAL, t.QUANTITY
        FROM AR_DETAIL_TEMP t
        WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
          AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = 90000425
          AND t.FROM_TIME >= TRUNC(t.FROM_TIME) + c_r4_from_min
          AND t.TO_TIME   >= TRUNC(t.FROM_TIME) + c_r4_to_min
          AND t.TO_TIME    < TRUNC(t.FROM_TIME) + 1;

    CURSOR c_ot1 IS
        SELECT t.NO, t.PERSON_ID, t.ITEM_NO, t.FROM_TIME, t.TO_TIME,
               t.SHIFT_NO, t.AR_DATE_STR, t.AR_MONTH_STR,
               t.LOCK_YN, t.DATE_TYPE, t.UNIT, t.ITEM_TYPE, t.STATUS_CODE,
               t.STATUS_NAME, t.TEMP_QUANTITY, t.CREATED_BY, t.UPDATED_BY,
               t.ACTIVITY, t.ORDERNO, t.DETAIL_TYPE, t.DATE_TYPE_REAL, t.QUANTITY
        FROM AR_DETAIL_TEMP t
        WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
          AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = 90000425
          AND t.FROM_TIME <= TRUNC(t.FROM_TIME) + c_r4_from_min
          AND t.TO_TIME    > TRUNC(t.FROM_TIME) + c_start_h;

    CURSOR c_ot2 IS
        SELECT t.NO, t.PERSON_ID, t.ITEM_NO, t.FROM_TIME, t.TO_TIME,
               t.SHIFT_NO, t.AR_DATE_STR, t.AR_MONTH_STR,
               t.LOCK_YN, t.DATE_TYPE, t.UNIT, t.ITEM_TYPE, t.STATUS_CODE,
               t.STATUS_NAME, t.TEMP_QUANTITY, t.CREATED_BY, t.UPDATED_BY,
               t.ACTIVITY, t.ORDERNO, t.DETAIL_TYPE, t.DATE_TYPE_REAL, t.QUANTITY
        FROM AR_DETAIL_TEMP t
        WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
          AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = 90000425
          AND t.FROM_TIME <= TRUNC(t.FROM_TIME) + c_start_h2
          AND t.TO_TIME   >= TRUNC(t.FROM_TIME) + c_end_h2;

    CURSOR c_ot5 IS
        SELECT t.NO, t.PERSON_ID, t.ITEM_NO, t.FROM_TIME, t.TO_TIME,
               t.SHIFT_NO, t.AR_DATE_STR, t.AR_MONTH_STR,
               t.LOCK_YN, t.DATE_TYPE, t.UNIT, t.ITEM_TYPE, t.STATUS_CODE,
               t.STATUS_NAME, t.TEMP_QUANTITY, t.CREATED_BY, t.UPDATED_BY,
               t.ACTIVITY, t.ORDERNO, t.DETAIL_TYPE, t.DATE_TYPE_REAL, t.QUANTITY
        FROM AR_DETAIL_TEMP t
        WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
          AND t.ITEM_NO = '90000299' AND t.DATE_TYPE_REAL = 90000425
          AND t.FROM_TIME >= TRUNC(t.FROM_TIME) + c_r5_from_min
          AND t.TO_TIME   >= TRUNC(t.FROM_TIME) + c_r5_to_min;

    CURSOR c_ot3 IS
        SELECT t.NO, t.PERSON_ID, t.ITEM_NO, t.FROM_TIME, t.TO_TIME,
               t.SHIFT_NO, t.AR_DATE_STR, t.AR_MONTH_STR,
               t.LOCK_YN, t.DATE_TYPE, t.UNIT, t.ITEM_TYPE, t.STATUS_CODE,
               t.STATUS_NAME, t.TEMP_QUANTITY, t.CREATED_BY, t.UPDATED_BY,
               t.ACTIVITY, t.ORDERNO, t.DETAIL_TYPE, t.DATE_TYPE_REAL, t.QUANTITY
        FROM AR_DETAIL_TEMP t
        WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
          AND t.ITEM_NO = '90000299' AND t.DATE_TYPE_REAL = 90000425
          AND t.FROM_TIME <= TRUNC(t.FROM_TIME) + c_start_h3;

    v_base_date       DATE;
    v_split_from      DATE;
    v_split_to        DATE;
    v_lunch_ov_h      NUMBER;
    v_split_qty       NUMBER;
    v_already_exists  NUMBER;

    v_splitA_from     DATE;
    v_splitA_to       DATE;
    v_splitA_qty      NUMBER;
    v_splitA_fired    BOOLEAN;

    v_splitB_from     DATE;
    v_splitB_to       DATE;
    v_splitB_qty      NUMBER;
    v_splitB_fired    BOOLEAN;
    v_rule5_covered   BOOLEAN;

    v_total_qty       NUMBER;
    v_new_from_time   DATE;

    v_gate            BOOLEAN;

BEGIN
    ----------------------------------------------------------------
    -- Bước 0: Kẹp FROM_TIME/TO_TIME theo IN_IN_TIME/IN_OUT_TIME
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET FROM_TIME = CASE WHEN t.FROM_TIME <= IN_IN_TIME  THEN IN_IN_TIME  ELSE t.FROM_TIME END,
        TO_TIME   = CASE WHEN t.TO_TIME   >= IN_OUT_TIME THEN IN_OUT_TIME ELSE t.TO_TIME   END
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO IN ('90000298', '90000299') AND t.DATE_TYPE_REAL = 90000425
      AND (t.FROM_TIME <= IN_IN_TIME OR t.TO_TIME >= IN_OUT_TIME);

    ----------------------------------------------------------------
    -- Bước 0.5: Loại trừ khoảng "đến muộn/về sớm" khỏi QUANTITY
    --           ITEM_NO = 90000298: W1 + W2 + W3
    --           *** ĐÃ SỬA W3: điều kiện "về sớm" chỉ áp dụng cho dòng
    --               bắt đầu từ 20:00 trở đi (ca đêm). Ca ngày kéo dài
    --               (FROM_TIME < 20:00) không bị trừ khoảng 20:00-00:10. ***
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET QUANTITY = t.QUANTITY
        - CASE WHEN (IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w1_late
                      OR IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w1_early)
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w1_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w1_excl_from) ) * 24)
               ELSE 0 END
        - CASE WHEN (IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w2_late
                      OR IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w2_early)
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w2_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w2_excl_from) ) * 24)
               ELSE 0 END
        - CASE WHEN ( IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w3_late
                      OR ( IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w3_early
                           AND t.FROM_TIME >= TRUNC(t.FROM_TIME)+c_w3_late ) )
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_from) ) * 24)
               ELSE 0 END
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = 90000425;

    ----------------------------------------------------------------
    -- Bước 0.5: ITEM_NO = 90000299: W3 + W4 (giữ nguyên)
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET QUANTITY = t.QUANTITY
        - CASE WHEN (IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w3_late
                      OR IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w3_early)
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_from) ) * 24)
               ELSE 0 END
        - CASE WHEN (IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w4_late
                      OR IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w4_early)
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w4_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w4_excl_from) ) * 24)
               ELSE 0 END
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000299' AND t.DATE_TYPE_REAL = 90000425;

    ----------------------------------------------------------------
    -- Bước 0.6: Xóa dòng 90000298 không hợp lệ
    --           (FROM_TIME đúng vào khung 20h nhưng TO_TIME chưa đạt 22h cùng ngày)
    ----------------------------------------------------------------
    DELETE FROM AR_DETAIL_TEMP t
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = 90000425
      AND t.FROM_TIME >= TRUNC(t.FROM_TIME) + c_start_h2
      AND t.TO_TIME    < TRUNC(t.FROM_TIME) + c_end_h2;

    ----------------------------------------------------------------
    -- Rule 4 (gate = W2)
    ----------------------------------------------------------------
    FOR r IN c_ot4 LOOP
        v_base_date := TRUNC(r.FROM_TIME);
        v_gate := (IN_IN_TIME > v_base_date + c_w2_late OR IN_OUT_TIME < v_base_date + c_w2_early);

        IF NOT v_gate THEN
            v_split_from := v_base_date + c_r4_ins_from;
            v_split_to   := v_base_date + c_r4_ins_to;
            v_split_qty  := 0.5;

            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278599' AND d2.FROM_TIME = v_split_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278599', v_split_from, v_split_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_split_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );
                UPDATE AR_DETAIL_TEMP SET QUANTITY = r.QUANTITY - v_split_qty WHERE NO = r.NO;
            END IF;
        END IF;
    END LOOP;

    ----------------------------------------------------------------
    -- Rule 1 (gate = W1) + nhánh bổ sung khi W1 vi phạm nhưng TO_TIME >= 17:30
    ----------------------------------------------------------------
    FOR r IN c_ot1 LOOP
        v_base_date := TRUNC(r.FROM_TIME);
        v_gate := (IN_IN_TIME > v_base_date + c_w1_late OR IN_OUT_TIME < v_base_date + c_w1_early);

        IF NOT v_gate THEN
            v_split_from := v_base_date + c_start_h;
            v_split_to   := LEAST(r.TO_TIME, v_base_date + c_limit_h);

            v_lunch_ov_h := GREATEST(0, ( LEAST(v_split_to, v_base_date + c_lunch_to)
                                           - GREATEST(v_split_from, v_base_date + c_lunch_from) ) * 24);
            v_split_qty := ROUND( (v_split_to - v_split_from) * 24 - v_lunch_ov_h, 2 );

            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278599' AND d2.FROM_TIME = v_split_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278599', v_split_from, v_split_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_split_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );
                UPDATE AR_DETAIL_TEMP SET FROM_TIME = v_split_to, QUANTITY = r.QUANTITY - v_split_qty WHERE NO = r.NO;
            END IF;

        ELSIF r.TO_TIME >= v_base_date + c_r4_to_min THEN
            v_split_from := v_base_date + c_r4_ins_from;   -- 13:00
            v_split_to   := v_base_date + c_r4_ins_to;     -- 13:30
            v_split_qty  := 0.5;

            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278599' AND d2.FROM_TIME = v_split_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278599', v_split_from, v_split_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_split_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );

                UPDATE AR_DETAIL_TEMP
                SET FROM_TIME = v_split_to,
                    QUANTITY  = FLOOR( (r.TO_TIME - v_split_to) * 24 * 4 ) / 4
                WHERE NO = r.NO;
            END IF;
        END IF;
    END LOOP;

    ----------------------------------------------------------------
    -- Rule 2 (gate = W3) — có rẽ nhánh xuyên đêm
    ----------------------------------------------------------------
    FOR r IN c_ot2 LOOP
        v_base_date := TRUNC(r.FROM_TIME);
        v_gate := (IN_IN_TIME > v_base_date + c_w3_late OR IN_OUT_TIME < v_base_date + c_w3_early);

        IF NOT v_gate THEN
            v_split_from := v_base_date + c_start_h2;
            v_split_to   := v_base_date + c_end_h2;
            v_split_qty  := 2;

            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278599' AND d2.FROM_TIME = v_split_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278599', v_split_from, v_split_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_split_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );

                IF r.TO_TIME >= v_base_date + 1 THEN
                    UPDATE AR_DETAIL_TEMP
                    SET FROM_TIME = v_base_date + c_r2_resume_night,
                        QUANTITY  = r.QUANTITY - v_split_qty
                    WHERE NO = r.NO;
                ELSE
                    UPDATE AR_DETAIL_TEMP
                    SET FROM_TIME = v_split_to,
                        QUANTITY  = r.QUANTITY - v_split_qty
                    WHERE NO = r.NO;
                END IF;
            END IF;
        END IF;
    END LOOP;

    ----------------------------------------------------------------
    -- Rule 5 (gate = W4)
    ----------------------------------------------------------------
    FOR r IN c_ot5 LOOP
        v_base_date := TRUNC(r.FROM_TIME);
        v_gate := (IN_IN_TIME > v_base_date + c_w4_late OR IN_OUT_TIME < v_base_date + c_w4_early);

        IF NOT v_gate THEN
            v_split_from := v_base_date + c_r5_ins_from;
            v_split_to   := v_base_date + c_r5_ins_to;
            v_split_qty  := 0.5;

            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278598' AND d2.FROM_TIME = v_split_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278598', v_split_from, v_split_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_split_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );
                UPDATE AR_DETAIL_TEMP SET QUANTITY = r.QUANTITY - v_split_qty WHERE NO = r.NO;
            END IF;
        END IF;
    END LOOP;

    ----------------------------------------------------------------
    -- Rule 3 (A gate = W3, B gate = W4, B loại trừ nếu trùng Rule 5)
    ----------------------------------------------------------------
    FOR r IN c_ot3 LOOP
        v_base_date := TRUNC(r.FROM_TIME);

        v_splitA_from := v_base_date + c_start_h3;
        v_splitA_to   := v_base_date + c_splitA_end3;
        v_splitA_qty  := ROUND( (v_splitA_to - v_splitA_from) * 24, 2 );
        v_splitA_fired := (r.TO_TIME >= v_splitA_to)
                           AND NOT (IN_IN_TIME > v_base_date + c_w3_late OR IN_OUT_TIME < v_base_date + c_w3_early);

        v_rule5_covered := (r.FROM_TIME >= v_base_date + c_r5_from_min
                             AND r.TO_TIME >= v_base_date + c_r5_to_min);

        v_splitB_from := v_base_date + c_splitB_from3;
        v_splitB_to   := v_base_date + c_splitB_end3;
        v_splitB_qty  := ROUND( (v_splitB_to - v_splitB_from) * 24, 2 );
        v_splitB_fired := (r.TO_TIME >= v_splitB_to)
                           AND NOT (IN_IN_TIME > v_base_date + c_w4_late OR IN_OUT_TIME < v_base_date + c_w4_early)
                           AND NOT v_rule5_covered;

        v_total_qty     := 0;
        v_new_from_time := NULL;

        IF v_splitA_fired THEN
            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278598' AND d2.FROM_TIME = v_splitA_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278598', v_splitA_from, v_splitA_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_splitA_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );
            END IF;
            v_total_qty     := v_total_qty + v_splitA_qty;
            v_new_from_time := v_splitA_to;
        END IF;

        IF v_splitB_fired THEN
            SELECT COUNT(1) INTO v_already_exists FROM AR_DETAIL_TEMP d2
            WHERE d2.PERSON_ID = r.PERSON_ID AND d2.AR_DATE_STR = r.AR_DATE_STR
              AND d2.ITEM_NO = '278598' AND d2.FROM_TIME = v_splitB_from;

            IF v_already_exists = 0 THEN
                INSERT INTO AR_DETAIL_TEMP (
                    NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, AR_MONTH_STR,
                    QUANTITY, LOCK_YN, DATE_TYPE, UNIT, ITEM_TYPE, STATUS_CODE, STATUS_NAME, TEMP_QUANTITY,
                    CREATE_DATE, CREATED_BY, UPDATE_DATE, UPDATED_BY, ACTIVITY, ORDERNO, DETAIL_TYPE, DATE_TYPE_REAL
                ) VALUES (
                    AR_DETAIL_TEMP_SEQ.NEXTVAL, r.PERSON_ID, '278598', v_splitB_from, v_splitB_to,
                    r.SHIFT_NO, r.AR_DATE_STR, r.AR_MONTH_STR, v_splitB_qty, r.LOCK_YN, r.DATE_TYPE,
                    r.UNIT, r.ITEM_TYPE, r.STATUS_CODE, r.STATUS_NAME, r.TEMP_QUANTITY,
                    SYSDATE, r.CREATED_BY, SYSDATE, r.UPDATED_BY, r.ACTIVITY, r.ORDERNO, r.DETAIL_TYPE, r.DATE_TYPE_REAL
                );
            END IF;
            v_total_qty     := v_total_qty + v_splitB_qty;
            v_new_from_time := v_splitB_to;
        END IF;

        IF v_new_from_time IS NOT NULL THEN
            UPDATE AR_DETAIL_TEMP SET FROM_TIME = v_new_from_time, QUANTITY = r.QUANTITY - v_total_qty
            WHERE NO = r.NO;
        END IF;
    END LOOP;

    -- Không COMMIT ở đây, để procedure cha quản lý transaction
END AR_DETAIL_SPLIT_STATURDAY;
/

