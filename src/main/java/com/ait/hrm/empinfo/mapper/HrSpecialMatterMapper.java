package com.ait.hrm.empinfo.mapper;

import com.ait.hrm.empinfo.dto.HrSpecialMatterSearch;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/** Hạng mục đặc biệt (HR_SPECIAL_MATTER). cpnyId / lang / adminID / adminIP tự inject bởi LanguageParameterInterceptor. */
@Mapper
public interface HrSpecialMatterMapper {

    long countSpecialMatter(HrSpecialMatterSearch search);

    List<HrSpecialMatter> selectSpecialMatterPage(HrSpecialMatterSearch search);

    /** Danh sách hạng mục đặc biệt của một nhân viên (hồ sơ nhân viên /view-personal-info và ess/viewDept). */
    List<HrSpecialMatter> searchByPersonId(@Param("personId") String personId);

    String selectNextSpecialNo();

    int insertSpecialMatter(HrSpecialMatter matter);

    int updateSpecialMatter(HrSpecialMatter matter);

    /** Xóa mềm (ACTIVITY = 0). @param personId null = không giới hạn theo nhân viên (trang danh sách chung) */
    int deleteSpecialMatters(@Param("personId") String personId, @Param("specialNos") List<String> specialNos);
}
