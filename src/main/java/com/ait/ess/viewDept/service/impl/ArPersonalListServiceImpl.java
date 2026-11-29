package com.ait.ess.viewDept.service.impl;

import com.ait.ess.viewDept.dto.ArPersonalListDetailDto;
import com.ait.ess.viewDept.dto.ArPersonalListDto;
import com.ait.ess.viewDept.dto.ArPersonalSingleDto;
import com.ait.ess.viewDept.dto.ArPersonalStatDto;
import com.ait.ess.viewDept.mapper.ArPersonalListMapper;
import com.ait.ess.viewDept.service.ArPersonalListService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@Service
public class ArPersonalListServiceImpl implements ArPersonalListService {

    private static final Logger log = LoggerFactory.getLogger(ArPersonalListServiceImpl.class);
    private static final DateTimeFormatter DD_MM_YYYY = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    @Autowired
    private ArPersonalListMapper mapper;

    @Override
    public List<ArPersonalListDto> getItemList(ArPersonalListDto params) {
        try {
            return mapper.selectItemList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách loại chấm công (AR_ITEM): {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<Map<String, Object>> getSummaryList(ArPersonalListDto params) {
        try {
            // Lấy danh sách ITEM_ID active để build SELECT động
            List<String> itemIds = mapper.selectActiveItemIds(params);
            log.debug("Danh sách ITEM_ID active từ AR_ITEM: {}", itemIds);
            params.setItemIds(itemIds);
            return mapper.selectSummaryList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy tổng hợp tình hình chấm công: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<ArPersonalListDetailDto> getDetailList(ArPersonalListDetailDto params) {
        try {
            return mapper.selectDetailList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy chi tiết chấm công (personId={}, itemId={}): {}",
                    params.getPersonId(), params.getItemId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<ArPersonalStatDto> getStatList(ArPersonalStatDto params) {
        ArPersonalStatDto p = params == null ? new ArPersonalStatDto() : params;
        try {
            // Bản gốc: không truyền ngày -> từ ngày 1 tháng hiện tại đến hôm nay.
            LocalDate today = LocalDate.now();
            if (isBlank(p.getStartDate())) {
                p.setStartDate(today.withDayOfMonth(1).format(DD_MM_YYYY));
            }
            if (isBlank(p.getEndDate())) {
                p.setEndDate(today.format(DD_MM_YYYY));
            }
            List<ArPersonalStatDto> list = mapper.selectStatList(p);
            return list == null ? Collections.emptyList() : list;
        } catch (Exception e) {
            log.error("Lỗi khi lấy thống kê chấm công theo nhân viên: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<ArPersonalSingleDto> getSingleList(ArPersonalSingleDto params) {
        if (params == null || isBlank(params.getPersonId()) || isBlank(params.getItemNo())) {
            return Collections.emptyList();
        }
        try {
            List<ArPersonalSingleDto> list = mapper.selectSingleList(params);
            return list == null ? Collections.emptyList() : list;
        } catch (Exception e) {
            log.error("Lỗi khi lấy chi tiết chấm công (personId={}, itemNo={}): {}",
                    params.getPersonId(), params.getItemNo(), e.getMessage(), e);
            throw e;
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
