package com.ait.sy.appConfig.mapper;

import com.ait.sy.appConfig.dto.SyAppConfigDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/** Mapper bảng SY_APP_CONFIG (cấu hình hệ thống, dùng chung mọi công ty). */
@Mapper
public interface SyAppConfigMapper {

    List<SyAppConfigDto> selectList(@Param("keyword") String keyword, @Param("configGroup") String configGroup);

    SyAppConfigDto selectByKey(@Param("configKey") String configKey);

    /** Các cấu hình đang có hiệu lực (USE_YN = 'Y' và có giá trị) - dùng khi tải lại runtime. */
    List<SyAppConfigDto> selectActiveValues();

    int insert(SyAppConfigDto dto);

    int update(SyAppConfigDto dto);

    int deleteByKey(@Param("configKey") String configKey);
}
