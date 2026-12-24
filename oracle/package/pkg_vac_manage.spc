CREATE OR REPLACE PACKAGE "PKG_VAC_MANAGE" IS
  /******************************************************************************
     NAME:       PKG_VAC_EXCEL_IMP
     PURPOSE:    年假信息
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-23    weizhengchen       1. Created this package body.
  /******************************************************************************/
  PROCEDURE AR_CREATE_VAC_HTSV(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_LAST_YEAR_VAC_HTSV(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_HAE(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_LAST_YEAR_VAC_HAE(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_DL(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_SH(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_NJ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_HZ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);

  /******************************
  获取已使用年假天数
  *******************************/
  FUNCTION GET_USE_VAC(V_YEAR      IN VARCHAR2,
                       V_CPNY_ID   IN VARCHAR2,
                       V_PERSON_ID IN VARCHAR2,
                       V_TYPE      IN VARCHAR2) RETURN VARCHAR2;
  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
END;
/

