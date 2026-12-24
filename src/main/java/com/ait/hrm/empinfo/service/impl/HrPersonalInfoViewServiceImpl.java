package com.ait.hrm.empinfo.service.impl;

import com.ait.hrm.empinfo.dto.PersonalInfoViewDto;
import com.ait.hrm.empinfo.mapper.HrPersonalInfoViewMapper;
import com.ait.hrm.empinfo.service.HrPersonalInfoAccess;
import com.ait.hrm.empinfo.service.HrPersonalInfoViewService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Chuyển từ EmpInfoCtroller.getPersonalInfo (dự án HTSV): bản gốc tải toàn bộ ~15 câu SQL mỗi lần mở trang,
 * bản mới tách theo tab để chỉ chạy các câu SQL của tab đang xem.
 */
@Service
@Transactional(readOnly = true)
public class HrPersonalInfoViewServiceImpl implements HrPersonalInfoViewService {

    private static final Logger log = LoggerFactory.getLogger(HrPersonalInfoViewServiceImpl.class);

    @Autowired
    private HrPersonalInfoViewMapper mapper;

    @Autowired
    private HrPersonalInfoAccess access;

    @Override
    public PersonalInfoViewDto.Info getInfo(String personId) {
        log.info("Lấy thông tin tổng hợp nhân viên personId={}", personId);
        access.requireView(personId);
        try {
            PersonalInfoViewDto.Info info = mapper.selectInfo(personId);
            if (info != null) {
                info.setCanEdit(access.canEdit(personId));
            }
            return info;
        } catch (Exception e) {
            log.error("Lỗi lấy thông tin tổng hợp nhân viên personId={}: {}", personId, e.getMessage(), e);
            throw new IllegalStateException("Lỗi lấy thông tin nhân viên", e);
        }
    }

    @Override
    public Map<String, Object> getTabData(String personId, String tab) {
        log.info("Lấy dữ liệu tab={} personId={}", tab, personId);
        access.requireView(personId);
        Map<String, Object> data = new LinkedHashMap<>();
        try {
            switch (tab) {
                case TAB_BASIC -> {
                    data.put("emergencies", mapper.selectEmergencyList(personId));
                    data.put("addresses", mapper.selectAddressList(personId));
                    data.put("families", mapper.selectFamilyList(personId));
                }
                case TAB_WORK -> {
                    data.put("startPoints", mapper.selectStartPointList(personId));
                    data.put("experiences", mapper.selectExperienceList(personId));
                }
                case TAB_ABILITY -> {
                    data.put("educations", mapper.selectEducationList(personId));
                    data.put("qualifications", mapper.selectQualificationList(personId));
                    data.put("languages", mapper.selectLanguageList(personId));
                    data.put("trainings", mapper.selectTrainingList(personId));
                }
                case TAB_REWARD -> {
                    data.put("rewards", mapper.selectRewardList(personId));
                    data.put("punishments", mapper.selectPunishmentList(personId));
                }
                case TAB_SPECIAL -> data.put("specialMatters", mapper.selectSpecialMatterList(personId));
                case TAB_DOCUMENT -> data.put("passports", mapper.selectPassportList(personId));
                default -> throw new IllegalArgumentException("Tab không hợp lệ: " + tab);
            }
            return data;
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            log.error("Lỗi lấy dữ liệu tab={} personId={}: {}", tab, personId, e.getMessage(), e);
            throw new IllegalStateException("Lỗi lấy dữ liệu tab " + tab, e);
        }
    }
}
