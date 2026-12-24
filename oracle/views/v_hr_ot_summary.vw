CREATE OR REPLACE FORCE VIEW V_HR_OT_SUMMARY AS
WITH ot_detail AS (
    SELECT
        d.PK_NO,
        d.PERSON_ID,
        d.AR_DATE_STR,
        TO_DATE(d.AR_DATE_STR,'YYYY/MM/DD') AS AR_DATE,           -- ngày tăng ca (DATE) - dùng để lọc khoảng ngày
        d.AR_MONTH_STR,                                            -- kỳ lương, vd '202607' = 2026/06/25 - 2026/07/24
        SUBSTR(d.AR_MONTH_STR,1,4) AS AR_YEAR,                      -- năm theo kỳ lương
        TO_CHAR(TO_DATE(d.AR_DATE_STR,'YYYY/MM/DD'),'YYYYMM') AS REAL_CAL_MONTH,  -- THÁNG DƯƠNG LỊCH THỰC -> ngưỡng 40h/tháng
        TO_CHAR(TO_DATE(d.AR_DATE_STR,'YYYY/MM/DD'),'YYYY')   AS REAL_CAL_YEAR,   -- NĂM DƯƠNG LỊCH THỰC  -> ngưỡng 300h/năm
        d.ITEM_NO,
        d.DATE_TYPE_REAL,
        d.QUANTITY,
        CASE
            WHEN d.STATUS_CODE IN ('10414','10416') THEN 'OFFICIAL'
            WHEN d.STATUS_CODE = '10420'             THEN 'PROBATION'
            ELSE 'OTHER'
        END AS EMP_STATUS_GROUP
    FROM AR_DETAIL_HTSV d
    WHERE d.ITEM_NO IN ('90000295','90000296','90000297','90000298',
                         '90000299','90000300','90000301')
      AND d.QUANTITY IS NOT NULL
),
-- Với ITEM_NO 90000298/90000299, DATE_TYPE_REAL = '90000425' là TĂNG CA
-- THỨ 7 -> mã hoá lại thành 'SAT298'/'SAT299'; còn lại là CUỐI TUẦN (giữ
-- nguyên mã). Các bước sau dùng ITEM_NO đã mã hoá lại làm khoá phân loại.
ot_type AS (
    SELECT
        t.PK_NO, t.PERSON_ID, t.AR_DATE_STR, t.AR_DATE, t.AR_MONTH_STR, t.AR_YEAR,
        t.REAL_CAL_MONTH, t.REAL_CAL_YEAR, t.QUANTITY, t.EMP_STATUS_GROUP,
        CASE
            WHEN t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = '90000425' THEN 'SAT298'
            WHEN t.ITEM_NO = '90000299' AND t.DATE_TYPE_REAL = '90000425' THEN 'SAT299'
            ELSE t.ITEM_NO
        END AS ITEM_NO,
        CASE
            WHEN t.ITEM_NO = '90000295' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\006E\0067\00E0\0079\0020\0074\0068\01B0\1EDD\006E\0067\0020\0031\0035\0030\0025')
            WHEN t.ITEM_NO = '90000296' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\006E\0067\00E0\0079\0020\0074\0068\01B0\1EDD\006E\0067\0020\0032\0030\0030\0025')
            WHEN t.ITEM_NO = '90000297' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\006E\0067\00E0\0079\0020\0074\0068\01B0\1EDD\006E\0067\0020\0032\0031\0030\0025')
            WHEN t.ITEM_NO = '90000298' AND t.DATE_TYPE_REAL = '90000425' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\0074\0068\1EE9\0020\0037\0020\0032\0030\0030\0025')
            WHEN t.ITEM_NO = '90000298' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\0063\0075\1ED1\0069\0020\0074\0075\1EA7\006E\0020\0032\0030\0030\0025')
            WHEN t.ITEM_NO = '90000299' AND t.DATE_TYPE_REAL = '90000425' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\0074\0068\1EE9\0020\0037\0020\0032\0037\0030\0025')
            WHEN t.ITEM_NO = '90000299' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\0063\0075\1ED1\0069\0020\0074\0075\1EA7\006E\0020\0032\0037\0030\0025')
            WHEN t.ITEM_NO = '90000300' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\006E\0067\00E0\0079\0020\004C\1EC5\0020\0033\0030\0030\0025')
            WHEN t.ITEM_NO = '90000301' THEN unistr('\0054\0103\006E\0067\0020\0063\0061\0020\006E\0067\00E0\0079\0020\004C\1EC5\0020\0033\0039\0030\0025')
        END AS OT_TYPE_NAME
    FROM ot_detail t
),
-- Lũy kế theo THÁNG DƯƠNG LỊCH (reset ngày 01, ngưỡng 40h) và theo NĂM
-- DƯƠNG LỊCH (reset 01/01, ngưỡng 300h) - CHUNG cho mọi loại tăng ca và
-- mọi trạng thái nhân viên (giống bản cũ).
running AS (
    SELECT
        o.*,
        SUM(o.QUANTITY) OVER (
            PARTITION BY o.PERSON_ID, o.REAL_CAL_MONTH
            ORDER BY o.AR_DATE, o.PK_NO
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS CUM_AFTER_MONTH,
        SUM(o.QUANTITY) OVER (
            PARTITION BY o.PERSON_ID, o.REAL_CAL_MONTH
            ORDER BY o.AR_DATE, o.PK_NO
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS CUM_BEFORE_MONTH,
        SUM(o.QUANTITY) OVER (
            PARTITION BY o.PERSON_ID, o.REAL_CAL_YEAR
            ORDER BY o.AR_DATE, o.PK_NO
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS CUM_AFTER_YEAR,
        SUM(o.QUANTITY) OVER (
            PARTITION BY o.PERSON_ID, o.REAL_CAL_YEAR
            ORDER BY o.AR_DATE, o.PK_NO
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS CUM_BEFORE_YEAR
    FROM ot_type o
)
SELECT
    r.PK_NO,
    r.PERSON_ID,
    r.AR_DATE,                                 -- ngày tăng ca (DATE) - LỌC KHOẢNG NGÀY BẰNG CỘT NÀY
    r.AR_DATE_STR,                             -- ngày tăng ca (YYYY/MM/DD)
    r.AR_MONTH_STR,                            -- kỳ lương (YYYYMM)
    r.AR_YEAR,                                 -- năm theo kỳ lương
    r.REAL_CAL_MONTH,                          -- tháng dương lịch (YYYYMM)
    r.REAL_CAL_YEAR,                           -- năm dương lịch (YYYY)
    r.EMP_STATUS_GROUP,                        -- OFFICIAL / PROBATION / OTHER (trạng thái của chính bản ghi)
    r.ITEM_NO,                                 -- mã loại tăng ca (đã tách SAT298/SAT299)
    r.OT_TYPE_NAME,                            -- tên loại tăng ca
    r.QUANTITY,                                -- số giờ của bản ghi
    r.CUM_AFTER_MONTH AS MONTH_CUM_QTY,        -- lũy kế tháng dương lịch tính đến hết bản ghi này
    r.CUM_AFTER_YEAR  AS YEAR_CUM_QTY,         -- lũy kế năm dương lịch tính đến hết bản ghi này
    -- phần giờ của bản ghi này vượt mốc 40h lũy kế TRONG THÁNG DƯƠNG LỊCH - CHỈ ĐỂ THAM KHẢO/DEBUG
    GREATEST(0, NVL(r.CUM_AFTER_MONTH,0) - 40)
        - GREATEST(0, NVL(r.CUM_BEFORE_MONTH,0) - 40) AS OVER_40_QTY,
    -- phần giờ của bản ghi này vượt mốc 300h lũy kế TRONG NĂM DƯƠNG LỊCH - CHỈ ĐỂ THAM KHẢO/DEBUG
    GREATEST(0, NVL(r.CUM_AFTER_YEAR,0) - 300)
        - GREATEST(0, NVL(r.CUM_BEFORE_YEAR,0) - 300) AS OVER_300_QTY,
    -- giờ VƯỢT CUỐI CÙNG của bản ghi: lấy giá trị lớn hơn giữa vượt 40h và
    -- vượt 300h (tránh tính trùng khi cùng 1 bản ghi vượt cả 2 mốc) - DÙNG
    -- CỘT NÀY để báo cáo/tính lương (SUM theo khoảng ngày cần lấy)
    GREATEST(
        GREATEST(0, NVL(r.CUM_AFTER_MONTH,0) - 40)  - GREATEST(0, NVL(r.CUM_BEFORE_MONTH,0) - 40),
        GREATEST(0, NVL(r.CUM_AFTER_YEAR,0)  - 300) - GREATEST(0, NVL(r.CUM_BEFORE_YEAR,0)  - 300)
    ) AS EXCESS_QTY
FROM running r
;

