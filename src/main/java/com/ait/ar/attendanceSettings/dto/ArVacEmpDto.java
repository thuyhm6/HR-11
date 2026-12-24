package com.ait.ar.attendanceSettings.dto;

import com.ait.hrm.empinfo.dto.EmployeeNameDto;
import lombok.Data;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Quản lý sử dụng phép năm (AR_VAC_EMP) - chuyển đổi từ JSP ar/attendanceSettings/viewVacEmpList (Hanwha_HTSV).
 * Vừa là DTO kết quả (1 dòng phép của nhân viên trong 1 năm phép VAC_ID), vừa là tham số tìm kiếm / lưu / thanh toán phép.
 * Không có cpnyId/adminID/adminIP/lang: do LanguageParameterInterceptor tự inject.
 */
@Data
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
public class ArVacEmpDto extends EmployeeNameDto {

    // ===== Kết quả =====
    private String vacationNo;
    private String vacId;
    private String dateStarted;
    private String strtDate;
    private String endDate;
    /** Còn lại năm ngoái. */
    private BigDecimal lastYearVac;
    /** Phép năm được tạo. */
    private BigDecimal totVacCnt;
    /** Phép đặc biệt (sửa được trên lưới). */
    private BigDecimal addVac;
    /** Số phép đã dùng nhập tay (cộng vào "Đã nghỉ"). */
    private BigDecimal useVacCnt;
    private BigDecimal mentVac;
    /** Đã nghỉ cả kỳ phép - AR_USE_VACATION(CONFIRM). */
    private BigDecimal useVac;
    /** Chờ duyệt cả kỳ phép - AR_USE_VACATION(AFFIRM). */
    private BigDecimal affirmUseVac;
    /** Đã dùng theo từng tháng (CONFIRM + AFFIRM). */
    private BigDecimal useVac1;
    private BigDecimal useVac2;
    private BigDecimal useVac3;
    private BigDecimal useVac4;
    private BigDecimal useVac5;
    private BigDecimal useVac6;
    private BigDecimal useVac7;
    private BigDecimal useVac8;
    private BigDecimal useVac9;
    private BigDecimal useVac10;
    private BigDecimal useVac11;
    private BigDecimal useVac12;
    private String remark;
    private String updateDate;
    private String updatedBy;

    // ===== Tham số tìm kiếm (seach_* bản gốc) =====
    private String keyword;
    private String year;
    /** "1" = bao gồm phòng ban con (seach_SON_FLAG). */
    private String sonFlag;

    // ===== Tham số thanh toán phép năm (executeVacClear) =====
    private String payScheduleNo;
    private String clearYear;
}
