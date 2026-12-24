-- =====================================================================
-- AR_OT_REPORT - bảng lưu dữ liệu chốt từ view V_HR_OT_REPORT.
-- Cấu trúc khớp với V_HR_OT_REPORT (oracle/views/V_HR_OT_REPORT.sql):
-- 1 DÒNG / NHÂN VIÊN / NGÀY, khoá chính (PERSON_ID, AR_DATE).
-- Đồng bộ dữ liệu: oracle/scripts/MERGE_AR_OT_REPORT.sql
--
-- Bảng cũ lưu 1 dòng / nhân viên / kỳ lương (AR_MONTH_STR) với các cột
-- *_MONTH, không chuyển đổi được sang mức ngày -> đổi tên bảng cũ để giữ
-- lại dữ liệu, tạo bảng mới rồi chạy lại MERGE cho các kỳ cần lấy.
-- =====================================================================

-- Bước 1: giữ lại bảng cũ (bỏ qua nếu chưa có bảng AR_OT_REPORT)
ALTER TABLE AR_OT_REPORT RENAME TO AR_OT_REPORT_BAK_MONTH;

-- Bước 2: tạo bảng mới theo cấu trúc view mới
CREATE TABLE AR_OT_REPORT (
    PERSON_ID                       VARCHAR2(50)    NOT NULL,
    AR_DATE                         DATE            NOT NULL,   -- ngày tăng ca
    AR_DATE_STR                     VARCHAR2(10),               -- YYYY/MM/DD
    AR_MONTH_STR                    VARCHAR2(6),                -- kỳ lương (YYYYMM)
    AR_YEAR                         VARCHAR2(4),                -- năm theo kỳ lương

    TOTAL_OT                        NUMBER(10,2),               -- tổng giờ tăng ca trong ngày
    TOTAL_OT_MONTH_CUM              NUMBER(10,2),               -- lũy kế tháng dương lịch đến hết ngày
    TOTAL_OT_YEAR                   NUMBER(10,2),               -- lũy kế năm dương lịch đến hết ngày

    -- Giờ tăng ca trong ngày theo loại
    REGULAR_150                     NUMBER(10,2),
    REGULAR_200                     NUMBER(10,2),
    REGULAR_210                     NUMBER(10,2),
    SATURDAY_200                    NUMBER(10,2),
    WEEKEND_200                     NUMBER(10,2),
    SATURDAY_270                    NUMBER(10,2),
    WEEKEND_270                     NUMBER(10,2),
    HOLIDAY_300                     NUMBER(10,2),
    HOLIDAY_390                     NUMBER(10,2),

    -- Giờ vượt ngưỡng - nhân viên CHÍNH THỨC
    REGULAR_150_EXCESS_OFFICIAL     NUMBER(10,2),
    REGULAR_200_EXCESS_OFFICIAL     NUMBER(10,2),
    REGULAR_210_EXCESS_OFFICIAL     NUMBER(10,2),
    SATURDAY_200_EXCESS_OFFICIAL    NUMBER(10,2),
    WEEKEND_200_EXCESS_OFFICIAL     NUMBER(10,2),
    SATURDAY_270_EXCESS_OFFICIAL    NUMBER(10,2),
    WEEKEND_270_EXCESS_OFFICIAL     NUMBER(10,2),
    HOLIDAY_300_EXCESS_OFFICIAL     NUMBER(10,2),
    HOLIDAY_390_EXCESS_OFFICIAL     NUMBER(10,2),

    -- Giờ vượt ngưỡng - nhân viên THỬ VIỆC
    REGULAR_150_EXCESS_PROBATION    NUMBER(10,2),
    REGULAR_200_EXCESS_PROBATION    NUMBER(10,2),
    REGULAR_210_EXCESS_PROBATION    NUMBER(10,2),
    SATURDAY_200_EXCESS_PROBATION   NUMBER(10,2),
    WEEKEND_200_EXCESS_PROBATION    NUMBER(10,2),
    SATURDAY_270_EXCESS_PROBATION   NUMBER(10,2),
    WEEKEND_270_EXCESS_PROBATION    NUMBER(10,2),
    HOLIDAY_300_EXCESS_PROBATION    NUMBER(10,2),
    HOLIDAY_390_EXCESS_PROBATION    NUMBER(10,2),

    SYNC_DATE                       DATE DEFAULT SYSDATE,       -- thời điểm đồng bộ gần nhất

    CONSTRAINT PK_AR_OT_REPORT PRIMARY KEY (PERSON_ID, AR_DATE)
);

CREATE INDEX IDX_AR_OT_REPORT_DATE  ON AR_OT_REPORT (AR_DATE);
CREATE INDEX IDX_AR_OT_REPORT_MONTH ON AR_OT_REPORT (AR_MONTH_STR);

COMMENT ON TABLE AR_OT_REPORT IS 'Báo cáo tăng ca chốt từ V_HR_OT_REPORT - 1 dòng / nhân viên / ngày';
