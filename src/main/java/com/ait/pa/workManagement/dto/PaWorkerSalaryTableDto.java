package com.ait.pa.workManagement.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Bảng lương công nhân theo thâm niên (bảng PA_WORKER_SALARY_TABLE) - migrate từ
 * Hanwha_HTSV pa/workManagement/viewPaWorkerSalaryTable.
 * START_MONTH / END_MONTH lưu dạng chuỗi 'MMYYYY' (giữ nguyên định dạng DB cũ).
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaWorkerSalaryTableDto {

    private Long seq;
    /** 1: Probation, 2: 2~3 months, 3: 4~6 months, 4: 7~12 months, 5..9: 1~5 years ~ */
    private Integer division;
    private BigDecimal basic;
    private BigDecimal fullAttend;
    private BigDecimal transportation;
    private BigDecimal longAttendance;
    /** 'MMYYYY' */
    private String startMonth;
    /** 'MMYYYY' */
    private String endMonth;
    private Integer activity;

    // ── Search params ──
    /** Tháng chuẩn 'YYYYMM' */
    private String paMonth;
}
