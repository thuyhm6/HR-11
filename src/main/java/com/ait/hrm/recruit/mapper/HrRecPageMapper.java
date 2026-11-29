package com.ait.hrm.recruit.mapper;

import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/** Hồ sơ ứng viên (REC_EMPLOYEE) - trang addRecPageHub / resumeSelection / resumeSearch. */
@Mapper
public interface HrRecPageMapper {

    // ── addRecPageHub: nhập hồ sơ ứng viên ──
    List<HrRecEmployeeDto> selectRecPageList(HrRecSearchDto criteria);

    HrRecEmployeeDto selectRecPageDetail(@Param("recEmployeeNo") String recEmployeeNo);

    String selectNextRecEmployeeNo();

    int insertRecPage(HrRecEmployeeDto dto);

    int updateRecPageHtsv(HrRecEmployeeDto dto);

    int updateRecPageHae(HrRecEmployeeDto dto);

    int deleteRecPage(@Param("recEmployeeNo") String recEmployeeNo);

    /** Gắn file CV theo số giấy tờ (tên file CV = CERT_NUMBER). */
    int updateCvByCertNumber(@Param("certNumber") String certNumber,
                             @Param("filePath") String filePath,
                             @Param("fileName") String fileName);

    // ── resumeSelection: chọn lọc hồ sơ ──
    List<HrRecEmployeeDto> selectResumeSelectionList(HrRecSearchDto criteria);

    int updateRecType(@Param("recEmployeeNo") String recEmployeeNo, @Param("recType") String recType);

    // ── resumeSearch: tra cứu hồ sơ ──
    List<HrRecEmployeeDto> selectResumeSearchList(HrRecSearchDto criteria);
}
