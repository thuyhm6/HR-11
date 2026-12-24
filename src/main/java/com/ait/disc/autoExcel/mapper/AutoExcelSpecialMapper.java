package com.ait.disc.autoExcel.mapper;

import org.apache.ibatis.annotations.Mapper;

import java.util.List;
import java.util.Map;

/**
 * Câu SQL lấy dữ liệu bổ sung cho báo cáo AutoExcel đặc biệt (IS_SPECIAL = 'Y'), xem AutoExcelSpecialMapper.xml.
 * Trả về Map theo alias cột của câu SQL gốc vì file mẫu đọc theo tên cột.
 */
@Mapper
public interface AutoExcelSpecialMapper {

    /**
     * Báo cáo 315 - tổng hợp số người tăng ca trong ngày của một nhóm phòng ban (1 dòng).
     *
     * @param param arDate (DD/MM/YYYY), deptNos (List&lt;String&gt;, không rỗng)
     */
    List<Map<String, Object>> selectDayOvertimeSummary(Map<String, Object> param);

    /**
     * Báo cáo 312 - bảng lương chi tiết theo kỳ lương.
     *
     * @param param payScheduleNo, deptNos (List&lt;String&gt;, rỗng = mọi phòng ban)
     */
    List<Map<String, Object>> selectPayDetailList(Map<String, Object> param);

    /** Báo cáo 312 - tháng công (MM.YYYY) của kỳ lương. */
    String selectPayScheduleArMonth(Map<String, Object> param);
}
