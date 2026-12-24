package com.ait.ess.viewDept.mapper;

import com.ait.ess.viewDept.dto.WeeklyDeptCountDto;
import com.ait.ess.viewDept.dto.WeeklyJoinResignDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface WeeklyHrReportMapper {

    /** allCompany = true: bỏ giới hạn cây phòng ban adminID quản lý (xem toàn công ty - trang HR). */
    List<WeeklyDeptCountDto> selectDeptCounts(@Param("weekEndDate") String weekEndDate,
                                              @Param("allCompany") boolean allCompany);

    List<WeeklyJoinResignDto> selectJoinResignByPostGrade(@Param("weekStart") String weekStart,
                                                            @Param("weekEnd") String weekEnd,
                                                            @Param("allCompany") boolean allCompany);
}
