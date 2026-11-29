package com.ait.ess.infoApplyAttendance.mapper;

import com.ait.ar.attendanceMintenance.dto.EssLeaveApplyDto;
import com.ait.ess.infoApplyAttendance.dto.EssAttendanceExDetailDto;
import com.ait.ess.infoApplyAttendance.dto.EssAttendanceExForBatchDto;
import com.ait.ess.infoApplyAttendance.dto.EssCheckAttendanceExDto;
import com.ait.sy.syAffirm.dto.SyAffirmEmailDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface EssAttendanceExForBatchMapper {
    List<EssAttendanceExForBatchDto> selectAttendanceExForBatchList(EssAttendanceExForBatchDto params);

    // ===== /check-attendance-ex-for-batch (viewCheckAttencetanceExForBatchList bản gốc) =====
    List<EssCheckAttendanceExDto> selectCheckAttendanceExList(EssCheckAttendanceExDto params);

    List<String> selectCancelableCardApplyNos(@Param("applyNos") List<String> applyNos);

    /** params: applyNo (IN), message (OUT). */
    void callDeleteAttendanceExConfirm(Map<String, Object> params);

    int cancelCardApply(@Param("applyNo") String applyNo);

    int updateArDetailForCardCancel(@Param("applyNo") String applyNo);

    EssLeaveApplyDto selectCardApplyInfo(@Param("applyNo") String applyNo);

    EssAttendanceExDetailDto selectAttendanceExDetail(@Param("applyNo") String applyNo);

    List<SyAffirmEmailDto> selectCardApprovalInfo(@Param("applyNo") String applyNo,
            @Param("applyType") String applyType);

    Long getNextCardApplyNo();

    int insertCardApply(EssAttendanceExForBatchDto params);

    Integer checkAttExClash(@Param("personId") String personId,
                            @Param("arDateStr") String arDateStr);
}
