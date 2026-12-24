package com.ait.ess.viewDept.controller;

import com.ait.ess.empinfo.dto.EssPersonalInfoDto;
import com.ait.ess.empinfo.dto.HrAddressMattersApplyDto;
import com.ait.ess.empinfo.dto.HrEducationApplyDto;
import com.ait.ess.empinfo.dto.HrEmergencyAddressApplyDto;
import com.ait.ess.empinfo.dto.HrFamilyApplyDto;
import com.ait.ess.empinfo.dto.HrPersonalInfoApplyDto;
import com.ait.ess.empinfo.service.EssPersonalInfoService;
import com.ait.ess.viewDept.dto.ArPersonalListDetailDto;
import com.ait.ess.viewDept.dto.ArPersonalListDto;
import com.ait.ess.viewDept.dto.ArPersonalSingleDto;
import com.ait.ess.viewDept.dto.ArPersonalStatDto;
import com.ait.ess.viewDept.dto.ArPersonalSelfDetailDto;
import com.ait.ess.viewDept.dto.ArPersonalSelfDto;
import com.ait.ess.viewDept.dto.EssEntryInfoListDto;
import com.ait.ess.viewDept.dto.ManageCountInfoEmpDto;
import com.ait.ess.viewDept.dto.ManageCountInfoSummaryDto;
import com.ait.ess.viewDept.dto.MonthCountInfoDto;
import com.ait.ess.viewDept.dto.MonthCountInfoEmpDto;
import com.ait.exception.ValidationException;
import com.ait.ess.viewDept.dto.ManageEvsResultEmpDto;
import com.ait.ess.viewDept.dto.ManageEmpPositionInfoDto;
import com.ait.ess.viewDept.dto.ManageEmpPositionInsideDto;
import com.ait.ess.viewDept.dto.OtApplyPersonalListDetailDto;
import com.ait.ess.viewDept.dto.OtApplyPersonalListDto;
import com.ait.ess.viewDept.dto.OtApplyPersonalSelfDetailDto;
import com.ait.ess.viewDept.dto.OtApplyPersonalSelfDto;
import com.ait.ess.viewDept.dto.UseOfAnnualLeaveDto;
import com.ait.ess.viewDept.dto.YearUseLeaveUsageDto;
import com.ait.ess.viewDept.dto.YearUseVacationDto;
import com.ait.ess.viewDept.service.ArPersonalListService;
import com.ait.ess.viewDept.service.ArPersonalSelfService;
import com.ait.ess.viewDept.service.EssEntryInfoListService;
import com.ait.ess.viewDept.service.ManageCountInfoService;
import com.ait.ess.viewDept.service.MonthCountInfoService;
import com.ait.ess.viewDept.service.ManageEvsResultEmpService;
import com.ait.ess.viewDept.service.ManageEmpPositionInfoService;
import com.ait.ess.viewDept.service.OtApplyPersonalListService;
import com.ait.ess.viewDept.service.OtApplyPersonalSelfService;
import com.ait.ess.viewDept.service.UseOfAnnualLeaveService;
import com.ait.ess.viewDept.service.WeeklyHrReportService;
import com.ait.ess.viewDept.service.YearUseInfoService;
import com.ait.evs.manage.dto.EvsObjectDto;
import com.ait.evs.manage.service.EvsObjectService;
import com.ait.hrm.contract.model.HrContract;
import com.ait.hrm.contract.service.HrContractService;
import com.ait.hrm.empinfo.mapper.HrSpecialMatterMapper;
import com.ait.hrm.empinfo.model.HrAddressMatters;
import com.ait.hrm.empinfo.model.HrEducation;
import com.ait.hrm.empinfo.model.HrEmergencyAddress;
import com.ait.hrm.empinfo.model.HrFamily;
import com.ait.hrm.empinfo.model.HrPunishment;
import com.ait.hrm.empinfo.model.HrQualification;
import com.ait.hrm.empinfo.model.HrReward;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.hrm.empinfo.model.HrWorkExperience;
import com.ait.hrm.empinfo.service.HrEducationService;
import com.ait.hrm.empinfo.service.HrPunishmentService;
import com.ait.hrm.empinfo.service.HrQualificationService;
import com.ait.hrm.empinfo.service.HrRewardService;
import com.ait.hrm.empinfo.service.HrSpecialMatterService;
import com.ait.hrm.empinfo.service.HrWorkExperienceService;
import com.ait.sy.sys.dto.DataTablesResponse;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.io.IOException;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/ess/viewDept")
public class EssViewDeptController {

    private static final Logger log = LoggerFactory.getLogger(EssViewDeptController.class);

    @Autowired
    private ManageEmpPositionInfoService service;

    @Autowired
    private EssPersonalInfoService essPersonalInfoService;

    @Autowired
    private HrEducationService hrEducationService;

    @Autowired
    private HrSpecialMatterService hrSpecialMatterService;

    @Autowired
    private HrSpecialMatterMapper hrSpecialMatterMapper;

    @Autowired
    private ManageEvsResultEmpService manageEvsResultEmpService;

    @Autowired
    private ArPersonalSelfService arPersonalSelfService;

    @Autowired
    private OtApplyPersonalSelfService otApplyPersonalSelfService;

    @Autowired
    private OtApplyPersonalListService otApplyPersonalListService;

    @Autowired
    private YearUseInfoService yearUseInfoService;

    @Autowired
    private UseOfAnnualLeaveService useOfAnnualLeaveService;

    @Autowired
    private ArPersonalListService arPersonalListService;

    @Autowired
    private EssEntryInfoListService essEntryInfoListService;

    @Autowired
    private ManageCountInfoService manageCountInfoService;

    @Autowired
    private WeeklyHrReportService weeklyHrReportService;

    @Autowired
    private MonthCountInfoService monthCountInfoService;

    @Autowired
    private HrContractService hrContractService;

    @Autowired
    private HrWorkExperienceService hrWorkExperienceService;

    @Autowired
    private HrQualificationService hrQualificationService;

    @Autowired
    private HrRewardService hrRewardService;

    @Autowired
    private HrPunishmentService hrPunishmentService;

    @Autowired
    private EvsObjectService evsObjectService;

    // Trang Thymeleaf viewEmpCalendar.html đã được thay bằng Angular route /ess-view-emp-calendar

    // Trang Thymeleaf viewDeptPersonalInfoManageList.html đã được thay bằng Angular route /view-dept-personal-info (dùng chung API bên dưới)

    // Trang Thymeleaf viewManageEvsResultEmpList.html đã được thay bằng Angular route /manage-evs-result-emp

    @GetMapping("/api/manageEmpPositionInfo/list")
    @ResponseBody
    public ResponseEntity<List<ManageEmpPositionInfoDto>> getManageEmpPositionInfoList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String postFamily,
            @RequestParam(required = false) String empTypeCode,
            @RequestParam(required = false) String empOffice,
            @RequestParam(required = false) String nationalityCode,
            @RequestParam(required = false) String asOfDate) {
        ManageEmpPositionInfoDto params = new ManageEmpPositionInfoDto();
        params.setKeyword(keyword);
        params.setDeptNos(deptNos);
        params.setFromDate(fromDate);
        params.setToDate(toDate);
        params.setPostFamily(postFamily);
        params.setEmpTypeCode(empTypeCode);
        params.setEmpOffice(empOffice);
        params.setNationalityCode(nationalityCode);
        params.setAsOfDate(asOfDate);
        return ResponseEntity.ok(service.getList(params));
    }

    @GetMapping("/api/manageEvsResultEmp/list")
    @ResponseBody
    public ResponseEntity<List<ManageEvsResultEmpDto>> getManageEvsResultEmpList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String fromDate,
            @RequestParam(required = false) String toDate,
            @RequestParam(required = false) String year,
            @RequestParam(required = false) String postFamily,
            @RequestParam(required = false) String empTypeCode,
            @RequestParam(required = false) String empOffice) {
        ManageEvsResultEmpDto params = new ManageEvsResultEmpDto();
        params.setKeyword(keyword);
        params.setDeptNos(deptNos);
        params.setFromDate(fromDate);
        params.setToDate(toDate);
        params.setYear(year);
        params.setPostFamily(postFamily);
        params.setEmpTypeCode(empTypeCode);
        params.setEmpOffice(empOffice);
        return ResponseEntity.ok(manageEvsResultEmpService.getList(params));
    }

    @GetMapping("/api/manageEmpPositionInfo/insideExperience")
    @ResponseBody
    public ResponseEntity<List<ManageEmpPositionInsideDto>> getInsideExperienceList(
            @RequestParam String personId) {
        return ResponseEntity.ok(service.getInsideExperienceList(personId));
    }

    // Trang Thymeleaf viewArPersonalSelfList.html đã được thay bằng Angular route
    // /view-ar-personal-self-list (xem frontend-ng/src/app/view-ar-personal-self-list/ và
    // MIGRATED_ROUTES trong app-shell.component.ts) - các API /api/arPersonalSelf/** bên dưới vẫn giữ nguyên.

    @GetMapping("/api/arPersonalSelf/items")
    @ResponseBody
    public ResponseEntity<List<ArPersonalSelfDto>> getArPersonalSelfItems() {
        return ResponseEntity.ok(arPersonalSelfService.getItemList());
    }

    @GetMapping("/api/arPersonalSelf/summary")
    @ResponseBody
    public ResponseEntity<List<ArPersonalSelfDto>> getArPersonalSelfSummary(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        ArPersonalSelfDto params = new ArPersonalSelfDto();
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(arPersonalSelfService.getSummaryList(params));
    }

    @GetMapping("/api/arPersonalSelf/detail")
    @ResponseBody
    public ResponseEntity<List<ArPersonalSelfDetailDto>> getArPersonalSelfDetail(
            @RequestParam String personId,
            @RequestParam String itemNo,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        ArPersonalSelfDetailDto params = new ArPersonalSelfDetailDto();
        params.setPersonId(personId);
        params.setItemNo(itemNo);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(arPersonalSelfService.getDetailList(params));
    }

    // Trang Thymeleaf viewOtApplyPersonalSelfList.html đã được thay bằng Angular route
    // /view-ot-apply-personal-self-list (xem frontend-ng/src/app/view-ot-apply-personal-self-list/ và
    // MIGRATED_ROUTES trong app-shell.component.ts) - các API /api/otApplyPersonalSelf/** bên dưới vẫn
    // giữ nguyên.

    @GetMapping("/api/otApplyPersonalSelf/items")
    @ResponseBody
    public ResponseEntity<List<OtApplyPersonalSelfDto>> getOtApplyPersonalSelfItems() {
        return ResponseEntity.ok(otApplyPersonalSelfService.getItemList());
    }

    @GetMapping("/api/otApplyPersonalSelf/summary")
    @ResponseBody
    public ResponseEntity<List<OtApplyPersonalSelfDto>> getOtApplyPersonalSelfSummary(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        OtApplyPersonalSelfDto params = new OtApplyPersonalSelfDto();
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(otApplyPersonalSelfService.getSummaryList(params));
    }

    @GetMapping("/api/otApplyPersonalSelf/detail")
    @ResponseBody
    public ResponseEntity<List<OtApplyPersonalSelfDetailDto>> getOtApplyPersonalSelfDetail(
            @RequestParam String personId,
            @RequestParam String itemNo,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        OtApplyPersonalSelfDetailDto params = new OtApplyPersonalSelfDetailDto();
        params.setPersonId(personId);
        params.setItemNo(itemNo);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(otApplyPersonalSelfService.getDetailList(params));
    }

    // Trang Thymeleaf yearUseInfo.html đã được thay bằng Angular route /year-use-info (xem
    // frontend-ng/src/app/year-use-info/ và MIGRATED_ROUTES trong app-shell.component.ts) - các API
    // /api/yearUseInfo/** bên dưới vẫn giữ nguyên.

    @GetMapping("/api/yearUseInfo/vacationRows")
    @ResponseBody
    public ResponseEntity<List<YearUseVacationDto>> getYearUseVacationRows(
            @RequestParam(required = false) String year) {
        return ResponseEntity.ok(yearUseInfoService.getVacationRows(year));
    }

    @GetMapping("/api/yearUseInfo/leaveUsage")
    @ResponseBody
    public ResponseEntity<List<YearUseLeaveUsageDto>> getYearUseLeaveUsage(
            @RequestParam(required = false) String year) {
        return ResponseEntity.ok(yearUseInfoService.getLeaveUsageList(year));
    }

    // Trang JSP viewUseOfAnnualLeaveList (Hanwha_HTSV) được chuyển sang Angular route /view-use-of-annual-leave-list

    @GetMapping("/api/useOfAnnualLeave/list")
    @ResponseBody
    public ResponseEntity<List<UseOfAnnualLeaveDto>> getUseOfAnnualLeaveList(UseOfAnnualLeaveDto params) {
        return ResponseEntity.ok(useOfAnnualLeaveService.getList(params));
    }

    // Trang JSP viewOtApplyPersonalList (Hanwha_HTSV) được chuyển sang Angular route /view-ot-apply-personal-list

    @GetMapping("/api/otApplyPersonalList/summary")
    @ResponseBody
    public ResponseEntity<List<OtApplyPersonalListDto>> getOtApplyPersonalListSummary(OtApplyPersonalListDto params) {
        return ResponseEntity.ok(otApplyPersonalListService.getSummaryList(params));
    }

    /** Chi tiết khi click số giờ (thay popup JSP cũ /ess/viewDept/viewOtApplySingleList). */
    @GetMapping("/api/otApplyPersonalList/detail")
    @ResponseBody
    public ResponseEntity<List<OtApplyPersonalListDetailDto>> getOtApplyPersonalListDetail(
            @RequestParam String personId,
            @RequestParam String otType,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        OtApplyPersonalListDetailDto params = new OtApplyPersonalListDetailDto();
        params.setPersonId(personId);
        params.setOtType(otType);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(otApplyPersonalListService.getDetailList(params));
    }

    // Trang /ess/viewDept/viewArPersonalList đã được thay bằng Angular route /view-ar-personal-list.
    // 2 API stat/single bên dưới bám theo viewArPersonalList + viewArPersonalSingleList dự án Hanwha_HTSV;
    // các API items/summary/detail giữ nguyên vì ar-count-info-list vẫn dùng.

    @GetMapping("/api/arPersonalList/stat")
    @ResponseBody
    public ResponseEntity<List<ArPersonalStatDto>> getArPersonalStatList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String empTypeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        ArPersonalStatDto params = new ArPersonalStatDto();
        params.setKeyword(keyword == null ? null : keyword.trim());
        params.setDeptNos(deptNos);
        params.setEmpTypeCode(empTypeCode);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(arPersonalListService.getStatList(params));
    }

    @GetMapping("/api/arPersonalList/single")
    @ResponseBody
    public ResponseEntity<List<ArPersonalSingleDto>> getArPersonalSingleList(
            @RequestParam String personId,
            @RequestParam String itemNo,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        ArPersonalSingleDto params = new ArPersonalSingleDto();
        params.setPersonId(personId);
        params.setItemNo(itemNo);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(arPersonalListService.getSingleList(params));
    }

    @GetMapping("/api/arPersonalList/items")
    @ResponseBody
    public ResponseEntity<List<ArPersonalListDto>> getArPersonalListItems(@RequestParam(required = false) String itemGroup) {
        ArPersonalListDto params = new ArPersonalListDto();
        params.setItemGroup(itemGroup);
        return ResponseEntity.ok(arPersonalListService.getItemList(params));
    }

    @GetMapping("/api/arPersonalList/detail")
    @ResponseBody
    public ResponseEntity<List<ArPersonalListDetailDto>> getArPersonalListDetail(
            @RequestParam String personId,
            @RequestParam String itemId,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        ArPersonalListDetailDto params = new ArPersonalListDetailDto();
        params.setPersonId(personId);
        params.setItemId(itemId);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        return ResponseEntity.ok(arPersonalListService.getDetailList(params));
    }

    @GetMapping("/api/manageCountInfo/summary")
    @ResponseBody
    public ResponseEntity<ManageCountInfoSummaryDto> getManageCountInfoSummary(ManageCountInfoEmpDto params) {
        params.setAllCompany(false); // ESS: luôn giới hạn theo phòng ban quản lý, không nhận allCompany từ request
        return ResponseEntity.ok(manageCountInfoService.getSummary(params));
    }

    @GetMapping("/api/manageCountInfo/list")
    @ResponseBody
    public ResponseEntity<List<ManageCountInfoEmpDto>> getManageCountInfoList(ManageCountInfoEmpDto params) {
        params.setAllCompany(false); // ESS: luôn giới hạn theo phòng ban quản lý, không nhận allCompany từ request
        return ResponseEntity.ok(manageCountInfoService.getList(params));
    }

    @GetMapping("/api/manageCountInfo/weeklyReport")
    public void exportManageCountInfoWeeklyReport(
            @RequestParam(required = false) String asOfDate,
            HttpServletResponse response) throws IOException {
        weeklyHrReportService.exportWeeklyReport(asOfDate, response);
    }

    // ===== Thống kê vào làm / nghỉ việc theo tháng (Angular: /month-count-info-list) =====
    // Phạm vi dữ liệu luôn giới hạn theo phòng ban adminID phụ trách (xem MonthCountInfoMapper.xml).

    @GetMapping("/api/monthCountInfo/summary")
    @ResponseBody
    public ResponseEntity<?> getMonthCountInfoSummary(MonthCountInfoDto params) {
        try {
            return ResponseEntity.ok(monthCountInfoService.getMonthSummary(params));
        } catch (ValidationException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi API monthCountInfo/summary: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Lỗi khi tải thống kê theo tháng"));
        }
    }

    @GetMapping("/api/monthCountInfo/list")
    @ResponseBody
    public ResponseEntity<?> getMonthCountInfoEmpList(MonthCountInfoEmpDto params) {
        try {
            return ResponseEntity.ok(monthCountInfoService.getEmpList(params));
        } catch (ValidationException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi API monthCountInfo/list: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Lỗi khi tải danh sách nhân viên"));
        }
    }

    // Trang view đã migrate sang Angular (/view-entry-info-list) - xem MIGRATED_ROUTES trong
    // app-shell.component.ts. API JSON bên dưới vẫn giữ nguyên vì Angular gọi lại nguyên backend.

    @GetMapping("/api/entryInfoList/list")
    @ResponseBody
    public DataTablesResponse<EssEntryInfoListDto> getEntryInfoList(EssEntryInfoListDto dto) {
        return essEntryInfoListService.getPageList(dto);
    }

    @GetMapping("/api/arPersonalList/summary")
    @ResponseBody
    public ResponseEntity<List<Map<String, Object>>> getArPersonalListSummary(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String deptNos,
            @RequestParam(required = false) String empTypeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String itemGroup) {
        ArPersonalListDto params = new ArPersonalListDto();
        params.setKeyword(keyword);
        params.setDeptNos(deptNos);
        params.setEmpTypeCode(empTypeCode);
        params.setStartDate(startDate);
        params.setEndDate(endDate);
        params.setItemGroup(itemGroup);
        return ResponseEntity.ok(arPersonalListService.getSummaryList(params));
    }

    // ==================== Hồ sơ nhân viên (viewPersonalInfoEss) ====================

    /**
     * API: Lấy thông tin hồ sơ. Nếu không truyền personId, mặc định lấy theo nhân viên đang đăng nhập
     * (PERSON_ID lưu trong session, tham chiếu từ SY_USER khi đăng nhập).
     */
    @GetMapping("/api/personalInfoEss/profile")
    @ResponseBody
    public ResponseEntity<EssPersonalInfoDto> getPersonalInfoEssProfile(
            @RequestParam(required = false) String personId, HttpSession session) {
        String pid = (personId != null && !personId.trim().isEmpty())
                ? personId
                : (String) session.getAttribute("adminID");
        return ResponseEntity.ok(essPersonalInfoService.getMyInfo(pid));
    }

    @GetMapping("/api/personalInfoEss/contract")
    @ResponseBody
    public ResponseEntity<List<HrContract>> getPersonalInfoEssContract(@RequestParam String personId) {
        return ResponseEntity.ok(hrContractService.getContractsByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/workExperience")
    @ResponseBody
    public ResponseEntity<List<HrWorkExperience>> getPersonalInfoEssWorkExperience(@RequestParam String personId) {
        return ResponseEntity.ok(hrWorkExperienceService.getByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/qualification")
    @ResponseBody
    public ResponseEntity<List<HrQualification>> getPersonalInfoEssQualification(@RequestParam String personId) {
        return ResponseEntity.ok(hrQualificationService.getByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/reward")
    @ResponseBody
    public ResponseEntity<List<HrReward>> getPersonalInfoEssReward(@RequestParam String personId) {
        return ResponseEntity.ok(hrRewardService.getByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/punishment")
    @ResponseBody
    public ResponseEntity<List<HrPunishment>> getPersonalInfoEssPunishment(@RequestParam String personId) {
        return ResponseEntity.ok(hrPunishmentService.getByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/evsObject")
    @ResponseBody
    public ResponseEntity<List<EvsObjectDto>> getPersonalInfoEssEvsObject(@RequestParam String personId) {
        return ResponseEntity.ok(evsObjectService.getByPersonId(personId));
    }

    @GetMapping("/api/personalInfoEss/address")
    @ResponseBody
    public ResponseEntity<List<HrAddressMatters>> getPersonalInfoEssAddress(@RequestParam String personId) {
        return ResponseEntity.ok(essPersonalInfoService.getMyAddresses(personId));
    }

    @GetMapping("/api/personalInfoEss/family")
    @ResponseBody
    public ResponseEntity<List<HrFamily>> getPersonalInfoEssFamily(@RequestParam String personId) {
        return ResponseEntity.ok(essPersonalInfoService.getMyFamilies(personId));
    }

    @GetMapping("/api/personalInfoEss/emergency")
    @ResponseBody
    public ResponseEntity<List<HrEmergencyAddress>> getPersonalInfoEssEmergency(@RequestParam String personId) {
        return ResponseEntity.ok(essPersonalInfoService.getMyEmergencies(personId));
    }

    @GetMapping("/api/personalInfoEss/education")
    @ResponseBody
    public ResponseEntity<List<HrEducation>> getPersonalInfoEssEducation(@RequestParam String personId) {
        return ResponseEntity.ok(hrEducationService.searchEducation(null, personId, null, null));
    }

    @GetMapping("/api/personalInfoEss/specialMatter")
    @ResponseBody
    public ResponseEntity<List<HrSpecialMatter>> getPersonalInfoEssSpecialMatter(@RequestParam String personId) {
        return ResponseEntity.ok(hrSpecialMatterMapper.searchByPersonId(personId));
    }

    /**
     * API: Gửi yêu cầu thay đổi thông tin cá nhân của nhân viên được chọn (lưu vào HR_PERSONAL_INFO_APPLY, chờ duyệt)
     */
    @PostMapping("/api/personalInfoEss/savePersonal")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssPersonal(@RequestBody HrPersonalInfoApplyDto dto) {
        try {
            if (dto.getPersonId() == null || dto.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            String personNo = essPersonalInfoService.savePersonalApply(dto, null);
            return ResponseEntity.ok(Collections.singletonMap("applyNo", personNo));
        } catch (Exception e) {
            log.error("Lỗi gửi yêu cầu thay đổi thông tin cá nhân (viewDept) personId={}", dto.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }

    /**
     * API: Gửi yêu cầu thêm mới/cập nhật địa chỉ (lưu vào HR_ADDRESS_MATTERS_APPLY, chờ duyệt)
     */
    @PostMapping("/api/personalInfoEss/saveAddress")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssAddress(@RequestBody HrAddressMattersApplyDto dto) {
        try {
            if (dto.getPersonId() == null || dto.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            String addressNo = essPersonalInfoService.saveAddressApply(dto, null);
            return ResponseEntity.ok(Collections.singletonMap("addressNo", addressNo));
        } catch (Exception e) {
            log.error("Lỗi lưu địa chỉ (viewDept) personId={}", dto.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }

    /**
     * API: Gửi yêu cầu thêm mới/cập nhật thông tin gia đình (lưu vào HR_FAMILY_APPLY, chờ duyệt)
     */
    @PostMapping("/api/personalInfoEss/saveFamily")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssFamily(@RequestBody HrFamilyApplyDto dto) {
        try {
            if (dto.getPersonId() == null || dto.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            String applyNo = essPersonalInfoService.saveFamilyApply(dto, null);
            return ResponseEntity.ok(Collections.singletonMap("applyNo", applyNo));
        } catch (Exception e) {
            log.error("Lỗi lưu thông tin gia đình (viewDept) personId={}", dto.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }

    /**
     * API: Gửi yêu cầu thêm mới/cập nhật người liên hệ khẩn cấp (lưu vào HR_EMERGENCY_ADDRESS_APPLY, chờ duyệt)
     */
    @PostMapping("/api/personalInfoEss/saveEmergency")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssEmergency(@RequestBody HrEmergencyAddressApplyDto dto) {
        try {
            if (dto.getPersonId() == null || dto.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            String applyNo = essPersonalInfoService.saveEmergencyApply(dto, null);
            return ResponseEntity.ok(Collections.singletonMap("applyNo", applyNo));
        } catch (Exception e) {
            log.error("Lỗi lưu liên hệ khẩn cấp (viewDept) personId={}", dto.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }

    /**
     * API: Gửi yêu cầu thêm mới/cập nhật học vấn (lưu vào HR_EDUCATION_APPLY, chờ duyệt)
     */
    @PostMapping("/api/personalInfoEss/saveEducation")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssEducation(@RequestBody HrEducationApplyDto dto) {
        try {
            if (dto.getPersonId() == null || dto.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            String applyNo = essPersonalInfoService.saveEducationApply(dto, null);
            return ResponseEntity.ok(Collections.singletonMap("applyNo", applyNo));
        } catch (Exception e) {
            log.error("Lỗi lưu học vấn (viewDept) personId={}", dto.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }

    /**
     * API: Thêm mới hạng mục đặc biệt. Ghi trực tiếp vào HR_SPECIAL_MATTER (không qua workflow duyệt
     * vì hệ thống chưa có bảng HR_SPECIAL_MATTER_APPLY).
     */
    @PostMapping("/api/personalInfoEss/saveSpecialMatter")
    @ResponseBody
    public ResponseEntity<?> savePersonalInfoEssSpecialMatter(@RequestBody HrSpecialMatter matter) {
        try {
            if (matter.getPersonId() == null || matter.getPersonId().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Thiếu personId"));
            }
            matter.setActivity(1);
            boolean success = hrSpecialMatterService.addSpecialMatter(matter);
            if (success) {
                return ResponseEntity.ok(Collections.singletonMap("message", "Thêm mới thành công"));
            }
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Thêm mới thất bại"));
        } catch (Exception e) {
            log.error("Lỗi lưu hạng mục đặc biệt personId={}", matter.getPersonId(), e);
            return ResponseEntity.status(500).body(Collections.singletonMap("error", "Lỗi hệ thống"));
        }
    }
}
