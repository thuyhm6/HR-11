CREATE OR REPLACE PACKAGE "PKG_PA_WORK_FLOW" AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       PKG_PA_WORK_FLOW
     PURPOSE:    ??????

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-15    esprince       1. Created this package body.
  /******************************************************************************/

  /************************
  ??????
  *************************/
  procedure PA_WORKFLOW_EXECUTE(IN_PAY_SCHEDULE_NO IN NUMBER,
                                IN_ADMIN_ID        IN VARCHAR2,
                                IN_ADMIN_IP        IN VARCHAR2,
                                IN_CPNY_ID         IN VARCHAR2,
                                IN_EXEC_TYPE       IN VARCHAR2,
                                V_RETURN           IN OUT VARCHAR2);

  /********************************
      ?????????
  ********************************/
  procedure PA_UPD_WORKFLOW_STATUS(IN_PAY_SCHEDULE_NO IN NUMBER,
                                IN_ADMIN_ID        IN VARCHAR2,
                                IN_ADMIN_IP        IN VARCHAR2,
                                IN_CPNY_ID         IN VARCHAR2,
                                IN_EXEC_TYPE       IN VARCHAR2,
                                V_RETURN           IN OUT VARCHAR2);

  /************************
  ??????
  *************************/
  procedure PA_CREATE_PAY_OBJ(IN_PAY_SCHEDULE_NO IN NUMBER,
                              IN_ADMIN_ID        IN VARCHAR2,
                              IN_ADMIN_IP        IN VARCHAR2,
                              IN_CPNY_ID         IN VARCHAR2,
                              V_RETURN           IN OUT VARCHAR2);

  /************************
  ??????????
  *************************/
  procedure PA_CHECK_IS_LOCK(IN_PAY_SCHEDULE_NO IN NUMBER,
                              V_RETURN           OUT NUMBER);

end;
/

