package com.ait.cleverse.service.impl;

import com.ait.cleverse.dto.CleverseApprovalApplyDto;
import com.ait.cleverse.dto.CleverseApprovalSignerDto;
import com.ait.cleverse.dto.CleverseSyncTraceAffirmDto;
import com.ait.cleverse.dto.CleverseSyncTraceApplyDto;
import com.ait.cleverse.dto.CleverseSyncTraceResultDto;
import com.ait.cleverse.dto.CleverseSyncTraceStepDto;
import com.ait.cleverse.mapper.CleverseApprovalMapper;
import com.ait.cleverse.service.CleverseApprovalService;
import com.ait.cleverse.util.TLS12SocketFactory;
import com.ait.sy.syAffirm.mapper.SyAffirmEmailMapper;
import hanwha.neo.branch.ss.approval.axisws.ApprovalServiceProxy;
import hanwha.neo.branch.ss.approval.vo.ApprovalDocument;
import hanwha.neo.branch.ss.approval.vo.ApprovalDocumentStatus;
import hanwha.neo.branch.ss.approval.vo.CancelApprovalDocument;
import hanwha.neo.branch.ss.approval.vo.MisKey;
import hanwha.neo.branch.ss.approval.vo.ReceiverInfo;
import hanwha.neo.branch.ss.approval.vo.SignerInfo;
import hanwha.neo.branch.ss.approval.vo.WsApAttachFile;
import hanwha.neo.branch.ss.common.vo.WsAttachFile;
import hanwha.neo.branch.ss.common.vo.WsException;
import org.apache.axis.AxisFault;
import hanwha.neo.branch.ss.mail.service.MailServiceProxy;
import hanwha.neo.branch.ss.mail.service.WsMailInfo;
import hanwha.neo.branch.ss.mail.service.WsRecipient;
import hanwha.neo.branch.ss.org.service.NeoOrgWsProxy;
import hanwha.neo.branch.ss.org.vo.OrgUserVO;
import jakarta.annotation.PostConstruct;
import org.apache.axis.AxisProperties;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.env.Environment;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.util.HtmlUtils;

import java.io.IOException;
import java.io.InputStream;
import java.net.ConnectException;
import java.net.NoRouteToHostException;
import java.net.SocketTimeoutException;
import java.net.URI;
import java.net.UnknownHostException;
import java.nio.charset.StandardCharsets;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.TextStyle;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.locks.ReentrantLock;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Port từ Hanwha_HAE: MailSendApprovalManager.sendAffirmInfoEmailApproval / sendApproval,
 * SendEmailSerImpl.getAffirmInfoEmailApproval và SendEmailSerImpl.synchronizationApprovalStatus.
 * <p>
 * Endpoint, systemId, companyId, tiền tố MISDOCID lấy từ application.properties (bản gốc hardcode).
 */
@Service
public class CleverseApprovalServiceImpl implements CleverseApprovalService {

    private static final Logger log = LoggerFactory.getLogger(CleverseApprovalServiceImpl.class);

    private static final String OT_OVER_APPLY_TYPE_NO = "310";
    private static final String TEMPLATE_PATH = "cleverse/approvalInfo.htm";
    private static final DateTimeFormatter SQL_DATE_FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter SQL_DATE_TIME_FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter ISO_DATE_TIME_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    /** Tránh 2 request lưu đơn đồng thời cùng lấy 1 đơn SEND_EMAIL_FLAG = 0 và gửi trùng sang Cleverse. */
    private final ReentrantLock sendLock = new ReentrantLock();

    /** Tránh màn duyệt (web/mobile) và scheduler đồng bộ cùng hủy + gửi lại 1 đơn. */
    private final ReentrantLock resyncLock = new ReentrantLock();

    /**
     * Giữ trong lúc cập nhật trạng thái duyệt của 1 đơn (PR_AFFIRM_EXECUTE + hủy/gửi lại): scheduler đồng bộ và màn hình
     * đồng bộ thủ công không cùng cập nhật 1 cấp duyệt 2 lần.
     */
    private final ReentrantLock syncApplyLock = new ReentrantLock();

    /** Trạng thái đơn còn chờ duyệt: 14014306 Gửi, 14014307 Đang duyệt */
    private static final Set<String> PENDING_APPLY_FLAGS = Set.of("14014306", "14014307");

    /** Ý kiến khi hủy văn bản Cleverse vì cấp duyệt đã xử lý trên VHR */
    private static final String CANCEL_COMMENT_HR_AFFIRM = "Đã xử lý trên VHR / VHR에서 처리됨";

    @Autowired
    private CleverseApprovalMapper mapper;

    @Autowired
    private Environment environment;

    /** 1: gửi, 0: không gửi (APPROVAL_SEND_FLAG bản gốc). Đọc mỗi lần dùng để đổi trên màn hình Cấu hình hệ thống (SY_APP_CONFIG) là có hiệu lực ngay */
    private String sendFlag() {
        return environment.getProperty("cleverse.approval.send-flag", "1");
    }

    @Value("${cleverse.approval.endpoint}")
    private String approvalEndpoint;

    @Value("${cleverse.approval.org-endpoint}")
    private String orgEndpoint;

    @Value("${cleverse.approval.system-id:VISION_VHR}")
    private String systemId;

    @Value("${cleverse.approval.company-id:517}")
    private String companyId;

    @Value("${cleverse.approval.form-code:VISION_VHR}")
    private String formCode;

    @Value("${cleverse.approval.mis-doc-id-prefix:VISION_VHR_001_}")
    private String misDocIdPrefix;

    /** Mã NV dùng để kiểm tra kết nối NeoOrgWs trước khi gửi (bản gốc hardcode 20100196) */
    @Value("${cleverse.approval.health-check-empid:20100196}")
    private String healthCheckEmpId;

    @Value("${cleverse.approval.trust-all:true}")
    private boolean trustAll;

    /** Mã công ty dùng khi đồng bộ từ scheduler (không có session) - phải trùng session cpnyId (HVV = HTSV) */
    @Value("${cleverse.approval.cpny-id:HTSV}")
    private String syncCpnyId;

    /** adminIP ghi vào PR_AFFIRM_EXECUTE để phân biệt duyệt từ Cleverse (bản gốc: hanwha.eagleoffice) */
    @Value("${cleverse.approval.sync-admin-ip:hanwha.eagleoffice}")
    private String syncAdminIp;

    /** 1: gửi mail báo bảo vệ qua Cleverse MailService, 0: không gửi nhưng vẫn đánh dấu ATTENDACE_FLAG (MAIL_SEND_FLAG bản gốc) */
    private String mailSendFlag() {
        return environment.getProperty("cleverse.mail.send-flag", "0");
    }

    @Value("${cleverse.mail.endpoint:https://ep.cleverse.hanwha.com/soap/mail/axis/services/MailService}")
    private String mailEndpoint;

    @Value("${cleverse.mail.from:techwin.chr@hanwha.com}")
    private String mailFrom;

    @Value("${cleverse.mail.security-email:hae.security@hanwha.com}")
    private String securityEmail;

    @Autowired
    private SyAffirmEmailMapper affirmEmailMapper;

    @Autowired
    private PlatformTransactionManager transactionManager;

    private volatile String template;

    /** Lần ghi log thống kê chẩn đoán gần nhất - tối đa 1 lần/giờ để log không bị ngập (lần chạy đầu sau khởi động luôn ghi) */
    private volatile long lastSummaryLogAt = 0L;
    private static final long SUMMARY_LOG_INTERVAL_MS = 60L * 60 * 1000;

    /**
     * Khi scheduler không tìm thấy đơn: ghi thống kê đơn 30 ngày gần đây theo nguồn / CPNY_ID / trạng thái duyệt /
     * SEND_EMAIL_FLAG / có MISDOCID hay không - để biết vì sao không có đơn (sai cpny-id, chưa gửi Cleverse, thiếu
     * MISDOCID, đã duyệt xong...).
     */
    private void logApplyStatusSummary(String tag) {
        long now = System.currentTimeMillis();
        if (now - lastSummaryLogAt < SUMMARY_LOG_INTERVAL_MS) {
            return;
        }
        lastSummaryLogAt = now;
        try {
            List<Map<String, Object>> rows = mapper.selectApplyStatusSummary(new HashMap<>());
            if (rows == null || rows.isEmpty()) {
                log.info("{} Thống kê 30 ngày: không có đơn nào (nghỉ phép / tăng ca / nghỉ bất thường) trong DB", tag);
                return;
            }
            StringBuilder sb = new StringBuilder();
            for (Map<String, Object> r : rows) {
                sb.append("\n  - ").append(r.get("SRC"))
                  .append(" | CPNY_ID=").append(r.get("CPNY_ID"))
                  .append(" | AFFIRM_FLAG=").append(r.get("AFFIRM_FLAG"))
                  .append(" | SEND_EMAIL_FLAG=").append(r.get("SEND_EMAIL_FLAG"))
                  .append(" | MISDOCID=").append(r.get("HAS_MISDOCID"))
                  .append(" | số đơn=").append(r.get("CNT"));
            }
            log.info("{} Thống kê đơn 30 ngày gần đây (cpny-id cấu hình={}; 14014306=Gửi, 14014307=Đang duyệt,"
                    + " 14014308=Đã duyệt, 14014309=Từ chối, 14014310=Hủy; SEND_EMAIL_FLAG 0=chưa gửi Cleverse,"
                    + " 1=đã gửi):{}", tag, syncCpnyId, sb);
        } catch (Exception e) {
            log.warn("{} Không lấy được thống kê chẩn đoán: {}", tag, e.getMessage());
        }
    }

    @PostConstruct
    public void initAxisSocketFactory() {
        // Bản gốc đăng ký trong static block của MailSendApprovalManager để fix lỗi PKIX/TLS với Cleverse
        if (trustAll) {
            String factoryClass = TLS12SocketFactory.class.getName();
            AxisProperties.setProperty("axis.socketSecureFactory", factoryClass);
            log.info("[Cleverse] Registered Axis socketSecureFactory: {}", factoryClass);
        }
    }

    /**
     * Không mở transaction bao ngoài: mỗi đơn gửi thành công phải được đánh dấu SEND_EMAIL_FLAG ngay
     * (auto-commit), nếu rollback cả lô thì đơn đã có trên Cleverse sẽ bị gửi trùng ở lần sau.
     */
    @Override
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public int sendAffirmInfoEmailApproval() {
        if (!"1".equals(sendFlag())) {
            log.debug("[Cleverse] sendAffirmInfoEmailApproval skipped (send-flag={})", sendFlag());
            return 0;
        }
        sendLock.lock();
        try {
            Map<String, Object> waitParams = new HashMap<>();
            if (RequestContextHolder.getRequestAttributes() == null) {
                // Gọi từ scheduler (gửi lại đơn bị bỏ qua do lỗi mạng): không có session để inject cpnyId
                waitParams.put("cpnyId", syncCpnyId);
            }
            List<CleverseApprovalApplyDto> applyList = mapper.selectWaitSendApplyList(waitParams);
            if (applyList == null || applyList.isEmpty()) {
                log.info("[Cleverse] No pending apply to send (cpnyId={})",
                        waitParams.containsKey("cpnyId") ? syncCpnyId : "theo session");
                if (waitParams.containsKey("cpnyId")) {
                    logApplyStatusSummary("[Cleverse-Resend]");
                }
                return 0;
            }
            log.info("[Cleverse] Pending apply count: {}{}", applyList.size(), describeApplies(applyList));

            NeoOrgWsProxy orgProxy = new NeoOrgWsProxy(orgEndpoint);
            if (!checkOrgConnection(orgProxy)) {
                log.warn("[Cleverse] Hoãn gửi {} đơn sang Cleverse do không kết nối được (sẽ gửi lại theo lịch"
                        + " cleverse.approval.resend-cron):{}", applyList.size(), describeApplies(applyList));
                return 0;
            }

            Map<String, String> userKeyCache = new HashMap<>();
            int successCount = 0;
            for (CleverseApprovalApplyDto apply : applyList) {
                // Mỗi đơn xử lý độc lập, 1 đơn lỗi không dừng cả lô
                try {
                    if (sendOneApply(orgProxy, apply, userKeyCache)) {
                        successCount++;
                    }
                } catch (Exception e) {
                    log.error("[Cleverse] Send apply error, applyNo={}", apply.getApplyNo(), e);
                }
            }
            log.info("[Cleverse] sendAffirmInfoEmailApproval done: {}/{} sent", successCount, applyList.size());
            return successCount;
        } catch (Exception e) {
            log.error("[Cleverse] sendAffirmInfoEmailApproval error", e);
            return 0;
        } finally {
            sendLock.unlock();
        }
    }

    /**
     * Không mở transaction bao ngoài vì phải gọi web service Cleverse cho từng đơn; mỗi đơn được
     * cập nhật trong transaction riêng (TransactionTemplate) để 1 đơn lỗi không rollback đơn khác.
     */
    @Override
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public int synchronizationApprovalStatus() {
        if (!"1".equals(sendFlag())) {
            log.debug("[Cleverse-Sync] skipped (send-flag={})", sendFlag());
            return 0;
        }
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("cpnyId", syncCpnyId);
            List<CleverseApprovalApplyDto> approvalList = mapper.selectSyncApprovalList(params);
            if (approvalList == null || approvalList.isEmpty()) {
                log.info("[Cleverse-Sync] No apply to synchronize (cpnyId={}). Điều kiện: CPNY_ID = cpnyId, SEND_EMAIL_FLAG = 1,"
                        + " có MISDOCID, AFFIRM_FLAG chưa kết thúc (khác 14014308/09/10)", syncCpnyId);
                logApplyStatusSummary("[Cleverse-Sync]");
                return 0;
            }
            log.info("[Cleverse-Sync] Apply count to synchronize: {}", approvalList.size());

            // Map MISDOCID (Cleverse) -> đơn trong HR để khớp O(1)
            Map<String, CleverseApprovalApplyDto> applyByMisDocId = new HashMap<>();
            for (CleverseApprovalApplyDto apply : approvalList) {
                applyByMisDocId.put(misDocIdPrefix + safe(apply.getMisDocId()), apply);
            }

            ApprovalServiceProxy proxy = new ApprovalServiceProxy(approvalEndpoint);
            TransactionTemplate txTemplate = new TransactionTemplate(transactionManager);
            int processed = 0;
            int renewed = 0;
            for (Map.Entry<String, CleverseApprovalApplyDto> entry : applyByMisDocId.entrySet()) {
                CleverseApprovalApplyDto apply = entry.getValue();
                ApprovalDocumentStatus docStatus = getApprovalStatus(proxy, entry.getKey());
                // WS lỗi -> null / không có misDocId; status 4: bỏ qua (giữ logic bản gốc)
                if (docStatus == null || docStatus.getMisDocId() == null || docStatus.getStatus() == 4) {
                    continue;
                }
                syncApplyLock.lock();
                try {
                    try {
                        syncApprovalByApply(apply, docStatus.getSignerInfos(), txTemplate);
                        processed++;
                    } catch (Exception e) {
                        log.error("[Cleverse-Sync] Error, applyNo={}", apply.getApplyNo(), e);
                        continue;
                    }
                    // Thử lại cho đơn có cấp duyệt trên VHR mà lúc duyệt chưa hủy/gửi lại được (vd. mất kết nối Cleverse)
                    try {
                        if (resyncIfProcessedOutsideCleverse(proxy, apply.getApplyNo(), docStatus.getSignerInfos(),
                                txTemplate, null)) {
                            renewed++;
                        }
                    } catch (Exception e) {
                        log.error("[Cleverse-Resync] Error, applyNo={}", apply.getApplyNo(), e);
                    }
                } finally {
                    syncApplyLock.unlock();
                }
            }
            log.info("[Cleverse-Sync] Done: {}/{} processed, {} gửi lại do duyệt trên VHR", processed,
                    approvalList.size(), renewed);
            if (renewed > 0) {
                sendAffirmInfoEmailApproval();
            }
            return processed;
        } catch (Exception e) {
            log.error("[Cleverse-Sync] synchronizationApprovalStatus error", e);
            return 0;
        }
    }

    /**
     * Không khai báo @Transactional: phải chạy trong transaction của nghiệp vụ gọi tới để đọc được MISDOCID trước khi
     * đơn bị xóa / thấy được trạng thái hủy chưa commit; việc gọi web service hủy được hoãn tới afterCommit.
     */
    @Override
    public void cancelSentApprovalsAfterCommit(Collection<String> applyNos, boolean cancelledOnly) {
        if (!"1".equals(sendFlag())) {
            return;
        }
        List<String> nos = normalizeApplyNos(applyNos);
        if (nos.isEmpty()) {
            return;
        }
        List<String> misDocIds;
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("applyNos", nos);
            params.put("cancelledOnly", cancelledOnly ? "1" : "0");
            misDocIds = mapper.selectSentMisDocIds(params);
        } catch (Exception e) {
            log.error("[Cleverse-Cancel] selectSentMisDocIds error, applyNos={}", nos, e);
            return;
        }
        if (misDocIds == null || misDocIds.isEmpty()) {
            log.debug("[Cleverse-Cancel] applyNos={} chưa gửi Cleverse, không cần hủy", nos);
            return;
        }
        List<String> toCancel = List.copyOf(misDocIds);
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            // Không gọi web service khi đang giữ transaction/khóa dòng; rollback thì văn bản trên Cleverse giữ nguyên
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    cancelApprovals(toCancel, " ");
                }
            });
            log.info("[Cleverse-Cancel] Sẽ hủy {} văn bản sau khi commit, applyNos={}, misDocIds={}",
                    toCancel.size(), nos, toCancel);
        } else {
            cancelApprovals(toCancel, " ");
        }
    }

    @Override
    public String renewMisDocIdForUpdate(String applyNo) {
        cancelSentApprovalsAfterCommit(Collections.singletonList(applyNo), false);
        // Không bắt lỗi: thiếu MISDOCID thì đơn sẽ không bao giờ được gửi Cleverse -> để nghiệp vụ lưu đơn báo lỗi
        return mapper.selectNextMisDocId();
    }

    /**
     * Không mở transaction bao ngoài: gọi web service Cleverse cho từng đơn, việc đổi MISDOCID chạy trong transaction
     * riêng của từng đơn (TransactionTemplate).
     */
    @Override
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public int resyncAfterHrAffirm(Collection<String> applyNos) {
        if (!"1".equals(sendFlag())) {
            return 0;
        }
        List<String> nos = normalizeApplyNos(applyNos);
        if (nos.isEmpty()) {
            return 0;
        }
        int renewed = 0;
        try {
            ApprovalServiceProxy proxy = new ApprovalServiceProxy(approvalEndpoint);
            TransactionTemplate txTemplate = new TransactionTemplate(transactionManager);
            for (String applyNo : nos) {
                // Mỗi đơn xử lý độc lập, 1 đơn lỗi không dừng cả lô
                try {
                    if (resyncIfProcessedOutsideCleverse(proxy, applyNo, null, txTemplate, null)) {
                        renewed++;
                    }
                } catch (Exception e) {
                    log.error("[Cleverse-Resync] Error, applyNo={}", applyNo, e);
                }
            }
        } catch (Exception e) {
            log.error("[Cleverse-Resync] resyncAfterHrAffirm error, applyNos={}", nos, e);
        }
        if (renewed > 0) {
            // Gửi văn bản mới (MISDOCID mới, chỉ gồm các cấp còn chờ duyệt)
            sendAffirmInfoEmailApproval();
        }
        return renewed;
    }

    // ============ Đồng bộ thủ công 1 văn bản theo MISDOCID (màn hình /view-ess-check-param-list) ============

    /** Tiền tố dòng lỗi trong nhật ký của resyncIfProcessedOutsideCleverse */
    private static final String NOTE_ERROR = "[LỖI] ";
    /** Trạng thái đơn đã kết thúc: 14014308 Đã duyệt, 14014309 Từ chối, 14014310 Hủy */
    private static final Set<String> FINISHED_APPLY_FLAGS = Set.of("14014308", "14014309", "14014310");
    /** Chỉ đơn của nhân viên POST_FAMILY này mới gửi Cleverse (xem selectWaitSendApplyList) */
    private static final String CLEVERSE_POST_FAMILY = "14015813";
    private static final DateTimeFormatter TRACE_TIME_FORMAT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    /** Thời gian tối đa chờ scheduler xử lý xong đơn đang đồng bộ */
    private static final long TRACE_LOCK_WAIT_SECONDS = 60;

    private static void note(List<String> notes, String message) {
        if (notes != null) {
            notes.add(message);
        }
    }

    /** Dừng quy trình đồng bộ thủ công tại bước hiện tại (bước đã được ghi trạng thái trước khi ném). */
    private static final class TraceStop extends RuntimeException {
        private static final long serialVersionUID = 1L;

        TraceStop() {
            super(null, null, false, false);
        }
    }

    /** Trạng thái của 1 lần đồng bộ thủ công. */
    private static final class TraceCtx {
        final CleverseSyncTraceResultDto result;
        String misDocId;
        CleverseSyncTraceApplyDto apply;
        String affirmFlagBefore;
        boolean finished;
        boolean needSend;
        /** true = thao tác "Duyệt các cấp còn lại" (không bắt buộc bật send-flag) */
        boolean forceApprove;
        boolean changed;
        String timeFlag;
        ApprovalServiceProxy proxy;
        TransactionTemplate txTemplate;
        SignerInfo[] signerInfos;
        List<CleverseApprovalSignerDto> pendingAffirms = Collections.emptyList();
        final List<CleverseApprovalSignerDto> executeAffirms = new ArrayList<>();
        final List<SignerInfo> executeSigners = new ArrayList<>();
        CleverseSyncTraceStepDto current;
        long currentStart;

        TraceCtx(CleverseSyncTraceResultDto result) {
            this.result = result;
        }
    }

    @Override
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public CleverseSyncTraceResultDto traceSynchronizationByMisDocId(String inputMisDocId) {
        return runTraced(inputMisDocId, false, ctx -> runTrace(ctx, inputMisDocId));
    }

    @Override
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    public CleverseSyncTraceResultDto forceApproveRemainingByMisDocId(String inputMisDocId) {
        return runTraced(inputMisDocId, true, ctx -> runForceApprove(ctx, inputMisDocId));
    }

    /**
     * Khung chung của 2 thao tác thủ công: ghi nhật ký từng bước, bắt lỗi, đọc lại trạng thái đơn khi có thay đổi
     * và tổng hợp kết quả.
     */
    private CleverseSyncTraceResultDto runTraced(String inputMisDocId, boolean forceApprove,
                                                 java.util.function.Consumer<TraceCtx> body) {
        long startedAt = System.currentTimeMillis();
        String action = forceApprove ? "Duyệt các cấp còn lại" : "Đồng bộ";
        CleverseSyncTraceResultDto result = new CleverseSyncTraceResultDto();
        result.setInputMisDocId(inputMisDocId);
        result.setAction(forceApprove ? "FORCE_APPROVE" : "SYNC");
        result.setStartedAt(LocalDateTime.now().format(TRACE_TIME_FORMAT));
        TraceCtx ctx = new TraceCtx(result);
        ctx.forceApprove = forceApprove;
        log.info("[Cleverse-Trace] Bắt đầu {} thủ công, misDocId={}", action, inputMisDocId);
        try {
            body.accept(ctx);
        } catch (TraceStop stop) {
            // Bước dừng đã được ghi trạng thái
        } catch (Exception e) {
            log.error("[Cleverse-Trace] Lỗi không mong đợi, misDocId={}: {}", inputMisDocId, e.getMessage(), e);
            if (ctx.current == null) {
                beginStep(ctx, "UNEXPECTED", "Lỗi không mong đợi");
            }
            ctx.current.setErrorDetail(describeTraceError(e, null));
            endStep(ctx, CleverseSyncTraceStepDto.ERROR, "Lỗi không mong đợi: " + e.getMessage());
        }
        if (ctx.changed && ctx.apply != null) {
            try {
                traceSnapshot(ctx);
            } catch (Exception e) {
                log.error("[Cleverse-Trace] Không đọc lại được trạng thái đơn applyNo={}: {}", result.getApplyNo(),
                        e.getMessage(), e);
                if (ctx.current != null) {
                    ctx.current.setErrorDetail(describeTraceError(e, null));
                    endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Không đọc lại được trạng thái đơn: " + e.getMessage());
                }
            }
        }

        CleverseSyncTraceStepDto firstError = null;
        CleverseSyncTraceStepDto firstWarning = null;
        for (CleverseSyncTraceStepDto step : result.getSteps()) {
            if (firstError == null && CleverseSyncTraceStepDto.ERROR.equals(step.getStatus())) {
                firstError = step;
            }
            if (firstWarning == null && CleverseSyncTraceStepDto.WARNING.equals(step.getStatus())) {
                firstWarning = step;
            }
        }
        if (firstError != null) {
            result.setOverallStatus(CleverseSyncTraceStepDto.ERROR);
            result.setSummary(action + " thất bại tại bước " + firstError.getNo() + " - " + firstError.getTitle() + ": "
                    + firstError.getMessage());
        } else if (firstWarning != null) {
            result.setOverallStatus(CleverseSyncTraceStepDto.WARNING);
            result.setSummary(action + " kết thúc, có cảnh báo tại bước " + firstWarning.getNo() + " - "
                    + firstWarning.getTitle() + ": " + firstWarning.getMessage());
        } else {
            result.setOverallStatus(CleverseSyncTraceStepDto.SUCCESS);
            result.setSummary(ctx.changed ? action + " hoàn tất, dữ liệu VHR / Cleverse đã được cập nhật."
                    : action + " hoàn tất, không có dữ liệu nào cần cập nhật.");
        }
        result.setDurationMs(System.currentTimeMillis() - startedAt);
        log.info("[Cleverse-Trace] Kết thúc {} misDocId={}, applyNo={}, kết quả={}, {}", action, inputMisDocId,
                result.getApplyNo(), result.getOverallStatus(), result.getSummary());
        return result;
    }

    private void runTrace(TraceCtx ctx, String inputMisDocId) {
        traceConfig(ctx, inputMisDocId);
        traceFindApply(ctx);
        traceAffirmLine(ctx);
        traceConditions(ctx);
        if (ctx.needSend) {
            traceSend(ctx, "SEND", "Gửi đơn sang Cleverse (submitApproval)");
        }
        ctx.proxy = new ApprovalServiceProxy(approvalEndpoint);
        ctx.txTemplate = new TransactionTemplate(transactionManager);
        traceCleverseStatus(ctx);

        boolean renewed;
        lockSyncApply(ctx);
        try {
            if (ctx.finished) {
                beginStep(ctx, "EXECUTE", "Cập nhật kết quả duyệt vào VHR (PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE)");
                endStep(ctx, CleverseSyncTraceStepDto.SKIPPED,
                        "Đơn đã kết thúc trên VHR - không cập nhật trạng thái duyệt từ Cleverse về nữa.");
            } else {
                traceMatchSigners(ctx);
                traceSecurityMail(ctx);
                traceExecute(ctx);
            }
            renewed = traceResync(ctx);
        } finally {
            syncApplyLock.unlock();
        }
        if (renewed) {
            traceSend(ctx, "SEND_RENEW", "Gửi lại văn bản mới sang Cleverse (MISDOCID mới)");
        }
    }

    /**
     * Duyệt tất cả các cấp (AFFIRM_TYPE = 1, AFFIRM_FLAG = 0) còn lại của đơn trên VHR - dùng khi kết quả duyệt trên
     * Cleverse không đồng bộ về được. Chỉ xử lý trên VHR, không gọi Cleverse.
     */
    private void runForceApprove(TraceCtx ctx, String inputMisDocId) {
        traceConfig(ctx, inputMisDocId);
        traceFindApply(ctx);
        traceAffirmLine(ctx);
        traceForceApproveConditions(ctx);
        ctx.txTemplate = new TransactionTemplate(transactionManager);
        lockSyncApply(ctx);
        try {
            traceForceApproveExecute(ctx);
        } finally {
            syncApplyLock.unlock();
        }
    }

    /** Điều kiện duyệt bổ sung: đơn còn hiệu lực và chưa kết thúc. */
    private void traceForceApproveConditions(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "CONDITIONS", "Kiểm tra điều kiện duyệt các cấp còn lại");
        CleverseSyncTraceApplyDto apply = ctx.apply;
        List<String> d = step.getDetails();
        if (!"1".equals(safe(apply.getActivity()).trim())) {
            d.add("✘ ACTIVITY = " + safe(apply.getActivity()) + " (đơn đã bị vô hiệu / xóa mềm)");
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn không còn hiệu lực (ACTIVITY = " + safe(apply.getActivity())
                    + ") - không duyệt.");
        }
        d.add("✔ ACTIVITY = 1");
        String flag = safe(apply.getAffirmFlag()).trim();
        if (FINISHED_APPLY_FLAGS.contains(flag)) {
            d.add("✘ AFFIRM_FLAG = " + flag + " (" + safe(apply.getAffirmFlagName()) + ")");
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn đã kết thúc trên VHR (AFFIRM_FLAG = " + flag + " - "
                    + safe(apply.getAffirmFlagName()) + ") - không còn cấp nào để duyệt.");
        }
        d.add("✔ AFFIRM_FLAG = " + flag + " (" + safe(apply.getAffirmFlagName()) + ") - đơn chưa kết thúc");
        d.add("• SEND_EMAIL_FLAG = " + safe(apply.getSendEmailFlag()) + ", CPNY_ID = "
                + (!isBlank(apply.getCpnyId()) ? apply.getCpnyId() : safe(apply.getEmpCpnyId())));
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đơn còn chờ duyệt, có thể duyệt các cấp còn lại.");
    }

    /** Gọi PR_AFFIRM_EXECUTE (duyệt) lần lượt cho từng cấp còn chờ - 1 transaction, lỗi thì rollback toàn bộ. */
    private void traceForceApproveExecute(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "FORCE_APPROVE",
                "Duyệt các cấp còn lại trên VHR (PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE)");
        String applyNo = ctx.apply.getApplyNo();
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", applyNo);
        // Đọc lại sau khi giữ khóa: scheduler có thể vừa cập nhật. Procedure cập nhật mọi dòng cùng cấp nên gọi 1 lần/cấp
        Map<String, CleverseApprovalSignerDto> levels = new LinkedHashMap<>();
        for (CleverseApprovalSignerDto a : nullToEmpty(mapper.selectAffirmListByApplyNo(params))) {
            if ("1".equals(safe(a.getAffirmType()))) {
                levels.putIfAbsent(safe(a.getApplyType()) + "|" + safe(a.getApplyFlag()) + "|" + safe(a.getAffirmLevel()), a);
            }
        }
        if (levels.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.WARNING, "Không còn cấp duyệt nào đang chờ (AFFIRM_TYPE = 1, AFFIRM_FLAG = 0)"
                    + " - không có gì để duyệt.");
        }
        step.getDetails().add("Không nhập ý kiến duyệt, không gửi / hủy gì trên Cleverse; người thực hiện ghi vào UPDATED_BY.");
        CleverseSyncTraceStepDto.Table table = table("Kết quả duyệt từng cấp",
                "level", "Cấp", "empId", "Người duyệt", "applyType", "APPLY_TYPE", "applyFlag", "APPLY_FLAG",
                "message", "Thông báo procedure");
        step.getTables().add(table);
        String[] failure = new String[1];
        try {
            ctx.txTemplate.executeWithoutResult(status -> {
                for (CleverseApprovalSignerDto affirm : levels.values()) {
                    Map<String, Object> execParams = new HashMap<>();
                    execParams.put("applyNo", applyNo);
                    execParams.put("applyType", safe(affirm.getApplyType()));
                    execParams.put("applyFlag", safe(affirm.getApplyFlag()));
                    execParams.put("flag", 1);
                    execParams.put("affirmContent", "");
                    // Không đặt adminID: LanguageParameterInterceptor tự gắn tài khoản đang đăng nhập -> UPDATED_BY.
                    // adminIP = "" (khác null để interceptor không gắn IP): chỉ lưu người thực hiện
                    execParams.put("adminIP", "");
                    execParams.put("affirmLevel", safe(affirm.getAffirmLevel()));
                    execParams.put("message", "");
                    affirmEmailMapper.callAffirmExecute(execParams);
                    String message = execParams.get("message") == null ? "" : String.valueOf(execParams.get("message"));
                    table.getRows().add(row("level", affirm.getAffirmLevel(), "empId", affirm.getAffirmEmpId(),
                            "applyType", affirm.getApplyType(), "applyFlag", affirm.getApplyFlag(), "message", message));
                    log.info("[Cleverse-Trace] Duyệt bổ sung applyNo={}, affirmLevel={}, message={}", applyNo,
                            affirm.getAffirmLevel(), message);
                    if (message.toUpperCase(Locale.ROOT).contains("ERROR")) {
                        failure[0] = "cấp " + affirm.getAffirmLevel() + ": " + message;
                        status.setRollbackOnly();
                        return;
                    }
                }
            });
        } catch (Exception e) {
            log.error("[Cleverse-Trace] Duyệt bổ sung lỗi, applyNo={}", applyNo, e);
            step.setErrorDetail(describeTraceError(e, null));
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Lỗi khi gọi PR_AFFIRM_EXECUTE - đã rollback, chưa cấp nào được"
                    + " duyệt: " + e.getMessage());
        }
        if (failure[0] != null) {
            step.setErrorDetail(failure[0]);
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "PR_AFFIRM_EXECUTE báo lỗi ở " + failure[0]
                    + " - đã rollback, chưa cấp nào được duyệt.");
        }
        ctx.changed = true;
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đã duyệt " + levels.size() + " cấp còn lại trên VHR.");
    }

    /** Bước 1: chuẩn hóa MISDOCID, hiển thị cấu hình, kiểm tra cờ bật/tắt. */
    private void traceConfig(TraceCtx ctx, String inputMisDocId) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "CONFIG", "Kiểm tra MISDOCID và cấu hình Cleverse");
        String id = safe(inputMisDocId).trim();
        if (id.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Chưa nhập MISDOCID.");
        }
        String prefix = safe(misDocIdPrefix);
        if (!prefix.isEmpty() && id.startsWith(prefix)) {
            id = id.substring(prefix.length()).trim();
            step.getDetails().add("Đã bỏ tiền tố \"" + prefix + "\" (cleverse.approval.mis-doc-id-prefix) khỏi MISDOCID nhập.");
        }
        if (id.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "MISDOCID chỉ có tiền tố \"" + prefix + "\", thiếu phần mã.");
        }
        ctx.misDocId = id;
        ctx.result.setMisDocId(id);
        ctx.result.setCleverseMisDocId(prefix + id);
        if (ctx.forceApprove) {
            // Duyệt các cấp còn lại chỉ xử lý trên VHR - không cần cấu hình Cleverse
            endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "MISDOCID cần duyệt: " + id + ".");
            return;
        }

        String send = sendFlag();
        String sync = environment.getProperty("cleverse.approval.sync-flag", "1");
        List<String> d = step.getDetails();
        d.add("MISDOCID trong VHR: " + id + " | trên Cleverse: " + prefix + id);
        d.add("cleverse.approval.send-flag = " + send + " (1 = bật gửi / đồng bộ Cleverse)");
        d.add("cleverse.approval.sync-flag = " + sync + " (1 = scheduler tự đồng bộ theo lịch "
                + environment.getProperty("cleverse.approval.sync-cron", "30 0/20 * * * *") + ")");
        d.add("cleverse.approval.endpoint = " + approvalEndpoint);
        d.add("cleverse.approval.org-endpoint = " + orgEndpoint);
        d.add("systemId = " + systemId + " | companyId = " + companyId + " | formCode = " + formCode);
        d.add("cleverse.approval.cpny-id = " + syncCpnyId + " | sync-admin-ip = " + syncAdminIp);
        d.add("cleverse.mail.send-flag = " + mailSendFlag() + " | mail báo bảo vệ: " + securityEmail);

        if (!"1".equals(send)) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "cleverse.approval.send-flag = " + send
                    + ": chức năng gửi / đồng bộ Cleverse đang TẮT (scheduler cũng bỏ qua). Bật lại ở màn hình Cấu hình"
                    + " hệ thống rồi chạy lại.");
        }
        if (!"1".equals(sync)) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Scheduler đồng bộ định kỳ đang tắt (sync-flag = " + sync
                    + "); đồng bộ thủ công vẫn thực hiện.");
            return;
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Cấu hình hợp lệ, MISDOCID cần đồng bộ: " + id + ".");
    }

    /** Bước 2: tìm đơn theo MISDOCID trong 5 bảng đơn (không lọc trạng thái). */
    private void traceFindApply(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "FIND_APPLY", "Tìm đơn trong VHR theo MISDOCID");
        Map<String, Object> params = new HashMap<>();
        params.put("misDocId", ctx.misDocId);
        List<CleverseSyncTraceApplyDto> applies = nullToEmpty(mapper.selectTraceApplyList(params));
        step.getDetails().add("Tìm trong ESS_LEAVE_APPLY_TB, ESS_APPLY_OT, ESS_APPLY_OT_OVER, ESS_CARD_APPLY_TB,"
                + " EDU_TRAINING_REGISTER theo MISDOCID = " + ctx.misDocId);
        if (applies.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Không tìm thấy đơn nào có MISDOCID = " + ctx.misDocId
                    + ". Có thể: nhập sai mã; đơn đã bị xóa / xin phép lại; hoặc đơn đã được gửi lại với MISDOCID mới"
                    + " (khi có cấp duyệt trên VHR, văn bản cũ bị hủy và đơn nhận MISDOCID mới).");
        }
        step.getTables().add(applyTable("Đơn tìm thấy", applies));
        CleverseSyncTraceApplyDto apply = applies.get(0);
        ctx.apply = apply;
        ctx.affirmFlagBefore = apply.getAffirmFlag();
        ctx.result.setApplyNo(apply.getApplyNo());
        ctx.result.setApplySource(apply.getApplySource());
        String desc = "APPLY_NO = " + apply.getApplyNo() + " - " + applySourceLabel(apply.getApplySource()) + " - "
                + safe(apply.getEmpId()) + " " + safe(apply.getLocalName());
        if (applies.size() > 1) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Có " + applies.size() + " đơn trùng MISDOCID, xử lý đơn đầu tiên: "
                    + desc + ".");
            return;
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Tìm thấy đơn " + desc + ".");
    }

    /** Bước 3: tuyến duyệt SY_AFFIRM_EMAIL của đơn. */
    private void traceAffirmLine(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "AFFIRM_LINE", "Tuyến duyệt của đơn trong VHR (SY_AFFIRM_EMAIL)");
        List<CleverseSyncTraceAffirmDto> line = loadAffirmLine(ctx.apply.getApplyNo());
        if (line.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn không có dòng nào trong SY_AFFIRM_EMAIL - không có tuyến"
                    + " duyệt để gửi / đồng bộ với Cleverse.");
        }
        step.getTables().add(affirmTable("Tuyến duyệt", line));
        long approvers = line.stream().filter(a -> "1".equals(safe(a.getAffirmType()).trim())).count();
        long pending = line.stream().filter(a -> "1".equals(safe(a.getAffirmType()).trim())
                && "0".equals(safe(a.getAffirmFlag()).trim())).count();
        long noEmail = line.stream().filter(a -> "1".equals(safe(a.getAffirmType()).trim()) && isBlank(a.getEmail())).count();
        String msg = approvers + " cấp duyệt, " + pending + " cấp đang chờ duyệt trên VHR.";
        if (approvers == 0) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn không có người duyệt (AFFIRM_TYPE = 1) trong SY_AFFIRM_EMAIL.");
        }
        if (noEmail > 0) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, msg + " " + noEmail + " người duyệt không có email"
                    + " (HR_PERSONAL_INFO.EMAIL) - chỉ khớp được với Cleverse theo thứ tự cấp (AFFIRM_LEVEL).");
            return;
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, msg);
    }

    /** Bước 4: các điều kiện để scheduler đồng bộ đơn (giống selectSyncApprovalList). */
    private void traceConditions(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "CONDITIONS", "Kiểm tra điều kiện đồng bộ (giống scheduler)");
        CleverseSyncTraceApplyDto apply = ctx.apply;
        List<String> d = step.getDetails();
        List<String> blocking = new ArrayList<>();

        if ("TRAIN".equals(apply.getApplySource())) {
            d.add("✘ Loại đơn: Đào tạo - scheduler chỉ gửi đơn đào tạo sang Cleverse, không đồng bộ trạng thái duyệt về VHR.");
            blocking.add("Đơn đào tạo không thuộc phạm vi đồng bộ trạng thái");
        } else {
            d.add("✔ Loại đơn: " + applySourceLabel(apply.getApplySource()));
        }
        if ("1".equals(safe(apply.getActivity()).trim())) {
            d.add("✔ ACTIVITY = 1");
        } else {
            d.add("✘ ACTIVITY = " + safe(apply.getActivity()) + " (đơn đã bị vô hiệu / xóa mềm)");
            blocking.add("ACTIVITY = " + safe(apply.getActivity()));
        }
        String cpny = !isBlank(apply.getCpnyId()) ? apply.getCpnyId().trim() : safe(apply.getEmpCpnyId()).trim();
        if (syncCpnyId.equals(cpny)) {
            d.add("✔ CPNY_ID = " + cpny + " (khớp cleverse.approval.cpny-id)");
        } else {
            d.add("✘ CPNY_ID của đơn = " + cpny + " khác cleverse.approval.cpny-id = " + syncCpnyId
                    + " - scheduler không lấy đơn này");
            blocking.add("CPNY_ID của đơn (" + cpny + ") khác cleverse.approval.cpny-id (" + syncCpnyId + ")");
        }
        String flag = safe(apply.getAffirmFlag()).trim();
        ctx.finished = FINISHED_APPLY_FLAGS.contains(flag);
        if (ctx.finished) {
            d.add("⚠ AFFIRM_FLAG = " + flag + " (" + safe(apply.getAffirmFlagName()) + ") - đơn đã kết thúc trên VHR,"
                    + " scheduler không đồng bộ nữa; chỉ đối chiếu và hủy văn bản còn treo trên Cleverse (nếu có).");
        } else {
            d.add("✔ AFFIRM_FLAG = " + flag + " (" + safe(apply.getAffirmFlagName()) + ") - đơn chưa kết thúc");
        }
        String sendEmail = safe(apply.getSendEmailFlag()).trim();
        if ("1".equals(sendEmail)) {
            d.add("✔ SEND_EMAIL_FLAG = 1 (đã gửi sang Cleverse)");
        } else {
            d.add("⚠ SEND_EMAIL_FLAG = " + (sendEmail.isEmpty() ? "(trống)" : sendEmail) + " - đơn CHƯA được gửi sang Cleverse");
        }
        String postFamily = safe(apply.getPostFamily()).trim();
        if (CLEVERSE_POST_FAMILY.equals(postFamily)) {
            d.add("✔ POST_FAMILY của nhân viên = " + CLEVERSE_POST_FAMILY + " (thuộc đối tượng gửi Cleverse)");
        } else {
            d.add("⚠ POST_FAMILY của nhân viên = " + (postFamily.isEmpty() ? "(trống)" : postFamily)
                    + " - chỉ nhân viên POST_FAMILY = " + CLEVERSE_POST_FAMILY + " mới được gửi đơn sang Cleverse");
        }

        if (!blocking.isEmpty()) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn không thỏa điều kiện đồng bộ: " + String.join("; ", blocking) + ".");
        }
        if (!"1".equals(sendEmail)) {
            if (ctx.finished) {
                throw stop(ctx, CleverseSyncTraceStepDto.WARNING, "Đơn đã kết thúc trên VHR và chưa từng gửi sang Cleverse"
                        + " - không có văn bản nào trên Cleverse để đồng bộ.");
            }
            ctx.needSend = true;
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Đơn chưa được gửi sang Cleverse (thường do mất kết nối lúc lưu"
                    + " đơn) - sẽ gửi ở bước tiếp theo.");
            return;
        }
        if (ctx.finished) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Đơn đã kết thúc trên VHR - chỉ đối chiếu với Cleverse.");
            return;
        }
        loadTimeFlag(ctx, step);
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đơn thỏa điều kiện, nằm trong danh sách scheduler đồng bộ.");
    }

    /** Lấy TIME_FLAG (đơn nghỉ bắt đầu sau giờ vào ca) bằng chính câu SQL của scheduler, lọc theo APPLY_NO. */
    private void loadTimeFlag(TraceCtx ctx, CleverseSyncTraceStepDto step) {
        Map<String, Object> params = new HashMap<>();
        params.put("cpnyId", syncCpnyId);
        params.put("applyNo", ctx.apply.getApplyNo());
        List<CleverseApprovalApplyDto> rows = nullToEmpty(mapper.selectSyncApprovalList(params));
        if (rows.isEmpty()) {
            step.getDetails().add("⚠ Câu SQL của scheduler (selectSyncApprovalList) không trả về đơn này.");
            ctx.timeFlag = "0";
            return;
        }
        ctx.timeFlag = safe(rows.get(0).getTimeFlag());
        step.getDetails().add("✔ Có trong danh sách scheduler (selectSyncApprovalList), TIME_FLAG = " + ctx.timeFlag
                + (("1".equals(ctx.timeFlag)) ? " (đơn nghỉ bắt đầu sau giờ vào ca - cần báo bảo vệ)" : ""));
    }

    /** Gửi đơn (SEND_EMAIL_FLAG = 0) sang Cleverse - cùng logic sendOneApply nhưng ghi chi tiết từng người ký. */
    private void traceSend(TraceCtx ctx, String code, String title) {
        CleverseSyncTraceStepDto step = beginStep(ctx, code, title);
        CleverseSyncTraceApplyDto apply = ctx.apply;
        String postFamily = safe(apply.getPostFamily()).trim();
        if (!CLEVERSE_POST_FAMILY.equals(postFamily)) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Nhân viên có POST_FAMILY = " + (postFamily.isEmpty() ? "(trống)" : postFamily)
                    + ", chỉ nhân viên POST_FAMILY = " + CLEVERSE_POST_FAMILY + " mới gửi đơn sang Cleverse - đơn này"
                    + " được duyệt trên VHR.");
        }
        sendLock.lock();
        try {
            Map<String, Object> waitParams = new HashMap<>();
            waitParams.put("cpnyId", syncCpnyId);
            waitParams.put("applyNo", apply.getApplyNo());
            List<CleverseApprovalApplyDto> waits = nullToEmpty(mapper.selectWaitSendApplyList(waitParams));
            if (waits.isEmpty()) {
                throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đơn không có trong danh sách chờ gửi (selectWaitSendApplyList)."
                        + " Điều kiện: AFFIRM_FLAG IN (14014306, 14014307), CPNY_ID = " + syncCpnyId + ", ACTIVITY = 1,"
                        + " SEND_EMAIL_FLAG = 0, có MISDOCID, PERSON_ID / CREATED_BY không bắt đầu bằng 111111, nhân viên"
                        + " thuộc CPNY_ID và POST_FAMILY = " + CLEVERSE_POST_FAMILY + ". Có thể đơn vừa được scheduler gửi.");
            }
            CleverseApprovalApplyDto wait = waits.get(0);
            step.getDetails().add("MISDOCID gửi: " + misDocIdPrefix + wait.getMisDocId());

            NeoOrgWsProxy orgProxy = new NeoOrgWsProxy(orgEndpoint);
            try {
                orgProxy.searchUserByEmpolyeeNo(healthCheckEmpId);
                step.getDetails().add("✔ Kết nối NeoOrgWs (" + orgEndpoint + ") OK");
            } catch (Exception e) {
                log.error("[Cleverse-Trace] NeoOrgWs unreachable ({}){}", orgEndpoint, describeWsError(e), e);
                step.setErrorDetail(describeTraceError(e, orgEndpoint));
                throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Không kết nối được dịch vụ tổ chức Cleverse (NeoOrgWs: "
                        + orgEndpoint + "). Đơn vẫn giữ SEND_EMAIL_FLAG = 0, scheduler sẽ gửi lại khi kết nối được.");
            }

            Map<String, Object> params = new HashMap<>();
            params.put("applyNo", apply.getApplyNo());
            List<CleverseApprovalSignerDto> affirmList = nullToEmpty(mapper.selectAffirmListByApplyNo(params));
            List<CleverseApprovalSignerDto> receiverList = nullToEmpty(mapper.selectReceiverListByApplyNo(params));
            if (affirmList.isEmpty()) {
                throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Không còn người duyệt / người lập nào chờ xử lý"
                        + " (SY_AFFIRM_EMAIL: AFFIRM_TYPE khác 3, AFFIRM_FLAG = 0) - không có gì để gửi.");
            }

            CleverseSyncTraceStepDto.Table table = table("Người ký / người nhận gửi sang Cleverse",
                    "role", "Vai trò", "level", "Cấp", "empId", "Mã NV", "userKey", "userKey Cleverse", "result", "Kết quả tra cứu");
            Map<String, String> userKeyCache = new HashMap<>();
            int missing = 0;
            List<CleverseApprovalSignerDto> all = new ArrayList<>(affirmList);
            all.addAll(receiverList);
            for (CleverseApprovalSignerDto signer : all) {
                String role = signer.getReceiverType() != null ? signer.getReceiverType()
                        : ("0".equals(safe(signer.getAssignType())) ? "Người lập (기안)" : "Người duyệt (결재)");
                String empId = signer.getAffirmEmpId();
                String lookup;
                if (isBlank(empId)) {
                    lookup = "Không có mã NV";
                    missing++;
                } else if (userKeyCache.containsKey(empId)) {
                    signer.setUserKey(userKeyCache.get(empId));
                    lookup = signer.getUserKey() != null ? "OK" : "Không có user trên Cleverse";
                    if (signer.getUserKey() == null) {
                        missing++;
                    }
                } else {
                    String userKey = null;
                    try {
                        OrgUserVO[] users = orgProxy.searchUserByEmpolyeeNo(empId);
                        if (users != null && users.length > 0) {
                            userKey = users[0].getUserKey();
                            lookup = "OK";
                        } else {
                            lookup = "Không có user trên Cleverse";
                        }
                    } catch (Exception e) {
                        log.error("[Cleverse-Trace] searchUserByEmpolyeeNo error, empId={}{}", empId, describeWsError(e), e);
                        lookup = "Lỗi tra cứu: " + e.getMessage();
                    }
                    if (userKey == null) {
                        missing++;
                    }
                    userKeyCache.put(empId, userKey);
                    signer.setUserKey(userKey);
                }
                table.getRows().add(row("role", role, "level", signer.getAffirmLevel(), "empId", empId,
                        "userKey", signer.getUserKey(), "result", lookup));
            }
            step.getTables().add(table);

            String docTitle = buildTitle(wait);
            String content = buildContent(wait);
            step.getDetails().add("Tiêu đề văn bản: " + docTitle);
            String response;
            try {
                response = doSubmitApproval(docTitle, content, wait.getMisDocId(), affirmList, receiverList);
            } catch (Exception e) {
                log.error("[Cleverse-Trace] submitApproval error, misDocId={}{}\n  signers: {}\n  receivers: {}",
                        misDocIdPrefix + wait.getMisDocId(), describeWsError(e), describeSigners(affirmList),
                        describeSigners(receiverList), e);
                step.setErrorDetail(describeTraceError(e, approvalEndpoint) + "\n  request: endpoint=" + approvalEndpoint
                        + ", systemId=" + systemId + ", companyId=" + companyId + ", formCode=" + formCode
                        + "\n  signers: " + describeSigners(affirmList) + "\n  receivers: " + describeSigners(receiverList));
                throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Gửi văn bản sang Cleverse thất bại"
                        + (missing > 0 ? " (" + missing + " người không có userKey Cleverse - nguyên nhân thường gặp)" : "")
                        + ". Xem chi tiết lỗi bên dưới.");
            }
            step.getDetails().add("✔ Cleverse response: " + response);

            int updated;
            try {
                updated = mapper.updateAttApplySendFlag(params) + mapper.updateOtApplySendFlag(params)
                        + mapper.updateOtOverApplySendFlag(params) + mapper.updateCardApplySendFlag(params)
                        + mapper.updateTrainApplySendFlag(params);
            } catch (Exception e) {
                log.error("[Cleverse-Trace] updateApplySendFlag error, applyNo={}", apply.getApplyNo(), e);
                step.setErrorDetail(describeTraceError(e, null));
                ctx.changed = true;
                throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Đã gửi văn bản lên Cleverse nhưng không cập nhật được"
                        + " SEND_EMAIL_FLAG = 1 - cần cập nhật tay để tránh scheduler gửi trùng.");
            }
            step.getDetails().add("✔ Đã cập nhật SEND_EMAIL_FLAG = 1 (" + updated + " dòng)");
            ctx.changed = true;
            apply.setSendEmailFlag("1");
            apply.setMisDocId(wait.getMisDocId());
            ctx.misDocId = wait.getMisDocId();
            ctx.result.setMisDocId(ctx.misDocId);
            ctx.result.setCleverseMisDocId(misDocIdPrefix + ctx.misDocId);
            loadTimeFlag(ctx, step);
            if (missing > 0) {
                endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Đã gửi văn bản lên Cleverse, nhưng " + missing
                        + " người không có userKey Cleverse - kiểm tra lại tuyến duyệt trên Cleverse.");
                return;
            }
            endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đã gửi văn bản " + misDocIdPrefix + ctx.misDocId + " lên Cleverse.");
        } finally {
            sendLock.unlock();
        }
    }

    /** Lấy trạng thái văn bản và người ký trên Cleverse (getStatusByMisId). */
    private void traceCleverseStatus(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "CLEVERSE_STATUS", "Lấy trạng thái văn bản trên Cleverse (getStatusByMisId)");
        String fullId = misDocIdPrefix + ctx.misDocId;
        step.getDetails().add("Gọi " + approvalEndpoint + " - systemId = " + systemId + ", misDocId = " + fullId);
        ApprovalDocumentStatus docStatus;
        try {
            MisKey misKey = new MisKey();
            misKey.setSystemId(systemId);
            misKey.setMisDocId(fullId);
            docStatus = ctx.proxy.getStatusByMisId(misKey);
        } catch (Exception e) {
            log.error("[Cleverse-Trace] getStatusByMisId error, misDocId={}{}", fullId, describeWsError(e), e);
            step.setErrorDetail(describeTraceError(e, approvalEndpoint));
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Gọi Cleverse lấy trạng thái văn bản thất bại. Xem chi tiết lỗi"
                    + " bên dưới (lỗi mạng / VPN, sai systemId, hoặc văn bản không tồn tại trên Cleverse).");
        }
        if (docStatus == null || docStatus.getMisDocId() == null) {
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Cleverse không trả về văn bản " + fullId + ". Có thể văn bản"
                    + " chưa được gửi thành công, đã bị hủy, hoặc sai systemId / tiền tố MISDOCID.");
        }
        ctx.signerInfos = docStatus.getSignerInfos();
        step.getDetails().add("Trạng thái văn bản (status) = " + docStatus.getStatus() + " | tiêu đề: " + safe(docStatus.getTitle())
                + (isBlank(docStatus.getStdDate()) ? "" : " | ngày: " + docStatus.getStdDate()));
        SignerInfo[] signers = ctx.signerInfos;
        int approved = 0;
        int rejected = 0;
        int waiting = 0;
        if (signers != null && signers.length > 0) {
            CleverseSyncTraceStepDto.Table table = table("Người ký trên Cleverse",
                    "sequence", "Thứ tự", "userName", "Họ tên", "deptName", "Phòng ban", "email", "Email",
                    "status", "Trạng thái", "comment", "Ý kiến", "endDate", "Thời gian xử lý");
            for (SignerInfo s : signers) {
                if (s == null) {
                    continue;
                }
                if (s.getStatus() == 0) {
                    waiting++;
                } else if (s.getStatus() == 1) {
                    approved++;
                } else if (s.getStatus() == 2) {
                    rejected++;
                }
                table.getRows().add(row("sequence", s.getSequence(), "userName", s.getUserName(), "deptName", s.getDeptName(),
                        "email", s.getEmailAddr(), "status", signerStatusLabel(s.getStatus()), "comment", s.getComment(),
                        "endDate", s.getEndDate()));
            }
            step.getTables().add(table);
        }
        if (docStatus.getStatus() == 4) {
            throw stop(ctx, CleverseSyncTraceStepDto.WARNING, "Văn bản trên Cleverse có status = 4 - scheduler bỏ qua văn bản"
                    + " này (giữ logic bản gốc), không cập nhật về VHR.");
        }
        if (signers == null || signers.length == 0) {
            throw stop(ctx, CleverseSyncTraceStepDto.WARNING, "Văn bản trên Cleverse không có người ký - không có gì để đồng bộ.");
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Văn bản có " + signers.length + " người ký: " + approved + " đã duyệt, "
                + rejected + " từ chối, " + waiting + " đang chờ.");
    }

    /** Chờ scheduler xử lý xong đơn đang đồng bộ (tránh cùng cập nhật 1 cấp duyệt 2 lần). */
    private void lockSyncApply(TraceCtx ctx) {
        try {
            if (syncApplyLock.tryLock(TRACE_LOCK_WAIT_SECONDS, TimeUnit.SECONDS)) {
                return;
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        beginStep(ctx, "LOCK", "Chờ scheduler đồng bộ");
        throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Scheduler đồng bộ Cleverse đang cập nhật đơn khác quá "
                + TRACE_LOCK_WAIT_SECONDS + " giây - vui lòng thử lại sau.");
    }

    /** Đối chiếu các cấp còn chờ trên VHR với người ký trên Cleverse (findSigner như scheduler). */
    private void traceMatchSigners(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "MATCH", "Đối chiếu người duyệt VHR với người ký Cleverse");
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", ctx.apply.getApplyNo());
        // Đọc lại sau khi giữ khóa: scheduler có thể vừa cập nhật
        ctx.pendingAffirms = nullToEmpty(mapper.selectAffirmListByApplyNo(params));
        List<CleverseApprovalSignerDto> approvers = ctx.pendingAffirms.stream()
                .filter(a -> "1".equals(safe(a.getAffirmType()))).toList();
        if (approvers.isEmpty()) {
            endStep(ctx, CleverseSyncTraceStepDto.INFO, "Không còn cấp duyệt nào đang chờ trên VHR.");
            return;
        }
        CleverseSyncTraceStepDto.Table table = table("Đối chiếu từng cấp đang chờ trên VHR",
                "level", "Cấp", "empId", "Mã NV", "email", "Email VHR", "signer", "Người ký Cleverse khớp",
                "cleverseStatus", "Trạng thái Cleverse", "action", "Xử lý");
        int notFound = 0;
        for (CleverseApprovalSignerDto affirm : approvers) {
            SignerInfo signer = findSigner(affirm, ctx.signerInfos);
            String action;
            if (signer == null) {
                notFound++;
                action = "✘ Không tìm thấy người ký tương ứng (khớp theo email, nếu không được thì theo thứ tự cấp ="
                        + " AFFIRM_LEVEL và phải duy nhất)";
            } else if (signer.getStatus() == 0) {
                action = "Chờ xử lý trên Cleverse - chưa cập nhật";
            } else {
                action = "Sẽ cập nhật: " + signerStatusLabel(signer.getStatus());
                ctx.executeAffirms.add(affirm);
                ctx.executeSigners.add(signer);
            }
            table.getRows().add(row("level", affirm.getAffirmLevel(), "empId", affirm.getAffirmEmpId(), "email", affirm.getEmail(),
                    "signer", signer == null ? "" : signer.getSequence() + " - " + safe(signer.getUserName()) + " <"
                            + safe(signer.getEmailAddr()) + ">",
                    "cleverseStatus", signer == null ? "" : signerStatusLabel(signer.getStatus()), "action", action));
        }
        step.getTables().add(table);
        String msg = approvers.size() + " cấp đang chờ trên VHR, " + ctx.executeAffirms.size()
                + " cấp đã xử lý trên Cleverse cần cập nhật về VHR.";
        if (notFound > 0) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, msg + " " + notFound + " cấp không tìm thấy người ký tương ứng trên"
                    + " Cleverse - kiểm tra email (HR_PERSONAL_INFO.EMAIL) và tuyến duyệt trên Cleverse.");
            return;
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, msg);
    }

    /** Báo bảo vệ 1 lần/đơn khi cấp 2 còn chờ duyệt và đơn nghỉ bắt đầu sau giờ vào ca (như syncApprovalByApply). */
    private void traceSecurityMail(TraceCtx ctx) {
        beginStep(ctx, "SECURITY_MAIL", "Báo bảo vệ (đơn nghỉ bắt đầu sau giờ vào ca)");
        if (!"1".equals(ctx.timeFlag)) {
            endStep(ctx, CleverseSyncTraceStepDto.SKIPPED, "Không áp dụng (TIME_FLAG = " + safe(ctx.timeFlag)
                    + "; chỉ đơn nghỉ bắt đầu sau giờ vào ca đầu tiên mới báo bảo vệ).");
            return;
        }
        if (ctx.pendingAffirms.stream().noneMatch(a -> "2".equals(safe(a.getAffirmLevel())))) {
            endStep(ctx, CleverseSyncTraceStepDto.SKIPPED, "Không áp dụng (không còn cấp 2 đang chờ duyệt).");
            return;
        }
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", ctx.apply.getApplyNo());
        if (nullToEmpty(mapper.selectApplyLeaveData(params)).isEmpty()) {
            endStep(ctx, CleverseSyncTraceStepDto.INFO, "Đã báo bảo vệ trước đó (ESS_LEAVE_APPLY_TB.ATTENDACE_FLAG đã đánh dấu).");
            return;
        }
        sendAttendanceEmail(ctx.apply.getApplyNo());
        mapper.updateAttendanceFlag(params);
        ctx.changed = true;
        if (!"1".equals(mailSendFlag())) {
            endStep(ctx, CleverseSyncTraceStepDto.INFO, "cleverse.mail.send-flag = " + mailSendFlag() + ": không gửi mail,"
                    + " chỉ đánh dấu ATTENDACE_FLAG = 1.");
            return;
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đã gửi mail báo bảo vệ tới " + securityEmail
                + " (kết quả gửi xem log [Cleverse-Mail]) và đánh dấu ATTENDACE_FLAG = 1.");
    }

    /** Gọi PR_AFFIRM_EXECUTE cho các cấp đã xử lý trên Cleverse - 1 transaction, lỗi thì rollback toàn bộ. */
    private void traceExecute(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "EXECUTE",
                "Cập nhật kết quả duyệt vào VHR (PKG_AFFIRM_EMAIL.PR_AFFIRM_EXECUTE)");
        if (ctx.executeAffirms.isEmpty()) {
            endStep(ctx, CleverseSyncTraceStepDto.SKIPPED, "Không có cấp nào đã xử lý trên Cleverse mà VHR chưa cập nhật.");
            return;
        }
        String applyNo = ctx.apply.getApplyNo();
        CleverseSyncTraceStepDto.Table table = table("Kết quả gọi PR_AFFIRM_EXECUTE",
                "level", "Cấp", "applyType", "APPLY_TYPE", "applyFlag", "APPLY_FLAG", "flag", "Kết quả duyệt",
                "comment", "Ý kiến", "message", "Thông báo procedure");
        step.getTables().add(table);
        String[] failure = new String[1];
        try {
            ctx.txTemplate.executeWithoutResult(status -> {
                for (int i = 0; i < ctx.executeAffirms.size(); i++) {
                    CleverseApprovalSignerDto affirm = ctx.executeAffirms.get(i);
                    SignerInfo signer = ctx.executeSigners.get(i);
                    Map<String, Object> execParams = new HashMap<>();
                    execParams.put("applyNo", applyNo);
                    execParams.put("applyType", safe(affirm.getApplyType()));
                    execParams.put("applyFlag", safe(affirm.getApplyFlag()));
                    execParams.put("flag", signer.getStatus());
                    execParams.put("affirmContent", safe(signer.getComment()));
                    execParams.put("adminID", "");
                    execParams.put("adminIP", syncAdminIp);
                    execParams.put("affirmLevel", safe(affirm.getAffirmLevel()));
                    execParams.put("message", "");
                    affirmEmailMapper.callAffirmExecute(execParams);
                    String message = execParams.get("message") == null ? "" : String.valueOf(execParams.get("message"));
                    table.getRows().add(row("level", affirm.getAffirmLevel(), "applyType", affirm.getApplyType(),
                            "applyFlag", affirm.getApplyFlag(), "flag", signerStatusLabel(signer.getStatus()),
                            "comment", signer.getComment(), "message", message));
                    log.info("[Cleverse-Trace] applyNo={}, affirmLevel={}, affirmFlag={}, message={}", applyNo,
                            affirm.getAffirmLevel(), signer.getStatus(), message);
                    // Procedure tự bắt lỗi (WHEN OTHERS) và trả về "SQLCODE--ERROR: ..." qua tham số OUT
                    if (message.toUpperCase(Locale.ROOT).contains("ERROR")) {
                        failure[0] = "cấp " + affirm.getAffirmLevel() + ": " + message;
                        status.setRollbackOnly();
                        return;
                    }
                }
            });
        } catch (Exception e) {
            log.error("[Cleverse-Trace] PR_AFFIRM_EXECUTE error, applyNo={}", applyNo, e);
            step.setErrorDetail(describeTraceError(e, null));
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "Lỗi khi gọi PR_AFFIRM_EXECUTE - đã rollback toàn bộ cập nhật"
                    + " của đơn: " + e.getMessage());
        }
        if (failure[0] != null) {
            step.setErrorDetail(failure[0]);
            throw stop(ctx, CleverseSyncTraceStepDto.ERROR, "PR_AFFIRM_EXECUTE báo lỗi ở " + failure[0]
                    + " - đã rollback toàn bộ cập nhật của đơn.");
        }
        ctx.changed = true;
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đã cập nhật " + ctx.executeAffirms.size() + " cấp duyệt từ Cleverse"
                + " vào VHR.");
    }

    /** Cấp đã xử lý trên VHR mà Cleverse còn chờ: hủy văn bản cũ, đổi MISDOCID để gửi lại (resyncIfProcessedOutsideCleverse). */
    private boolean traceResync(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "RESYNC",
                "Kiểm tra cấp đã duyệt trên VHR mà Cleverse chưa xử lý (hủy / gửi lại văn bản)");
        List<String> notes = new ArrayList<>();
        boolean renewed;
        try {
            renewed = resyncIfProcessedOutsideCleverse(ctx.proxy, ctx.apply.getApplyNo(), ctx.signerInfos, ctx.txTemplate, notes);
        } catch (Exception e) {
            log.error("[Cleverse-Trace] resync error, applyNo={}", ctx.apply.getApplyNo(), e);
            step.getDetails().addAll(notes);
            step.setErrorDetail(describeTraceError(e, approvalEndpoint));
            endStep(ctx, CleverseSyncTraceStepDto.ERROR, "Lỗi khi kiểm tra / gửi lại văn bản: " + e.getMessage());
            return false;
        }
        step.getDetails().addAll(notes);
        String error = notes.stream().filter(n -> n.startsWith(NOTE_ERROR)).findFirst().orElse(null);
        if (notes.stream().anyMatch(n -> n.startsWith("Đã hủy văn bản"))) {
            ctx.changed = true;
        }
        if (error != null) {
            endStep(ctx, CleverseSyncTraceStepDto.ERROR, error.substring(NOTE_ERROR.length()));
            return false;
        }
        if (!renewed) {
            endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, notes.isEmpty() ? "Không cần hủy / gửi lại văn bản."
                    : notes.get(notes.size() - 1));
            return false;
        }
        ctx.changed = true;
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", ctx.apply.getApplyNo());
        List<CleverseSyncTraceApplyDto> reloaded = nullToEmpty(mapper.selectTraceApplyList(params));
        if (!reloaded.isEmpty()) {
            ctx.apply = reloaded.get(0);
        }
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "Đã hủy văn bản cũ và cấp MISDOCID mới " + safe(ctx.apply.getMisDocId())
                + " - gửi lại ở bước tiếp theo.");
        return true;
    }

    /** Bước cuối: đọc lại đơn + tuyến duyệt sau khi đã cập nhật. */
    private void traceSnapshot(TraceCtx ctx) {
        CleverseSyncTraceStepDto step = beginStep(ctx, "RESULT", "Trạng thái đơn trên VHR sau đồng bộ");
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", ctx.apply.getApplyNo());
        List<CleverseSyncTraceApplyDto> applies = nullToEmpty(mapper.selectTraceApplyList(params));
        if (applies.isEmpty()) {
            endStep(ctx, CleverseSyncTraceStepDto.WARNING, "Không còn tìm thấy đơn APPLY_NO = " + ctx.apply.getApplyNo() + ".");
            return;
        }
        CleverseSyncTraceApplyDto after = applies.get(0);
        step.getTables().add(applyTable("Đơn", applies));
        step.getTables().add(affirmTable("Tuyến duyệt", loadAffirmLine(after.getApplyNo())));
        ctx.result.setMisDocId(after.getMisDocId());
        ctx.result.setCleverseMisDocId(misDocIdPrefix + safe(after.getMisDocId()));
        endStep(ctx, CleverseSyncTraceStepDto.SUCCESS, "AFFIRM_FLAG: " + safe(ctx.affirmFlagBefore) + " -> "
                + safe(after.getAffirmFlag()) + " (" + safe(after.getAffirmFlagName()) + "), SEND_EMAIL_FLAG = "
                + safe(after.getSendEmailFlag()) + ", MISDOCID = " + safe(after.getMisDocId()) + ".");
    }

    private List<CleverseSyncTraceAffirmDto> loadAffirmLine(String applyNo) {
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", applyNo);
        return nullToEmpty(mapper.selectTraceAffirmList(params));
    }

    private CleverseSyncTraceStepDto beginStep(TraceCtx ctx, String code, String title) {
        CleverseSyncTraceStepDto step = new CleverseSyncTraceStepDto();
        step.setNo(ctx.result.getSteps().size() + 1);
        step.setCode(code);
        step.setTitle(title);
        ctx.result.getSteps().add(step);
        ctx.current = step;
        ctx.currentStart = System.currentTimeMillis();
        return step;
    }

    private void endStep(TraceCtx ctx, String status, String message) {
        CleverseSyncTraceStepDto step = ctx.current;
        if (step == null) {
            return;
        }
        step.setStatus(status);
        step.setMessage(message);
        step.setDurationMs(System.currentTimeMillis() - ctx.currentStart);
        ctx.current = null;
        if (CleverseSyncTraceStepDto.ERROR.equals(status)) {
            log.warn("[Cleverse-Trace] misDocId={} bước {}. {} -> {}: {}{}", ctx.misDocId, step.getNo(), step.getTitle(),
                    status, message, step.getErrorDetail() != null ? "\n  " + step.getErrorDetail() : "");
        } else {
            log.info("[Cleverse-Trace] misDocId={} bước {}. {} -> {}: {}", ctx.misDocId, step.getNo(), step.getTitle(),
                    status, message);
        }
    }

    /** Ghi trạng thái bước hiện tại rồi trả về TraceStop để nơi gọi ném ra (dừng quy trình). */
    private TraceStop stop(TraceCtx ctx, String status, String message) {
        endStep(ctx, status, message);
        return new TraceStop();
    }

    /** Chi tiết lỗi kỹ thuật: exception, SOAP fault, gợi ý lỗi mạng, nguyên nhân gốc. */
    private static String describeTraceError(Throwable e, String endpoint) {
        StringBuilder sb = new StringBuilder(e.getClass().getName());
        if (e instanceof Exception) {
            sb.append(describeWsError((Exception) e));
        } else if (e.getMessage() != null) {
            sb.append("\n  message=").append(e.getMessage());
        }
        if (endpoint != null) {
            String hint = describeNetworkError(e, endpoint);
            if (hint != null) {
                sb.append(hint);
            }
        }
        Throwable root = e;
        for (int i = 0; i < 10; i++) {
            Throwable next = nextCause(root);
            if (next == null) {
                break;
            }
            root = next;
        }
        if (root != e) {
            sb.append("\n  rootCause=").append(root.getClass().getName()).append(": ").append(root.getMessage());
        }
        return sb.toString();
    }

    private static CleverseSyncTraceStepDto.Table table(String title, String... keyLabels) {
        CleverseSyncTraceStepDto.Table table = new CleverseSyncTraceStepDto.Table();
        table.setTitle(title);
        for (int i = 0; i + 1 < keyLabels.length; i += 2) {
            table.getColumns().put(keyLabels[i], keyLabels[i + 1]);
        }
        return table;
    }

    private static Map<String, Object> row(Object... keyValues) {
        Map<String, Object> row = new LinkedHashMap<>();
        for (int i = 0; i + 1 < keyValues.length; i += 2) {
            row.put(String.valueOf(keyValues[i]), keyValues[i + 1]);
        }
        return row;
    }

    private static CleverseSyncTraceStepDto.Table applyTable(String title, List<CleverseSyncTraceApplyDto> applies) {
        CleverseSyncTraceStepDto.Table table = table(title,
                "source", "Loại đơn", "applyNo", "APPLY_NO", "misDocId", "MISDOCID", "cpnyId", "CPNY_ID",
                "emp", "Nhân viên", "applyType", "Loại", "time", "Thời gian", "applyTime", "Ngày lập",
                "affirmFlag", "AFFIRM_FLAG", "sendEmailFlag", "SEND_EMAIL_FLAG", "activity", "ACTIVITY",
                "postFamily", "POST_FAMILY");
        for (CleverseSyncTraceApplyDto a : applies) {
            table.getRows().add(row("source", applySourceLabel(a.getApplySource()), "applyNo", a.getApplyNo(),
                    "misDocId", a.getMisDocId(), "cpnyId", !isBlank(a.getCpnyId()) ? a.getCpnyId() : a.getEmpCpnyId(),
                    "emp", safe(a.getEmpId()) + " - " + safe(a.getLocalName()), "applyType", a.getApplyTypeName(),
                    "time", safe(a.getFromTime()) + " ~ " + safe(a.getToTime()), "applyTime", a.getApplyTime(),
                    "affirmFlag", safe(a.getAffirmFlag()) + (isBlank(a.getAffirmFlagName()) ? "" : " - " + a.getAffirmFlagName()),
                    "sendEmailFlag", a.getSendEmailFlag(), "activity", a.getActivity(), "postFamily", a.getPostFamily()));
        }
        return table;
    }

    private static CleverseSyncTraceStepDto.Table affirmTable(String title, List<CleverseSyncTraceAffirmDto> line) {
        CleverseSyncTraceStepDto.Table table = table(title,
                "type", "Vai trò", "level", "Cấp", "emp", "Người duyệt", "email", "Email",
                "flag", "Trạng thái", "date", "Thời gian duyệt", "content", "Ý kiến");
        for (CleverseSyncTraceAffirmDto a : line) {
            table.getRows().add(row("type", affirmTypeLabel(a.getAffirmType()), "level", a.getAffirmLevel(),
                    "emp", safe(a.getAffirmEmpId()) + " - " + safe(a.getAffirmName()), "email", a.getEmail(),
                    "flag", affirmFlagLabel(a.getAffirmFlag()), "date", a.getAffirmDate(), "content", a.getAffirmContent()));
        }
        return table;
    }

    private static String applySourceLabel(String source) {
        return switch (safe(source)) {
            case "LEAVE" -> "Nghỉ phép (ESS_LEAVE_APPLY_TB)";
            case "OT" -> "Tăng ca (ESS_APPLY_OT)";
            case "OT_OVER" -> "OT Over (ESS_APPLY_OT_OVER)";
            case "CARD" -> "Quẹt thẻ / bất thường (ESS_CARD_APPLY_TB)";
            case "TRAIN" -> "Đào tạo (EDU_TRAINING_REGISTER)";
            default -> safe(source);
        };
    }

    private static String signerStatusLabel(int status) {
        return switch (status) {
            case 0 -> "0 - Chờ xử lý";
            case 1 -> "1 - Đã duyệt";
            case 2 -> "2 - Từ chối";
            default -> status + " - Khác";
        };
    }

    private static String affirmTypeLabel(String type) {
        return switch (safe(type).trim()) {
            case "1" -> "Người duyệt";
            case "3" -> "Tham chiếu";
            case "4" -> "Người lập / nhận";
            default -> safe(type);
        };
    }

    private static String affirmFlagLabel(String flag) {
        return switch (safe(flag).trim()) {
            case "0" -> "0 - Chờ duyệt";
            case "1" -> "1 - Đã duyệt";
            case "2" -> "2 - Từ chối";
            default -> safe(flag);
        };
    }

    /**
     * Kiểm tra 1 đơn đã gửi Cleverse: có cấp đã xử lý trên VHR (AFFIRM_FLAG khác 0) mà người đó trên Cleverse chưa xử lý
     * (status 0) không. Có thì hủy văn bản cũ; đơn còn chờ duyệt thì đổi MISDOCID mới + SEND_EMAIL_FLAG = 0.
     *
     * @param signerInfos trạng thái người ký trên Cleverse nếu đã lấy sẵn (scheduler), null thì gọi getStatusByMisId
     * @param notes       nhật ký từng nhánh xử lý cho màn hình đồng bộ thủ công (dòng lỗi bắt đầu bằng {@link #NOTE_ERROR});
     *                    null = không ghi
     * @return true nếu đơn cần gửi lại văn bản mới (đã đổi MISDOCID)
     */
    private boolean resyncIfProcessedOutsideCleverse(ApprovalServiceProxy proxy, String applyNo, SignerInfo[] signerInfos,
                                                     TransactionTemplate txTemplate, List<String> notes) {
        resyncLock.lock();
        try {
            // Đọc lại trạng thái mới nhất (đã commit) - đơn chưa gửi Cleverse / không thuộc đối tượng gửi thì không có dòng
            Map<String, Object> stateParams = new HashMap<>();
            stateParams.put("applyNos", Collections.singletonList(applyNo));
            stateParams.put("cancelledOnly", "0");
            List<CleverseApprovalApplyDto> states = mapper.selectSentApplyStateList(stateParams);
            if (states == null || states.isEmpty() || isBlank(states.get(0).getMisDocId())) {
                note(notes, "Đơn không ở trạng thái đã gửi Cleverse (ACTIVITY = 1, SEND_EMAIL_FLAG = 1, có MISDOCID)"
                        + " -> không cần kiểm tra.");
                return false;
            }
            CleverseApprovalApplyDto state = states.get(0);
            String oldMisDocId = state.getMisDocId().trim();

            Map<String, Object> params = new HashMap<>();
            params.put("applyNo", applyNo);
            List<CleverseApprovalSignerDto> processed = nullToEmpty(mapper.selectProcessedAffirmListByApplyNo(params));
            if (processed.isEmpty()) {
                note(notes, "Chưa có cấp duyệt nào được xử lý trên VHR -> không cần hủy / gửi lại văn bản.");
                return false;
            }

            if (signerInfos == null) {
                ApprovalDocumentStatus docStatus = getApprovalStatus(proxy, misDocIdPrefix + oldMisDocId);
                if (docStatus == null || docStatus.getMisDocId() == null) {
                    log.warn("[Cleverse-Resync] Không lấy được trạng thái văn bản misDocId={} (applyNo={}), scheduler"
                            + " đồng bộ sẽ thử lại", misDocIdPrefix + oldMisDocId, applyNo);
                    note(notes, NOTE_ERROR + "Không lấy được trạng thái văn bản " + misDocIdPrefix + oldMisDocId
                            + " trên Cleverse (xem log [Cleverse-Sync] getStatusByMisId).");
                    return false;
                }
                if (docStatus.getStatus() == 4) {
                    // Giữ nguyên cách xử lý của scheduler đồng bộ: status 4 bỏ qua
                    note(notes, "Văn bản Cleverse có status = 4 -> bỏ qua (giữ logic bản gốc).");
                    return false;
                }
                signerInfos = docStatus.getSignerInfos();
            }
            if (signerInfos == null || signerInfos.length == 0) {
                note(notes, "Văn bản trên Cleverse không có người ký -> không kiểm tra được.");
                return false;
            }

            // Cấp đã xử lý trên VHR nhưng trên Cleverse văn bản hiện tại vẫn chờ người đó
            StringBuilder outside = new StringBuilder();
            for (CleverseApprovalSignerDto affirm : processed) {
                SignerInfo signer = findSignerByLevel(affirm, signerInfos);
                if (signer != null && signer.getStatus() == 0) {
                    outside.append(outside.length() > 0 ? ", " : "").append("level=").append(affirm.getAffirmLevel())
                           .append(" empId=").append(affirm.getAffirmEmpId()).append(" flag=").append(affirm.getAffirmFlag());
                }
            }
            if (outside.length() == 0) {
                // Văn bản Cleverse đã khớp với HR (cấp đó đã xử lý trên Cleverse, hoặc không nằm trong văn bản này)
                note(notes, "Các cấp đã xử lý trên VHR (" + processed.size() + ") đều đã xử lý trên Cleverse hoặc không"
                        + " nằm trong văn bản này -> văn bản khớp, không cần gửi lại.");
                return false;
            }
            note(notes, "Có cấp đã xử lý trên VHR mà Cleverse vẫn chờ: [" + outside + "] -> hủy văn bản "
                    + misDocIdPrefix + oldMisDocId + ".");
            log.info("[Cleverse-Resync] applyNo={} có cấp duyệt trên VHR mà Cleverse chưa xử lý: [{}] -> hủy văn bản {}",
                    applyNo, outside, misDocIdPrefix + oldMisDocId);

            try {
                cancelOneApproval(proxy, oldMisDocId, CANCEL_COMMENT_HR_AFFIRM);
            } catch (Exception e) {
                String networkHint = describeNetworkError(e, approvalEndpoint);
                log.error("[Cleverse-Resync] Hủy văn bản misDocId={} lỗi (applyNo={}), scheduler đồng bộ sẽ thử lại{}{}",
                        misDocIdPrefix + oldMisDocId, applyNo, describeWsError(e), networkHint != null ? networkHint : "", e);
                note(notes, NOTE_ERROR + "Hủy văn bản " + misDocIdPrefix + oldMisDocId + " trên Cleverse lỗi:"
                        + describeWsError(e) + (networkHint != null ? networkHint : ""));
                return false;
            }
            note(notes, "Đã hủy văn bản " + misDocIdPrefix + oldMisDocId + " trên Cleverse.");

            boolean stillPending = PENDING_APPLY_FLAGS.contains(safe(state.getAffirmFlag()).trim())
                    && nullToEmpty(mapper.selectAffirmListByApplyNo(params)).stream()
                            .anyMatch(a -> "1".equals(safe(a.getAffirmType())));
            if (!stillPending) {
                // Đơn đã kết thúc trên VHR (cấp cuối duyệt / từ chối): chỉ hủy văn bản để Cleverse không còn đơn treo
                log.info("[Cleverse-Resync] applyNo={} đã kết thúc trên VHR (AFFIRM_FLAG={}), đã hủy văn bản trên Cleverse",
                        applyNo, state.getAffirmFlag());
                note(notes, "Đơn đã kết thúc trên VHR (AFFIRM_FLAG = " + state.getAffirmFlag()
                        + ") -> chỉ hủy văn bản, không gửi lại.");
                return false;
            }

            String newMisDocId = mapper.selectNextMisDocId();
            Map<String, Object> renewParams = new HashMap<>();
            renewParams.put("applyNo", applyNo);
            renewParams.put("oldMisDocId", oldMisDocId);
            renewParams.put("newMisDocId", newMisDocId);
            Integer updated = txTemplate.execute(status -> mapper.updateAttApplyRenewMisDocId(renewParams)
                    + mapper.updateOtApplyRenewMisDocId(renewParams)
                    + mapper.updateOtOverApplyRenewMisDocId(renewParams)
                    + mapper.updateCardApplyRenewMisDocId(renewParams));
            if (updated == null || updated == 0) {
                log.error("[Cleverse-Resync] applyNo={}: đã hủy văn bản cũ nhưng không đổi được MISDOCID (đơn vừa thay đổi"
                        + " trạng thái?) - đơn sẽ không còn trên Cleverse, cần kiểm tra", applyNo);
                note(notes, NOTE_ERROR + "Đã hủy văn bản cũ nhưng không đổi được MISDOCID (đơn vừa thay đổi trạng thái?)"
                        + " - đơn không còn trên Cleverse, cần kiểm tra.");
                return false;
            }
            log.info("[Cleverse-Resync] applyNo={} đổi MISDOCID {} -> {}, chờ gửi lại các cấp còn lại",
                    applyNo, oldMisDocId, newMisDocId);
            note(notes, "Đổi MISDOCID " + oldMisDocId + " -> " + newMisDocId
                    + ", SEND_EMAIL_FLAG = 0 (chờ gửi lại văn bản mới gồm các cấp còn chờ duyệt).");
            return true;
        } finally {
            resyncLock.unlock();
        }
    }

    /**
     * Tìm người ký trên Cleverse ứng với 1 cấp duyệt của HR, chặt hơn {@link #findSigner}: bắt buộc trùng sequence
     * (= AFFIRM_LEVEL lúc gửi) và trùng email nếu 2 bên đều có email. Tránh nhầm khi 1 người có nhiều cấp trong tuyến
     * hoặc cấp đã duyệt không còn trong văn bản gửi lại (nếu nhầm sẽ hủy / gửi lại văn bản liên tục).
     */
    private SignerInfo findSignerByLevel(CleverseApprovalSignerDto affirm, SignerInfo[] signerInfos) {
        String level = safe(affirm.getAffirmLevel()).trim();
        String email = safe(affirm.getEmail()).trim();
        SignerInfo matched = null;
        for (SignerInfo signer : signerInfos) {
            if (signer == null || !level.equals(String.valueOf(signer.getSequence()))) {
                continue;
            }
            String signerEmail = safe(signer.getEmailAddr()).trim();
            if (!email.isEmpty() && !signerEmail.isEmpty() && !email.equalsIgnoreCase(signerEmail)) {
                continue;
            }
            if (matched != null) {
                return null; // nhiều người ký khớp -> không xác định được
            }
            matched = signer;
        }
        return matched;
    }

    private static List<String> normalizeApplyNos(Collection<String> applyNos) {
        if (applyNos == null) {
            return Collections.emptyList();
        }
        return applyNos.stream()
                .filter(Objects::nonNull)
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .distinct()
                .toList();
    }

    /** Hủy 1 văn bản trên Cleverse - ném lỗi để nơi gọi quyết định dừng / thử lại. */
    private void cancelOneApproval(ApprovalServiceProxy proxy, String misDocId, String comment) throws Exception {
        CancelApprovalDocument doc = new CancelApprovalDocument();
        doc.setSystemId(systemId);
        doc.setMisDocId(misDocIdPrefix + misDocId);
        doc.setComment(comment);
        String result = proxy.cancelApproval(doc);
        log.info("[Cleverse-Cancel] Đã hủy misDocId={} response={}", misDocIdPrefix + misDocId, result);
    }

    /**
     * Port MailSendApprovalManager.cancelApprovals / doCancelApproval: hủy văn bản trên Cleverse theo MISDOCID.
     * Bỏ qua MISDOCID rỗng/trùng; gặp lỗi mạng thì dừng luôn (không chờ timeout cho từng văn bản).
     */
    private void cancelApprovals(List<String> misDocIds, String comment) {
        try {
            ApprovalServiceProxy proxy = new ApprovalServiceProxy(approvalEndpoint);
            Set<String> done = new HashSet<>();
            for (int i = 0; i < misDocIds.size(); i++) {
                String misDocId = safe(misDocIds.get(i)).trim();
                if (misDocId.isEmpty() || !done.add(misDocId)) {
                    continue;
                }
                try {
                    cancelOneApproval(proxy, misDocId, comment);
                } catch (Exception e) {
                    String networkHint = describeNetworkError(e, approvalEndpoint);
                    log.error("[Cleverse-Cancel] cancelApproval error, misDocId={}{}{}", misDocIdPrefix + misDocId,
                            describeWsError(e), networkHint != null ? networkHint : "", e);
                    if (networkHint != null) {
                        log.error("[Cleverse-Cancel] Cleverse không phản hồi, dừng hủy {} văn bản còn lại",
                                misDocIds.size() - i - 1);
                        break;
                    }
                }
            }
        } catch (Exception e) {
            // afterCommit: không được ném lỗi ra ngoài (nghiệp vụ đã commit thành công)
            log.error("[Cleverse-Cancel] cancelApprovals error, misDocIds={}", misDocIds, e);
        }
    }

    /** Port MailSendApprovalManager.getApprovalStatusByMisId - lỗi WS trả về null. */
    private ApprovalDocumentStatus getApprovalStatus(ApprovalServiceProxy proxy, String misDocId) {
        try {
            MisKey misKey = new MisKey();
            misKey.setSystemId(systemId);
            misKey.setMisDocId(misDocId);
            return proxy.getStatusByMisId(misKey);
        } catch (Exception e) {
            log.error("[Cleverse-Sync] getStatusByMisId error, misDocId={}, systemId={}{}", misDocId, systemId,
                    describeWsError(e), e);
            return null;
        }
    }

    /** Port SendEmailSerImpl.syncApprovalByApply: cập nhật trạng thái duyệt của 1 đơn vào SY_AFFIRM_EMAIL. */
    private void syncApprovalByApply(CleverseApprovalApplyDto apply, SignerInfo[] signerInfos,
                                     TransactionTemplate txTemplate) {
        if (signerInfos == null || signerInfos.length == 0) {
            return;
        }
        String applyNo = apply.getApplyNo();
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", applyNo);
        // Query đã lọc AFFIRM_FLAG = 0 và sắp xếp theo AFFIRM_LEVEL tăng dần
        List<CleverseApprovalSignerDto> affirmList = mapper.selectAffirmListByApplyNo(params);
        if (affirmList == null || affirmList.isEmpty()) {
            return;
        }

        // Báo bảo vệ 1 lần/đơn khi cấp 2 còn chờ duyệt và đơn nghỉ bắt đầu sau giờ vào ca
        if ("1".equals(apply.getTimeFlag())
                && affirmList.stream().anyMatch(a -> "2".equals(safe(a.getAffirmLevel())))) {
            sendAttendanceEmail(applyNo);
            mapper.updateAttendanceFlag(params);
        }

        txTemplate.executeWithoutResult(status -> {
            for (CleverseApprovalSignerDto affirm : affirmList) {
                if (!"1".equals(safe(affirm.getAffirmType()))) {
                    continue;
                }
                SignerInfo signer = findSigner(affirm, signerInfos);
                // Không tìm thấy hoặc người duyệt chưa xử lý (status 0) trên Cleverse
                if (signer == null || signer.getStatus() == 0) {
                    continue;
                }
                Map<String, Object> execParams = new HashMap<>();
                execParams.put("applyNo", applyNo);
                execParams.put("applyType", safe(affirm.getApplyType()));
                execParams.put("applyFlag", safe(affirm.getApplyFlag()));
                execParams.put("flag", signer.getStatus());
                execParams.put("affirmContent", safe(signer.getComment()));
                execParams.put("adminID", "");
                execParams.put("adminIP", syncAdminIp);
                execParams.put("affirmLevel", safe(affirm.getAffirmLevel()));
                execParams.put("message", "");
                affirmEmailMapper.callAffirmExecute(execParams);
                log.info("[Cleverse-Sync] applyNo={}, affirmLevel={}, affirmFlag={}, message={}",
                        applyNo, affirm.getAffirmLevel(), signer.getStatus(), execParams.get("message"));
            }
        });
    }

    /**
     * Tìm signer trên Cleverse tương ứng với 1 dòng duyệt trong HR (port findSigner bản gốc).
     * Ưu tiên khớp email; chỉ fallback theo sequence (AFFIRM_LEVEL) khi sequence đó là duy nhất
     * (tránh nhầm khi duyệt song song).
     */
    private SignerInfo findSigner(CleverseApprovalSignerDto affirm, SignerInfo[] signerInfos) {
        String email = safe(affirm.getEmail()).trim();
        if (!email.isEmpty()) {
            for (SignerInfo signer : signerInfos) {
                if (signer != null && email.equalsIgnoreCase(safe(signer.getEmailAddr()).trim())) {
                    return signer;
                }
            }
        }
        String level = safe(affirm.getAffirmLevel());
        SignerInfo matched = null;
        for (SignerInfo signer : signerInfos) {
            if (signer != null && level.equals(String.valueOf(signer.getSequence()))) {
                if (matched != null) {
                    return null; // nhiều signer cùng sequence -> không xác định được
                }
                matched = signer;
            }
        }
        return matched;
    }

    /** Port SendEmailSerImpl.sendAttendanceEmail + MailManager.sendMailWebService: báo bảo vệ về đơn nghỉ. */
    private void sendAttendanceEmail(String applyNo) {
        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", applyNo);
        List<CleverseApprovalApplyDto> leaveList = mapper.selectApplyLeaveData(params);
        if (leaveList == null || leaveList.isEmpty()) {
            return;
        }
        for (CleverseApprovalApplyDto leave : leaveList) {
            // Dùng chung bố cục với văn bản phê duyệt (mẫu VHR)
            sendMail("Thông báo xin nghỉ phép / 휴가신청 알림", buildContent(leave), securityEmail);
        }
    }

    private void sendMail(String title, String content, String address) {
        if (!"1".equals(mailSendFlag())) {
            log.info("[Cleverse-Mail] skipped (mail send-flag={}), to={}, title={}", mailSendFlag(), address, title);
            return;
        }
        try {
            WsMailInfo mailInfo = new WsMailInfo();
            mailInfo.setSubject(title);
            mailInfo.setSenderEmail(mailFrom);
            mailInfo.setHtmlContent(true);
            mailInfo.setMhtContent(false);
            mailInfo.setImportant(false);
            mailInfo.setAttachCount(0);

            WsRecipient receiver = new WsRecipient();
            receiver.setSeqID(1);
            receiver.setRecvType("TO");
            receiver.setRecvEmail(address);
            receiver.setDept(false);

            MailServiceProxy mailProxy = new MailServiceProxy(mailEndpoint);
            String result = mailProxy.sendMISMail(content, mailInfo, new WsRecipient[] { receiver }, new WsAttachFile[0]);
            log.info("[Cleverse-Mail] Sent to={}, title={}, result={}", address, title, result);
        } catch (Exception e) {
            log.error("[Cleverse-Mail] sendMISMail error, to={}{}", address, describeWsError(e), e);
        }
    }

    private boolean checkOrgConnection(NeoOrgWsProxy orgProxy) {
        try {
            OrgUserVO[] users = orgProxy.searchUserByEmpolyeeNo(healthCheckEmpId);
            // Chỉ cần WS phản hồi được; empId kiểm tra có thể không tồn tại trên Cleverse DEV (type=517)
            if (users == null || users.length == 0) {
                log.warn("[Cleverse] NeoOrgWs health check returned no user for empId={}", healthCheckEmpId);
            }
            return true;
        } catch (Exception e) {
            String networkHint = describeNetworkError(e, orgEndpoint);
            if (networkHint != null) {
                // Lỗi mạng (DNS/VPN/firewall): không phải lỗi code -> log gọn, stacktrace chỉ in ở DEBUG
                log.warn("[Cleverse] NeoOrgWs unreachable ({}), skip sending. Đơn vẫn được lưu (SEND_EMAIL_FLAG=0)"
                        + " và sẽ được scheduler gửi lại khi kết nối được.{}", orgEndpoint, networkHint);
                log.debug("[Cleverse] NeoOrgWs unreachable - stacktrace", e);
            } else {
                log.error("[Cleverse] NeoOrgWs unreachable ({}), skip sending{}", orgEndpoint, describeWsError(e), e);
            }
            return false;
        }
    }

    /**
     * Nhận diện lỗi kết nối mạng trong chuỗi cause (AxisFault bọc trong detail) và trả về gợi ý kiểm tra;
     * null nếu không phải lỗi mạng.
     */
    private static String describeNetworkError(Throwable e, String endpoint) {
        String host = endpoint;
        try {
            host = URI.create(endpoint).getHost();
        } catch (Exception ignore) {
            // giữ nguyên endpoint
        }
        for (Throwable t = e; t != null; t = nextCause(t)) {
            String hint = null;
            if (t instanceof UnknownHostException) {
                hint = "không phân giải được tên miền (DNS). Kiểm tra VPN/mạng nội bộ Hanwha, chạy: nslookup " + host;
            } else if (t instanceof ConnectException || t instanceof NoRouteToHostException) {
                hint = "không mở được kết nối TCP. Kiểm tra firewall/proxy, chạy: Test-NetConnection " + host + " -Port 443";
            } else if (t instanceof SocketTimeoutException) {
                hint = "hết thời gian chờ phản hồi từ server Cleverse";
            }
            if (hint != null) {
                return "\n  rootCause=" + t.getClass().getName() + ": " + t.getMessage() + "\n  hint: " + hint;
            }
        }
        return null;
    }

    private static Throwable nextCause(Throwable t) {
        Throwable next = (t instanceof AxisFault && ((AxisFault) t).detail != null) ? ((AxisFault) t).detail : t.getCause();
        return next == t ? null : next;
    }

    private boolean sendOneApply(NeoOrgWsProxy orgProxy, CleverseApprovalApplyDto apply,
                                 Map<String, String> userKeyCache) {
        String applyNo = apply.getApplyNo();
        if (isBlank(apply.getMisDocId())) {
            log.warn("[Cleverse] applyNo={} has no MISDOCID, skip", applyNo);
            return false;
        }

        Map<String, Object> params = new HashMap<>();
        params.put("applyNo", applyNo);
        List<CleverseApprovalSignerDto> affirmList = nullToEmpty(mapper.selectAffirmListByApplyNo(params));
        List<CleverseApprovalSignerDto> receiverList = nullToEmpty(mapper.selectReceiverListByApplyNo(params));
        fillUserKeys(orgProxy, affirmList, userKeyCache);
        fillUserKeys(orgProxy, receiverList, userKeyCache);

        String title = buildTitle(apply);
        String content = buildContent(apply);

        boolean sent = submitApproval(title, content, apply.getMisDocId(), affirmList, receiverList);
        if (sent) {
            updateApplySendFlag(params);
            log.info("[Cleverse] Sent applyNo={}, misDocId={}", applyNo, apply.getMisDocId());
        }
        return sent;
    }

    /** Lấy userKey Cleverse theo mã NV (bản gốc gọi WS cho từng người; ở đây cache trong 1 lần chạy). */
    private void fillUserKeys(NeoOrgWsProxy orgProxy, List<CleverseApprovalSignerDto> signers,
                              Map<String, String> userKeyCache) {
        if (signers == null) {
            return;
        }
        for (CleverseApprovalSignerDto signer : signers) {
            String empId = signer.getAffirmEmpId();
            if (isBlank(empId)) {
                continue;
            }
            if (!userKeyCache.containsKey(empId)) {
                String userKey = null;
                try {
                    OrgUserVO[] users = orgProxy.searchUserByEmpolyeeNo(empId);
                    if (users != null && users.length > 0) {
                        userKey = users[0].getUserKey();
                    } else {
                        log.warn("[Cleverse] No Cleverse user for empId={}", empId);
                    }
                } catch (Exception e) {
                    log.error("[Cleverse] searchUserByEmpolyeeNo error, empId={}{}", empId, describeWsError(e), e);
                }
                userKeyCache.put(empId, userKey);
            }
            signer.setUserKey(userKeyCache.get(empId));
        }
    }

    /** Port MailSendApprovalManager.sendApproval (không gửi file đính kèm - bản gốc cũng truyền list rỗng). */
    private boolean submitApproval(String title, String content, String misDocId,
                                   List<CleverseApprovalSignerDto> approverList,
                                   List<CleverseApprovalSignerDto> receiverList) {
        try {
            doSubmitApproval(title, content, misDocId, approverList, receiverList);
            return true;
        } catch (Exception e) {
            String networkHint = describeNetworkError(e, approvalEndpoint);
            log.error("[Cleverse] submitApproval error, misDocId={}{}{}\n  request: endpoint={}, systemId={}, companyId={},"
                            + " formCode={}, flowCase=customized, title={}\n  signers: {}\n  receivers: {}",
                    misDocIdPrefix + misDocId, describeWsError(e), networkHint != null ? networkHint : "",
                    approvalEndpoint, systemId, companyId, formCode,
                    title, describeSigners(approverList), describeSigners(receiverList), e);
            return false;
        }
    }

    /** Gọi ApprovalService.submitApproval - ném lỗi để nơi gọi ghi log / hiển thị; trả về response của Cleverse. */
    private String doSubmitApproval(String title, String content, String misDocId,
                                    List<CleverseApprovalSignerDto> approverList,
                                    List<CleverseApprovalSignerDto> receiverList) throws Exception {
        ApprovalDocument doc = new ApprovalDocument();
        doc.setTitle(title);
        doc.setBodyContent(content);
        doc.setBodyContentType(1);                 // 1: html
        doc.setMisDocId(misDocIdPrefix + misDocId);
        doc.setSystemId(systemId);
        doc.setCompanyId(companyId);
        if (!isBlank(formCode)) {
            doc.setFormCode(formCode);
        }
        doc.setFlowCase("customized");             // customized: bắt buộc truyền signerInfos

        int approverSize = approverList.size();
        SignerInfo[] signerInfos = new SignerInfo[approverSize];
        for (int i = 0; i < approverSize; i++) {
            CleverseApprovalSignerDto approver = approverList.get(i);
            SignerInfo signer = new SignerInfo();
            signer.setAssignType(parseInt(approver.getAssignType()));  // 0: 기안, 1: 결재
            signer.setSequence(parseInt(approver.getAffirmLevel()));
            signer.setUserkey(approver.getUserKey());
            signer.setUserId("");
            signer.setDelegeted(false);
            signer.setNotRemovable(true);
            signer.setNotEditable(true);
            signerInfos[i] = signer;
        }

        int receiverSize = receiverList.size();
        ReceiverInfo[] receiverInfos = new ReceiverInfo[receiverSize];
        for (int i = 0; i < receiverSize; i++) {
            CleverseApprovalSignerDto receiver = receiverList.get(i);
            ReceiverInfo info = new ReceiverInfo();
            info.setRoleType(receiver.getReceiverType());               // referer / receiver
            info.setReceiverKey(receiver.getUserKey());
            info.setReceiverId("");
            receiverInfos[i] = info;
        }

        doc.setSignerInfos(signerInfos);
        doc.setReceiverInfos(receiverInfos);
        doc.setAttachfiles(new WsApAttachFile[0]);

        ApprovalServiceProxy proxy = new ApprovalServiceProxy(approvalEndpoint);
        String message = proxy.submitApproval(doc);
        log.info("[Cleverse] submitApproval misDocId={} response={}", misDocId, message);
        return message;
    }

    /**
     * Trích thông tin lỗi SOAP: WsException (exceptionCode/Message/Actor do Cleverse trả về) và
     * AxisFault (faultCode/faultString) - toString() mặc định của 2 class này không in các trường đó.
     */
    private static String describeWsError(Exception e) {
        StringBuilder sb = new StringBuilder();
        if (e instanceof WsException) {
            WsException ws = (WsException) e;
            sb.append("\n  WsException: code=").append(ws.getExceptionCode())
              .append(", message=").append(ws.getExceptionMessage())
              .append(", actor=").append(ws.getExceptionActor());
        }
        if (e instanceof AxisFault) {
            AxisFault fault = (AxisFault) e;
            sb.append("\n  AxisFault: faultCode=").append(fault.getFaultCode())
              .append(", faultString=").append(fault.getFaultString());
            if (fault.getFaultReason() != null && !fault.getFaultReason().equals(fault.getFaultString())) {
                sb.append(", faultReason=").append(fault.getFaultReason());
            }
            Throwable cause = fault.detail;
            if (cause != null) {
                sb.append(", cause=").append(cause);
            }
        } else if (e.getMessage() != null) {
            sb.append("\n  message=").append(e.getMessage());
        }
        return sb.toString();
    }

    /** Liệt kê các đơn chờ gửi (mỗi đơn 1 dòng) để biết cụ thể đơn nào chưa lên Cleverse. */
    private static String describeApplies(List<CleverseApprovalApplyDto> applies) {
        StringBuilder sb = new StringBuilder();
        for (CleverseApprovalApplyDto a : applies) {
            sb.append("\n  - applyNo=").append(a.getApplyNo())
              .append(", misDocId=").append(a.getMisDocId())
              .append(", type=").append(a.getApplyTypeNo()).append(" ").append(safe(a.getApplyTypeName()))
              .append(", empId=").append(a.getEmpId())
              .append(", name=").append(a.getLocalName())
              .append(", dept=").append(a.getDeptName())
              .append(", time=").append(a.getFromTime()).append(" ~ ").append(a.getToTime())
              .append(", applyTime=").append(a.getApplyTime());
        }
        return sb.toString();
    }

    /** Tóm tắt người duyệt/nhận gửi sang Cleverse - userKey=null nghĩa là không tra được user trên Cleverse. */
    private static String describeSigners(List<CleverseApprovalSignerDto> signers) {
        if (signers == null || signers.isEmpty()) {
            return "[]";
        }
        StringBuilder sb = new StringBuilder("[");
        for (CleverseApprovalSignerDto s : signers) {
            if (sb.length() > 1) {
                sb.append("; ");
            }
            sb.append("empId=").append(s.getAffirmEmpId())
              .append(", level=").append(s.getAffirmLevel())
              .append(s.getAssignType() != null ? ", assignType=" + s.getAssignType() : "")
              .append(s.getReceiverType() != null ? ", roleType=" + s.getReceiverType() : "")
              .append(", userKey=").append(s.getUserKey());
        }
        return sb.append("]").toString();
    }

    /** Port updateApplySendFlag: APPLY_NO duy nhất giữa các bảng nên update cả 5 bảng. */
    private void updateApplySendFlag(Map<String, Object> params) {
        try {
            mapper.updateAttApplySendFlag(params);
            mapper.updateOtApplySendFlag(params);
            mapper.updateOtOverApplySendFlag(params);
            mapper.updateCardApplySendFlag(params);
            mapper.updateTrainApplySendFlag(params);
        } catch (Exception e) {
            log.error("[Cleverse] updateApplySendFlag error, applyNo={}", params.get("applyNo"), e);
        }
    }

    /**
     * Tiêu đề văn bản Cleverse bằng tiếng Anh, vd.
     * "Overtime Request - Weekend OT (Nguyen Dang Hoang) [Date: 05/12/2026]".
     * Không tự thêm "[MIS]": Cleverse tự gắn tiền tố này cho văn bản gửi từ hệ thống MIS (thêm ở đây sẽ bị lặp).
     */
    private String buildTitle(CleverseApprovalApplyDto apply) {
        StringBuilder title = new StringBuilder(applyCategoryTitle(apply));
        String typeName = safe(apply.getApplyTypeNameEn()).trim();
        if (OT_OVER_APPLY_TYPE_NO.equals(safe(apply.getApplyTypeNo()))) {
            typeName = ("(OT Over) " + typeName).trim();
        }
        if (!typeName.isEmpty()) {
            title.append(" - ").append(typeName);
        }
        String date = !isBlank(apply.getWorkDate()) ? apply.getWorkDate() : safe(apply.getApplyTime());
        return title.append(" (").append(titleName(apply)).append(") [Date: ").append(date).append("]").toString();
    }

    /** Nhóm đơn cho tiêu đề tiếng Anh: nghỉ phép / công tác dùng chung "Attendance Request". */
    private static String applyCategoryTitle(CleverseApprovalApplyDto apply) {
        switch (safe(apply.getApplySource())) {
            case "LEAVE":    return "Attendance Request";
            case "OT":       return "Overtime Request";
            case "CARD":     return "Attendance Correction Request";
            case "TRAINING": return "Training Request";
            default:         return "Approval Request";
        }
    }

    private static String typeNameVi(CleverseApprovalApplyDto apply) {
        String vi = safe(apply.getApplyTypeNameVi()).trim();
        return vi.isEmpty() ? safe(apply.getApplyTypeName()).trim() : vi;
    }

    private static String typeNameKo(CleverseApprovalApplyDto apply) {
        return safe(apply.getApplyTypeNameKo()).trim();
    }

    /** Giá trị song ngữ cho ô HTML: tiếng Việt dòng trên, tiếng Hàn dòng dưới (đã escape). */
    private static String biHtml(String vi, String ko) {
        String v = HtmlUtils.htmlEscape(safe(vi).trim());
        String k = HtmlUtils.htmlEscape(safe(ko).trim());
        if (v.isEmpty()) {
            return k;
        }
        if (k.isEmpty() || k.equals(v)) {
            return v;
        }
        return v + "<br/>" + k;
    }

    /** Tên không dấu (ENGLISH_NAME) cho tiêu đề tiếng Anh; chưa khai báo thì dùng LOCAL_NAME. */
    private static String titleName(CleverseApprovalApplyDto apply) {
        return !isBlank(apply.getEnglishName()) ? apply.getEnglishName().trim() : safe(apply.getLocalName());
    }

    /**
     * Dựng nội dung HTML (song ngữ Việt / Hàn) từ template approvalInfo.htm theo mẫu VHR:
     * 신청자정보 dạng nhãn - giá trị (2 dòng x 2 cặp), 신청정보 dạng lưới. Đơn tăng ca có đủ cột
     * 일자 / 요일 / 잔업유형 / 잔업시작시간 / 마감일자 / 식사여부 / 잔업시간 / 금월집계시간수 / 금년누적시간 / 사유 / 결재상태.
     */
    private String buildContent(CleverseApprovalApplyDto apply) {
        // Song ngữ: nhãn và giá trị tiếng Việt dòng trên, tiếng Hàn dòng dưới
        String personInfo = "<tr>" + labelTd("Họ tên", "성명") + valueTd(apply.getLocalName())
                + labelTd("Mã NV", "사번") + valueTd(apply.getEmpId()) + "</tr>"
                + "<tr>" + labelTd("Phòng ban", "부서") + valueHtmlTd(biHtml(apply.getDeptName(), apply.getDeptNameKo()))
                + labelTd("Chức vụ", "직급") + valueHtmlTd(biHtml(apply.getPositionName(), apply.getPositionNameKo()))
                + "</tr>";

        String typeName = biHtml(typeNameVi(apply), typeNameKo(apply));
        if (OT_OVER_APPLY_TYPE_NO.equals(safe(apply.getApplyTypeNo()))) {
            typeName = "(OT Over) " + typeName;
        }
        String affirmStatus = biHtml(apply.getAffirmFlagNameVi(), apply.getAffirmFlagNameKo());

        StringBuilder header = new StringBuilder();
        StringBuilder row = new StringBuilder("<tr>");
        header.append(headTd("Ngày", "일자", "8%")).append(headTd("Thứ", "요일", "7%"));
        row.append(td(apply.getWorkDate()))
           .append(rawTd(biHtml(vietnameseDayOfWeek(apply.getWorkDate()), koreanDayOfWeek(apply.getWorkDate())), ""));
        if ("OT".equals(apply.getApplySource())) {
            boolean meal = "1".equals(apply.getMealYn());
            header.append(headTd("Loại tăng ca", "잔업유형", "9%"))
                  .append(headTd("Bắt đầu", "잔업시작시간", "9%"))
                  .append(headTd("Kết thúc", "마감일자", "9%"))
                  .append(headTd("Bảo cơm / Nghỉ ngơi (30')", "식사여부", "8%"))
                  .append(headTd("Số giờ tăng ca", "잔업시간", "8%"))
                  .append(headTd("Tổng giờ tháng", "금월집계시간수", "9%"))
                  .append(headTd("Lũy kế năm", "금년누적시간", "9%"))
                  .append(headTd("Lý do", "사유", null))
                  .append(headTd("Trạng thái", "결재상태", "8%"));
            row.append(rawTd(typeName, ""))
               .append(dateTimeTd(apply.getFromTime()))
               .append(dateTimeTd(apply.getToTime()))
               .append(rawTd((meal ? "&#9745;" : "&#9744;") + "<br/><span style=\"font-size:11px;\">"
                       + (meal ? "Có / 예" : "Không / 아니오") + "</span>", "font-size:15px;"))
               .append(rawTd(hoursHtml(apply.getApplyLength()), "color:#C0392B;"))
               .append(rawTd(hoursHtml(apply.getOtTotalMonth()), ""))
               .append(rawTd(hoursHtml(apply.getOtTotalYear()), ""))
               .append(td(apply.getRemark()))
               .append(rawTd(affirmStatus, ""));
        } else {
            // Đơn nghỉ phép: ATT_LENGTH đã quy đổi ngày/giờ (dạng "1 day 4 hours"); đơn khác: số giờ
            String length = !isBlank(apply.getAttLength()) ? lengthHtml(apply.getAttLength()) : hoursHtml(apply.getApplyLength());
            header.append(headTd("Loại đơn", "신청유형", "12%"))
                  .append(headTd("Từ ngày", "신청시작일자", "11%"))
                  .append(headTd("Đến ngày", "신청마감일자", "11%"))
                  .append(headTd("Thời lượng", "신청시간수", "10%"))
                  .append(headTd("Lý do", "사유", null))
                  .append(headTd("Trạng thái", "결재상태", "9%"));
            row.append(rawTd(typeName, ""))
               .append(dateTimeTd(apply.getFromTime()))
               .append(dateTimeTd(apply.getToTime()))
               .append(rawTd(length, ""))
               .append(td(apply.getRemark()))
               .append(rawTd(affirmStatus, ""));
        }
        row.append("</tr>");

        String html = getTemplate()
                .replace("[APPLY_PERSON_INFO]", personInfo)
                .replace("[APPLY_VAC_INFO]", buildVacInfo(apply))
                .replace("[APPLY_INFO_HEADER]", header.toString())
                .replace("[APPAL_ATT_INFO]", row.toString())
                .replace("[APPLY_HISTORY_INFO]", buildHistoryInfo(apply.getApplyNo()));

        // 4 ô ẩn trong approvalInfo.htm để phía Cleverse đọc theo class (không hiển thị cho người duyệt)
        html = fillHiddenCell(html, "applyType", apply.getApplyTypeCode());
        html = fillHiddenCell(html, "startTime", toIsoDateTime(apply.getFromTime()));
        html = fillHiddenCell(html, "endTime", toIsoDateTime(apply.getToTime()));
        html = fillHiddenCell(html, "employeeNo", apply.getEmpId());
        return html;
    }

    private static final String CELL_BORDER = "border:1px solid #D5D5D5;padding:5px 6px;";

    /**
     * Bảng "Thông tin nghỉ phép năm" (Tổng phép năm / Đã sử dụng / Còn lại) giống màn hình chi tiết đơn nghỉ trên HR.
     * Chỉ đơn nghỉ phép năm có dữ liệu (SQL selectWaitSendApplyList chỉ tính khi LEAVE_TYPE_CODE = '26'); đơn khác trả rỗng.
     */
    private static String buildVacInfo(CleverseApprovalApplyDto apply) {
        if (!"LEAVE".equals(apply.getApplySource()) || isBlank(apply.getVacTotal())) {
            return "";
        }
        return "<div style=\"font-weight:bold;font-size:13px;margin:10px 0 8px 0;\">"
                + "Thông tin nghỉ phép năm / 연차정보</div>"
                + "<table width=\"66%\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\""
                + " style=\"border-collapse:collapse;border-top:2px solid #A9BCDB;font-size:12px;\">"
                + "<tr>" + headTd("Tổng phép năm", "총 연차일수", "33%")
                + headTd("Đã sử dụng", "사용일수", "33%")
                + headTd("Còn lại", "잔여일수", null) + "</tr>"
                + "<tr>" + rawTd(daysHtml(apply.getVacTotal()), "")
                + rawTd(daysHtml(apply.getVacUsed()), "")
                + rawTd(daysHtml(apply.getVacRemain()), "color:#C0392B;font-weight:bold;") + "</tr>"
                + "</table><br/>";
    }

    /**
     * Bảng "Lịch sử phê duyệt" các cấp đã xử lý (trên VHR hoặc Cleverse). Cần khi văn bản được gửi lại sau khi 1 cấp
     * duyệt trên VHR: văn bản mới chỉ còn các cấp chưa duyệt nên cấp sau xem được ai đã duyệt trước. Lỗi -> rỗng.
     */
    private String buildHistoryInfo(String applyNo) {
        List<CleverseApprovalSignerDto> history;
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("applyNo", applyNo);
            history = nullToEmpty(mapper.selectProcessedAffirmListByApplyNo(params));
        } catch (Exception e) {
            log.warn("[Cleverse] Không lấy được lịch sử phê duyệt applyNo={}: {}", applyNo, e.getMessage());
            return "";
        }
        if (history.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder("<br/><div style=\"font-weight:bold;font-size:13px;margin:10px 0 8px 0;\">"
                + "Lịch sử phê duyệt / 결재이력</div>"
                + "<table width=\"100%\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\""
                + " style=\"border-collapse:collapse;border-top:2px solid #A9BCDB;font-size:12px;\">"
                + "<tr>" + headTd("Cấp", "차수", "8%") + headTd("Người duyệt", "결재자", "20%")
                + headTd("Kết quả", "결과", "12%") + headTd("Thời gian", "처리일시", "15%")
                + headTd("Ý kiến", "의견", null) + "</tr>");
        for (CleverseApprovalSignerDto h : history) {
            boolean approved = "1".equals(safe(h.getAffirmFlag()).trim());
            sb.append("<tr>")
              .append(td(h.getAffirmLevel()))
              .append(td(safe(h.getLocalName()) + (isBlank(h.getAffirmEmpId()) ? "" : " (" + h.getAffirmEmpId() + ")")))
              .append(rawTd(approved ? biHtml("Đã duyệt", "승인") : biHtml("Từ chối", "반려"),
                      approved ? "" : "color:#C0392B;"))
              .append(dateTimeTd(h.getAffirmDate()))
              .append(td(h.getAffirmContent()))
              .append("</tr>");
        }
        return sb.append("</table>").toString();
    }

    /** Số ngày song ngữ: "12 ngày<br/>12일"; rỗng -> 0; không phải số thì giữ nguyên. */
    private static String daysHtml(String value) {
        String raw = isBlank(value) ? "0" : value.trim();
        try {
            String num = new BigDecimal(raw).stripTrailingZeros().toPlainString();
            return biHtml(num + " ngày", num + "일");
        } catch (NumberFormatException e) {
            return HtmlUtils.htmlEscape(raw);
        }
    }

    private static String labelTd(String labelVi, String labelKo) {
        return "<td style=\"" + CELL_BORDER + "width:15%;background:#EFEFEF;text-align:right;color:#555;\">"
                + biHtml(labelVi, labelKo) + "</td>";
    }

    private static String valueTd(String value) {
        return valueHtmlTd(HtmlUtils.htmlEscape(safe(value)));
    }

    /** Ô giá trị có nội dung HTML đã escape sẵn. */
    private static String valueHtmlTd(String html) {
        return "<td style=\"" + CELL_BORDER + "width:35%;text-align:left;\">" + html + "</td>";
    }

    private static String headTd(String labelVi, String labelKo, String width) {
        return "<td style=\"" + CELL_BORDER + (width != null ? "width:" + width + ";" : "")
                + "background:#EFEFEF;text-align:center;color:#555;\">" + biHtml(labelVi, labelKo) + "</td>";
    }

    /** Số giờ song ngữ: "4 giờ<br/>4시간"; rỗng/không phải số thì giữ nguyên. */
    private static String hoursHtml(String value) {
        if (isBlank(value)) {
            return "";
        }
        try {
            String num = new BigDecimal(value.trim()).stripTrailingZeros().toPlainString();
            return biHtml(num + " giờ", num + "시간");
        } catch (NumberFormatException e) {
            return HtmlUtils.htmlEscape(value.trim());
        }
    }

    private static final Pattern LENGTH_PART = Pattern.compile("([0-9]+(?:\\.[0-9]+)?)\\s*(days?|hours?|minutes?)",
            Pattern.CASE_INSENSITIVE);

    /** Thời lượng đơn nghỉ từ SQL ("1 day 4 hours", "30 minutes") -> "1 ngày 4 giờ<br/>1일 4시간". */
    private static String lengthHtml(String value) {
        Matcher m = LENGTH_PART.matcher(safe(value));
        StringBuilder vi = new StringBuilder();
        StringBuilder ko = new StringBuilder();
        while (m.find()) {
            String num = m.group(1);
            String unit = m.group(2).toLowerCase(Locale.ROOT);
            String[] u = unit.startsWith("day") ? new String[] { " ngày", "일" }
                    : unit.startsWith("hour") ? new String[] { " giờ", "시간" }
                    : new String[] { " phút", "분" };
            if (vi.length() > 0) {
                vi.append(' ');
                ko.append(' ');
            }
            vi.append(num).append(u[0]);
            ko.append(num).append(u[1]);
        }
        if (vi.length() == 0) {
            return HtmlUtils.htmlEscape(safe(value).trim());
        }
        return biHtml(vi.toString(), ko.toString());
    }

    private static final String[] VI_DAY_OF_WEEK = {
            "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy", "Chủ Nhật" };

    /** "DD/MM/YYYY" -> thứ tiếng Việt (vd. Thứ Bảy); sai định dạng trả rỗng. */
    private static String vietnameseDayOfWeek(String date) {
        if (isBlank(date)) {
            return "";
        }
        try {
            return VI_DAY_OF_WEEK[LocalDate.parse(date.trim(), SQL_DATE_FORMAT).getDayOfWeek().getValue() - 1];
        } catch (DateTimeParseException e) {
            return "";
        }
    }

    /** Ô ngày giờ "DD/MM/YYYY HH24:MI" hiển thị 2 dòng: ngày / giờ (như mẫu VHR). */
    private static String dateTimeTd(String value) {
        String[] parts = safe(value).trim().split("\\s+", 2);
        String html = HtmlUtils.htmlEscape(parts[0]);
        if (parts.length > 1) {
            html += "<br/>" + HtmlUtils.htmlEscape(parts[1]);
        }
        return rawTd(html, "");
    }

    /** Ô có nội dung HTML đã escape sẵn. */
    private static String rawTd(String html, String extraStyle) {
        return "<td class=\"td_type\" style=\"" + CELL_BORDER + "text-align:center;" + extraStyle + "\">" + html + "</td>";
    }


    /** "DD/MM/YYYY" -> thứ tiếng Hàn (vd. 토요일); sai định dạng trả rỗng. */
    private static String koreanDayOfWeek(String date) {
        if (isBlank(date)) {
            return "";
        }
        try {
            return LocalDate.parse(date.trim(), SQL_DATE_FORMAT).getDayOfWeek().getDisplayName(TextStyle.FULL, Locale.KOREAN);
        } catch (DateTimeParseException e) {
            return "";
        }
    }

    /** Thay nội dung của &lt;td class="cssClass" ...&gt;...&lt;/td&gt; trong template bằng value (đã escape HTML). */
    private String fillHiddenCell(String html, String cssClass, String value) {
        Pattern pattern = Pattern.compile("(<td\\s+class=\"" + Pattern.quote(cssClass) + "\"[^>]*>)[^<]*(</td>)");
        return pattern.matcher(html)
                .replaceAll("$1" + Matcher.quoteReplacement(HtmlUtils.htmlEscape(safe(value))) + "$2");
    }

    /** "DD/MM/YYYY HH24:MI" (định dạng SQL selectWaitSendApplyList) -> "YYYY-MM-DD HH24:MI"; sai định dạng thì giữ nguyên. */
    private static String toIsoDateTime(String value) {
        if (isBlank(value)) {
            return "";
        }
        try {
            return LocalDateTime.parse(value.trim(), SQL_DATE_TIME_FORMAT).format(ISO_DATE_TIME_FORMAT);
        } catch (DateTimeParseException e) {
            log.warn("[Cleverse] Cannot convert date time '{}' to yyyy-MM-dd HH:mm", value);
            return value;
        }
    }

    private static String td(String value) {
        return rawTd(HtmlUtils.htmlEscape(safe(value)), "");
    }

    private String getTemplate() {
        if (template == null) {
            synchronized (this) {
                if (template == null) {
                    try (InputStream in = new ClassPathResource(TEMPLATE_PATH).getInputStream()) {
                        template = new String(in.readAllBytes(), StandardCharsets.UTF_8);
                    } catch (IOException e) {
                        log.error("[Cleverse] Cannot read template {}", TEMPLATE_PATH, e);
                        return "<table>[APPLY_PERSON_INFO]</table><br/>[APPLY_VAC_INFO]<table><tr>[APPLY_INFO_HEADER]</tr>[APPAL_ATT_INFO]</table>[APPLY_HISTORY_INFO]";
                    }
                }
            }
        }
        return template;
    }

    private static <T> List<T> nullToEmpty(List<T> list) {
        return list == null ? Collections.emptyList() : list;
    }

    private static int parseInt(String value) {
        try {
            return Integer.parseInt(safe(value).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static String safe(String value) {
        return value == null ? "" : value;
    }

    private static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
