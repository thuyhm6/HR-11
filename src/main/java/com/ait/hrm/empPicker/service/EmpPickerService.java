package com.ait.hrm.empPicker.service;

import com.ait.exception.BusinessException;
import com.ait.hrm.empPicker.dto.EmpPickerDto;
import com.ait.hrm.empPicker.dto.EmpPickerSearchDto;

import java.util.List;

public interface EmpPickerService {

    List<EmpPickerDto> searchEmployees(EmpPickerSearchDto search) throws BusinessException;
}
