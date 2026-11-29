package com.ait.ess.empinfo.service;

import com.ait.ess.empinfo.dto.EssGoAbroadDto;
import com.ait.ess.empinfo.dto.EssGoAbroadRegisterDto;

import java.util.List;

/** Thông báo tăng lương (ESS) - bản Angular của /ess/empinfo/essViewGoAbroad (Hanwha_HTSV). */
public interface EssGoAbroadService {

    List<EssGoAbroadRegisterDto> getRegisterList();

    /**
     * Lấy thông báo tăng lương theo đợt quyết định. seq rỗng → lấy đợt mới nhất (giống bản gốc);
     * seq không thuộc danh sách đợt của nhân viên → trả null.
     */
    EssGoAbroadDto getGoAbroadDetail(String seq);
}
