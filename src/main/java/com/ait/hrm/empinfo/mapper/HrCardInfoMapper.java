package com.ait.hrm.empinfo.mapper;

import com.ait.hrm.empinfo.dto.HrCardInfoDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * Trang Thẻ nhân sự (Angular /hr-card-info) - chuyển từ hrm.empinfo.viewCardInfoList1 và các câu SQL con
 * viewBaseInfoList / viewJiaoyuInfoList / ... / viewFalingInfoList (sqlEmpInfo.xml dự án HTSV).
 * cpnyId / lang / adminID tự inject bởi LanguageParameterInterceptor.
 */
@Mapper
public interface HrCardInfoMapper {

    List<HrCardInfoDto.Employee> selectEmployeeList(HrCardInfoDto.SearchCriteria criteria);

    HrCardInfoDto.Base selectBase(@Param("personId") String personId);

    List<HrCardInfoDto.Education> selectEducationList(@Param("personId") String personId);

    List<HrCardInfoDto.Family> selectFamilyList(@Param("personId") String personId);

    List<HrCardInfoDto.Experience> selectExperienceList(@Param("personId") String personId);

    List<HrCardInfoDto.Evaluation> selectEvaluationList(@Param("personId") String personId);

    List<HrCardInfoDto.Qualification> selectQualificationList(@Param("personId") String personId);

    List<HrCardInfoDto.Training> selectTrainingList(@Param("personId") String personId);

    List<HrCardInfoDto.Order> selectOrderList(@Param("personId") String personId);
}
