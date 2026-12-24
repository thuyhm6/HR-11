package com.ait.ar.attendanceMintenance.mapper;

import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSaveDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSearchDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ArOverTimeLimitMapper {

    /** Danh sách nhân viên + trạng thái khóa tăng ca + tăng ca lũy kế (không phân trang - giống bản gốc). */
    List<ArOverTimeLimitDto> selectOverTimeLimitList(ArOverTimeLimitSearchDto params);

    /** Cập nhật OT_LIMIT / OT_LIMIT_100 theo PERSON_ID (nút Lưu). */
    int updateOverTimeLimitByPersonId(ArOverTimeLimitSaveDto params);

    /** Cập nhật OT_LIMIT / OT_LIMIT_100 theo EMPID (Import Excel). */
    int updateOverTimeLimitByEmpId(ArOverTimeLimitSaveDto params);
}
