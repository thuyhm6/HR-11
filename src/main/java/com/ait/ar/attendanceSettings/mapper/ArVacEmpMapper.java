package com.ait.ar.attendanceSettings.mapper;

import com.ait.ar.attendanceSettings.dto.ArVacEmpDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ArVacEmpMapper {

    /** Danh sách phép năm (viewVacEmpList bản gốc). */
    List<ArVacEmpDto> selectVacEmpList(ArVacEmpDto params);

    /** Lưu phép đặc biệt + ghi chú 1 dòng (saveEmpVacInfo bản gốc). */
    int updateEmpVacInfo(ArVacEmpDto dto);

    /** Thanh toán phép năm - bước 1: ghi số phép còn lại năm ngoái vào PA_PARAM_DATA (addVacEmpIntoPaParamData). */
    int insertVacClearIntoPaParamData(ArVacEmpDto params);

    /** Thanh toán phép năm - bước 2: cập nhật MENT_VAC / LAST_YEAR_VAC sau thanh toán (updateVacEmpAfterClear). */
    int updateVacEmpAfterClear(ArVacEmpDto params);
}
