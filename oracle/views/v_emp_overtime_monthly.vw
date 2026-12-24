CREATE OR REPLACE FORCE VIEW V_EMP_OVERTIME_MONTHLY AS
WITH OT_BASE AS (
    SELECT
        d.PERSON_ID,
        d.FROM_TIME,
        d.TO_TIME,
        d.QUANTITY,
        d.DATE_TYPE_REAL,
        TRUNC(d.FROM_TIME)                     AS D_DATE,
        -- Khung 1: 08:00 - 13:00 cùng ngày với FROM_TIME
        TRUNC(d.FROM_TIME) + 8/24               AS W1_START,
        TRUNC(d.FROM_TIME) + 13/24              AS W1_END,
        -- Khung 2: 20:00 cùng ngày - 01:30 ngày hôm sau
        TRUNC(d.FROM_TIME) + 20/24              AS W2_START,
        TRUNC(d.FROM_TIME) + 1 + 1.5/24         AS W2_END
    FROM AR_DETAIL_HTSV d
    WHERE d.ITEM_NO IN (
        '90000295','90000296','90000297',
        '90000298','90000299','90000300','90000301'
    )
),
OT_WITH_OVERLAP AS (
    SELECT
        b.PERSON_ID,
        b.FROM_TIME,
        b.QUANTITY,
        b.DATE_TYPE_REAL,
        GREATEST(0,
            (LEAST(b.TO_TIME, b.W1_END) - GREATEST(b.FROM_TIME, b.W1_START)) * 24
        ) AS OVERLAP_MORNING,
        GREATEST(0,
            (LEAST(b.TO_TIME, b.W2_END) - GREATEST(b.FROM_TIME, b.W2_START)) * 24
        ) AS OVERLAP_NIGHT
    FROM OT_BASE b
),
OT_AGG AS (
    SELECT
        o.PERSON_ID,
        EXTRACT(YEAR  FROM o.FROM_TIME)  AS OT_YEAR,
        EXTRACT(MONTH FROM o.FROM_TIME)  AS OT_MONTH,
        TO_CHAR(o.FROM_TIME, 'YYYYMM')   AS OT_YEARMONTH,
        SUM(o.QUANTITY)                                          AS RAW_TOTAL_OVERTIME_HOURS,
        COUNT(*)                                                 AS TOTAL_OT_RECORDS,
        SUM(
            CASE WHEN o.DATE_TYPE_REAL = 90000425
                 THEN o.OVERLAP_MORNING + o.OVERLAP_NIGHT
                 ELSE 0
            END
        ) AS SATURDAY_INCENTIVE_RAW
    FROM OT_WITH_OVERLAP o
    GROUP BY
        o.PERSON_ID,
        EXTRACT(YEAR  FROM o.FROM_TIME),
        EXTRACT(MONTH FROM o.FROM_TIME),
        TO_CHAR(o.FROM_TIME, 'YYYYMM')
)
SELECT
    a.PERSON_ID,
    a.OT_YEAR,
    a.OT_MONTH,
    a.OT_YEARMONTH,
    ROUND(a.RAW_TOTAL_OVERTIME_HOURS - a.SATURDAY_INCENTIVE_RAW, 2)  AS TOTAL_OVERTIME_HOURS,  -- đã làm tròn 2 số lẻ
    a.TOTAL_OT_RECORDS,
    ROUND(a.SATURDAY_INCENTIVE_RAW, 2)                               AS SATURDAY_INCENTIVE      -- đã làm tròn 2 số lẻ
FROM OT_AGG a
;

