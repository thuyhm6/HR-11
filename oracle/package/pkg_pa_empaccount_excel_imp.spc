create or replace package PKG_PA_EMPACCOUNT_EXCEL_IMP is

  -- Author  : MO
  -- Created : 2016/11/25 12:15:28
  -- Purpose : 
  
procedure PR_VALID_PA_EMPACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
procedure  PR_IMPORT_PA_EMPACCOUNT_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2);
 FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
end PKG_PA_EMPACCOUNT_EXCEL_IMP;
/

