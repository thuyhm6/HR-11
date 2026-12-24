package com.ait.disc.autoExcel.util;

import org.apache.ibatis.mapping.ResultMap;
import org.apache.ibatis.mapping.ResultMapping;
import org.apache.ibatis.session.SqlSessionFactory;
import org.springframework.beans.BeanWrapper;
import org.springframework.beans.PropertyAccessorFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedCaseInsensitiveMap;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Đổi DTO (kết quả mapper của màn hình mới) ngược về Map theo tên cột của resultMap - dùng cho file mẫu Excel dự án
 * Hanwha_HTSV vốn đọc theo alias cột SQL gốc (vd ${item.LEAVE_TYPE_CODE_NAME}). Nhờ vậy báo cáo theo mẫu dùng lại đúng
 * câu truy vấn + bộ lọc của màn hình mới thay vì chép lại câu SQL iBatis cũ.
 */
@Component
public class ResultMapRowConverter {

    @Autowired
    private SqlSessionFactory sqlSessionFactory;

    /** resultMapId -> (cột -> property), giữ thứ tự khai báo. */
    private final Map<String, Map<String, String>> cache = new ConcurrentHashMap<>();

    /**
     * @param resultMapId id đầy đủ, vd com.ait.ess.infoApply.mapper.EssPiciOtAffirmMapper.PiciOtAffirmResultMap
     * @return mỗi DTO thành 1 Map (không phân biệt hoa thường) cột -> giá trị
     */
    public List<Map<String, Object>> toRows(List<?> dtos, String resultMapId) {
        List<Map<String, Object>> rows = new ArrayList<>();
        if (dtos == null || dtos.isEmpty()) {
            return rows;
        }
        Map<String, String> columns = cache.computeIfAbsent(resultMapId, this::loadColumns);
        for (Object dto : dtos) {
            BeanWrapper bw = PropertyAccessorFactory.forBeanPropertyAccess(dto);
            Map<String, Object> row = new LinkedCaseInsensitiveMap<>(columns.size());
            columns.forEach((column, property) -> {
                if (bw.isReadableProperty(property)) {
                    row.put(column, bw.getPropertyValue(property));
                }
            });
            rows.add(row);
        }
        return rows;
    }

    private Map<String, String> loadColumns(String resultMapId) {
        ResultMap resultMap = sqlSessionFactory.getConfiguration().getResultMap(resultMapId);
        Map<String, String> columns = new LinkedHashMap<>();
        for (ResultMapping m : resultMap.getResultMappings()) {
            if (m.getColumn() != null && m.getProperty() != null && m.getNestedResultMapId() == null) {
                columns.put(m.getColumn(), m.getProperty());
            }
        }
        return columns;
    }
}
