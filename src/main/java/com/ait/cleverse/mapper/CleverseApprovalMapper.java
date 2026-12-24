package com.ait.cleverse.mapper;

import com.ait.cleverse.dto.CleverseApprovalApplyDto;
import com.ait.cleverse.dto.CleverseApprovalSignerDto;
import com.ait.cleverse.dto.CleverseSyncTraceAffirmDto;
import com.ait.cleverse.dto.CleverseSyncTraceApplyDto;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;
import java.util.Map;

/**
 * Port từ sqlMap sys.endEmail (Hanwha_HAE - sqlSendEmail.xml), phần gửi đơn sang Cleverse.
 */
@Mapper
public interface CleverseApprovalMapper {

    /** Các đơn (nghỉ phép, tăng ca, OT over, quẹt thẻ, đào tạo) đang chờ duyệt và chưa gửi sang Cleverse. */
    List<CleverseApprovalApplyDto> selectWaitSendApplyList(Map<String, Object> params);

    /** Danh sách người duyệt (AFFIRM_TYPE khác 3, AFFIRM_FLAG = 0) của đơn - params: applyNo */
    List<CleverseApprovalSignerDto> selectAffirmListByApplyNo(Map<String, Object> params);

    /** Các cấp duyệt (AFFIRM_TYPE = 1) đã xử lý (AFFIRM_FLAG khác 0) của đơn, kèm tên / thời gian / ý kiến - params: applyNo */
    List<CleverseApprovalSignerDto> selectProcessedAffirmListByApplyNo(Map<String, Object> params);

    /** Danh sách người nhận thông báo (AFFIRM_TYPE IN (3,4)) của đơn - params: applyNo */
    List<CleverseApprovalSignerDto> selectReceiverListByApplyNo(Map<String, Object> params);

    /** Các đơn đã gửi Cleverse và chưa kết thúc, cần đồng bộ trạng thái duyệt - params: cpnyId */
    List<CleverseApprovalApplyDto> selectSyncApprovalList(Map<String, Object> params);

    /** Thông tin đơn nghỉ chưa báo bảo vệ (ATTENDACE_FLAG IS NULL) - params: applyNo */
    List<CleverseApprovalApplyDto> selectApplyLeaveData(Map<String, Object> params);

    /** Đánh dấu đơn nghỉ đã báo bảo vệ - params: applyNo */
    int updateAttendanceFlag(Map<String, Object> params);

    int updateAttApplySendFlag(Map<String, Object> params);

    int updateOtApplySendFlag(Map<String, Object> params);

    int updateOtOverApplySendFlag(Map<String, Object> params);

    int updateCardApplySendFlag(Map<String, Object> params);

    int updateTrainApplySendFlag(Map<String, Object> params);

    /**
     * MISDOCID các đơn (nghỉ phép, tăng ca, OT over, nghỉ bất thường) đã gửi Cleverse (SEND_EMAIL_FLAG = 1) -
     * dùng để hủy văn bản trên Cleverse khi đơn bị hủy/sửa/xin phép lại (port getNeedCancelApprovalList).
     * params: applyNos (List&lt;String&gt;), cancelledOnly ("1" = chỉ lấy đơn đã ở trạng thái hủy 14014310)
     */
    List<String> selectSentMisDocIds(Map<String, Object> params);

    /** MISDOCID + AFFIRM_FLAG hiện tại của các đơn đã gửi Cleverse - params: applyNos, cancelledOnly = "0" */
    List<CleverseApprovalApplyDto> selectSentApplyStateList(Map<String, Object> params);

    /** Đổi sang MISDOCID mới + SEND_EMAIL_FLAG = 0 để gửi lại đơn - params: applyNo, oldMisDocId, newMisDocId */
    int updateAttApplyRenewMisDocId(Map<String, Object> params);

    int updateOtApplyRenewMisDocId(Map<String, Object> params);

    int updateOtOverApplyRenewMisDocId(Map<String, Object> params);

    int updateCardApplyRenewMisDocId(Map<String, Object> params);

    /** MISDOCID mới (YYYYMMDDHH24MISS + MISDOCID.NEXTVAL) cho đơn sửa tại chỗ */
    String selectNextMisDocId();

    /** Chẩn đoán: số đơn 30 ngày gần đây theo nguồn / CPNY_ID / AFFIRM_FLAG / SEND_EMAIL_FLAG / có MISDOCID */
    List<Map<String, Object>> selectApplyStatusSummary(Map<String, Object> params);

    /** Kiểm tra đồng bộ: đơn trong 5 bảng đơn theo MISDOCID hoặc APPLY_NO, không lọc trạng thái - params: misDocId | applyNo */
    List<CleverseSyncTraceApplyDto> selectTraceApplyList(Map<String, Object> params);

    /** Kiểm tra đồng bộ: toàn bộ dòng SY_AFFIRM_EMAIL của đơn - params: applyNo */
    List<CleverseSyncTraceAffirmDto> selectTraceAffirmList(Map<String, Object> params);
}
