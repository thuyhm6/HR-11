CREATE OR REPLACE PACKAGE "PKG_AFFIRM_EMAIL" IS
  /******************************************************************************
     NAME:       PKG_AFFIRM_EMAIL
     PURPOSE:    审批相关处理
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-21    weizhengchen       1. Created this package body.
  /******************************************************************************/

  PROCEDURE PR_AFFIRM_EXECUTE(V_APPLY_NO       IN VARCHAR2,
                              V_APPLY_TYPE     IN VARCHAR2,
                              V_APPLY_FLAG     IN VARCHAR2,
                              V_AFFIRM_FLAG    IN VARCHAR2,
                              V_AFFIRM_CONTENT IN VARCHAR2,
                              V_ADMIN_ID       IN VARCHAR2,
                              V_ADMIN_IP       IN VARCHAR2,
                              V_AFFIRM_LEVEL   IN VARCHAR2,
                              V_RET            IN OUT VARCHAR2);

  PROCEDURE PR_AFFIRM_CANCEL(V_APPLY_NO   IN VARCHAR2,
                             V_APPLY_TYPE IN VARCHAR2,
                             V_APPLY_FLAG IN VARCHAR2,
                             V_ADMIN_ID   IN VARCHAR2,
                             V_ADMIN_IP   IN VARCHAR2,
                             V_RET        IN OUT VARCHAR2);

  /************************
  考勤申请确认
  *************************/
  procedure PR_LEAVE_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_HR_COMMENT IN VARCHAR2,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2);
                             
     /************************
  考勤申请确认
  *************************/
  procedure PR_DELETE_LEAVE_CONFIRM(V_SEQ       IN VARCHAR,
                             V_RET       IN OUT VARCHAR2);
  
   /************************
  年假信息申请确认
  *************************/
  procedure PR_VAC_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2);
                             
  /************************
  考勤申请确认
  *************************/
  procedure PR_ATTENDANCEEX_CONFIRM(V_SEQ       IN VARCHAR,
                                    V_FLAG      IN VARCHAR,
                                    V_HR_COMMENT IN VARCHAR2,
                                    V_PERSON_ID IN VARCHAR2,
                                    V_ADMIN_IP  IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2);
  /************************
  取消考勤申请确认
  *************************/
  procedure PR_DELETE_ATTENDANCEEX_CONFIRM(V_SEQ IN VARCHAR,
                                           V_RET IN OUT VARCHAR2);
  /************************
  加班申请确认
  *************************/
  procedure PR_OT_CONFIRM(V_SEQ       IN VARCHAR,
                          V_FLAG      IN VARCHAR,
                          V_PERSON_ID IN VARCHAR2,
                          V_ADMIN_IP  IN VARCHAR2,
                          V_RET       IN OUT VARCHAR2);
    /************************
  取消考勤申请确认
  *************************/
  procedure PR_DELETE_OT_CONFIRM(V_SEQ IN VARCHAR,
                                           V_RET IN OUT VARCHAR2);
  /*********************************
  获取审批人列表
  **********************************/
  FUNCTION GET_AFFIRMOR_LIST(IN_APPLYTYPENO    IN VARCHAR2,
                             IN_PERSONID       IN VARCHAR2,
                             IN_APPLYTYPECODE1 IN VARCHAR2,
                             IN_APPLYLENGTH1   IN VARCHAR2,
                             IN_LANGUAGE IN VARCHAR2) RETURN VARCHAR2;
  /*********************************
  获取审批人列表
  **********************************/
  FUNCTION GET_AFFIRMOR_LIST_NEW(IN_APPLYTYPENO    IN VARCHAR2,
                                 IN_PERSONID       IN VARCHAR2,
                                 IN_APPLYTYPECODE1 IN VARCHAR2,
                                 IN_APPLYLENGTH1   IN VARCHAR2)
    RETURN VARCHAR2;
    
   --Cải tiến GET_AFFIRMOR_LIST  
  FUNCTION GET_AFFIRMOR_LIST_IMPROVE(IN_APPLYTYPENO    IN VARCHAR2,
                                     IN_PERSONID       IN VARCHAR2,
                                     IN_APPLYTYPECODE1 IN VARCHAR2,
                                     IN_APPLYLENGTH1   IN VARCHAR2,
                                     IN_LANGUAGE IN VARCHAR2) RETURN SYS_REFCURSOR;
 --调休清算   
  procedure PR_CLEAN_AR_TX_LGEHN_AFFIRM (IN_DATE_STR VARCHAR2,IN_PERSON_ID VARCHAR2,IN_TX_USE VARCHAR2);
  procedure PR_CLEAN_AR_TX_LGEHN_DE_AFFIRM(IN_DATE_STR VARCHAR2,IN_PERSON_ID VARCHAR2,IN_TX_USE VARCHAR2);
END;
/

