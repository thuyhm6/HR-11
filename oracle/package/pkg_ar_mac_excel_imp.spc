CREATE OR REPLACE PACKAGE "PKG_AR_MAC_EXCEL_IMP" IS
/******************************************************************************
     NAME:       PKG_AR_MAC_EXCEL_IMP
     PURPOSE:    漏刷卡信息excel导入处理

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-7-10    weizhengchen       1. Created this package body.
  /******************************************************************************/
procedure  PR_VALID_AR_MAC_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2);
procedure  PR_IMPORT_AR_MAC_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2);
FUNCTION fn_checkAffirm(IN_PERSON_ID IN VARCHAR2,
         IN_APPLY_NO IN VARCHAR2,
         IN_PERSON_ID2 IN VARCHAR2,
         IN_APPLY_NO2 IN VARCHAR2) RETURN INT;
FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
FUNCTION COMPOSE_DATE(V_DATE IN DATE,V_TIME IN VARCHAR2)
  RETURN DATE;
end;
/

