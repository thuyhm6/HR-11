package com.ait.pa.workManagement.service.impl;

import com.ait.pa.workManagement.dto.PaPayObjDto;
import com.ait.pa.workManagement.dto.PaPayObjImportDto;
import com.ait.pa.workManagement.mapper.PaPayObjMapper;
import com.ait.pa.workManagement.service.PaPayObjService;
import com.ait.sy.sys.dto.DataTablesResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
public class PaPayObjServiceImpl implements PaPayObjService {

    private static final Logger log = LoggerFactory.getLogger(PaPayObjServiceImpl.class);

    @Autowired
    private PaPayObjMapper mapper;

    @Override
    public List<PaPayObjDto> getList(PaPayObjDto params) {
        try {
            return mapper.selectList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public DataTablesResponse<PaPayObjDto> getPagedList(PaPayObjDto params) {
        try {
            long total = mapper.countList(params);
            List<PaPayObjDto> data = mapper.selectListPage(params);
            log.info("Phân trang đối tượng nhận lương: total={}, start={}, length={}", total, params.getStart(), params.getLength());
            return new DataTablesResponse<>(params.getDraw(), total, total, data);
        } catch (Exception e) {
            log.error("Lỗi khi phân trang đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public PaPayObjDto findEmployee(String empId) {
        try {
            return mapper.selectEmployeeByEmpId(empId);
        } catch (Exception e) {
            log.error("Lỗi khi tìm nhân viên empId={}: {}", empId, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional
    public void save(PaPayObjDto dto) {
        try {
            int dup = mapper.countDuplicate(dto.getPayScheduleNo(), dto.getEmpId());
            if (dup > 0) {
                throw new IllegalArgumentException("Nhân viên đã tồn tại trong kế hoạch trả lương này!");
            }
            mapper.insert(dto);
            log.info("Thêm mới đối tượng nhận lương: payScheduleNo={}, empId={}", dto.getPayScheduleNo(), dto.getEmpId());
        } catch (Exception e) {
            log.error("Lỗi khi thêm mới đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional
    public void saveList(List<PaPayObjDto> items) {
        try {
            for (PaPayObjDto item : items) {
                mapper.updateIncludeType(item);
                log.info("Cập nhật includeType: payScheduleNo={}, empId={}, includeType={}", item.getPayScheduleNo(), item.getEmpId(), item.getIncludeType());
            }
        } catch (Exception e) {
            log.error("Lỗi khi lưu danh sách đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional
    public void deleteList(List<PaPayObjDto> keys) {
        try {
            for (PaPayObjDto key : keys) {
                mapper.deleteByKey(key.getPayScheduleNo(), key.getEmpId());
                log.info("Xóa đối tượng nhận lương: payScheduleNo={}, empId={}", key.getPayScheduleNo(), key.getEmpId());
            }
        } catch (Exception e) {
            log.error("Lỗi khi xóa danh sách đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Kiểm tra toàn bộ file trước (thiếu mã NV / mã NV không tồn tại) - có lỗi thì không lưu dòng nào.
     * Hợp lệ hết thì: chưa có → insert INCLUDE_TYPE=1; đã xóa mềm → kích hoạt lại; đang có hoặc trùng
     * trong file → bỏ qua (đếm skipped).
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public PaPayObjImportDto.Result importEmployees(PaPayObjImportDto request) {
        PaPayObjImportDto.Result result = new PaPayObjImportDto.Result();
        try {
            String payScheduleNo = request.getPayScheduleNo();
            if (payScheduleNo == null || payScheduleNo.isBlank()) {
                throw new IllegalArgumentException("payScheduleNo is required");
            }
            List<PaPayObjImportDto.Row> rows = request.getRows() == null ? List.of() : request.getRows();

            Set<String> seen = new HashSet<>();
            List<String> validEmpIds = new ArrayList<>();
            int duplicateInFile = 0;
            for (PaPayObjImportDto.Row row : rows) {
                String empId = row.getEmpId() == null ? "" : row.getEmpId().trim();
                if (empId.isEmpty()) {
                    result.getErrors().add(row.getRowNo() + "|EMPTY_EMP|");
                    continue;
                }
                if (!seen.add(empId)) {
                    duplicateInFile++;
                    continue;
                }
                if (mapper.selectEmployeeByEmpId(empId) == null) {
                    result.getErrors().add(row.getRowNo() + "|NOT_FOUND|" + empId);
                    continue;
                }
                validEmpIds.add(empId);
            }
            if (!result.getErrors().isEmpty()) {
                result.setSuccess(false);
                log.warn("Upload đối tượng nhận lương có lỗi: payScheduleNo={}, errors={}", payScheduleNo, result.getErrors().size());
                return result;
            }

            int inserted = 0;
            int skipped = duplicateInFile;
            for (String empId : validEmpIds) {
                PaPayObjDto dto = new PaPayObjDto();
                dto.setPayScheduleNo(payScheduleNo);
                dto.setEmpId(empId);
                dto.setIncludeType(1);
                Integer activity = mapper.selectActivityByKey(payScheduleNo, empId);
                if (activity == null) {
                    mapper.insert(dto);
                    inserted++;
                } else if (activity == 0) {
                    mapper.reactivate(dto);
                    inserted++;
                } else {
                    skipped++;
                }
            }
            result.setSuccess(true);
            result.setInserted(inserted);
            result.setSkipped(skipped);
            log.info("Upload đối tượng nhận lương: payScheduleNo={}, inserted={}, skipped={}", payScheduleNo, inserted, skipped);
            return result;
        } catch (Exception e) {
            log.error("Lỗi khi upload đối tượng nhận lương: {}", e.getMessage(), e);
            throw e;
        }
    }
}
