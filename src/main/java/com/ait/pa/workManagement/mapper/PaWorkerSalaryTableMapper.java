package com.ait.pa.workManagement.mapper;

import com.ait.pa.workManagement.dto.PaWorkerSalaryTableDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface PaWorkerSalaryTableMapper {

    List<PaWorkerSalaryTableDto> selectList(PaWorkerSalaryTableDto params);

    int insert(PaWorkerSalaryTableDto dto);

    int update(PaWorkerSalaryTableDto dto);

    /** Vô hiệu hóa toàn bộ bảng lương hiện hành (ACTIVITY = 0) trước khi thêm phiên bản mới. */
    int deactivateAll();
}
