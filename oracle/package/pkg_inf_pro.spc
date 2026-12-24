CREATE OR REPLACE PACKAGE "PKG_INF_PRO" IS
  /******************************************************************************
     NAME:       PKG_INF_PRO
     PURPOSE:    ????

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-10    weizhengchen       1. Created this package body.
  /******************************************************************************/
  /************************
  ??JOB??
  *************************/
  procedure PR_LOG_INFO(V_CPNY_ID VARCHAR2,
                        V_JOB_NAME VARCHAR2,
                        V_REMARK VARCHAR2,
                        V_LOG_INFO VARCHAR2);
  /************************
  ??GMES????
  *************************/
  procedure PR_SYNC_GMES_INFO;

  /************************
  ??SERP Code??????
  *************************/
  procedure PR_SYNC_CODEINFO_MDG_INFO;

  /************************
  ??SERP????????
  *************************/
  procedure PR_SYNC_DEPTINFO_MDG_INFO;

  /************************
  ??SERP??????????
  *************************/
  procedure PR_SYNC_MULTI_INFO_MDG_INFO;

  /************************
  ??SERP????????
  *************************/
  procedure PR_SYNC_EMPINFO_MDG_INFO;

  /************************
  SOFTCAMP??????
  *************************/
  --procedure PR_SYNC_SOFTCAMP_INFO;
  
  /************************
  SMS??????
  *************************/
  --procedure PR_SYNC_SMS_INFO;

END;
/

