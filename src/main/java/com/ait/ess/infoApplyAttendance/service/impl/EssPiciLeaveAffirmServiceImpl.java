package com.ait.ess.infoApplyAttendance.service.impl;

import com.ait.cleverse.service.CleverseApprovalService;
import com.ait.ar.attendanceMintenance.mapper.EssLeaveApplyMapper;
import com.ait.ar.attendanceMintenance.service.EssLeaveApplyService;
import com.ait.ess.empinfo.dto.EssPersonalInfoDto;
import com.ait.ess.empinfo.mapper.EssFileMapper;
import com.ait.ess.empinfo.mapper.EssPersonalInfoMapper;
import com.ait.ess.infoApplyAttendance.dto.EssPiciLeaveAffirmDto;
import com.ait.ess.infoApplyAttendance.mapper.EssPiciLeaveAffirmMapper;
import com.ait.ess.infoApplyAttendance.service.EssPiciLeaveAffirmService;
import com.ait.sy.syAffirm.dto.SyAffirmEmailDto;
import com.ait.sy.syAffirm.mapper.SyAffirmEmailMapper;
import com.ait.util.I18nUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Port từ Hanwha_HTSV: ApplyAttendanceCtroller.viewApplyAttenanceBatchInfoList / saveAttendanceApplyInfoForBatch /
 * addAttendanceApplyInfoForBatch / delAttendanceApplyInfoForBatch / getAttendanceInformation
 * (InfoApplyLeaveSerImpl + InfoApplyLeaveDaoImpl). Ghi tuyến duyệt dùng SyAffirmEmailMapper, hủy đơn dùng
 * EssLeaveApplyService.cancelLeaveApplyByApplyNo đã có của dự án mới.
 */
@Service
public class EssPiciLeaveAffirmServiceImpl implements EssPiciLeaveAffirmService {

    private static final Logger log = LoggerFactory.getLogger(EssPiciLeaveAffirmServiceImpl.class);
    private static final String LEAVE_TYPE_NO = "21";
    private static final String AFFIRM_SENT = "14014306";
    /** Từ chối / đã hủy - không sửa được (giống checkbox bị khóa trên màn hình). */
    private static final Set<String> LOCKED_FLAGS = Set.of("14014309", "14014310");
    /** ESS_FILE.APPLY_TYPE của file đính kèm đơn nghỉ phép. */
    private static final String FILE_APPLY_TYPE = "LEAVE_APPLY";

    @Autowired
    private EssPiciLeaveAffirmMapper mapper;

    /** Hủy văn bản trên Cleverse khi đơn đã gửi bị hủy / sửa / xin phép lại */
    @Autowired
    private CleverseApprovalService cleverseApprovalService;

    @Autowired
    private EssLeaveApplyMapper leaveMapper;

    @Autowired
    private EssLeaveApplyService leaveService;

    @Autowired
    private SyAffirmEmailMapper affirmEmailMapper;

    @Autowired
    private EssPersonalInfoMapper essPersonalInfoMapper;

    @Autowired
    private EssFileMapper essFileMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public List<EssPiciLeaveAffirmDto> getList(EssPiciLeaveAffirmDto search, boolean firstLoad) {
        try {
            if (firstLoad) {
                mapper.deleteEmptyApply();
            }
            List<EssPiciLeaveAffirmDto> list = mapper.selectList(search == null ? new EssPiciLeaveAffirmDto() : search);
            return list == null ? Collections.emptyList() : list;
        } catch (Exception e) {
            log.error("getList piciLeave error: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public EssPiciLeaveAffirmDto addEmptyRow() {
        try {
            String applyNo = String.valueOf(mapper.getNextApplySeq());
            mapper.insertEmptyApply(applyNo);
            return mapper.selectByApplyNo(applyNo);
        } catch (Exception e) {
            log.error("addEmptyRow piciLeave error: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public EssPiciLeaveAffirmDto getLeaveLength(EssPiciLeaveAffirmDto dto) {
        if (dto == null || isBlank(dto.getPersonId()) || isBlank(dto.getFromDate()) || isBlank(dto.getToDate())) {
            return new EssPiciLeaveAffirmDto();
        }
        dto.setFromTime(defaultString(dto.getFromTime(), "00:00"));
        dto.setToTime(defaultString(dto.getToTime(), "00:00"));
        try {
            EssPiciLeaveAffirmDto result = mapper.selectLeaveLength(dto);
            return result == null ? new EssPiciLeaveAffirmDto() : result;
        } catch (Exception e) {
            log.error("getLeaveLength error personId={}: {}", dto.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public EssPiciLeaveAffirmDto getEmpLeaveInfo(String personId, String applyDate) {
        if (isBlank(personId) || isBlank(applyDate)) {
            return new EssPiciLeaveAffirmDto();
        }
        try {
            EssPiciLeaveAffirmDto result = mapper.selectEmpLeaveInfo(personId, applyDate);
            return result == null ? new EssPiciLeaveAffirmDto() : result;
        } catch (Exception e) {
            log.error("getEmpLeaveInfo error personId={}, date={}: {}", personId, applyDate, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public String getAffirmorPreview(String personId, String leaveTypeCode, String applyLength) {
        if (isBlank(personId)) {
            return "";
        }
        try {
            List<SyAffirmEmailDto> list = findAffirmors(personId, leaveTypeCode, applyLength);
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < list.size(); i++) {
                SyAffirmEmailDto a = list.get(i);
                sb.append(i + 1).append(" [").append(safe(a.getEmpId())).append(']').append(safe(a.getLocalName())).append("<br>");
            }
            return sb.toString();
        } catch (Exception e) {
            log.error("getAffirmorPreview leave error personId={}: {}", personId, e.getMessage(), e);
            return "";
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveBatch(List<EssPiciLeaveAffirmDto> rows, String adminPersonId, boolean hrMode) {
        if (rows == null || rows.isEmpty()) {
            throw new IllegalArgumentException(I18nUtil.getMessage("ar.alert.message.viewardetail.choosetoadd"));
        }
        try {
            // Tạo toàn bộ đơn mới trước, hủy đơn cũ sau cùng: PKG_AFFIRM_EMAIL.PR_DELETE_LEAVE_CONFIRM có COMMIT bên trong
            // (AR_DETAIL_CHANGESHIFT_PROC) nên mọi kiểm tra phải xong trước khi gọi, lỗi giữa chừng mới rollback được hết
            List<String> replacedApplyNos = new ArrayList<>();
            for (EssPiciLeaveAffirmDto row : rows) {
                String replacedApplyNo = saveOne(row, adminPersonId, hrMode);
                if (replacedApplyNo != null) {
                    replacedApplyNos.add(replacedApplyNo);
                }
            }
            for (String replacedApplyNo : replacedApplyNos) {
                mapper.insertArShiftChange(replacedApplyNo);
                leaveService.cancelLeaveApplyByApplyNo(replacedApplyNo);
            }
        } catch (IllegalArgumentException e) {
            log.warn("saveBatch piciLeave validation: {}", e.getMessage());
            throw e;
        } catch (Exception e) {
            log.error("saveBatch piciLeave error: {}", e.getMessage(), e);
            throw e;
        }
    }

    /** 1 dòng - đúng thứ tự xử lý InfoApplyLeaveDaoImpl.saveAttendanceApplyInfoForBatch bản gốc. */
    // Trang quản lý: đơn đã gửi (kể cả đã duyệt) -> hủy đơn cũ + tạo đơn mới; trả về APPLY_NO đơn cũ cần hủy (null = không có)
    private String saveOne(EssPiciLeaveAffirmDto row, String adminPersonId, boolean hrMode) {
        String applyNo = safe(row.getApplyNo());
        String personId = safe(row.getPersonId());
        if (applyNo.isEmpty()) {
            throw new IllegalArgumentException(I18nUtil.getMessage("ar.alert.message.viewardetail.choosetoadd"));
        }
        if (personId.isEmpty()) {
            throw new IllegalArgumentException(I18nUtil.getMessage("ar.viewarcardrecord.title.empidnotnull"));
        }
        EssPersonalInfoDto empInfo = essPersonalInfoMapper.findMyInfo(personId);
        String localName = empInfo != null ? safe(empInfo.getLocalName()) : safe(row.getLocalName());

        if (isBlank(row.getLeaveTypeCode())) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ar.viewApplyAttenanceManagentInfoList.KAOQINBUNENGWEIKONG.b"));
        }
        if (isBlank(row.getFromDate())) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGKAISHIRIQI.b"));
        }
        if (isBlank(row.getToDate())) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGJIESHURIQI.b"));
        }
        row.setFromTime(defaultString(row.getFromTime(), "00:00"));
        row.setToTime(defaultString(row.getToTime(), "00:00"));

        // Xóa kết quả xác nhận/duyệt cũ của đơn
        EssPiciLeaveAffirmDto oldApply = null;
        if (hrMode) {
            leaveMapper.deleteArApplyResult(applyNo);
            Map<String, Object> deleteParams = new HashMap<>();
            deleteParams.put("applyNo", applyNo);
            deleteParams.put("message", "");
            leaveMapper.callDeleteLeaveConfirm(deleteParams);
        } else {
            oldApply = prepareReplace(applyNo, personId, localName);
        }

        List<SyAffirmEmailDto> affirmors = findAffirmors(personId, row.getLeaveTypeCode(), row.getApplyLength());
        if (affirmors.isEmpty()) {
            throw new IllegalArgumentException(localName + ": "
                    + I18nUtil.getMessage("ar.alert.message.viewApplyAttenanceManagentInfoList.noAffirmNoApply"));
        }

        // Bản gốc gọi AR_GET_LEAVE_CLASH bằng ajax bất đồng bộ ở client (không chặn được việc lưu) -> chuyển về server
        String clashMsg = clashMessage(mapper.checkLeaveClash(row), true, hrMode);
        if (clashMsg != null) {
            throw new IllegalArgumentException(localName + ": " + clashMsg);
        }

        // Hủy văn bản cũ trên Cleverse sau commit (port collectCancelMisDocId bản gốc), đơn được gửi lại với MISDOCID mới
        // (sửa đơn ở trang quản lý: văn bản cũ được hủy khi hủy đơn cũ ở cuối saveBatch)
        if (oldApply == null) {
            cleverseApprovalService.cancelSentApprovalsAfterCommit(Collections.singletonList(applyNo), false);
        } else {
            applyNo = String.valueOf(mapper.getNextApplySeq());
            mapper.insertReplacementApply(applyNo, oldApply.getApplyNo());
            row.setApplyNo(applyNo);
        }
        row.setMisDocId(mapper.selectNextMisDocId());
        mapper.updateLeaveApply(row);

        String fromDate = safe(row.getFromDate());
        String toDate = safe(row.getToDate());
        String lastName = fromDate.equals(toDate) && safe(row.getFromTime()).equals(safe(row.getToTime()))
                ? "Apply(" + localName + ")[Date: " + fromDate + "]"
                : "Apply(" + localName + ")[Date: " + fromDate + " ~ " + toDate + "]";
        String applyPersonInfo = empInfo != null
                ? localName + "/" + safe(empInfo.getPostGradeName()) + "/" + safe(empInfo.getDeptName())
                : localName;

        affirmEmailMapper.delete(applyNo);

        // Mức 0: người lập đơn (người đăng nhập) - đúng AFFIRMOR_ID = adminID bản gốc
        SyAffirmEmailDto drafter = new SyAffirmEmailDto();
        drafter.setAffirmType("4");
        drafter.setAffirmLevel("0");
        drafter.setAffirmPersonId(isBlank(adminPersonId) ? personId : adminPersonId);
        fillAffirmCommon(drafter, applyNo, row.getLeaveTypeCode(), lastName, applyPersonInfo);
        affirmEmailMapper.insert(drafter);

        for (SyAffirmEmailDto affirmor : affirmors) {
            affirmor.setAffirmType("1");
            affirmor.setAffirmPersonId(affirmor.getAffirmorId());
            fillAffirmCommon(affirmor, applyNo, row.getLeaveTypeCode(), lastName, applyPersonInfo);
            affirmEmailMapper.insert(affirmor);
        }

        if (oldApply == null) {
            return null;
        }
        // Ngày mới cũng không được nằm trong kỳ đã khóa công
        if (isLocked(applyNo)) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ess.applyEdit.locked"));
        }
        essFileMapper.relinkFiles(FILE_APPLY_TYPE, oldApply.getApplyNo(), applyNo);
        log.info("saveBatch piciLeave: thay đơn cũ {} bằng đơn mới {}", oldApply.getApplyNo(), applyNo);
        return oldApply.getApplyNo();
    }

    /**
     * Chuẩn bị sửa 1 đơn ở trang quản lý: khóa dòng, kiểm tra trạng thái / khóa công theo dữ liệu trong DB rồi đánh dấu
     * hủy (chưa commit) để kiểm tra trùng giờ, lũy kế của đơn mới không tính đơn cũ.
     *
     * @return đơn cũ, hoặc null nếu là dòng mới chưa gửi (lưu trực tiếp trên dòng đó)
     */
    private EssPiciLeaveAffirmDto prepareReplace(String applyNo, String personId, String localName) {
        EssPiciLeaveAffirmDto oldApply = mapper.lockApply(applyNo) == null ? null : mapper.selectByApplyNo(applyNo);
        if (oldApply != null && isBlank(oldApply.getAffirmFlag())) {
            return null;
        }
        if (oldApply == null || LOCKED_FLAGS.contains(oldApply.getAffirmFlag())
                || !personId.equals(safe(oldApply.getPersonId()))) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ess.piciBatch.notEditable"));
        }
        int flag = mapper.checkLeaveClash(oldApply);
        if (flag == -1 || flag == -2 || isLocked(applyNo)) {
            throw new IllegalArgumentException(localName + ": " + I18nUtil.getMessage("ess.applyEdit.locked"));
        }
        Map<String, Object> cancelParams = new HashMap<>();
        cancelParams.put("applyNo", applyNo);
        leaveMapper.updateCancelLeaveApply(cancelParams);
        return oldApply;
    }

    /** Đơn nằm trong ngày đã khóa công (cùng điều kiện với chức năng sửa đơn cá nhân). */
    private boolean isLocked(String applyNo) {
        List<String> applyNos = Collections.singletonList(applyNo);
        return leaveMapper.countLockedByArDetailHtsv(applyNos) > 0 || leaveMapper.countLockedByArDeptManage(applyNos) > 0;
    }

    private void fillAffirmCommon(SyAffirmEmailDto dto, String applyNo, String leaveTypeCode, String lastName, String applyPersonInfo) {
        dto.setApplyNo(applyNo);
        dto.setApplyType(leaveTypeCode);
        dto.setApplyTypeCode(LEAVE_TYPE_NO);
        dto.setApplyAffirmFlag(AFFIRM_SENT);
        dto.setApplyFlag("0");
        dto.setLastName(lastName);
        dto.setApplyPersonInfo(applyPersonInfo);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int cancelBatch(List<EssPiciLeaveAffirmDto> rows, boolean hrMode) {
        if (rows == null || rows.isEmpty()) {
            throw new IllegalArgumentException(I18nUtil.getMessage("alert.message.ess.affirmApply.chooseApplyRecordFirstForBatch"));
        }
        try {
            int count = 0;
            for (EssPiciLeaveAffirmDto row : rows) {
                String applyNo = safe(row.getApplyNo());
                if (applyNo.isEmpty()) {
                    continue;
                }
                // Trang quản lý: không cho hủy đơn nằm trong kỳ đã chốt công / đã khóa (delLeaveApplyCallbackBatch bản gốc)
                if (!hrMode && !isBlank(row.getPersonId()) && !isBlank(row.getFromDate()) && !isBlank(row.getToDate())) {
                    row.setFromTime(defaultString(row.getFromTime(), "00:00"));
                    row.setToTime(defaultString(row.getToTime(), "00:00"));
                    String clashMsg = clashMessage(mapper.checkLeaveClash(row), false, false);
                    if (clashMsg != null) {
                        throw new IllegalArgumentException(safe(row.getLocalName()) + ": " + clashMsg);
                    }
                }
                mapper.insertArShiftChange(applyNo);
                leaveService.cancelLeaveApplyByApplyNo(applyNo);
                count++;
            }
            if (count == 0) {
                throw new IllegalArgumentException(I18nUtil.getMessage("alert.message.ess.affirmApply.chooseApplyRecordFirstForBatch"));
            }
            return count;
        } catch (IllegalArgumentException e) {
            log.warn("cancelBatch piciLeave validation: {}", e.getMessage());
            throw e;
        } catch (Exception e) {
            log.error("cancelBatch piciLeave error: {}", e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Thông báo theo AR_GET_LEAVE_CLASH (message key giữ nguyên bản gốc).
     * Khi hủy (forSave = false) chỉ chặn -1 / -2. Trang HR khi lưu: chỉ báo >0 và -2 (-1, -3 bị comment ở bản gốc).
     */
    private String clashMessage(int flag, boolean forSave, boolean hrMode) {
        if (flag == -2) {
            return I18nUtil.getMessage("ar.viewArOvertimeManaget_fast.Include_apply_closed.b");
        }
        if (flag == -1 && !hrMode) {
            return I18nUtil.getMessage("ar.viewApplyAttenanceManagentInfoList.BAOHANKAOQINGUANBIDESHIJIAN.b");
        }
        if (!forSave) {
            return null;
        }
        if (flag > 0) {
            return I18nUtil.getMessage("ar.viewApplyAttenanceManagentInfoList.KAOQINCHONGTUJIANCHASHIJIAN.b");
        }
        if (flag == -3 && !hrMode) {
            return I18nUtil.getMessage("alert.message.ess.infoApply.noEnoughAnnualCannotApplyAnnualLeave");
        }
        return null;
    }

    /** Tuyến duyệt theo PKG_AFFIRM_EMAIL.GET_AFFIRMOR_LIST_IMPROVE (thay getAffirmorListByString bản gốc). */
    private List<SyAffirmEmailDto> findAffirmors(String personId, String leaveTypeCode, String applyLength) {
        Map<String, Object> params = new HashMap<>();
        params.put("applyTypeNo", LEAVE_TYPE_NO);
        params.put("personId", personId);
        params.put("applyTypeCode", safe(leaveTypeCode));
        params.put("applyLength", safe(applyLength));
        affirmEmailMapper.getAffirmorList(params);
        @SuppressWarnings("unchecked")
        List<SyAffirmEmailDto> list = (List<SyAffirmEmailDto>) params.get("resultList");
        if (list == null) {
            return Collections.emptyList();
        }
        List<SyAffirmEmailDto> result = new ArrayList<>();
        for (SyAffirmEmailDto a : list) {
            if (a != null) {
                result.add(a);
            }
        }
        return result;
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String defaultString(String value, String defaultValue) {
        return isBlank(value) ? defaultValue : value.trim();
    }

    private String safe(Object value) {
        return value == null ? "" : value.toString().trim();
    }
}
