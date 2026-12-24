package com.ait.hrm.empinfo.mapper;

import com.ait.hrm.empinfo.model.HrCompliance;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface HrComplianceMapper {

    List<HrCompliance> searchCompliance(@Param("keyword") String keyword,
            @Param("complianceContent") String complianceContent,
            @Param("year") String year);

    int insert(HrCompliance info);

    int update(HrCompliance info);

    int delete(@Param("complianceNo") Long complianceNo);
}
