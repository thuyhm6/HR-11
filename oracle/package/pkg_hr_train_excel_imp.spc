create or replace package PKG_HR_TRAIN_EXCEL_IMP is


  
procedure HR_TRAIN_ACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
procedure  HR_IMPORT_ACCOUNT_DATA(
                  V_PERSON_ID IN VARCHAR2 ,
                  V_CPNY_ID IN VARCHAR2 ,
                  V_RET IN OUT VARCHAR2);
 --FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
end PKG_HR_TRAIN_EXCEL_IMP;
/

