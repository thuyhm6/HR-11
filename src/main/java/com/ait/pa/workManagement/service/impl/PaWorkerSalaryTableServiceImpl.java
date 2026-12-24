package com.ait.pa.workManagement.service.impl;

import com.ait.exception.BusinessException;
import com.ait.pa.workManagement.dto.PaWorkerSalaryTableDto;
import com.ait.pa.workManagement.mapper.PaWorkerSalaryTableMapper;
import com.ait.pa.workManagement.service.PaWorkerSalaryTableService;
import com.ait.util.I18nUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.regex.Pattern;

/**
 * Migrate từ Hanwha_HTSV PaWorkerSalaryTableSerImp.
 * - Update And Save: UPDATE theo SEQ các dòng được chọn.
 * - Add And Save: UPDATE ACTIVITY=0 toàn bảng rồi INSERT phiên bản mới (ACTIVITY=1) cho các dòng gửi lên.
 */
@Service
public class PaWorkerSalaryTableServiceImpl implements PaWorkerSalaryTableService {

    private static final Logger log = LoggerFactory.getLogger(PaWorkerSalaryTableServiceImpl.class);

    /** 'MMYYYY' */
    private static final Pattern MONTH_PATTERN = Pattern.compile("^(0[1-9]|1[0-2])\\d{4}$");

    @Autowired
    private PaWorkerSalaryTableMapper mapper;

    @Override
    public List<PaWorkerSalaryTableDto> getList(String paMonth, Integer activity) {
        try {
            PaWorkerSalaryTableDto params = new PaWorkerSalaryTableDto();
            params.setPaMonth(paMonth);
            params.setActivity(activity == null ? 1 : activity);
            return mapper.selectList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy bảng lương công nhân paMonth={}, activity={}: {}", paMonth, activity, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateList(List<PaWorkerSalaryTableDto> rows) throws BusinessException {
        try {
            validateRows(rows);
            int count = 0;
            for (PaWorkerSalaryTableDto row : rows) {
                if (row.getSeq() == null) {
                    throw new BusinessException("PA_WST_SEQ", I18nUtil.getMessage("alert.message.update_fail"));
                }
                count += mapper.update(row);
            }
            log.info("Cập nhật bảng lương công nhân: {} dòng", count);
            return count;
        } catch (Exception e) {
            log.error("Lỗi khi cập nhật bảng lương công nhân: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int addList(List<PaWorkerSalaryTableDto> rows) throws BusinessException {
        try {
            validateRows(rows);
            int deactivated = mapper.deactivateAll();
            int count = 0;
            for (PaWorkerSalaryTableDto row : rows) {
                count += mapper.insert(row);
            }
            log.info("Thêm mới bảng lương công nhân: hủy {} dòng cũ, thêm {} dòng mới", deactivated, count);
            return count;
        } catch (Exception e) {
            log.error("Lỗi khi thêm mới bảng lương công nhân: {}", e.getMessage(), e);
            throw e;
        }
    }

    /** Kiểm tra danh sách không rỗng, định dạng tháng MMYYYY và tháng kết thúc không sớm hơn tháng bắt đầu. */
    private void validateRows(List<PaWorkerSalaryTableDto> rows) throws BusinessException {
        if (rows == null || rows.isEmpty()) {
            throw new BusinessException("PA_WST_EMPTY",
                    I18nUtil.getMessage("ar.viewPaArSummaryForManageList.QINGXUANZEBAOCUNSHUJU.b"));
        }
        for (PaWorkerSalaryTableDto row : rows) {
            String start = trimToNull(row.getStartMonth());
            String end = trimToNull(row.getEndMonth());
            row.setStartMonth(start);
            row.setEndMonth(end);
            if ((start != null && !MONTH_PATTERN.matcher(start).matches())
                    || (end != null && !MONTH_PATTERN.matcher(end).matches())) {
                throw new BusinessException("PA_WST_MONTH_FORMAT", I18nUtil.getMessage("alert.message.update_fail"));
            }
            if (start != null && end != null && toYm(end).compareTo(toYm(start)) < 0) {
                throw new BusinessException("PA_WST_END_BEFORE_START",
                        I18nUtil.getMessage("alert.message.pa.insurance.endMonthIsBeforeStartDate"));
            }
        }
    }

    /** 'MMYYYY' → 'YYYYMM' để so sánh chuỗi. */
    private static String toYm(String mmyyyy) {
        return mmyyyy.substring(2) + mmyyyy.substring(0, 2);
    }

    private static String trimToNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }
}
