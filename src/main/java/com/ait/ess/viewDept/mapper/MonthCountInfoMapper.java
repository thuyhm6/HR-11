package com.ait.ess.viewDept.mapper;

import com.ait.ess.viewDept.dto.MonthCountInfoDto;
import com.ait.ess.viewDept.dto.MonthCountInfoEmpDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface MonthCountInfoMapper {

    /** 12 dòng (tháng 1..12): số vào làm, nghỉ việc, NV đầu tháng, NV cuối tháng. */
    List<MonthCountInfoDto> selectMonthSummary(MonthCountInfoDto params);

    /** Danh sách nhân viên theo loại (JOIN/LEAVE/END) và tháng (null = cả năm). */
    List<MonthCountInfoEmpDto> selectEmpList(MonthCountInfoEmpDto params);
}
