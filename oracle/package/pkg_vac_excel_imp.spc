CREATE OR REPLACE PACKAGE "PKG_VAC_EXCEL_IMP" IS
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
  PROCEDURE AR_CREATE_VAC_HAE(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_DL(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_SH(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_NJ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
  PROCEDURE AR_CREATE_VAC_SPC_HZ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2);
end;
/

