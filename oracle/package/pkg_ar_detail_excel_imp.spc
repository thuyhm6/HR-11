CREATE OR REPLACE PACKAGE "PKG_AR_DETAIL_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_AR_DETAIL_EXCEL_IMP
     PURPOSE:    明细excel导入处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-18    weizhengchen       1. Created this package body.
  /******************************************************************************/
  PROCEDURE PR_VALID_AR_DETAIL_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
  PROCEDURE PR_IMPORT_AR_DETAIL_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
  /*************************
  把日期和时间合并成为日期格式
  **************************/
  FUNCTION COMPOSE_DATE(V_DATE IN VARCHAR2, V_TIME IN VARCHAR2) RETURN DATE;

end;
/

