package com.ait.hrm.empinfo.mapper;

import com.ait.hrm.empinfo.dto.PersonalInfoViewDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * Trang Tổng hợp thông tin nhân viên (Angular /view-personal-info) - chuyển từ các câu SQL của
 * hrm/empinfo/viewPersonalInfo (sqlEmpInfo.xml dự án HTSV). cpnyId / lang tự inject bởi
 * LanguageParameterInterceptor.
 */
@Mapper
public interface HrPersonalInfoViewMapper {

    PersonalInfoViewDto.Info selectInfo(@Param("personId") String personId);

    List<PersonalInfoViewDto.Emergency> selectEmergencyList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Address> selectAddressList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Family> selectFamilyList(@Param("personId") String personId);

    List<PersonalInfoViewDto.StartPoint> selectStartPointList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Experience> selectExperienceList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Education> selectEducationList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Qualification> selectQualificationList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Language> selectLanguageList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Training> selectTrainingList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Reward> selectRewardList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Punishment> selectPunishmentList(@Param("personId") String personId);

    List<PersonalInfoViewDto.SpecialMatter> selectSpecialMatterList(@Param("personId") String personId);

    List<PersonalInfoViewDto.Passport> selectPassportList(@Param("personId") String personId);
}
