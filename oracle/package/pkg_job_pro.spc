CREATE OR REPLACE PACKAGE "PKG_JOB_PRO" IS
  /******************************************************************************
     NAME:       PKG_JOB_PRO
     PURPOSE:    定时任务

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-10    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  部门最终管理
  *************************/
  procedure PR_GENERATION_DEPT_INFO;

  /************************
  锁定前日考勤加班
  *************************/
  procedure PR_LOCK_YESTERDAY;
  
  /************************
  锁定今日加班15:00
  *************************/
  procedure PR_LOCK_TODAY;
  
  /************************
  锁定今日考勤07:00
  *************************/
  procedure PR_LOCK_TODAY_ATT;

  /************************
  解锁前日考勤加班
  *************************/
  procedure PR_UNLOCK_YESTERDAY;
  
  /************************
  每天12点自动否决待审批信息
  *************************/
  procedure PR_APPROVAL_VETO;

  /************************
  记录JOB日志
  *************************/
  procedure PR_LOG_INFO(V_CPNY_ID VARCHAR2,
                        V_JOB_NAME VARCHAR2,
                        V_REMARK VARCHAR2,
                        V_LOG_INFO VARCHAR2);

  
  /************************
  人员日报生成
  *************************/
  procedure PR_HR_PERSONNEL_DAILY;
  
  /************************
  当前年假生成1:00 每月第一天
  *************************/
  PROCEDURE AR_CREATE_VACATIONEMP;
  
  /************************
  移年年假生成2:00 每年第一天
  *************************/
  PROCEDURE AR_CREATE_LAST_VACATIONEMP;
  
  /************************
  时候处理  5分钟一次
  *************************/
  PROCEDURE AR_CHANGE_SHIFT_JOB;
  
  /************************
  人员日信息生成
  *************************/
  procedure PR_HR_PERSONNAL_DAILY;
  
  /*******************************
    班组变更变更日生效  一天一次 0点
  *******************************/
  PROCEDURE PR_AR_SHIFTGROUP_CHANGE;
  
  PROCEDURE CLEAR_AR_MAC_RECORD;
  
  /************************************
    ERP 人员部门参考信息生成  一天一次 
  *************************************/
  PROCEDURE PR_ERP_EMP_INTERFACE;
  
END;
/

