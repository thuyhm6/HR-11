CREATE OR REPLACE PACKAGE "PKG_EVS_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_EVS_PROCESS
     PURPOSE:    考核manager
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-12-14    weizhengchen   1. Created this package body.
  /******************************************************************************/

  /************************
  初始化考核信息
  *************************/
  PROCEDURE PR_INIT_EVS_PARAM(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2);

  /************************
  试用期考核概要生成
  *************************/
  PROCEDURE PR_INIT_PROBATION_EVS;

  /************************
  初始化考核信息
  *************************/
  PROCEDURE PR_CREATE_EVS_TARGET(V_SEQ       IN VARCHAR2,
                                 V_PERSON_ID IN VARCHAR2,
                                 V_ADMIN_IP  IN VARCHAR2,
                                 V_CPNY_ID   IN VARCHAR2,
                                 V_RET       IN OUT VARCHAR2);

  /************************
  新增考核对象
  *************************/
  PROCEDURE PR_ADD_EVS_OBJECT(V_SEQ       IN VARCHAR2,
                              V_OBJECT_ID IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2);

  /************************
  开始考核
  *************************/
  PROCEDURE PR_EVS_START(V_SEQ       IN VARCHAR2,
                         V_PERSON_ID IN VARCHAR2,
                         V_ADMIN_IP  IN VARCHAR2,
                         V_CPNY_ID   IN VARCHAR2,
                         V_RET       IN OUT VARCHAR2);

  /************************
  结束考核
  *************************/
  PROCEDURE PR_EVS_END(V_SEQ       IN VARCHAR2,
                       V_PERSON_ID IN VARCHAR2,
                       V_ADMIN_IP  IN VARCHAR2,
                       V_CPNY_ID   IN VARCHAR2,
                       V_RET       IN OUT VARCHAR2);

  /************************
  确定等级反映
  *************************/
  PROCEDURE PR_CONFIRM_FINAL_GRADE(V_SEQ       IN VARCHAR2,
                                   V_PERSON_ID IN VARCHAR2,
                                   V_ADMIN_IP  IN VARCHAR2,
                                   V_CPNY_ID   IN VARCHAR2,
                                   V_RET       IN OUT VARCHAR2);

  /************************
  复制之前最后一次评价等级
  *************************/
  PROCEDURE PR_COPY_EVS_GRADE(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_EVS_STEP  IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2);

  /************************
  考勤数据生成
  *************************/
  PROCEDURE PR_CREATE_AR_DETAIL(V_SEQ       IN VARCHAR2,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);

  /************************
  考核者状态修改
  *************************/
  PROCEDURE PR_MODIFY_OBJECT_ACTIVITY(V_SEQ       IN VARCHAR2,
                                      V_PERSON_ID IN VARCHAR2,
                                      V_ADMIN_IP  IN VARCHAR2,
                                      V_FLAG      IN VARCHAR2,
                                      V_RET       IN OUT VARCHAR2);

  /************************
  试用期考核者状态修改
  *************************/
  PROCEDURE PR_MODIFY_PROBATION_ACTIVITY(V_SEQ       IN VARCHAR2,
                                         V_PERSON_ID IN VARCHAR2,
                                         V_ADMIN_IP  IN VARCHAR2,
                                         V_FLAG      IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2);

  PROCEDURE PR_AFFIRM_EXECUTE(V_SEQ          IN VARCHAR2,
                              V_AFFIRM_LEVEL IN VARCHAR2,
                              V_RET          IN OUT VARCHAR2);
  /************************
  评价者修改
  *************************/
  PROCEDURE PR_MODIFY_AFFIRM_INFO(V_RESUME_SEQ   IN VARCHAR2,
                                  V_SEQ          IN VARCHAR2,
                                  V_AFFIRM_ID    IN VARCHAR2,
                                  V_AFFIRM_LEVEL IN VARCHAR2,
                                  V_PERSON_ID    IN VARCHAR2,
                                  V_ADMIN_IP     IN VARCHAR2,
                                  V_RET          IN OUT VARCHAR2);

  /***********************************
  获取考核者id
  ************************************/
  FUNCTION GET_MANAGER_ID(V_CPNY_ID   IN VARCHAR2,
                          V_DEPTNO    IN VARCHAR2,
                          V_DEPT_TYPE IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  根绝personid 获取人员信息
  ************************************/
  FUNCTION GET_PERSONAL_INFO(V_PERSON_ID IN VARCHAR2, V_TYPE IN VARCHAR2)
    RETURN VARCHAR2;

  /***********************************
  判断是否在考核期间
  ************************************/
  FUNCTION GET_EVS_LIMIT(V_PERSON_ID  IN VARCHAR2,
                         V_RESUME_SEQ IN VARCHAR2,
                         V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  反馈时间限制
  ************************************/
  FUNCTION GET_EVS_FEEDBACK(V_RESUME_SEQ IN VARCHAR2,
                            V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  判断是否在考核期间
  ************************************/
  FUNCTION GET_PROBATION_EVS_LIMIT(V_PERSON_ID  IN VARCHAR2,
                                   V_RESUME_SEQ IN VARCHAR2,
                                   V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  获取考核信息
  ************************************/
  FUNCTION GET_EVS_AFFIRM_INFO(V_SEQ          IN VARCHAR2,
                               V_AFFIRM_LEVEL IN VARCHAR2,
                               V_PARAM        IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  获取确认者信息
  ************************************/
  FUNCTION GET_EVS_CONFIRM_INFO(V_SEQ          IN VARCHAR2,
                                V_AFFIRM_LEVEL IN VARCHAR2,
                                V_PARAM        IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  获取下一个状态
  ************************************/
  FUNCTION GET_EVS_NEXT_ACTIVITY(V_ACTIVITY IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  判断是否忽略此步骤
  ************************************/
  FUNCTION IS_CAN_SKIP_CURRENT_STEP(V_PERSON_ID    IN VARCHAR2,
                                    V_SEQ          IN VARCHAR2,
                                    V_AFFIRM_LEVEL IN VARCHAR2) RETURN NUMBER;

  /***********************************
  判断是否忽略此步骤
  ************************************/
  FUNCTION IS_HAS_NEXT(V_PERSON_ID    IN VARCHAR2,
                       V_SEQ          IN VARCHAR2,
                       V_AFFIRM_LEVEL IN VARCHAR2,
                       V_TYPE         IN VARCHAR2) RETURN NUMBER;

  /***********************************
  获取考核参数名称
  ************************************/
  FUNCTION GET_EVS_PARAM_NAME(V_SEQ        IN VARCHAR2,
                              V_PARAM_TYPE IN VARCHAR2,
                              V_PARAM_CODE IN VARCHAR2) RETURN VARCHAR2;

  /***********************************
  获取职级排序号
  ************************************/
  FUNCTION GET_CODE_ORDERNO(V_CODE_NO IN VARCHAR2) RETURN VARCHAR2;

  /************************
  更新活动对象信息
  *************************/
  PROCEDURE UPDATE_ACTIVITY_EMP_INFO(V_SEQ IN VARCHAR2,
                                     V_RET IN OUT VARCHAR2);
END;
/

