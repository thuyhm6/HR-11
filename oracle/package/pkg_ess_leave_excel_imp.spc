CREATE OR REPLACE PACKAGE "PKG_ESS_LEAVE_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_ESS_LEAVE_EXCEL_IMP
     PURPOSE:    ????excel????
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-7-10    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_VALID_ESS_LEAVE_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
  /**procedure  PR_IMPORT_ESS_LEAVE_DATA(
  V_PERSON_ID IN VARCHAR2 ,
  V_CPNY_ID IN VARCHAR2 ,
  V_RET IN OUT VARCHAR2);**/
  procedure PR_IMPORT_ASS_LEAVE_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

  PROCEDURE PR_ADD_SHOP_SHIFT(V_APPLY_NO IN VARCHAR2,
                              V_ADMIN_ID IN VARCHAR2,
                              V_ADMIN_IP IN VARCHAR2,
                              V_RET      IN OUT VARCHAR2);

  PROCEDURE PR_DELETE_SHOP_SHIFT(V_APPLY_NO IN VARCHAR2,
                                 V_RET      IN OUT VARCHAR2);
  /**FUNCTION fn_checkAffirm(IN_PERSON_ID IN VARCHAR2,
  IN_APPLY_NO IN VARCHAR2,
  IN_APPLY_TYPE IN VARCHAR2,
  IN_APPLY_LENGTH IN VARCHAR2,
  IN_PERSON_ID2 IN VARCHAR2,
  IN_APPLY_NO2 IN VARCHAR2,
  IN_APPLY_TYPE2 IN VARCHAR2,
  IN_APPLY_LENGTH2 IN VARCHAR2) RETURN INT;**/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
  FUNCTION COMPOSE_DATE(V_DATE IN VARCHAR2, V_TIME IN VARCHAR2) RETURN DATE;
end;
/

