package com.ait.org.orgManage.controller;

import com.ait.org.orgManage.model.OrgCostCenter;
import com.ait.org.orgManage.service.OrgCostCenterService;
import com.ait.sy.sys.service.HrAuthenticationService.HrUserInfo;

import com.ait.exception.BusinessException;
import com.ait.util.I18nUtil;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import jakarta.servlet.http.HttpSession;
import java.util.List;
import java.util.Map;

@Controller
public class OrgCostCenterController {
    private static final Logger log = LoggerFactory.getLogger(OrgCostCenterController.class);

    @Autowired
    private OrgCostCenterService service;

    @PostMapping("/org/api/costCenter/list")
    @ResponseBody
    public org.springframework.http.ResponseEntity<?> getList(@RequestBody Map<String, String> payload) {
        try {
            String codeNo = payload.get("codeNo");
            String codeName = payload.get("codeName");
            List<OrgCostCenter> list = service.getList(codeNo, codeName);
            return org.springframework.http.ResponseEntity.ok(Map.of("data", list));
        } catch (Exception e) {
            log.error("Failed to get cost center list", e);
            return org.springframework.http.ResponseEntity.status(500)
                    .body(Map.of("error", "Loi he thong khi tai danh sach trung tam chi phi."));
        }
    }

    @PostMapping("/org/api/costCenter/save")
    @ResponseBody
    public org.springframework.http.ResponseEntity<?> save(
            @RequestBody OrgCostCenter obj, HttpSession session) {
        try {
            HrUserInfo user = (HrUserInfo) session.getAttribute("currentHrUser");
            if (user != null) {
                if (obj.getSeq() == null || obj.getSeq().isEmpty()) {
                    obj.setCreatedBy(user.getUsername());
                    // obj.setCreatedIp(user.getIpAddress());
                }
                obj.setUpdatedBy(user.getUsername());
                // obj.setUpdatedIp(user.getIpAddress());
            }
            service.save(obj);
            return org.springframework.http.ResponseEntity.ok(Map.of("message", "Lưu thành công"));
        } catch (Exception e) {
            log.error("Failed to save cost center seq={}", obj.getSeq(), e);
            return org.springframework.http.ResponseEntity.status(500)
                    .body(Map.of("error", "Loi he thong khi luu trung tam chi phi."));
        }
    }

    @PostMapping("/org/api/costCenter/delete")
    @ResponseBody
    public org.springframework.http.ResponseEntity<?> delete(@RequestParam String seq) {
        try {
            service.delete(seq);
            return org.springframework.http.ResponseEntity.ok(Map.of("message", "Xóa thành công"));
        } catch (Exception e) {
            log.error("Failed to delete cost center seq={}", seq, e);
            return org.springframework.http.ResponseEntity.status(500)
                    .body(Map.of("error", "Loi he thong khi xoa trung tam chi phi."));
        }
    }

    // ===== Trang viewCostCenterManagerInfo (Quản lý mã chi phí) =====

    /** cpnyId trả kèm vì cột/ô nhập hiển thị khác nhau theo công ty (HAE: 4 tên, SST: phạm vi công việc). */
    @GetMapping("/org/api/costCenter/manager/list")
    @ResponseBody
    public ResponseEntity<?> getManagerList(@RequestParam(required = false) String codeNo,
            @RequestParam(required = false) String codeName, @RequestParam(required = false) String activity,
            HttpSession session) {
        try {
            Object cpnyId = session.getAttribute("cpnyId");
            return ResponseEntity.ok(Map.of("data", service.getManagerList(codeNo, codeName, activity),
                    "cpnyId", cpnyId == null ? "" : cpnyId.toString()));
        } catch (Exception e) {
            log.error("Failed to get cost center manager list: {}", e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", I18nUtil.getMessage("common.loadFail")));
        }
    }

    @PostMapping("/org/api/costCenter/manager/save")
    @ResponseBody
    public ResponseEntity<?> saveManager(@RequestBody OrgCostCenter obj) {
        try {
            String seq = service.saveManager(obj);
            return ResponseEntity.ok(Map.of("success", true, "message", I18nUtil.getMessage("common.saveSuccess"),
                    "seq", seq));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Failed to save cost center: {}", e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", I18nUtil.getMessage("common.saveFail")));
        }
    }

    @DeleteMapping("/org/api/costCenter/manager/delete")
    @ResponseBody
    public ResponseEntity<?> deleteManager(@RequestParam String seq) {
        try {
            service.deleteManager(seq);
            return ResponseEntity.ok(Map.of("success", true, "message", I18nUtil.getMessage("common.deleteSuccess")));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Failed to delete cost center seq={}: {}", seq, e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", I18nUtil.getMessage("common.deleteFail")));
        }
    }
}
