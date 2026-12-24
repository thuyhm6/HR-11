package com.ait.org.orgManage.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.ait.org.orgManage.dto.*;
import com.ait.org.orgManage.model.OrgResumeInfo;

@Mapper
public interface OrgCommonTreeMapper {
    List<OrgResumeInfo> selectResumeList();

    List<OrgCommonTreeNodeDto> selectDeptTree(@Param("resumeNo") String resumeNo);

    List<OrgChangeDeptDto> selectChangeDeptList(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo);

    List<OrgChangeEmpDto> selectChangeEmpList(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo);

    List<OrgDeptHistoryDto> selectDeptHistoryList(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo);

    List<OrgDeptHistoryDto> selectManagerHistoryList(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo);

    List<OrgDeptBusinessDto> selectBusinessList(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo);

    int insertBusiness(@Param("resumeNo") String resumeNo, @Param("deptNo") String deptNo,
            @Param("codeNo") String codeNo, @Param("isDefault") String isDefault);

    int updateBusiness(@Param("seq") String seq, @Param("codeNo") String codeNo,
            @Param("isDefault") String isDefault);

    int deleteBusiness(@Param("seq") String seq);
}
