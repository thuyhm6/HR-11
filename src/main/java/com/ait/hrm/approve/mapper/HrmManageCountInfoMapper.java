package com.ait.hrm.approve.mapper;

import com.ait.hrm.approve.dto.HrmManageCountInfoDto;
import com.ait.hrm.approve.dto.HrmManageCountInfoSearchDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface HrmManageCountInfoMapper {

    int countEmployee(HrmManageCountInfoSearchDto params);

    /** Phân trang theo start/length; length &lt;= 0 thì trả toàn bộ (xuất Excel). */
    List<HrmManageCountInfoDto> selectEmployeePage(HrmManageCountInfoSearchDto params);
}
