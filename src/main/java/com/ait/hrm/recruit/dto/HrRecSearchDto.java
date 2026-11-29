package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Điều kiện tìm kiếm dùng chung cho các trang tuyển dụng (/hrm/recruit/*).
 * Mỗi trang chỉ dùng một phần các trường - trường rỗng thì bỏ qua điều kiện.
 */
@Data
@NoArgsConstructor
public class HrRecSearchDto {

    /** Họ tên ứng viên (tìm không dấu). */
    private String keyword;
    /** Phân loại vị trí - SY_CODE con của 90000339 (HTSV). */
    private String postTypeCode;
    /** Trình độ học vấn cuối - SY_CODE con của 13769. */
    private String finalEduCode;
    /** Năng lực ngoại ngữ - SY_CODE con của 14015514 (HAE). */
    private String languageAbility;
    /** Xếp loại tốt nghiệp - SY_CODE con của 14014324 (HAE). */
    private String graduationAchievement;
    private String certNumber;
    private String empTelphone;
    private String oldCompany;

    /** REC_TYPE (0/1/2/3). */
    private String recType;
    /** So sánh số năm kinh nghiệm: 0 = bằng, 1 = lớn hơn hoặc bằng. */
    private String eqOrMore;
    /** Số năm kinh nghiệm. */
    private String workExperience;
    /** Đã phỏng vấn hay chưa - SY_CODE con của 14892 (14893 = Có, 14894 = Không). */
    private String interviewedYn;
    /** Kết quả phỏng vấn cuối (REC_INTERVIEW.FINAL_CONFIRM). */
    private String finalConfirm;
    private String avgScoreFrom;
    private String avgScoreTo;
    /** Thời gian tuyển dụng từ ngày (dd/MM/yyyy). */
    private String interviewPeriod;
    /** Trạng thái xác nhận lịch phỏng vấn (0/1). */
    private String confirm;
    /** Tình trạng phỏng vấn của người phỏng vấn: 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
    private String interStatus;
}
