package com.ait.cleverse.service;

import com.ait.cleverse.dto.CleverseSyncTraceResultDto;

import java.util.Collection;

/**
 * Đồng bộ đơn xin phép (nghỉ phép, tăng ca, OT over, quẹt thẻ, đào tạo) sang hộp phê duyệt Cleverse.
 * Port từ Hanwha_HAE: MailSendApprovalManager.sendAffirmInfoEmailApproval
 * + SendEmailSerImpl.getAffirmInfoEmailApproval.
 */
public interface CleverseApprovalService {

    /**
     * Lấy toàn bộ đơn chờ duyệt chưa gửi (SEND_EMAIL_FLAG = 0) của công ty hiện tại, gửi từng đơn
     * sang Cleverse (ApprovalService.submitApproval) và đánh dấu SEND_EMAIL_FLAG = 1 nếu gửi thành công.
     * Không ném exception - lỗi chỉ được ghi log để không ảnh hưởng nghiệp vụ lưu đơn.
     *
     * @return số đơn gửi thành công
     */
    int sendAffirmInfoEmailApproval();

    /**
     * Port SendEmailSerImpl.synchronizationApprovalStatus (chạy định kỳ từ CleverseApprovalScheduler):
     * lấy trạng thái phê duyệt trên Cleverse của các đơn đã gửi và chưa kết thúc, với mỗi người duyệt
     * đã xử lý trên Cleverse thì gọi PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE để cập nhật vào HR.
     * Đơn nghỉ bắt đầu sau giờ vào ca (TIME_FLAG = 1) được báo mail cho bảo vệ 1 lần.
     * Không ném exception - lỗi được ghi log, 1 đơn lỗi không dừng cả lô.
     *
     * @return số đơn đã xử lý đồng bộ
     */
    int synchronizationApprovalStatus();

    /**
     * Port MailSendApprovalManager.collectCancelMisDocId + cancelApprovals (Hanwha_HAE): lấy MISDOCID của các đơn đã
     * gửi Cleverse (SEND_EMAIL_FLAG = 1) NGAY LÚC GỌI (trong transaction hiện tại - phải gọi trước khi xóa đơn), rồi hủy
     * văn bản trên Cleverse SAU KHI transaction commit (rollback thì không hủy). Không có transaction thì hủy ngay.
     * Không ném exception - lỗi chỉ ghi log để không ảnh hưởng nghiệp vụ hủy/sửa đơn.
     *
     * @param applyNos      số đơn bị hủy / sửa / xin phép lại
     * @param cancelledOnly true = chỉ hủy văn bản của đơn đã ở trạng thái hủy (14014310) - dùng khi gọi sau câu UPDATE
     *                      hủy có điều kiện (vd. chỉ hủy được đơn đang ở trạng thái Gửi)
     */
    void cancelSentApprovalsAfterCommit(Collection<String> applyNos, boolean cancelledOnly);

    /**
     * Chuẩn bị sửa tại chỗ 1 đơn (giữ APPLY_NO): đăng ký hủy văn bản cũ trên Cleverse sau commit
     * ({@link #cancelSentApprovalsAfterCommit}) và trả về MISDOCID mới - câu UPDATE đơn phải ghi MISDOCID này cùng
     * SEND_EMAIL_FLAG = 0 để đơn được gửi lại sang Cleverse.
     */
    String renewMisDocIdForUpdate(String applyNo);

    /**
     * Gọi SAU khi duyệt / từ chối trên VHR (web, mobile) đã commit. Cleverse không có API duyệt hộ nên với mỗi đơn đã
     * gửi Cleverse (SEND_EMAIL_FLAG = 1): nếu có cấp đã xử lý trên VHR mà trên Cleverse người đó chưa xử lý (status 0)
     * thì hủy văn bản cũ trên Cleverse; đơn còn cấp chờ duyệt thì cấp MISDOCID mới + SEND_EMAIL_FLAG = 0 và gửi lại
     * (văn bản mới chỉ gồm các cấp chưa duyệt, kèm bảng lịch sử phê duyệt). Cấp đã xử lý trên Cleverse trước đó
     * (duyệt đồng thời 2 nơi) thì không làm gì - scheduler đồng bộ như bình thường.
     * Không ném exception - lỗi chỉ ghi log; lỗi mạng sẽ được scheduler đồng bộ thử lại.
     *
     * @return số đơn đã gửi lại văn bản mới
     */
    int resyncAfterHrAffirm(Collection<String> applyNos);

    /**
     * Đồng bộ thủ công 1 văn bản theo MISDOCID (màn hình /view-ess-check-param-list - menu
     * /sys/essParam/viewEssCheckParamList): chạy đủ quy trình như scheduler (gửi lại nếu chưa gửi, lấy trạng thái
     * trên Cleverse, PR_AFFIRM_EXECUTE, báo bảo vệ, hủy + gửi lại khi duyệt trên VHR) cho riêng đơn đó và ghi nhật ký
     * từng bước. Không ném exception - lỗi được ghi vào bước tương ứng.
     *
     * @param misDocId MISDOCID lưu trong VHR, hoặc MISDOCID trên Cleverse (có tiền tố cleverse.approval.mis-doc-id-prefix)
     */
    CleverseSyncTraceResultDto traceSynchronizationByMisDocId(String misDocId);

    /**
     * Duyệt hộ trên VHR tất cả các cấp (AFFIRM_TYPE = 1, AFFIRM_FLAG = 0) còn lại của đơn theo MISDOCID - xử lý trường
     * hợp kết quả duyệt trên Cleverse không đồng bộ về được. Chỉ xử lý trên VHR (không gọi Cleverse), không ghi ý kiến
     * duyệt, người thực hiện lưu ở UPDATED_BY. Ghi nhật ký từng bước như {@link #traceSynchronizationByMisDocId}.
     */
    CleverseSyncTraceResultDto forceApproveRemainingByMisDocId(String misDocId);
}
