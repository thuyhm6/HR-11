package com.ait.ess.viewDept.dto;

import java.math.BigDecimal;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Thống kê chấm công theo nhân viên (AR_DETAIL_HTSV) - bản chuyển đổi của /ess/viewDept/viewArPersonalList
 * (sqlDeptPer.xml "viewArPersonalList") dự án Hanwha_HTSV. Mỗi dòng = 1 nhân viên, các cột là tổng
 * theo từng loại chấm công (đơn vị giờ/ngày như bản gốc).
 */
@Data
@NoArgsConstructor
public class ArPersonalStatDto {

    // ===== Điều kiện tìm kiếm (seach_DEPT_NO, seach_KEY, seach_EMP_TYPE_CODE, seach_STIME, seach_ETIME) =====
    private String keyword;
    /** Danh sách mã phòng ban (đã mở rộng phòng ban con ở client), phân tách bằng dấu phẩy. */
    private String deptNos;
    private String empTypeCode;
    /** dd/MM/yyyy */
    private String startDate;
    /** dd/MM/yyyy */
    private String endDate;

    // ===== Kết quả =====
    private String personId;
    private String empId;
    private String localName;
    private String deptNo;
    private String deptName;
    private String postGradeName;
    private String shiftName;
    /** Tổng các loại nghỉ (HEJI). */
    private BigDecimal heji;
    /** Tổng đi muộn + về sớm + ra ngoài (HEJI_CHIDAO_ZAOTUI_CHUMEN). */
    private BigDecimal hejiLateEarlyGoOut;
    private BigDecimal nianjia;
    private BigDecimal shijia;
    private BigDecimal yibanbingjia;
    private BigDecimal haizibingjia;
    private BigDecimal changqibingjia;
    private BigDecimal gerenhunjia;
    private BigDecimal haizihunjia;
    private BigDecimal gongshangjia;
    private BigDecimal youxinsangjia;
    private BigDecimal chanjia;
    private BigDecimal peichanjia;
    private BigDecimal burujia;
    private BigDecimal chanqianjianchajia;
    private BigDecimal chuchai;
    private BigDecimal kuanggong;
    private BigDecimal forgetCards;
    private BigDecimal houbingjia;
    private BigDecimal tempLeave;
    private BigDecimal temp50Leave;
    private BigDecimal chumen;
    private BigDecimal chidao;
    private BigDecimal zaotui;
}
