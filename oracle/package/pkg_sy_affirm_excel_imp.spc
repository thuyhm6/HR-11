CREATE OR REPLACE PACKAGE "PKG_SY_AFFIRM_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_SY_AFFIRM_EXCEL_IMP
     PURPOSE:    最终确认excel导入处理

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-4-7    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_VALID_AFFIRM_FINAL_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
  procedure PR_IMPORT_AFFIRM_FINAL_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);
end;
/

