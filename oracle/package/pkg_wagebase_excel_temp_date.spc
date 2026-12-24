CREATE OR REPLACE PACKAGE PKG_WAGEBASE_EXCEL_TEMP_DATE is

  /******************************************************************************
     NAME:       PKG_WAGEBASE_EXCEL_TEMP_DATE
     PURPOSE:    Import Excel dữ liệu tham số lương (PA_PARAM_DATA_TEMP -> PA_PARAM_DATA / PA_PARAM_DATA_OTHER)
                 THEO NGÀY (START_DATE/END_DATE) + kiểm tra chồng lấn ngày hiệu lực.
                 Dành riêng cho dự án mới HVV-VHR. Bản gốc PKG_WAGEBASE_EXCEL_TEMP (theo tháng) giữ nguyên
                 cho dự án cũ Hanwha_HTSV (dùng chung database).

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2026/10/14                   1. Tách từ PKG_WAGEBASE_EXCEL_TEMP.PR_VALID_TEMP_PAPARAM_DATA /
                                                PR_IMPORT_PAPARAM_DATA
  ******************************************************************************/

  procedure PR_VALID_TEMP_PAPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_DISTINCT_FIELD IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_PAPARAM_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_DISTINCT_FIELD IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

end PKG_WAGEBASE_EXCEL_TEMP_DATE;
/

