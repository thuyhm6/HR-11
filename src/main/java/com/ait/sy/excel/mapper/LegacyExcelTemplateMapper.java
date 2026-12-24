package com.ait.sy.excel.mapper;

import com.ait.sy.excel.dto.TemplateCodeItemDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * Danh mục điền vào sheet "TemplateCode" khi tải file mẫu import (các câu SQL DEPT_NO_SQL, CODE_NO_SQL,
 * PARENT_CODE_NO_SQL, COST_CENTER_SQL, WORK_AREA_SQL, PA_SQL... trong ExcelExportCtroller bản gốc). cpnyId / lang do
 * LanguageParameterInterceptor tự inject.
 */
@Mapper
public interface LegacyExcelTemplateMapper {

    /**
     * Mã con của các mã cha (SY_CODE.PARENT_CODE_NO IN ...).
     *
     * @param useDescription true: mô tả = NVL(DESCRIPTION, CODE_NO) || ' > ' || tên (getCodeList1 bản gốc);
     *                       false: CODE_NO || ' > ' || tên (getCodeList / CODE_NO_SQL bản gốc)
     */
    List<TemplateCodeItemDto> selectCodeByParents(@Param("parentCodes") List<String> parentCodes,
                                                  @Param("useDescription") boolean useDescription);

    /** Mã cấp cháu: PARENT_CODE_NO thuộc các mã con của {@code grandParentCode} (PARENT_CODE_NO_SQL bản gốc). */
    List<TemplateCodeItemDto> selectCodeByGrandParent(@Param("grandParentCode") String grandParentCode);

    List<TemplateCodeItemDto> selectDeptList();

    List<TemplateCodeItemDto> selectCostCenterList();

    List<TemplateCodeItemDto> selectWorkAreaList();

    List<TemplateCodeItemDto> selectShiftList();

    /** Hạng mục ca của cửa hàng / nhà máy (AR_SHOP_SHIFT_ITEM) theo loại nhân viên - getShiftItemList bản gốc. */
    List<TemplateCodeItemDto> selectShopShiftItemList(@Param("empType") String empType);

    /** Tham số lương nhập theo nhân viên (PA_PARAM_ITEM_PARAM) - PA_SQL của downloadPaExcelTemplate bản gốc. */
    List<TemplateCodeItemDto> selectPaParamItemList(@Param("paramItemNos") List<String> paramItemNos);
}
