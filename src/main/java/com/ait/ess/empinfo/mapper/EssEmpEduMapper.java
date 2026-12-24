package com.ait.ess.empinfo.mapper;

import com.ait.ess.empinfo.dto.EssEmpEduDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

/**
 * Thông tin đào tạo cá nhân (ESS) - adminID (PERSON_ID người đăng nhập) / lang được
 * LanguageParameterInterceptor tự inject, không truyền từ Java.
 */
@Mapper
public interface EssEmpEduMapper {

    /** Thông tin cơ bản của nhân viên đang đăng nhập. */
    EssEmpEduDto.Employee selectEmployee();

    /** Danh sách khóa đào tạo của nhân viên đang đăng nhập, mới nhất trước. */
    List<EssEmpEduDto.Training> selectTrainingList();
}
