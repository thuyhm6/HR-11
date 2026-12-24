package com.ait.ess.arConfirm.mapper;

import com.ait.ess.arConfirm.dto.EssSickLeaveProofConfirmDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface EssSickLeaveProofConfirmMapper {

    int countList(EssSickLeaveProofConfirmDto dto);

    List<EssSickLeaveProofConfirmDto> selectListPage(EssSickLeaveProofConfirmDto dto);

    /** Cập nhật trạng thái nộp giấy khám bệnh (PROOF_YN) cho 1 đơn. */
    int updateProofConfirm(@Param("applyNo") String applyNo, @Param("flag") String flag);
}
