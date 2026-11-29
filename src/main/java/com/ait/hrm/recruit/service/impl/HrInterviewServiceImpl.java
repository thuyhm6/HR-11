package com.ait.hrm.recruit.service.impl;

import com.ait.hrm.recruit.dto.HrInterviewApprovalDto;
import com.ait.hrm.recruit.dto.HrInterviewCandidateDto;
import com.ait.hrm.recruit.dto.HrInterviewProcessDto;
import com.ait.hrm.recruit.dto.HrInterviewScheduleSaveDto;
import com.ait.hrm.recruit.dto.HrInterviewerDto;
import com.ait.hrm.recruit.dto.HrRecAffirmDto;
import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecHrConfirmDto;
import com.ait.hrm.recruit.dto.HrRecHrConfirmSaveDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import com.ait.hrm.recruit.mapper.HrInterviewMapper;
import com.ait.hrm.recruit.service.HrInterviewService;
import com.ait.sy.sys.dto.ApiResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.interceptor.TransactionAspectSupport;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.ResolverStyle;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;

/**
 * Chuyển từ InterviewScheduleSerImpl / InterviewScheduleConfirmSerImpl / InterviewProcessSerImpl /
 * RecHrConfirmSerImpl + RecHrConfirmDaoImpl (Hanwha_HTSV).
 * Khác bản gốc:
 * <ul>
 *   <li>Phê duyệt chỉ cập nhật dòng REC_AFFIRM của chính người đăng nhập và còn chờ (AFFIRM_FLAG = 0);
 *       bản gốc cập nhật theo REC_AFFIRM_NO gửi lên mà không kiểm tra người phỏng vấn.</li>
 *   <li>Lỗi trong vòng lặp phê duyệt được rollback và báo về frontend (bản gốc nuốt exception, vẫn báo thành công).</li>
 *   <li>Nhân sự xác nhận: chỉ xử lý cuộc phỏng vấn còn chờ (FINAL_CONFIRM = 0), chặn tạo trùng hồ sơ nhận việc khi
 *       cùng ứng viên đã được thông qua ở lần phỏng vấn khác, kiểm tra EMPID sinh ra không trùng; mọi lỗi rollback
 *       toàn bộ (bản gốc nuốt exception, có thể cập nhật FINAL_CONFIRM mà không tạo hồ sơ nhận việc).</li>
 * </ul>
 */
@Service
public class HrInterviewServiceImpl implements HrInterviewService {

    private static final Logger log = LoggerFactory.getLogger(HrInterviewServiceImpl.class);

    static final String ERR_SYSTEM = "SYSTEM_ERROR";
    static final String ERR_NO_SELECTION = "NO_SELECTION";
    static final String ERR_NO_INTERVIEWER = "NO_INTERVIEWER";
    static final String ERR_TOO_MANY_INTERVIEWER = "TOO_MANY_INTERVIEWER";
    static final String ERR_INVALID_TIME = "INVALID_TIME";
    static final String ERR_INTERVIEW_STARTED = "INTERVIEW_STARTED";
    static final String ERR_INVALID_FLAG = "INVALID_FLAG";
    static final String ERR_ALREADY_PROCESSED = "ALREADY_PROCESSED";
    static final String ERR_ALREADY_HIRED = "ALREADY_HIRED";
    static final String ERR_EMPID_GEN_FAIL = "EMPID_GEN_FAIL";
    static final String ERR_EMPID_EXISTS = "EMPID_EXISTS";
    static final String ERR_NOT_FOUND = "NOT_FOUND";

    /** Tham số PKG_RECRUIT_MANAGE.HR_GET_EMP_NO giống bản gốc RecHrConfirmDaoImpl (V_EMP_TYPE = NORMAL). */
    private static final String EMP_TYPE_NORMAL = "NORMAL";
    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/uuuu");

    /** Tối đa 5 cấp người phỏng vấn (giống 5 dòng nhập trên trang gốc). */
    static final int MAX_INTERVIEWER = 5;

    private static final DateTimeFormatter DMY_HM = DateTimeFormatter.ofPattern("dd/MM/uuuu HH:mm")
            .withResolverStyle(ResolverStyle.STRICT);

    @Autowired
    private HrInterviewMapper mapper;

    // ════════════════════ interviewSchedule ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecEmployeeDto>> getScheduleList(HrRecSearchDto criteria) {
        log.info("getScheduleList - keyword={}, postType={}, edu={}", criteria.getKeyword(),
                criteria.getPostTypeCode(), criteria.getFinalEduCode());
        try {
            List<HrRecEmployeeDto> list = mapper.selectScheduleList(criteria);
            log.info("getScheduleList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách sắp xếp phỏng vấn: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Integer> saveSchedule(HrInterviewScheduleSaveDto dto) {
        List<HrInterviewCandidateDto> candidates = dto.getCandidates();
        log.info("saveSchedule - {} ứng viên, interviewer={}", candidates == null ? 0 : candidates.size(),
                dto.getAffirmorIds());
        if (candidates == null || candidates.isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        // Bỏ ô trống + trùng, giữ thứ tự nhập làm cấp phỏng vấn
        LinkedHashSet<String> affirmors = new LinkedHashSet<>();
        if (dto.getAffirmorIds() != null) {
            dto.getAffirmorIds().stream().filter(StringUtils::hasText).map(String::trim).forEach(affirmors::add);
        }
        if (affirmors.isEmpty()) {
            return ApiResponse.error(ERR_NO_INTERVIEWER, ERR_NO_INTERVIEWER);
        }
        if (affirmors.size() > MAX_INTERVIEWER) {
            return ApiResponse.error(ERR_TOO_MANY_INTERVIEWER, ERR_TOO_MANY_INTERVIEWER);
        }
        for (HrInterviewCandidateDto c : candidates) {
            if (!isValidTime(c.getInterviewTime())) {
                return ApiResponse.error(ERR_INVALID_TIME, c.getRecEmployeeNo());
            }
        }
        try {
            List<String> affirmorList = new ArrayList<>(affirmors);
            int count = 0;
            for (HrInterviewCandidateDto c : candidates) {
                String recInterviewNo = mapper.selectNextRecInterviewNo();
                mapper.insertRecInterview(recInterviewNo, c.getRecEmployeeNo());
                for (int i = 0; i < affirmorList.size(); i++) {
                    mapper.insertRecAffirm(recInterviewNo, i + 1, affirmorList.get(i));
                }
                count += mapper.updateRecScheduled(c);
            }
            log.info("saveSchedule - đã lên lịch {} ứng viên", count);
            return ApiResponse.success("SAVED", count);
        } catch (Exception e) {
            log.error("Lỗi lưu người phỏng vấn: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrInterviewerDto>> searchInterviewer(String keyword) {
        log.info("searchInterviewer - keyword={}", keyword);
        try {
            return ApiResponse.success(mapper.searchInterviewer(keyword == null ? null : keyword.trim()));
        } catch (Exception e) {
            log.error("Lỗi tra cứu người phỏng vấn: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ interviewScheduleConfirm ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecEmployeeDto>> getConfirmList(HrRecSearchDto criteria) {
        log.info("getConfirmList - keyword={}, confirm={}", criteria.getKeyword(), criteria.getConfirm());
        try {
            List<HrRecEmployeeDto> list = mapper.selectConfirmList(criteria);
            log.info("getConfirmList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách xác nhận lịch phỏng vấn: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Integer> saveConfirm(List<HrInterviewCandidateDto> candidates) {
        log.info("saveConfirm - {} ứng viên", candidates == null ? 0 : candidates.size());
        if (candidates == null || candidates.isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        for (HrInterviewCandidateDto c : candidates) {
            if (!isValidTime(c.getInterviewTime())) {
                return ApiResponse.error(ERR_INVALID_TIME, c.getRecEmployeeNo());
            }
        }
        try {
            int count = 0;
            for (HrInterviewCandidateDto c : candidates) {
                // Đã có kết quả phỏng vấn thì không sửa được lịch (bản gốc trả về 2)
                if (mapper.countInterviewStarted(c.getRecEmployeeNo()) > 0) {
                    TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
                    return ApiResponse.error(ERR_INTERVIEW_STARTED, c.getRecEmployeeNo());
                }
                count += mapper.updateInterviewConfirm(c);
            }
            return ApiResponse.success("CONFIRMED", count);
        } catch (Exception e) {
            log.error("Lỗi xác nhận lịch phỏng vấn: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ interviewProcess ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrInterviewProcessDto>> getProcessList(HrRecSearchDto criteria) {
        if (!StringUtils.hasText(criteria.getInterStatus())) {
            criteria.setInterStatus(HrInterviewProcessDto.FLAG_PENDING);
        }
        log.info("getProcessList - keyword={}, interStatus={}", criteria.getKeyword(), criteria.getInterStatus());
        try {
            List<HrInterviewProcessDto> list = mapper.selectProcessList(criteria);
            log.info("getProcessList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách tiến hành phỏng vấn: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<Integer> approve(HrInterviewApprovalDto dto) {
        String flag = dto.getAffirmFlag();
        log.info("approve - flag={}, count={}", flag, dto.getItems() == null ? 0 : dto.getItems().size());
        if (!HrInterviewProcessDto.FLAG_PASS.equals(flag) && !HrInterviewProcessDto.FLAG_REJECT.equals(flag)) {
            return ApiResponse.error(ERR_INVALID_FLAG, ERR_INVALID_FLAG);
        }
        if (dto.getItems() == null || dto.getItems().isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        try {
            int count = 0;
            for (HrInterviewProcessDto item : dto.getItems()) {
                int updated = mapper.updateAffirmApproval(item.getRecAffirmNo(), flag, item.getScore(),
                        item.getAffirmRemark());
                if (updated == 0) {
                    TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
                    return ApiResponse.error(ERR_ALREADY_PROCESSED, item.getEmpName());
                }
                if (HrInterviewProcessDto.FLAG_PASS.equals(flag)) {
                    // Chỉ khi người phỏng vấn cấp cuối thông qua thì cuộc phỏng vấn mới "Thông qua"
                    if (mapper.isMaxAffirmLevel(item.getRecInterviewNo()) > 0) {
                        mapper.updateInterviewStatus(item.getRecInterviewNo(), HrInterviewProcessDto.FLAG_PASS);
                    }
                } else {
                    // Bất kỳ cấp nào phủ quyết → cuộc phỏng vấn bị phủ quyết
                    mapper.updateInterviewStatus(item.getRecInterviewNo(), HrInterviewProcessDto.FLAG_REJECT);
                }
                count++;
            }
            return ApiResponse.success("APPROVED", count);
        } catch (Exception e) {
            log.error("Lỗi phê duyệt phỏng vấn: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ Popup tình hình phỏng vấn ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecAffirmDto>> getAffirmList(String recInterviewNo, String recEmployeeNo) {
        log.info("getAffirmList - recInterviewNo={}, recEmployeeNo={}", recInterviewNo, recEmployeeNo);
        if (!StringUtils.hasText(recInterviewNo) && !StringUtils.hasText(recEmployeeNo)) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        try {
            return ApiResponse.success(mapper.selectAffirmList(recInterviewNo, recEmployeeNo));
        } catch (Exception e) {
            log.error("Lỗi lấy tình hình phỏng vấn: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    // ════════════════════ recHrConfirm (nhân sự xác nhận cuối) ════════════════════

    @Override
    @Transactional(readOnly = true)
    public ApiResponse<List<HrRecHrConfirmDto>> getHrConfirmList(HrRecSearchDto criteria) {
        if (!StringUtils.hasText(criteria.getFinalConfirm())) {
            criteria.setFinalConfirm(HrInterviewProcessDto.FLAG_PENDING); // bản gốc mặc định FINAL_CONFIRM = 0
        }
        log.info("getHrConfirmList - keyword={}, finalConfirm={}, interStatus={}", criteria.getKeyword(),
                criteria.getFinalConfirm(), criteria.getInterStatus());
        try {
            List<HrRecHrConfirmDto> list = mapper.selectHrConfirmList(criteria);
            log.info("getHrConfirmList - {} dòng", list.size());
            return ApiResponse.success(list);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách nhân sự xác nhận: {}", e.getMessage(), e);
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ApiResponse<List<String>> saveHrConfirm(HrRecHrConfirmSaveDto dto) {
        String flag = dto.getAffirmFlag();
        log.info("saveHrConfirm - flag={}, count={}", flag, dto.getItems() == null ? 0 : dto.getItems().size());
        if (!HrInterviewProcessDto.FLAG_PASS.equals(flag) && !HrInterviewProcessDto.FLAG_REJECT.equals(flag)) {
            return ApiResponse.error(ERR_INVALID_FLAG, ERR_INVALID_FLAG);
        }
        if (dto.getItems() == null || dto.getItems().isEmpty()) {
            return ApiResponse.error(ERR_NO_SELECTION, ERR_NO_SELECTION);
        }
        try {
            List<String> createdEmpIds = new ArrayList<>();
            for (HrRecHrConfirmDto item : dto.getItems()) {
                String recInterviewNo = item.getRecInterviewNo();
                String remark = item.getFinalRemark() == null ? null : item.getFinalRemark().trim();
                boolean pass = HrInterviewProcessDto.FLAG_PASS.equals(flag);

                // Ứng viên đã được thông qua ở cuộc phỏng vấn khác → không tạo thêm hồ sơ nhận việc
                if (pass && mapper.countOtherFinalPassed(recInterviewNo) > 0) {
                    return rollback(ERR_ALREADY_HIRED, item.getEmpName());
                }
                if (mapper.updateFinalConfirm(recInterviewNo, flag, remark) == 0) {
                    return rollback(ERR_ALREADY_PROCESSED, item.getEmpName());
                }
                if (!pass) {
                    continue;
                }

                // Thông qua → sinh EMPID (ngày vào làm tạm = hôm nay như bản gốc) + tạo hồ sơ nhận việc
                Map<String, Object> params = new HashMap<>();
                params.put("dateStarted", LocalDate.now().format(DMY));
                params.put("empType", EMP_TYPE_NORMAL);
                params.put("postFamily", null);
                params.put("workArea", null);
                mapper.callGetEmpNo(params);
                Object out = params.get("message");
                String empId = out == null ? null : out.toString().trim();
                if (!StringUtils.hasText(empId)) {
                    log.warn("saveHrConfirm - HR_GET_EMP_NO không trả mã NV, recInterviewNo={}", recInterviewNo);
                    return rollback(ERR_EMPID_GEN_FAIL, item.getEmpName());
                }
                if (mapper.countExistingEmpId(empId) > 0) {
                    log.warn("saveHrConfirm - mã NV {} đã tồn tại, recInterviewNo={}", empId, recInterviewNo);
                    return rollback(ERR_EMPID_EXISTS, empId);
                }
                String personId = mapper.selectNextPersonId();
                if (mapper.insertEmployeeRecruitFromRec(recInterviewNo, personId, empId) == 0) {
                    return rollback(ERR_NOT_FOUND, item.getEmpName());
                }
                mapper.insertEducationRecruitFromRec(recInterviewNo, personId);
                createdEmpIds.add(empId);
                log.info("saveHrConfirm - recInterviewNo={} → nhận việc personId={}, empId={}", recInterviewNo,
                        personId, empId);
            }
            return ApiResponse.success("CONFIRMED", createdEmpIds);
        } catch (Exception e) {
            log.error("Lỗi nhân sự xác nhận: {}", e.getMessage(), e);
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
            return ApiResponse.error(ERR_SYSTEM, e.getMessage());
        }
    }

    private <T> ApiResponse<T> rollback(String errorCode, String detail) {
        TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
        return ApiResponse.error(errorCode, detail);
    }

    // ════════════════════ Helpers ════════════════════

    /** Thời gian phỏng vấn được phép trống; nếu có phải đúng dd/MM/yyyy HH:mm. */
    private boolean isValidTime(String s) {
        if (!StringUtils.hasText(s)) {
            return true;
        }
        try {
            LocalDateTime.parse(s.trim(), DMY_HM);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
