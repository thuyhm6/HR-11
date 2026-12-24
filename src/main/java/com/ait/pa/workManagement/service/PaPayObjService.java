package com.ait.pa.workManagement.service;

import com.ait.pa.workManagement.dto.PaPayObjDto;
import com.ait.pa.workManagement.dto.PaPayObjImportDto;
import com.ait.sy.sys.dto.DataTablesResponse;

import java.util.List;

public interface PaPayObjService {

    List<PaPayObjDto> getList(PaPayObjDto params);

    DataTablesResponse<PaPayObjDto> getPagedList(PaPayObjDto params);

    PaPayObjDto findEmployee(String empId);

    void save(PaPayObjDto dto);

    void saveList(List<PaPayObjDto> items);

    void deleteList(List<PaPayObjDto> keys);

    /** Upload danh sách nhân viên tham gia tính lương (INCLUDE_TYPE=1) vào 1 kế hoạch trả lương. */
    PaPayObjImportDto.Result importEmployees(PaPayObjImportDto request);
}
