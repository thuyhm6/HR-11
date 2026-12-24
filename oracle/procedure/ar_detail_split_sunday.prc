CREATE OR REPLACE PROCEDURE AR_DETAIL_SPLIT_SUNDAY (
    IN_PERSON_ID    IN VARCHAR2,
    IN_AR_DATE_STR  IN VARCHAR2,
    IN_IN_TIME      IN DATE,
    IN_OUT_TIME     IN DATE
) IS

    -- Ca ngày: giờ bắt đầu ca, và mốc bắt đầu tính khi đến muộn
    c_day_start    CONSTANT NUMBER := 8/24;     -- 08:00
    c_day_resume   CONSTANT NUMBER := 13/24;    -- 13:00

    -- Gate về sớm (ca ngày chỉ dùng điều kiện "về sớm")
    c_w1_early     CONSTANT NUMBER := (12*60+10)/1440;   -- về trước 12:10
    c_w1_excl_from CONSTANT NUMBER := 8/24;
    c_w1_excl_to   CONSTANT NUMBER := (12*60+10)/1440;

    c_w2_early     CONSTANT NUMBER := 17.5/24;           -- về trước 17:30
    c_w2_excl_from CONSTANT NUMBER := 13/24;
    c_w2_excl_to   CONSTANT NUMBER := 20/24;

    -- Gate ca đêm (giữ cả điều kiện muộn và sớm)
    c_w3_late      CONSTANT NUMBER := 20/24;
    c_w3_early     CONSTANT NUMBER := 1 + 10/1440;
    c_w3_excl_from CONSTANT NUMBER := 20/24;
    c_w3_excl_to   CONSTANT NUMBER := 1 + 10/1440;

    c_w4_late      CONSTANT NUMBER := 1 + 1/24;
    c_w4_early     CONSTANT NUMBER := 1 + 5.5/24;
    c_w4_excl_from CONSTANT NUMBER := 1 + 1/24;
    c_w4_excl_to   CONSTANT NUMBER := 1 + 8/24;

BEGIN
    ----------------------------------------------------------------
    -- Bước A1: Xóa dòng ca ngày 90000298 không được tính tăng ca
    --   - đến muộn sau 13:00, hoặc
    --   - đến muộn sau 08:00 nhưng giờ ra không vượt quá 13:00
    --   (chỉ áp dụng cho dòng ca ngày: FROM_TIME gốc <= 08:00)
    ----------------------------------------------------------------
    DELETE FROM AR_DETAIL_TEMP t
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL != 90000425
      AND t.FROM_TIME <= TRUNC(t.FROM_TIME) + c_day_start
      AND ( IN_IN_TIME > TRUNC(t.FROM_TIME) + c_day_resume
            OR ( IN_IN_TIME > TRUNC(t.FROM_TIME) + c_day_start
                 AND LEAST(t.TO_TIME, IN_OUT_TIME) <= TRUNC(t.FROM_TIME) + c_day_resume ) );

    ----------------------------------------------------------------
    -- Bước A2: Đến muộn sau 08:00 (và không quá 13:00) -> tính từ 13:00
    --          QUANTITY tính lại từ 13:00 đến giờ ra
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET FROM_TIME = TRUNC(t.FROM_TIME) + c_day_resume,
        QUANTITY  = ROUND( ( LEAST(t.TO_TIME, IN_OUT_TIME)
                             - (TRUNC(t.FROM_TIME) + c_day_resume) ) * 24, 2 )
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL != 90000425
      AND t.FROM_TIME <= TRUNC(t.FROM_TIME) + c_day_start
      AND IN_IN_TIME > TRUNC(t.FROM_TIME) + c_day_start
      AND IN_IN_TIME <= TRUNC(t.FROM_TIME) + c_day_resume;

    ----------------------------------------------------------------
    -- Bước 0: Kẹp FROM_TIME/TO_TIME theo IN_IN_TIME/IN_OUT_TIME
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET FROM_TIME = CASE WHEN t.FROM_TIME <= IN_IN_TIME  THEN IN_IN_TIME  ELSE t.FROM_TIME END,
        TO_TIME   = CASE WHEN t.TO_TIME   >= IN_OUT_TIME THEN IN_OUT_TIME ELSE t.TO_TIME   END
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO IN ('90000298', '90000299')
      AND t.DATE_TYPE_REAL != 90000425
      AND (t.FROM_TIME <= IN_IN_TIME OR t.TO_TIME >= IN_OUT_TIME);

    ----------------------------------------------------------------
    -- Bước 0.5: ITEM_NO = 90000298
    --   W1/W2: chỉ xét "về sớm" (đến muộn đã xử lý ở A1/A2)
    --   W3: điều kiện "về sớm" chỉ áp dụng cho dòng bắt đầu từ 20:00 trở đi
    --       (ca ngày kéo dài FROM_TIME < 20:00 không bị trừ 20:00-00:10)
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET QUANTITY = GREATEST(0, t.QUANTITY
        - CASE WHEN IN_OUT_TIME < TRUNC(t.FROM_TIME) + c_w1_early
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w1_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w1_excl_from) ) * 24)
               ELSE 0 END
        - CASE WHEN IN_OUT_TIME < TRUNC(t.FROM_TIME) + c_w2_early
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w2_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w2_excl_from) ) * 24)
               ELSE 0 END
        - CASE WHEN ( IN_IN_TIME > TRUNC(t.FROM_TIME)+c_w3_late
                      OR ( IN_OUT_TIME < TRUNC(t.FROM_TIME)+c_w3_early
                           AND t.FROM_TIME >= TRUNC(t.FROM_TIME)+c_w3_late ) )
               THEN GREATEST(0, ( LEAST(t.TO_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_to)
                                   - GREATEST(t.FROM_TIME, TRUNC(t.FROM_TIME)+c_w3_excl_from) ) * 24)
               ELSE 0 END
        )
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000298'
      AND t.DATE_TYPE_REAL != 90000425;

    ----------------------------------------------------------------
    -- Bước 0.5: ITEM_NO = 90000299 (W3 + W4, giữ nguyên)
    ----------------------------------------------------------------
    UPDATE AR_DETAIL_TEMP t
    SET QUANTITY = GREATEST(0, t.QUANTITY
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
        )
    WHERE t.PERSON_ID = IN_PERSON_ID AND t.AR_DATE_STR = IN_AR_DATE_STR
      AND t.ITEM_NO = '90000299'
      AND t.DATE_TYPE_REAL != 90000425;

    -- Không COMMIT ở đây, để procedure cha quản lý transaction
    -- (AR_DETAIL_TEMP là bảng ON COMMIT DELETE ROWS)
END AR_DETAIL_SPLIT_SUNDAY;
/

