CREATE OR REPLACE PACKAGE "PKG_RESUME_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_RESUME_PROCESS
     PURPOSE:    改编流程
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-9    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  改编流程执行
  *************************/
  procedure PR_PROCESS_EXECUTE(V_RESUME_NO IN VARCHAR2,
                               V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);

  /************************
  复制现组织
  *************************/
  procedure PR_PROCESS_COPY_ORG(V_RESUME_NO IN VARCHAR2,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);

  /************************
  生产发令基础材料
  *************************/
  procedure PR_PROCESS_SCFL(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2);

  /************************
   生成组织变更详细内
  *************************/
  procedure PR_PROCESS_SCZZ(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2);

  /************************
   确认组织
  *************************/
  procedure PR_PROCESS_QDZZ(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2);

  /********************************
   更新状态表，不存在创建
  ********************************/
  procedure PR_RESUME_OROGRESS(V_RESUME_NO IN VARCHAR2,
                               V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);

  /************************
  删除组织
  *************************/
  procedure PR_DELETE_ORG(V_RESUME_NO IN VARCHAR2,
                          V_PERSON_ID IN VARCHAR2,
                          V_ADMIN_IP  IN VARCHAR2,
                          V_CPNY_ID   IN VARCHAR2,
                          V_DEPTNO    IN VARCHAR2,
                          V_RET       IN OUT VARCHAR2);

  /************************
  合并组织
  *************************/
  procedure PR_MERGE_ORG(V_RESUME_NO   IN VARCHAR2,
                         V_PERSON_ID   IN VARCHAR2,
                         V_ADMIN_IP    IN VARCHAR2,
                         V_CPNY_ID     IN VARCHAR2,
                         V_UP_DEPTNOS  IN VARCHAR2,
                         V_DOWN_DEPTNO IN VARCHAR2,
                         V_RET         IN OUT VARCHAR2);
  /************************
  分割组织
  *************************/
  procedure PR_SPLIT_ORG(V_RESUME_NO IN VARCHAR2,
                         V_PERSON_ID IN VARCHAR2,
                         V_ADMIN_IP  IN VARCHAR2,
                         V_CPNY_ID   IN VARCHAR2,
                         V_DEPTNO    IN VARCHAR2,
                         V_EMPIDS    IN VARCHAR2,
                         V_TYPE      IN VARCHAR2,
                         V_RET       IN OUT VARCHAR2);

  /************************
   重新设置部门排序号
  *************************/
  procedure PR_MODIFY_ORG_ORDER(V_RESUME_NO IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);

  /************************
   重新设置部门排序号
  *************************/
  procedure PR_MODIFY_HRD_ORDER(V_CPNY_ID IN VARCHAR2,
                                V_RET     IN OUT VARCHAR2);
  /************************
  根据日期获取日期所在的概要NO
  *************************/
  FUNCTION GET_HISTORY_RESUME_NO(V_CPNY_ID IN VARCHAR2, V_DATE IN VARCHAR2)
    RETURN VARCHAR2;
  /************************
  获取部门下人数
  *************************/
  FUNCTION GET_EMP_CNT(V_CPNY_ID IN VARCHAR2, V_DEPTNO IN VARCHAR2)
    RETURN VARCHAR2;

  procedure PR_VALID_DEPT_DATA(V_PERSON_ID IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2);

  procedure PR_IMPORT_DEPT_DATA(V_PERSON_ID IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2);
end;
/

