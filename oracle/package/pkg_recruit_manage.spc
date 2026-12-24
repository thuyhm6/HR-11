CREATE OR REPLACE PACKAGE "PKG_RECRUIT_MANAGE" IS
  /******************************************************************************
     NAME:       PKG_RECRUIT_MANAGE
     PURPOSE:    招聘处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-25    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  招聘处理
  *************************/
  procedure PR_RECRUIT_EXECUTE(V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);

  /************************
  拉回采用合格者
  *************************/
  procedure PR_CANCEL_RECRUIT(V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_EMPIDS    IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2);

  /************************
  发令确认
  *************************/
  procedure PR_CONFIRM_RECRUIT(V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);

  /************************
  统一入社发令确认
  *************************/
  procedure PR_CONFIRM_RECRUIT_BATCH(V_PERSON_ID IN VARCHAR2,
                                     V_ADMIN_IP  IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_SEQ       IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2);

  /************************
  统一发令确认
  *************************/
  procedure PR_CONFIRM_EXP_BATCH(V_PERSON_ID IN VARCHAR2,
                                 V_ADMIN_IP  IN VARCHAR2,
                                 V_CPNY_ID   IN VARCHAR2,
                                 V_SEQ       IN VARCHAR2,
                                 V_RET       IN OUT VARCHAR2);

  /************************
  发令处理
  *************************/
  procedure PR_EXPERIENCE_EXECUTE;

  /************************
  获取EMPID
  *************************/
  procedure HR_GET_EMP_NO(V_CPNY_ID      IN VARCHAR,
                          V_DATE_STARTED IN VARCHAR,
                          V_EMP_TYPE     IN VARCHAR,
                          V_POST_FAMILY  IN VARCHAR2,
                          V_WORK_AREA    IN VARCHAR2,
                          OUT_EMPID      OUT VARCHAR2);

  /************************
  获取 临时工EMPID
  *************************/
  procedure HR_GET_LS_EMP_NO(V_CPNY_ID IN VARCHAR, OUT_EMPID OUT VARCHAR2);

  /************************
  处理临时工EMPID
  *************************/
  procedure PR_SET_LS_EMPID;

  /************************
  小时工入离职确认
  *************************/
  procedure TEMP_EMP_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2);
  /************************
  正式工离职确认
  *************************/
  procedure EMP_LEFT_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2);
  /************************
  员工调店确认
  *************************/
  procedure CHANGE_SHOP_CONFIRM(V_SEQ       IN VARCHAR,
                                V_FLAG      IN VARCHAR,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);

  procedure HR_REWARD_JINSHENG;
  /************************
  发令处理 个人发令
  *************************/
  procedure PR_EXPERIENCE_EXECUTE_SINGLE;

  /************************
  获取员工号
  *************************/
  FUNCTION FN_GET_EMPID(V_CPNY_ID     IN VARCHAR2,
                        V_DEPTNO      IN VARCHAR2,
                        V_WORK_AREA   IN VARCHAR2,
                        V_TYPE        IN VARCHAR2,
                        V_POST_FAMILY IN VARCHAR2,
                        V_EMPID       IN VARCHAR2) RETURN VARCHAR2;

  /************************
  获取员工号前缀 上海
  *************************/
  FUNCTION FN_GET_EMPID_SH(V_EMP_TYPE IN VARCHAR2) RETURN VARCHAR2;

  /************************
  验证社号是否重复 上海
  *************************/
  PROCEDURE PR_VALID_EMP_DATA(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2);
  /************************
  判断身份证号是否重复
  *************************/
  FUNCTION FN_IS_EXISTS_IDCARD(V_ID_CARD IN VARCHAR2,
                               V_CPNY_ID IN VARCHAR2) RETURN VARCHAR2;

  /************************
  去掉名字中的字母
  *************************/
  FUNCTION FN_REPLACE_NAME(V_NAME IN VARCHAR2) RETURN VARCHAR2;

end;
/

