CREATE OR REPLACE PACKAGE "PKG_TEMP_EMP_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_TEMP_EMP_PROCESS
     PURPOSE:    店铺 工厂 员工排班处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-9    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /******************************
     月考勤锁定状态
  *******************************/
  FUNCTION AR_MONTH_LOCK_STATUS(IN_PERSON_ID   VARCHAR2,
                                IN_AR_DATE_STR VARCHAR2,
                                IN_CPNY_ID     VARCHAR2) RETURN VARCHAR2;

  /******************************
     获取排班信息
  *******************************/
  FUNCTION AR_GET_SHIFT_VALUE(IN_PERSON_ID   VARCHAR2,
                              IN_AR_DATE_STR VARCHAR2,
                              IN_CPNY_ID     VARCHAR2,
                              IN_FLAG        VARCHAR2) RETURN VARCHAR2;

  PROCEDURE PR_VALID_SHIFT_DATA(V_PERSON_ID IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);

  PROCEDURE PR_IMPORT_SHIFT_DATA(V_PERSON_ID IN VARCHAR2,
                                 V_CPNY_ID   IN VARCHAR2,
                                 V_RET       IN OUT VARCHAR2);

  PROCEDURE AR_DETAIL_CAL_TEMP_EMP(IN_PERSON_ID   VARCHAR2,
                                   IN_AR_DATE_STR VARCHAR2,
                                   OUT_STR        OUT VARCHAR2);

  PROCEDURE PR_IMPORT_CHANGE_SHOP(V_PERSON_ID IN VARCHAR2,
                                  V_CPNY_ID   IN VARCHAR2,
                                  V_RET       IN OUT VARCHAR2);

  PROCEDURE AR_DETAIL_CAL_TEMP_SH(IN_PERSON_ID   VARCHAR2,
                                  IN_AR_DATE_STR VARCHAR2,
                                  OUT_STR        OUT VARCHAR2);

  PROCEDURE AR_DETAIL_CAL_TEMP_BJ(IN_PERSON_ID   VARCHAR2,
                                  IN_AR_DATE_STR VARCHAR2,
                                  OUT_STR        OUT VARCHAR2);
  FUNCTION GET_AR_SHOP_LEAVE_LENGTH(IN_PERSON_ID    VARCHAR2,
                                    IN_CPNY_ID      VARCHAR2,
                                    LEAVE_FROM_TIME DATE,
                                    LEAVE_TO_TIME   DATE,
                                    APPLY_TYPE_CODE NUMBER,
                                    IN_POST_FAMILY  VARCHAR2) RETURN NUMBER;
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT;
  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE_YYYYMMDD(V_DATE IN VARCHAR2) RETURN INT;
  FUNCTION FN_GET_SUMMATY(V_PERSON_ID    IN VARCHAR2,
                          V_AR_FROM_DATE IN VARCHAR2,
                          V_AR_TO_DATE   IN VARCHAR2,
                          V_ITEM_TYPE    IN VARCHAR2) RETURN INT;
  /******************************
     获取日考勤明细
  *******************************/
  FUNCTION AR_GET_DETAIL_VALUE(IN_PERSON_ID   VARCHAR2,
                               IN_AR_DATE_STR VARCHAR2,
                               IN_CPNY_ID     VARCHAR2) RETURN VARCHAR2;
  /******************************
     获取日考勤汇总
  *******************************/
  FUNCTION AR_GET_SUMMARY_VALUE(IN_PERSON_ID    VARCHAR2,
                                IN_AR_MONTH_STR VARCHAR2,
                                IN_CPNY_ID      VARCHAR2,
                                IN_POST_FAMILY  VARCHAR2,
                                IN_TYPE         VARCHAR2) RETURN VARCHAR2;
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

  FUNCTION GET_EMP_TYPE_FLAG(IN_CPNY_ID     VARCHAR2,
                             IN_PERSON_ID   VARCHAR2,
                             IN_POST_FAMILY VARCHAR2) RETURN INT;

  FUNCTION GET_WULIU_FLAG(IN_PERSON_ID VARCHAR2) RETURN INT;
  FUNCTION GET_DEPT_FLAG(IN_DEPT_NO VARCHAR2) RETURN INT;
  procedure AR_PA_SUMMARY_HTSV(IN_PERSON_ID VARCHAR2,
                                  IN_AR_MONTH  VARCHAR2,
                                  V_EMPIDS     IN VARCHAR2,
                                  V_RET        IN OUT VARCHAR2);
end;
/

