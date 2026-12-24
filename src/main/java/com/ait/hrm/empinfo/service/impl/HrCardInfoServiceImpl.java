package com.ait.hrm.empinfo.service.impl;

import com.ait.hrm.empinfo.dto.HrCardInfoDto;
import com.ait.hrm.empinfo.mapper.HrCardInfoMapper;
import com.ait.hrm.empinfo.service.HrCardInfoService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * Chuyển từ EmpInfoSerImpl.viewCardInfoList1 (dự án HTSV): bản gốc tìm danh sách nhân viên rồi với mỗi người
 * gọi tiếp các truy vấn thông tin cơ bản / học vấn / kinh nghiệm / gia đình / đánh giá / chứng chỉ / đào tạo /
 * phát lệnh để dựng thẻ. Bản mới tách làm 2 bước: tìm danh sách (searchEmployees) và lấy dữ liệu thẻ cho các
 * nhân viên được chọn in (getCards) - tránh tải dữ liệu thẻ của toàn bộ kết quả tìm kiếm ngay từ đầu.
 * Bỏ viewJiangliInfoList / viewChengfaInfoList vì trang gốc không hiển thị.
 */
@Service
public class HrCardInfoServiceImpl implements HrCardInfoService {

    private static final Logger log = LoggerFactory.getLogger(HrCardInfoServiceImpl.class);

    /** Giới hạn số thẻ mỗi lần lấy - mỗi thẻ chạy 8 câu SQL. */
    private static final int MAX_CARDS = 300;

    @Autowired
    private HrCardInfoMapper mapper;

    @Override
    @Transactional(readOnly = true)
    public List<HrCardInfoDto.Employee> searchEmployees(HrCardInfoDto.SearchCriteria criteria) {
        HrCardInfoDto.SearchCriteria c = criteria != null ? criteria : new HrCardInfoDto.SearchCriteria();
        log.info("searchEmployees - criteria={}", c);
        try {
            List<HrCardInfoDto.Employee> list = mapper.selectEmployeeList(c);
            log.info("searchEmployees - {} dòng", list.size());
            return list;
        } catch (Exception e) {
            log.error("Lỗi searchEmployees - criteria={}: {}", c, e.getMessage(), e);
            throw new IllegalStateException("Lỗi tải danh sách nhân viên: " + e.getMessage(), e);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<HrCardInfoDto.Card> getCards(List<String> personIds) {
        Set<String> ids = new LinkedHashSet<>();
        if (personIds != null) {
            personIds.stream().filter(id -> id != null && !id.isBlank()).map(String::trim).forEach(ids::add);
        }
        if (ids.isEmpty()) {
            throw new IllegalArgumentException("Chưa chọn nhân viên");
        }
        if (ids.size() > MAX_CARDS) {
            throw new IllegalArgumentException("Chỉ in tối đa " + MAX_CARDS + " thẻ mỗi lần");
        }
        log.info("getCards - {} nhân viên", ids.size());
        try {
            List<HrCardInfoDto.Card> cards = new ArrayList<>(ids.size());
            for (String personId : ids) {
                HrCardInfoDto.Base base = mapper.selectBase(personId);
                if (base == null) {
                    // Không thuộc công ty hiện tại / không có HR_PERSONAL_INFO - bỏ qua giống bản gốc (join bắt buộc)
                    log.warn("getCards - không tìm thấy thông tin cơ bản personId={}", personId);
                    continue;
                }
                HrCardInfoDto.Card card = new HrCardInfoDto.Card();
                card.setBase(base);
                card.setEducations(mapper.selectEducationList(personId));
                card.setFamilies(mapper.selectFamilyList(personId));
                card.setExperiences(mapper.selectExperienceList(personId));
                card.setEvaluations(mapper.selectEvaluationList(personId));
                card.setQualifications(mapper.selectQualificationList(personId));
                card.setTrainings(mapper.selectTrainingList(personId));
                card.setOrders(mapper.selectOrderList(personId));
                cards.add(card);
            }
            return cards;
        } catch (Exception e) {
            log.error("Lỗi getCards - personIds={}: {}", ids, e.getMessage(), e);
            throw new IllegalStateException("Lỗi tải dữ liệu thẻ nhân sự: " + e.getMessage(), e);
        }
    }
}
