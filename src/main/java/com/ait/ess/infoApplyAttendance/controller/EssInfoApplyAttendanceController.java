package com.ait.ess.infoApplyAttendance.controller;

import com.ait.ar.attendanceMintenance.controller.EssLeaveApplyController;
import com.ait.ar.attendanceMintenance.dto.EssLeaveApplyDto;
import com.ait.ar.attendanceMintenance.service.EssLeaveApplyService;
import com.ait.cleverse.service.CleverseApprovalService;
import com.ait.ess.infoApplyAttendance.dto.EssAttendanceExForBatchDto;
import com.ait.ess.infoApplyAttendance.dto.EssAttendancePersonalInfoDto;
import com.ait.ess.infoApplyAttendance.dto.EssCheckAttendanceExDto;
import com.ait.ess.infoApplyAttendance.dto.EssCoordApplyAttendanceDto;
import com.ait.ess.infoApplyAttendance.service.EssAttendanceExForBatchService;
import com.ait.ess.infoApplyAttendance.service.EssAttendancePersonalInfoService;
import com.ait.ess.infoApplyAttendance.service.EssCoordApplyAttendanceService;
import com.ait.ess.infoApplyAttendance.service.EssSstApplyAttendanceService;
import com.ait.util.I18nUtil;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.web.multipart.MultipartFile;
import com.ait.sy.sys.dto.DataTablesResponse;

import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/ess/infoApplyAttendance")
public class EssInfoApplyAttendanceController {
        private static final Logger log = LoggerFactory.getLogger(EssLeaveApplyController.class);

    @Autowired
    private EssSstApplyAttendanceService sstApplyService;

    @Autowired
    private CleverseApprovalService cleverseApprovalService;

    @Autowired
    private EssAttendanceExForBatchService service;

    @Autowired
    private EssLeaveApplyService essLeaveApplyService;

    @Autowired
    private EssAttendancePersonalInfoService personalInfoService;

    @Autowired
    private EssCoordApplyAttendanceService coordApplyAttendanceService;

    // Trang Thymeleaf viewSSTApplyAttendance.html đã được thay bằng Angular route
    // /sst-apply-attendance (xem frontend-ng/src/app/sst-apply-attendance/ và MIGRATED_ROUTES trong
    // app-shell.component.ts) - các API /api/vacationInfo, /api/leaveLength bên dưới vẫn giữ nguyên.

    @GetMapping("/api/vacationInfo")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> getMyVacationInfo(HttpSession session) {
        String personId = (String) session.getAttribute("adminID");
        return ResponseEntity.ok(essLeaveApplyService.getMyVacationInfo(personId));
    }

    @GetMapping("/api/leaveLength")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> getLeaveLength(
            @RequestParam String fromDateTime,
            @RequestParam String toDateTime,
            @RequestParam(required = false, defaultValue = "") String leaveTypeCode) {
        return ResponseEntity.ok(essLeaveApplyService.calculateLeaveLength(fromDateTime, toDateTime, leaveTypeCode));
    }

    // Trang Thymeleaf viewAttendanceExForBatchInfoList.html đã được thay bằng Angular route /attendance-ex-batch-info

    // Trang Thymeleaf viewCheckAttencetanceExForBatchList.html đã được thay bằng Angular route /check-attendance-ex-for-batch

    @GetMapping("/api/attendanceEx/list")
    @ResponseBody
    public ResponseEntity<List<EssAttendanceExForBatchDto>> getAttendanceExForBatchList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String postFamily,
            @RequestParam(required = false) String shiftNo,
            @RequestParam(required = false) String itemNo) {
        EssAttendanceExForBatchDto params = new EssAttendanceExForBatchDto();
        params.setKeyword(keyword);
        params.setDeptNos(deptNos);
        params.setFromDate(fromDate);
        params.setToDate(toDate);
        params.setPostFamily(postFamily);
        params.setShiftNo(shiftNo);
        params.setItemNo(itemNo);
        return ResponseEntity.ok(service.getAttendanceExForBatchList(params));
    }

    @GetMapping("/api/checkAttendanceEx/list")
    @ResponseBody
    public ResponseEntity<List<EssCheckAttendanceExDto>> getCheckAttendanceExList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String affirmFlag) {
        EssCheckAttendanceExDto params = new EssCheckAttendanceExDto();
        params.setKeyword(keyword == null ? null : keyword.trim());
        params.setDeptNos(deptNos);
        params.setFromDate(fromDate);
        params.setToDate(toDate);
        params.setAffirmFlag(affirmFlag);
        return ResponseEntity.ok(service.getCheckAttendanceExList(params));
    }

    /** Hủy hàng loạt đơn xác nhận chấm công bất thường (/ess/infoApplyLeave/delAttencetanceEx bản gốc). */
    @PostMapping("/api/checkAttendanceEx/cancel")
    @ResponseBody
    public ResponseEntity<?> cancelCheckAttendanceEx(@RequestBody List<String> applyNos) {
        try {
            int count = service.cancelCheckAttendanceEx(applyNos);
            return ResponseEntity.ok(Map.of("success", true, "count", count,
                    "message", I18nUtil.getMessage("essCommon.cancelSuccess")));
        } catch (Exception e) {
            log.error("cancelCheckAttendanceEx error: {}", e.getMessage(), e);
            String msg = e.getMessage() == null || e.getMessage().isBlank()
                    ? I18nUtil.getMessage("essCommon.cancelFail")
                    : e.getMessage();
            return ResponseEntity.badRequest().body(Map.of("error", msg));
        }
    }

    @GetMapping("/api/checkAttendanceEx/detail")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> getCardApplyDetail(
            @RequestParam(name = "applyNo") String applyNo,
            @RequestParam(name = "applyType", required = false) String applyType) {
        return ResponseEntity.ok(service.getCardApplyDetail(applyNo, applyType));
    }

    // Trang Thymeleaf viewApplyAttendanceInfoList.html đã được thay bằng Angular route
    // /apply-attendance-info-list (xem frontend-ng/src/app/apply-attendance-info-list/ và
    // MIGRATED_ROUTES trong app-shell.component.ts) - các API /api/myLeaveApply/** bên dưới vẫn giữ nguyên.

    // Trang Thymeleaf viewApplyAttenanceBatchInfoList.html đã được thay bằng Angular route /apply-attendance-batch-info

    @GetMapping("/api/myLeaveApply/list")
    @ResponseBody
    public ResponseEntity<List<EssLeaveApplyDto>> getMyLeaveApplyList(
            @RequestParam(required = false) String leaveTypeCode,
            @RequestParam(required = false) String affirmFlag,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate) {
        EssLeaveApplyDto params = new EssLeaveApplyDto();
        params.setLeaveTypeCode(leaveTypeCode);
        params.setAffirmFlag(affirmFlag);
        params.setFromDate(fromDate);
        params.setToDate(toDate);
        return ResponseEntity.ok(essLeaveApplyService.getMyLeaveApplyList(params));
    }

    @PostMapping("/api/myLeaveApply/cancel")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> cancelMyLeaveApplyList(
            @RequestBody List<String> applyNos) {
        Map<String, Object> response = new HashMap<>();
        try {
            int count = essLeaveApplyService.cancelMyLeaveApplyList(applyNos);
            response.put("success", true);
            response.put("count", count);
            response.put("message", "Hủy bỏ thành công " + count + " dòng.");
        } catch (Exception e) {
            log.error("Failed to cancel leave applications", e);
            response.put("success", false);
            response.put("error", e.getMessage() == null || e.getMessage().isBlank()
                    ? "Hủy bỏ thất bại."
                    : e.getMessage());
        }
        return ResponseEntity.ok(response);
    }

    // Trang Thymeleaf viewAttendancePersonalInfoList.html đã được thay bằng Angular route
    // /attendance-personal-info-list (xem frontend-ng/src/app/attendance-personal-info-list/ và
    // MIGRATED_ROUTES trong app-shell.component.ts) - các API /api/attendancePersonal/** bên dưới vẫn
    // giữ nguyên (DashboardService cũng đang gọi chung /api/attendancePersonal/list cho biểu đồ).

    @GetMapping("/api/attendancePersonal/list")
    @ResponseBody
    public ResponseEntity<List<EssAttendancePersonalInfoDto>> getPersonalAttendanceList(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String itemNoSearch) {
        EssAttendancePersonalInfoDto params = new EssAttendancePersonalInfoDto();
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        params.setItemNoSearch(itemNoSearch);
        return ResponseEntity.ok(personalInfoService.getPersonalAttendanceList(params));
    }

    @GetMapping("/api/attendancePersonal/items")
    @ResponseBody
    public ResponseEntity<List<EssAttendancePersonalInfoDto>> getAttendanceItemList() {
        return ResponseEntity.ok(personalInfoService.getAttendanceItemList());
    }

    // Trang Thymeleaf viewCoordApplyAttendanceInfoList.html đã được thay bằng Angular route /coord-apply-attendance-info

    @GetMapping("/api/coordApply/list")
    @ResponseBody
    public ResponseEntity<DataTablesResponse<EssCoordApplyAttendanceDto>> getCoordApplyAttendanceList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String shiftNo,
            @RequestParam(required = false) String itemNoSearch,
            @RequestParam(required = false) String statusCode,
            @RequestParam(required = false) String postFamily,
            @RequestParam(defaultValue = "1") int draw,
            @RequestParam(defaultValue = "0") int start,
            @RequestParam(defaultValue = "25") int length) {
        EssCoordApplyAttendanceDto dto = new EssCoordApplyAttendanceDto();
        dto.setKeyword(keyword);
        dto.setDeptNos(deptNos);
        dto.setStartDate(startDate);
        dto.setEndDate(endDate);
        dto.setShiftNo(shiftNo);
        dto.setItemNoSearch(itemNoSearch);
        dto.setStatusCode(statusCode);
        dto.setPostFamily(postFamily);
        dto.setDraw(draw);
        dto.setStart(start);
        dto.setLength(length);
        return ResponseEntity.ok(coordApplyAttendanceService.getPageList(dto));
    }

    // ===== Xin nghỉ phép cá nhân (viewSSTApplyAttendance.jsp bản gốc) - Angular route /sst-apply-attendance =====

    /** Loại nghỉ chỉ dành cho nam / nữ - đúng getLeaveDateSST bản gốc. */
    @GetMapping("/api/sstApply/check-leave-type")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> checkSstLeaveType(@RequestParam(required = false) String applyType, HttpSession session) {
        Map<String, Object> response = new HashMap<>();
        Object adminId = session.getAttribute("adminID");
        String message = sstApplyService.checkLeaveType(adminId == null ? null : adminId.toString(), applyType);
        response.put("success", message == null);
        if (message != null) {
            response.put("error", message);
        }
        return ResponseEntity.ok(response);
    }

    /** Lưu đơn nghỉ của chính người đăng nhập + file đính kèm (multipart: data = JSON đơn, attachFiles = file). */
    @PostMapping("/api/sstApply/save")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> saveSstApply(@RequestParam("data") String data,
            @RequestParam(value = "attachFiles", required = false) List<MultipartFile> attachFiles, HttpSession session) {
        Map<String, Object> response = new HashMap<>();
        try {
            Map<String, Object> params = new ObjectMapper().readValue(data, new TypeReference<Map<String, Object>>() { });
            Object adminId = session.getAttribute("adminID");
            if (adminId != null) {
                params.put("personId", adminId.toString());
            }
            String applyNo = sstApplyService.save(params, attachFiles);
            response.put("success", true);
            response.put("applyNo", applyNo);
            response.put("message", I18nUtil.getMessage("alert.message.save_success"));
        } catch (IllegalArgumentException | IllegalStateException e) {
            response.put("success", false);
            response.put("error", e.getMessage());
        } catch (Exception e) {
            log.error("Failed to save SST leave apply", e);
            response.put("success", false);
            response.put("error", I18nUtil.getMessage("alert.message.add_fail"));
        }
        if (Boolean.TRUE.equals(response.get("success"))) {
            cleverseApprovalService.sendAffirmInfoEmailApproval();
        }
        return ResponseEntity.ok(response);
    }

    /**
     * Sửa đơn nghỉ đã gửi (chưa ai duyệt) từ trang Chi tiết nghỉ phép: xóa đơn cũ, tạo đơn mới thay thế
     * (multipart: data = JSON đơn có oldApplyNo, attachFiles = file thêm mới).
     */
    @PostMapping("/api/sstApply/resubmit")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> resubmitSstApply(@RequestParam("data") String data,
            @RequestParam(value = "attachFiles", required = false) List<MultipartFile> attachFiles, HttpSession session) {
        Map<String, Object> response = new HashMap<>();
        try {
            Map<String, Object> params = new ObjectMapper().readValue(data, new TypeReference<Map<String, Object>>() { });
            Object adminId = session.getAttribute("adminID");
            if (adminId != null) {
                params.put("personId", adminId.toString());
            }
            Object oldApplyNo = params.get("oldApplyNo");
            String applyNo = sstApplyService.resubmit(oldApplyNo == null ? null : oldApplyNo.toString(), params, attachFiles);
            response.put("success", true);
            response.put("applyNo", applyNo);
            response.put("message", I18nUtil.getMessage("ess.applyEdit.resubmitSuccess"));
        } catch (IllegalArgumentException | IllegalStateException e) {
            response.put("success", false);
            response.put("error", e.getMessage());
        } catch (Exception e) {
            log.error("Failed to resubmit SST leave apply", e);
            response.put("success", false);
            response.put("error", I18nUtil.getMessage("alert.message.add_fail"));
        }
        if (Boolean.TRUE.equals(response.get("success"))) {
            cleverseApprovalService.sendAffirmInfoEmailApproval();
        }
        return ResponseEntity.ok(response);
    }

    @PostMapping("/api/attendanceEx/affirmor-preview")
    @ResponseBody
    public ResponseEntity<Map<String, String>> getAttendanceExAffirmorPreview(@RequestBody List<String> personIds) {
        return ResponseEntity.ok(service.getAffirmorPreview(personIds));
    }

    @PostMapping("/api/attendanceEx/apply")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> applyAttendanceExForBatch(
            @RequestBody List<EssAttendanceExForBatchDto> selectedRows, HttpSession session) {
        Map<String, Object> response = new HashMap<>();
        try {
            Object adminId = session.getAttribute("adminID");
            int successCount = service.applyAttendanceExForBatch(selectedRows, adminId == null ? null : adminId.toString());
            response.put("success", true);
            response.put("count", successCount);
            response.put("message", "Xin phép thành công " + successCount + " dòng.");
        } catch (Exception e) {
            log.error("Failed to save leave application data", e);
            response.put("success", false);
            response.put("error", e.getMessage() == null || e.getMessage().isBlank()
                    ? "Xin phép thất bại."
                    : e.getMessage());
        }
        // Đồng bộ sang hộp phê duyệt Cleverse sau khi transaction lưu đơn đã commit (giống các trang xin phép khác).
        if (Boolean.TRUE.equals(response.get("success"))) {
            cleverseApprovalService.sendAffirmInfoEmailApproval();
        }
        return ResponseEntity.ok(response);
    }
}
