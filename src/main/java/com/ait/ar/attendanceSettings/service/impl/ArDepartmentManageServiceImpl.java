package com.ait.ar.attendanceSettings.service.impl;

import com.ait.ar.attendanceSettings.dto.ArDepartmentManageDto;
import com.ait.ar.attendanceSettings.dto.ArDepartmentManageRangeDto;
import com.ait.ar.attendanceSettings.mapper.ArDepartmentManageMapper;
import com.ait.ar.attendanceSettings.model.ArDepartmentManage;
import com.ait.ar.attendanceSettings.service.ArDepartmentManageService;
import com.ait.exception.ValidationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.servlet.http.HttpServletRequest;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Stream;

@Service
public class ArDepartmentManageServiceImpl implements ArDepartmentManageService {

    private static final Logger log = LoggerFactory.getLogger(ArDepartmentManageServiceImpl.class);

    /** Số ngày tối đa cho 1 lần mở/đóng theo khoảng ngày. */
    private static final int MAX_RANGE_DAYS = 366;
    /** Oracle giới hạn 1000 phần tử trong mệnh đề IN. */
    private static final int DEPT_CHUNK_SIZE = 500;

    @Autowired
    private ArDepartmentManageMapper mapper;

    @Override
    public List<ArDepartmentManageDto> getDepartmentManageList(String lockDate, String deptNo,
            HttpServletRequest request) {
        // Keep YYYY-MM-DD format as requested

        java.util.Map<String, Object> params = new java.util.HashMap<>();
        params.put("lockDate", lockDate);

        if (deptNo != null && !deptNo.isEmpty()) {
            params.put("deptNos", new java.util.ArrayList<>(java.util.Arrays.asList(deptNo.split(","))));
        }

        return mapper.getDepartmentManageList(params);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveDepartmentManage(List<ArDepartmentManage> locks, HttpServletRequest request) {
        for (ArDepartmentManage model : locks) {
            int count = mapper.checkExists(model.getLockDate(), model.getDeptNo());
            if (count > 0) {
                mapper.updateDeptManage(model);
            } else {
                mapper.insertDeptManage(model);
            }
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveDepartmentManageRange(ArDepartmentManageRangeDto dto) throws ValidationException {
        validateRange(dto);
        log.info("Save department lock range: {} -> {}, {} departments",
                dto.getStartDate(), dto.getEndDate(), dto.getDeptNos().size());
        try {
            Map<String, Object> params = new HashMap<>();
            params.put("startDate", dto.getStartDate());
            params.put("endDate", dto.getEndDate());
            params.put("lockAttenAnnualFlag", dto.getLockAttenAnnualFlag());
            params.put("lockAttenAnnualNightFlag", dto.getLockAttenAnnualNightFlag());
            params.put("lockAttenFlag", dto.getLockAttenFlag());
            params.put("lockAttenNightFlag", dto.getLockAttenNightFlag());
            params.put("lockOtFlag", dto.getLockOtFlag());
            params.put("lockOtNightFlag", dto.getLockOtNightFlag());
            params.put("lockAttenExFlag", dto.getLockAttenExFlag());
            params.put("lockAttenExNightFlag", dto.getLockAttenExNightFlag());

            List<String> deptNos = dto.getDeptNos();
            for (int i = 0; i < deptNos.size(); i += DEPT_CHUNK_SIZE) {
                params.put("deptNos", deptNos.subList(i, Math.min(i + DEPT_CHUNK_SIZE, deptNos.size())));
                mapper.mergeDeptManageRange(params);
            }
        } catch (Exception e) {
            log.error("Failed to save department lock range: {}", e.getMessage(), e);
            throw e;
        }
    }

    private void validateRange(ArDepartmentManageRangeDto dto) throws ValidationException {
        LocalDate start;
        LocalDate end;
        try {
            start = LocalDate.parse(Objects.toString(dto.getStartDate(), ""));
            end = LocalDate.parse(Objects.toString(dto.getEndDate(), ""));
        } catch (DateTimeParseException e) {
            throw ValidationException.create("Ngày bắt đầu/kết thúc không hợp lệ.");
        }
        if (end.isBefore(start)) {
            throw ValidationException.create("Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu.");
        }
        if (ChronoUnit.DAYS.between(start, end) >= MAX_RANGE_DAYS) {
            throw ValidationException.create("Khoảng ngày tối đa là " + MAX_RANGE_DAYS + " ngày.");
        }
        if (dto.getDeptNos() == null || dto.getDeptNos().isEmpty()) {
            throw ValidationException.create("Chưa có phòng ban nào được chọn.");
        }
        List<String> flags = Stream.of(
                dto.getLockAttenAnnualFlag(), dto.getLockAttenAnnualNightFlag(),
                dto.getLockAttenFlag(), dto.getLockAttenNightFlag(),
                dto.getLockOtFlag(), dto.getLockOtNightFlag(),
                dto.getLockAttenExFlag(), dto.getLockAttenExNightFlag())
                .filter(Objects::nonNull).toList();
        if (flags.isEmpty() || !flags.stream().allMatch(f -> "0".equals(f) || "1".equals(f))) {
            throw ValidationException.create("Nhóm mở/đóng xin phép không hợp lệ.");
        }
    }
}
