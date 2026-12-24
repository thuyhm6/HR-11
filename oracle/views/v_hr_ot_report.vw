CREATE OR REPLACE FORCE VIEW V_HR_OT_REPORT AS
SELECT
    PERSON_ID,
    AR_DATE,                                       -- ngày tăng ca (DATE) - để lọc khoảng ngày
    AR_DATE_STR,                                   -- ngày tăng ca (YYYY/MM/DD)
    AR_MONTH_STR,                                  -- kỳ lương (YYYYMM)
    AR_YEAR,                                       -- năm theo kỳ lương

    DAILY_TOTAL_QTY                    AS TOTAL_OT,          -- tổng giờ tăng ca trong ngày -> SUM = tổng tăng ca của khoảng ngày
    MTD_TOTAL_QTY                      AS TOTAL_OT_MONTH_CUM, -- lũy kế tháng dương lịch đến hết ngày
    YTD_TOTAL_QTY                      AS TOTAL_OT_YEAR,     -- lũy kế năm dương lịch đến hết ngày -> MAX = tổng tăng ca năm tính đến ngày cuối khoảng

    -- ===== Giờ tăng ca trong ngày theo từng loại (gộp mọi trạng thái) =====
    TC150_THUONG                       AS REGULAR_150,
    TC200_THUONG                       AS REGULAR_200,
    TC210_THUONG                       AS REGULAR_210,
    TC200_THU7                         AS SATURDAY_200,
    TC200_CUOITUAN                     AS WEEKEND_200,
    TC270_THU7                         AS SATURDAY_270,
    TC270_CUOITUAN                     AS WEEKEND_270,
    TC300_LE                           AS HOLIDAY_300,
    TC390_LE                           AS HOLIDAY_390,

    -- ===== Giờ vượt ngưỡng - NHÂN VIÊN CHÍNH THỨC (9 cột) =====
    TC150_THUONG_VUOT_CHINHTHUC        AS REGULAR_150_EXCESS_OFFICIAL,
    TC200_THUONG_VUOT_CHINHTHUC        AS REGULAR_200_EXCESS_OFFICIAL,
    TC210_THUONG_VUOT_CHINHTHUC        AS REGULAR_210_EXCESS_OFFICIAL,
    TC200_THU7_VUOT_CHINHTHUC          AS SATURDAY_200_EXCESS_OFFICIAL,
    TC200_CUOITUAN_VUOT_CHINHTHUC      AS WEEKEND_200_EXCESS_OFFICIAL,
    TC270_THU7_VUOT_CHINHTHUC          AS SATURDAY_270_EXCESS_OFFICIAL,
    TC270_CUOITUAN_VUOT_CHINHTHUC      AS WEEKEND_270_EXCESS_OFFICIAL,
    TC300_LE_VUOT_CHINHTHUC            AS HOLIDAY_300_EXCESS_OFFICIAL,
    TC390_LE_VUOT_CHINHTHUC            AS HOLIDAY_390_EXCESS_OFFICIAL,

    -- ===== Giờ vượt ngưỡng - NHÂN VIÊN THỬ VIỆC (9 cột) =====
    TC150_THUONG_VUOT_THUVIEC          AS REGULAR_150_EXCESS_PROBATION,
    TC200_THUONG_VUOT_THUVIEC          AS REGULAR_200_EXCESS_PROBATION,
    TC210_THUONG_VUOT_THUVIEC          AS REGULAR_210_EXCESS_PROBATION,
    TC200_THU7_VUOT_THUVIEC            AS SATURDAY_200_EXCESS_PROBATION,
    TC200_CUOITUAN_VUOT_THUVIEC        AS WEEKEND_200_EXCESS_PROBATION,
    TC270_THU7_VUOT_THUVIEC            AS SATURDAY_270_EXCESS_PROBATION,
    TC270_CUOITUAN_VUOT_THUVIEC        AS WEEKEND_270_EXCESS_PROBATION,
    TC300_LE_VUOT_THUVIEC              AS HOLIDAY_300_EXCESS_PROBATION,
    TC390_LE_VUOT_THUVIEC              AS HOLIDAY_390_EXCESS_PROBATION
FROM V_HR_OT_SUMMARY_PIVOT
;

