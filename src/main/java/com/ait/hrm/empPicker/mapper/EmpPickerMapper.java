package com.ait.hrm.empPicker.mapper;

import com.ait.hrm.empPicker.dto.EmpPickerDto;
import com.ait.hrm.empPicker.dto.EmpPickerSearchDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

/** Popup tìm nhân viên dùng chung (cpnyId/lang do LanguageParameterInterceptor inject). */
@Mapper
public interface EmpPickerMapper {

    List<EmpPickerDto> searchEmployees(EmpPickerSearchDto search);
}
