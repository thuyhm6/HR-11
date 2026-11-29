package com.ait.ess.empinfo.mapper;

import com.ait.ess.empinfo.dto.EssGoAbroadDto;
import com.ait.ess.empinfo.dto.EssGoAbroadRegisterDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * Thông báo tăng lương (ESS) - cpnyId / adminID (PERSON_ID) / lang được LanguageParameterInterceptor
 * tự inject, không truyền từ Java.
 */
@Mapper
public interface EssGoAbroadMapper {

    /** Danh sách đợt quyết định của nhân viên đang đăng nhập, mới nhất trước. */
    List<EssGoAbroadRegisterDto> selectRegisterList();

    /** Thông báo tăng lương của nhân viên đang đăng nhập theo đợt quyết định (REGISTER_SEQ). */
    EssGoAbroadDto selectGoAbroadDetail(@Param("seq") String seq);
}
