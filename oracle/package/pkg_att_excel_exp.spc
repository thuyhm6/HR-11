create or replace package PKG_ATT_EXCEL_EXP is

  procedure PR_ATT_DATA(IN_AR_MONTH IN VARCHAR2,
                        IN_CPNY_ID   IN VARCHAR2,
                        IN_RET       IN OUT VARCHAR2);
    /******************************
     获取日考勤明细
  *******************************/                      
	FUNCTION AR_GET_DETAIL_VALUE(IN_PERSON_ID   VARCHAR2,
                               IN_AR_DATE_STR VARCHAR2,
                               IN_CPNY_ID     VARCHAR2,
                               IN_DEPTNO      VARCHAR2) RETURN VARCHAR2;
      /******************************
     获取日考勤汇总
  *******************************/
  FUNCTION AR_GET_SUMMARY_VALUE(IN_PERSON_ID    VARCHAR2,
                                IN_AR_MONTH_STR VARCHAR2,
                                IN_CPNY_ID      VARCHAR2,
                                IN_POST_FAMILY  VARCHAR2,
                                IN_TYPE         VARCHAR2,
                                IN_DEPT_NO      VARCHAR2) RETURN VARCHAR2;
    /******************************
     月考勤确认 人员初始化
  *******************************/
  PROCEDURE AR_SUMMARY_INIT(V_AR_MONTH IN VARCHAR2,
                            V_CPNY_ID  IN VARCHAR2,
                            V_RET      IN OUT VARCHAR2);
  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_APPLY(V_PERSON_ID IN VARCHAR2,
                             V_AR_MONTH  IN VARCHAR2,
                             V_CPNY_ID   IN VARCHAR2,
                             V_EMPIDS    IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2);
  /******************************
     月考勤确认
  *******************************/
  PROCEDURE AR_SUMMARY_CONFIRM(V_PERSON_ID IN VARCHAR2,
                               V_AR_MONTH  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_ACTIVITY  IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);
                               
  PROCEDURE PR_CALENDAR_VALID_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID  IN VARCHAR2,
                                    V_RET      IN OUT VARCHAR2);
                            
  PROCEDURE PR_IMPORT_CALENDAR_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID  IN VARCHAR2,
                                     V_RET      IN OUT VARCHAR2);
end PKG_ATT_EXCEL_EXP;
/

