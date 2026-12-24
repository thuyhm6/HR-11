CREATE OR REPLACE PACKAGE BODY "PKG_RESUME_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_RESUME_PROCESS
     PURPOSE:    改编流程处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-9   weizhengchen       1. Created this package body.
  /******************************************************************************/
  /************************
  改编流程执行
  *************************/
  procedure PR_PROCESS_EXECUTE(V_RESUME_NO IN VARCHAR2,
                               V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) IS
  BEGIN
    IF V_TYPE = 'copyOrg' THEN
      PR_PROCESS_COPY_ORG(V_RESUME_NO,
                          V_PERSON_ID,
                          V_ADMIN_IP,
                          V_CPNY_ID,
                          V_RET);
    ELSIF V_TYPE = 'scfl' THEN
      PR_PROCESS_SCFL(V_RESUME_NO,
                      V_PERSON_ID,
                      V_ADMIN_IP,
                      V_CPNY_ID,
                      V_RET);
    ELSIF V_TYPE = 'sczz' THEN
      PR_PROCESS_SCZZ(V_RESUME_NO,
                      V_PERSON_ID,
                      V_ADMIN_IP,
                      V_CPNY_ID,
                      V_RET);
    ELSIF V_TYPE = 'qdzz' THEN
      PR_PROCESS_QDZZ(V_RESUME_NO,
                      V_PERSON_ID,
                      V_ADMIN_IP,
                      V_CPNY_ID,
                      V_RET);
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_EXECUTE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  复制现组织
  *************************/
  procedure PR_PROCESS_COPY_ORG(V_RESUME_NO IN VARCHAR2,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) IS
    V_LIMIT_DATE VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
    --获取上次概要生效日期
    SELECT NVL(MAX(ORG.CHANGE_DATE), '1949.01.01')
      INTO V_LIMIT_DATE
      FROM ORG_RESUME_INFO ORG
     WHERE ORG.NO IN (SELECT FROM_NO
                        FROM ORG_RESUME_INFO
                       WHERE NO = V_RESUME_NO
                         AND CPNY_ID = V_CPNY_ID
                         AND ACTIVITY <> 0)
       AND CPNY_ID = V_CPNY_ID
       AND ACTIVITY <> 0;
    --清楚已经生成的数据
    DELETE FROM ORG_EXPERIRNCE_INSIDE
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
  
    DELETE FROM ORG_EXPERIRNCE_INSIDE_DEPT
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
    --先删除
    DELETE FROM ORG_INFO
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
    --复制组织信息
    INSERT INTO ORG_INFO
      (RESUME_NO,
       DEPTID,
       CPNY_ID,
       DATE_CREATED,
       DATE_ENDED,
       DEPT_LEVEL,
       MANAGER_EMP_ID,
       DEPTNO,
       PARENT_DEPT_NO,
       WORK_AREA,
       DEPT_TYPE,
       ORG_NAME_ENG,
       ORG_NAME_LOCAL,
       ORG_NAME_KO,
       ORG_NAME_VI,
       ORG_LEVEL,
       COST_CENTER,
       USE_YN,
       IS_DEPT,
       IS_PART_TIME,
       PRODUCT_TYPE,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ORDERNO,
       ACTIVITY,
       CHANGE_TYPE,
       FEE_STANDARD,
       DEPT_DISTINGUISH_STANDARD,
       ORDER_NO)
      SELECT V_RESUME_NO,
             DEPTID,
             CPNY_ID,
             DATE_CREATED,
             DATE_ENDED,
             DEPT_LEVEL,
             MANAGER_EMP_ID,
             DEPTNO,
             PARENT_DEPT_NO,
             WORK_AREA,
             DEPT_TYPE,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             ORG_NAME_KO,
             ORG_NAME_VI,
             ORG_LEVEL,
             COST_CENTER,
             USE_YN,
             IS_DEPT,
             IS_PART_TIME,
             PRODUCT_TYPE,
             CREATE_DATE,
             CREATED_BY,
             CREATED_IP,
             UPDATE_DATE,
             UPDATED_BY,
             UPDATED_IP,
             ORDERNO,
             ACTIVITY,
             '14013937',
             FEE_STANDARD,
             DEPT_DISTINGUISH_STANDARD,
             ORDER_NO
        FROM HR_DEPARTMENT
       WHERE CPNY_ID = V_CPNY_ID;
    --先删除
    DELETE FROM ORG_EMPLOYEE
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
    --复制人员信息
    INSERT INTO ORG_EMPLOYEE
      (RESUME_NO,
       EMPID,
       CHINESE_PINYIN,
       ENGLISH_NAME,
       POSITION_NO,
       DUTY_NO,
       POST_NO,
       POST_GRADE_NO,
       STATUS_CODE,
       DATE_STARTED,
       DATE_LEFT,
       END_PROBATION_DATE,
       EMP_TYPE_CODE,
       CPNY_ID,
       PERSON_ID,
       DEPTNO,
       LOCAL_NAME,
       WORK_AREA,
       ID_CARD_NO,
       SHIFT_NO,
       EMP_OFFICE,
       CREATE_DATE,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_BY,
       ACTIVITY,
       MAIN_BUSINESS,
       EXPERIENCE,
       INCUMBENCY,
       PROMOTION_DAY,
       UPDATED_IP,
       CREATED_IP,
       KOREAN_NAME,
       STANDARD_POSITION,
       POST_FAMILY,
       OLD_DEPTNO)
      SELECT V_RESUME_NO,
             EMPID,
             CHINESE_PINYIN,
             ENGLISH_NAME,
             POSITION_NO,
             DUTY_NO,
             POST_NO,
             POST_GRADE_NO,
             STATUS_CODE,
             DATE_STARTED,
             DATE_LEFT,
             END_PROBATION_DATE,
             EMP_TYPE_CODE,
             CPNY_ID,
             PERSON_ID,
             DEPTNO,
             LOCAL_NAME,
             WORK_AREA,
             ID_CARD_NO,
             SHIFT_NO,
             EMP_OFFICE,
             CREATE_DATE,
             CREATED_BY,
             UPDATE_DATE,
             UPDATED_BY,
             ACTIVITY,
             MAIN_BUSINESS,
             EXPERIENCE,
             INCUMBENCY,
             PROMOTION_DAY,
             UPDATED_IP,
             CREATED_IP,
             KOREAN_NAME,
             STANDARD_POSITION,
             POST_FAMILY,
             DEPTNO
        FROM HR_EMPLOYEE
       WHERE CPNY_ID = V_CPNY_ID
         AND EMPID NOT IN
             (SELECT EMPID FROM HR_EMPLOYEE WHERE EMPID LIKE '1111111%')
         AND DEPTNO IN (SELECT DEPTNO
                          FROM ORG_INFO
                         WHERE CPNY_ID = V_CPNY_ID
                           AND RESUME_NO = V_RESUME_NO)
         AND (DATE_LEFT IS NULL OR
             TO_CHAR(DATE_LEFT, 'YYYY.MM.DD') > V_LIMIT_DATE);
    --更新状态
    PR_RESUME_OROGRESS(V_RESUME_NO,
                       V_PERSON_ID,
                       V_ADMIN_IP,
                       V_CPNY_ID,
                       'copyOrg',
                       V_RET);
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_COPY_ORG -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  生产发令基础材料
  *************************/
  procedure PR_PROCESS_SCFL(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2) IS
  BEGIN
  
    --先删除多余的发令
    DELETE FROM ORG_EXPERIRNCE_INSIDE
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
  
    --部门改编发令
    INSERT INTO ORG_EXPERIRNCE_INSIDE
      (SEQ,
       RESUME_NO,
       CPNY_ID,
       PERSON_ID,
       EMPID,
       LOCAL_NAME,
       DEPTNO,
       DEPTNAME,
       EXPERIENCE_TYPE,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       EMP_OFFICE,
       START_DATE,
       WORK_AREA,
       OLD_DEPTNO,
       OLD_DEPTNAME,
       OLD_WORD_AREA,
       DUTY_NO,
       OLD_DUTY_NO)
      SELECT ORG_EXPERIRNCE_INSIDE_SEQ.NEXTVAL,
             V_RESUME_NO,
             V_CPNY_ID,
             PERSON_ID,
             EMPID,
             LOCAL_NAME,
             DEPTNO,
             GET_RESUME_DEPT_NAME(V_RESUME_NO, DEPTNO, 'zh'),
             '400428',
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             POST_GRADE_NO,
             GET_GLOBAL_NAME(POST_GRADE_NO, 'zh'),
             A.STATUS_CODE,
             (SELECT RESUME.CHANGE_DATE
                FROM ORG_RESUME_INFO RESUME
               WHERE RESUME.NO = A.RESUME_NO
                 AND RESUME.CPNY_ID = A.CPNY_ID
                 AND RESUME.ACTIVITY <> 0),
             (SELECT WORK_AREA
                FROM ORG_INFO ORG
               WHERE ORG.RESUME_NO = A.RESUME_NO
                 AND ORG.CPNY_ID = A.CPNY_ID
                 AND ORG.DEPTNO = A.DEPTNO
                 AND ORG.ACTIVITY <> 0),
             A.OLD_DEPTNO,
             GET_RESUME_DEPT_NAME_PRE(A.RESUME_NO, A.OLD_DEPTNO, 'zh'),
             A.WORK_AREA,
             A.DUTY_NO,
             A.DUTY_NO
        FROM ORG_EMPLOYEE A
       WHERE A.RESUME_NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID
         AND A.DEPTNO <> A.OLD_DEPTNO;
    --任职解除
    INSERT INTO ORG_EXPERIRNCE_INSIDE
      (SEQ,
       RESUME_NO,
       CPNY_ID,
       PERSON_ID,
       EMPID,
       LOCAL_NAME,
       DEPTNO,
       DEPTNAME,
       EXPERIENCE_TYPE,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       EMP_OFFICE,
       START_DATE,
       WORK_AREA,
       OLD_DEPTNO,
       OLD_DEPTNAME,
       OLD_WORD_AREA,
       DUTY_NO,
       OLD_DUTY_NO)
      SELECT ORG_EXPERIRNCE_INSIDE_SEQ.NEXTVAL,
             V_RESUME_NO,
             V_CPNY_ID,
             B.PERSON_ID,
             B.EMPID,
             B.LOCAL_NAME,
             B.DEPTNO,
             GET_RESUME_DEPT_NAME(V_RESUME_NO, B.DEPTNO, 'zh'),
             DECODE(A.IS_PART_TIME, 1, '14015880', '123348'),
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             B.POST_GRADE_NO,
             get_global_name(B.POST_GRADE_NO, 'zh'),
             B.Status_Code,
             (SELECT RESUME.CHANGE_DATE
                FROM ORG_RESUME_INFO RESUME
               WHERE RESUME.NO = V_RESUME_NO
                 AND RESUME.CPNY_ID = V_CPNY_ID
                 AND RESUME.ACTIVITY <> 0),
             (SELECT WORK_AREA
                FROM ORG_INFO ORG
               WHERE ORG.RESUME_NO = A.RESUME_NO
                 AND ORG.CPNY_ID = A.CPNY_ID
                 AND ORG.DEPTNO = A.DEPTNO
                 AND ORG.ACTIVITY <> 0),
             B.OLD_DEPTNO,
             GET_RESUME_DEPT_NAME_PRE(B.RESUME_NO, B.OLD_DEPTNO, 'zh'),
             B.WORK_AREA,
             B.DUTY_NO,
             B.DUTY_NO
        FROM HR_DEPARTMENT A, ORG_EMPLOYEE B
       WHERE A.MANAGER_EMP_ID = B.PERSON_ID
         AND B.RESUME_NO = V_RESUME_NO
         AND B.CPNY_ID = V_CPNY_ID
         AND (A.MANAGER_EMP_ID, A.DEPTNO) NOT IN
             (SELECT NVL(C.MANAGER_EMP_ID, ' '), C.DEPTNO
                FROM ORG_INFO C
               WHERE A.CPNY_ID = C.CPNY_ID
                 AND A.DEPTNO = C.DEPTNO
                 AND C.RESUME_NO = V_RESUME_NO
                 AND C.CPNY_ID = V_CPNY_ID);
    --任职
    INSERT INTO ORG_EXPERIRNCE_INSIDE
      (SEQ,
       RESUME_NO,
       CPNY_ID,
       PERSON_ID,
       EMPID,
       LOCAL_NAME,
       DEPTNO,
       DEPTNAME,
       EXPERIENCE_TYPE,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       EMP_OFFICE,
       START_DATE,
       WORK_AREA,
       OLD_DEPTNO,
       OLD_DEPTNAME,
       OLD_WORD_AREA,
       DUTY_NO,
       OLD_DUTY_NO)
      SELECT ORG_EXPERIRNCE_INSIDE_SEQ.NEXTVAL,
             V_RESUME_NO,
             V_CPNY_ID,
             B.PERSON_ID,
             B.EMPID,
             B.LOCAL_NAME,
             B.DEPTNO,
             GET_RESUME_DEPT_NAME(V_RESUME_NO, B.DEPTNO, 'zh'),
             DECODE(A.IS_PART_TIME, 1, '14015879', '123347'),
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             B.POST_GRADE_NO,
             get_global_name(B.POST_GRADE_NO, 'zh'),
             B.STATUS_CODE,
             (SELECT RESUME.CHANGE_DATE
                FROM ORG_RESUME_INFO RESUME
               WHERE RESUME.NO = V_RESUME_NO
                 AND RESUME.CPNY_ID = V_CPNY_ID
                 AND RESUME.ACTIVITY <> 0),
             (SELECT WORK_AREA
                FROM ORG_INFO ORG
               WHERE ORG.RESUME_NO = A.RESUME_NO
                 AND ORG.CPNY_ID = A.CPNY_ID
                 AND ORG.DEPTNO = A.DEPTNO
                 AND ORG.ACTIVITY <> 0),
             B.OLD_DEPTNO,
             GET_RESUME_DEPT_NAME_PRE(B.RESUME_NO, B.OLD_DEPTNO, 'zh'),
             B.WORK_AREA,
             B.DUTY_NO,
             B.DUTY_NO
        FROM ORG_INFO A, ORG_EMPLOYEE B
       WHERE A.MANAGER_EMP_ID = B.PERSON_ID
         AND A.RESUME_NO = B.RESUME_NO
         AND A.CPNY_ID = B.CPNY_ID
         AND A.RESUME_NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID
         AND (A.MANAGER_EMP_ID, A.DEPTNO) NOT IN
             (SELECT NVL(C.MANAGER_EMP_ID, ' '), C.DEPTNO
                FROM HR_DEPARTMENT C
               WHERE A.CPNY_ID = C.CPNY_ID
                 AND A.DEPTNO = C.DEPTNO);
    --部门变更处理
    /*INSERT INTO ORG_EXPERIRNCE_INSIDE
      (SEQ,
       RESUME_NO,
       CPNY_ID,
       PERSON_ID,
       EMPID,
       LOCAL_NAME,
       DEPTNO,
       DEPTNAME,
       EXPERIENCE_TYPE,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       EMP_OFFICE,
       START_DATE,
       WORK_AREA,
       OLD_DEPTNO,
       OLD_DEPTNAME,
       OLD_WORD_AREA,
       DUTY_NO,
       OLD_DUTY_NO)
    SELECT ORG_EXPERIRNCE_INSIDE_SEQ.NEXTVAL,
           V_RESUME_NO,
           V_CPNY_ID,
           PERSON_ID,
           EMPID,
           LOCAL_NAME,
           DEPTNO,
           GET_RESUME_DEPT_NAME(V_RESUME_NO, DEPTNO, 'zh'),
           '218038',                                                                                                                                                                                                                                                                                                                                                                                                                                                                     
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP,
           POST_GRADE_NO,
           get_global_name(POST_GRADE_NO, 'zh'),
           STATUS_CODE,
           (SELECT RESUME.CHANGE_DATE
              FROM ORG_RESUME_INFO RESUME
             WHERE RESUME.NO = A.RESUME_NO
               AND RESUME.CPNY_ID = A.CPNY_ID
               AND RESUME.ACTIVITY <> 0),
           (SELECT WORK_AREA
              FROM ORG_INFO ORG
             WHERE ORG.RESUME_NO = A.RESUME_NO
               AND ORG.CPNY_ID = A.CPNY_ID
               AND ORG.DEPTNO = A.DEPTNO
               AND ORG.ACTIVITY <> 0),
           A.OLD_DEPTNO,
           GET_RESUME_DEPT_NAME_PRE(A.RESUME_NO,A.OLD_DEPTNO,'zh'),
           A.WORK_AREA,
           A.DUTY_NO,
           A.DUTY_NO
      FROM ORG_EMPLOYEE A
     WHERE A.RESUME_NO = V_RESUME_NO
       AND A.CPNY_ID = V_CPNY_ID
       AND A.DEPTNO IN (SELECT DEPTNO
                          FROM ORG_INFO INFO
                         WHERE RESUME_NO = V_RESUME_NO
                           AND CPNY_ID = V_CPNY_ID
                           AND INFO.CHANGE_TYPE = '14013940');*/
  
    --更新状态
    PR_RESUME_OROGRESS(V_RESUME_NO,
                       V_PERSON_ID,
                       V_ADMIN_IP,
                       V_CPNY_ID,
                       'scfl',
                       V_RET);
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_SCFL -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
   生成组织变更详细内
  *************************/
  procedure PR_PROCESS_SCZZ(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2) IS
  BEGIN
    --更新组织排序号
    PR_MODIFY_ORG_ORDER(V_RESUME_NO, V_CPNY_ID, V_RET);
    --删除部门变更履历
    DELETE FROM ORG_EXPERIRNCE_INSIDE_DEPT
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
    --部门变更履历
    INSERT INTO ORG_EXPERIRNCE_INSIDE_DEPT
      (SEQ,
       RESUME_NO,
       CPNY_ID,
       START_DATE,
       DEPTNO,
       DEPTNAME,
       CURRENT_DEPTNO,
       CURRENT_DEPTNAME,
       EXPERIENCE_TYPE,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ORDER_NO,
       ORDER_NO_TYPE)
      SELECT ORG_EXPERIRNCE_INSIDE_DEPT_SEQ.NEXTVAL,
             V_RESUME_NO,
             V_CPNY_ID,
             (SELECT RESUME.CHANGE_DATE
                FROM ORG_RESUME_INFO RESUME
               WHERE RESUME.NO = V_RESUME_NO
                 AND RESUME.CPNY_ID = V_CPNY_ID
                 AND RESUME.ACTIVITY <> 0),
             A.DEPTNO,
             A.ORG_NAME_LOCAL,
             DECODE(B.CHANGE_TYPE, '14013939', '', B.DEPTNO),
             DECODE(B.CHANGE_TYPE, '14013939', '', B.ORG_NAME_LOCAL),
             NVL(B.CHANGE_TYPE, '14013937'),
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             A.ORDER_NO,
             DECODE(NVL(B.CHANGE_TYPE, '14013937'), '14013937', '2', '1')
        FROM HR_DEPARTMENT A, ORG_INFO B
       WHERE A.DEPTNO(+) = B.DEPTNO
         AND A.CPNY_ID(+) = B.CPNY_ID
         AND B.RESUME_NO = V_RESUME_NO
         AND B.CPNY_ID = V_CPNY_ID;
    --更新状态
    PR_RESUME_OROGRESS(V_RESUME_NO,
                       V_PERSON_ID,
                       V_ADMIN_IP,
                       V_CPNY_ID,
                       'sczz',
                       V_RET);
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_SCZZ -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
   确认组织
  *************************/
  procedure PR_PROCESS_QDZZ(V_RESUME_NO IN VARCHAR2,
                            V_PERSON_ID IN VARCHAR2,
                            V_ADMIN_IP  IN VARCHAR2,
                            V_CPNY_ID   IN VARCHAR2,
                            V_RET       IN OUT VARCHAR2) IS
    VAR_EXP_SEQ VARCHAR2(10);
  BEGIN
    --删除旧部门信息
    DELETE FROM HR_DEPARTMENT WHERE CPNY_ID = V_CPNY_ID;
    --插入新的部门信息
    INSERT INTO HR_DEPARTMENT
      (DEPTID,
       CPNY_ID,
       DATE_CREATED,
       DATE_ENDED,
       DEPT_LEVEL,
       MANAGER_EMP_ID,
       DEPTNO,
       PARENT_DEPT_NO,
       WORK_AREA,
       DEPT_TYPE,
       ORG_NAME_ENG,
       ORG_NAME_LOCAL,
       ORG_NAME_KO,
       ORG_NAME_VI,
       ORG_LEVEL,
       COST_CENTER,
       USE_YN,
       CREATE_DATE,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_BY,
       ORDERNO,
       ACTIVITY,
       IS_DEPT,
       IS_PART_TIME,
       PRODUCT_TYPE,
       CREATED_IP,
       UPDATED_IP,
       RESUME_NO,
       FEE_STANDARD,
       DEPT_DISTINGUISH_STANDARD)
      SELECT DEPTID,
             CPNY_ID,
             DATE_CREATED,
             DATE_ENDED,
             DEPT_LEVEL,
             MANAGER_EMP_ID,
             DEPTNO,
             PARENT_DEPT_NO,
             WORK_AREA,
             DEPT_TYPE,
             NVL(ORG_NAME_ENG, ORG_NAME_LOCAL),
             ORG_NAME_LOCAL,
             NVL(ORG_NAME_KO, ORG_NAME_LOCAL),
             NVL(ORG_NAME_VI, ORG_NAME_LOCAL),
             ORG_LEVEL,
             COST_CENTER,
             USE_YN,
             CREATE_DATE,
             CREATED_BY,
             UPDATE_DATE,
             UPDATED_BY,
             ORDERNO,
             ACTIVITY,
             IS_DEPT,
             IS_PART_TIME,
             PRODUCT_TYPE,
             CREATED_IP,
             UPDATED_IP,
             RESUME_NO,
             FEE_STANDARD,
             DEPT_DISTINGUISH_STANDARD
        FROM ORG_INFO
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 1;
  
    --更新部门排序号
    UPDATE HR_DEPARTMENT HRD
       SET HRD.ORDER_NO =
           (SELECT ORDER_FLAG
              FROM (SELECT DEPTNO, ORG_NAME_LOCAL, CPNY_ID, ROWNUM ORDER_FLAG
                      FROM HR_DEPARTMENT
                     WHERE CPNY_ID = V_CPNY_ID
                     START WITH parent_dept_no = '0'
                    CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO
                     ORDER SIBLINGS BY ORDERNO) HRO
             WHERE HRO.DEPTNO = HRD.DEPTNO
               AND HRO.CPNY_ID = HRD.CPNY_ID)
     WHERE CPNY_ID = V_CPNY_ID;
  
    IF V_CPNY_ID IN ('HTSV', 'HAE') THEN
      --先删除
      DELETE FROM INF_ZKNET_DEPT;
    
      --中控同步部门信息
      INSERT INTO INF_ZKNET_DEPT
        (CPNY_ID,
         DEPT_NO,
         DEPT_NAME,
         PARENT_DEPT_NO,
         CREATE_DATE,
         TRANSFER_DATE,
         TRANSFER_FLAG,
         ORDER_NO)
        SELECT ORG.CPNY_ID,
               ORG.DEPTNO,
               ORG.ORG_NAME_LOCAL,
               DECODE(ORG.PARENT_DEPT_NO, '0', '1', ORG.PARENT_DEPT_NO),
               SYSDATE,
               SYSDATE,
               '0',
               ORDER_NO
          FROM HR_DEPARTMENT ORG
         WHERE CPNY_ID IN ('HTSV', 'HAE')
         ORDER BY CPNY_ID, ORDER_NO;
    END IF;
    
    --更新现组织与否为N
    UPDATE ORG_RESUME_INFO
       SET IS_CURRENT_ORG = 'N'
     WHERE CPNY_ID = V_CPNY_ID
       AND ACTIVITY <> 0;
    --更新概要改编状态为Confirmed
    UPDATE ORG_RESUME_INFO
       SET ACTIVITY       = '14013947',
           IS_CURRENT_ORG = 'Y',
           UPDATE_DATE    = SYSDATE,
           UPDATED_BY     = V_PERSON_ID,
           UPDATED_IP     = V_ADMIN_IP
     WHERE CPNY_ID = V_CPNY_ID
       AND NO = V_RESUME_NO
       AND ACTIVITY <> 0;
  
    SELECT HR_RECRUIT_REGISTER_INFO_SEQ.NEXTVAL INTO VAR_EXP_SEQ FROM DUAL;
    --增加发令概要
    INSERT INTO HR_RECRUIT_REGISTER_INFO
      (SEQ,
       REGISTER_TYPE,
       REGISTER_DATE,
       REGISTER_INFO,
       REGISTER_CODE,
       CPNY_ID,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ACTIVITY,
       REMARK)
      SELECT VAR_EXP_SEQ,
             '14014413',
             TO_CHAR(TO_DATE(SUBSTR(A.NO, 1, 8), 'YYYYMMDD'), 'dd.MM.yyyy'),
             TO_CHAR(TO_DATE(SUBSTR(A.NO, 1, 8), 'YYYYMMDD'), 'dd.MM.yyyy'),
             'HO' || A.NO,
             V_CPNY_ID,
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             0,
             A.REMARK
        FROM ORG_RESUME_INFO A
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.NO = V_RESUME_NO
         AND A.ACTIVITY <> 0;
    --发令信息
    INSERT INTO HR_EXPERIENCE_INSIDE_BATCH
      (SEQ,
       REGISTER_SEQ,
       CPNY_ID,
       EMPID,
       LOCAL_NAME,
       START_DATE,
       TRANS_CODE,
       DEPTNO,
       DEPTNAME,
       WORK_AREA,
       COST_CENTER,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ACTIVITY,
       NEW_POST_GRADE_NO,
       ENGLISH_NAME,
       RECRUIT_TYPE,
       DATE_STARTED,
       AFFIRM_WORK_AGE,
       EMP_TYPE_CODE,
       EMPLOYEE_OWNED,
       STATUS_CODE,
       END_PROBATION_DATE,
       DUTY_NO,
       POST_FAMILY,
       WAGE_TYPE,
       WORK_HOUR_TYPE,
       FILENUMBER,
       POSITION)
      SELECT HR_EXPERIENCE_INSIDE_BATCH_SEQ.NEXTVAL,
             (SELECT SEQ
                FROM HR_RECRUIT_REGISTER_INFO
               WHERE REGISTER_CODE = 'HO' || V_RESUME_NO
                 AND CPNY_ID = V_CPNY_ID),
             A.CPNY_ID,
             A.EMPID,
             A.LOCAL_NAME,
             REPLACE(trim(A.START_DATE), '.', ''),
             A.EXPERIENCE_TYPE,
             A.DEPTNO,
             A.DEPTNAME,
             A.WORK_AREA,
             A.DEPTNO, --暂时使用部门编码当Costcenter
             A.UPDATE_DATE,
             A.UPDATED_BY,
             A.UPDATED_IP,
             A.UPDATE_DATE,
             A.UPDATED_BY,
             A.UPDATED_IP,
             0,
             HR.POST_GRADE_NO,
             HR.ENGLISH_NAME,
             HR.RECRUIT_TYPE,
             HR.DATE_STARTED,
             HR.AFFIRM_WORK_AGE,
             HR.EMP_TYPE_CODE,
             HR.EMPLOYEE_OWNED,
             HR.STATUS_CODE,
             TO_CHAR(HR.END_PROBATION_DATE, 'dd.MM.yyyy'),
             HR.DUTY_NO,
             HR.POST_FAMILY,
             HR.WAGE_TYPE,
             HR.WORK_HOUR_TYPE,
             HR.FILENUMBER,
             HR.POSITION
        FROM ORG_EXPERIRNCE_INSIDE A, HR_EMPLOYEE HR
       WHERE A.PERSON_ID = HR.PERSON_ID
         AND A.RESUME_NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY <> 0;
    --更新发令确认状态
    UPDATE ORG_EXPERIRNCE_INSIDE
       SET IS_CONFIRM = 1
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID;
    --更新状态
    PR_RESUME_OROGRESS(V_RESUME_NO,
                       V_PERSON_ID,
                       V_ADMIN_IP,
                       V_CPNY_ID,
                       'qdzz',
                       V_RET);
    --发令生效处理
    PKG_RECRUIT_MANAGE.PR_CONFIRM_EXP_BATCH(V_PERSON_ID,
                                            V_ADMIN_IP,
                                            V_CPNY_ID,
                                            VAR_EXP_SEQ,
                                            V_RET);
    V_RET := 'OK';
    
    --更新试用期结束
  UPDATE HR_EXPERIENCE_INSIDE HR
  SET (HR.DEPTNO, HR.MAIN_BUSINESS, HR.COST_CENTER) =(
   SELECT HRE.DEPTNO, HRE.MAIN_BUSINESS, HRE.COST_CENTER FROM HR_EXPERIENCE_INSIDE HRE 
   where hre.trans_code = '400428'
   and hr.person_id = hre.person_id
   and hre.start_date = (select START_DATE from  ORG_EXPERIRNCE_INSIDE
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID
       and IS_CONFIRM = 1
       and person_id = hre.person_id)
   )
       WHERE HR.Trans_Code = '400422'
      AND  to_date(hr.start_date, 'dd/mm/yyyy') >= (select to_date(org.start_date, 'dd/mm/yyyy') from  ORG_EXPERIRNCE_INSIDE org
     WHERE org.RESUME_NO = V_RESUME_NO
       AND org.CPNY_ID = V_CPNY_ID
       and org.IS_CONFIRM = 1
       and org.person_id = hr.person_id);
       
    --修改部门领导人权限
    SY_INIT_MANAGER_ROLEGROUP_P(V_CPNY_ID, V_PERSON_ID);
    --重新生成审批线
    AR_CREATE_SHANGJI_SPC(V_CPNY_ID);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_QDZZ -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /********************************
      更新状态表，不存在创建
  ********************************/
  procedure PR_RESUME_OROGRESS(V_RESUME_NO IN VARCHAR2,
                               V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) IS
    V_IS_EXIST NUMBER;
  BEGIN
    --判断是否存在，不存在先创建
    SELECT COUNT(1)
      INTO V_IS_EXIST
      FROM ORG_RESUME_PROCESS A
     WHERE A.NO = V_RESUME_NO
       AND A.CPNY_ID = V_CPNY_ID;
    --不存在创建
    IF V_IS_EXIST = 0 THEN
      INSERT INTO ORG_RESUME_PROCESS
        (NO,
         COPY_FLAG,
         SCFL_FLAG,
         SCZZ_FLAG,
         QDZZ_FLAG,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         CPNY_ID)
      VALUES
        (V_RESUME_NO,
         0,
         0,
         0,
         0,
         SYSDATE,
         V_PERSON_ID,
         V_ADMIN_IP,
         V_CPNY_ID);
    END IF;
    IF V_TYPE = 'copyOrg' THEN
      UPDATE ORG_RESUME_PROCESS A
         SET A.COPY_FLAG = 1,
             A.SCFL_FLAG = 0,
             A.SCZZ_FLAG = 0,
             A.QDZZ_FLAG = 0
       WHERE A.NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID;
    ELSIF V_TYPE = 'scfl' THEN
      UPDATE ORG_RESUME_PROCESS A
         SET A.SCFL_FLAG = 1
       WHERE A.NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID;
    ELSIF V_TYPE = 'sczz' THEN
      UPDATE ORG_RESUME_PROCESS A
         SET A.SCZZ_FLAG = 1
       WHERE A.NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID;
    ELSIF V_TYPE = 'qdzz' THEN
      UPDATE ORG_RESUME_PROCESS A
         SET A.QDZZ_FLAG = 1
       WHERE A.NO = V_RESUME_NO
         AND A.CPNY_ID = V_CPNY_ID;
    END IF;
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL.PR_RESUME_OROGRESS -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  删除组织
  *************************/
  procedure PR_DELETE_ORG(V_RESUME_NO IN VARCHAR2,
                          V_PERSON_ID IN VARCHAR2,
                          V_ADMIN_IP  IN VARCHAR2,
                          V_CPNY_ID   IN VARCHAR2,
                          V_DEPTNO    IN VARCHAR2,
                          V_RET       IN OUT VARCHAR2) IS
    V_EMP_CNT NUMBER := 0;
  BEGIN
    V_RET := 'OK';
    --判断此部门是否还有正在使用的子部门
    SELECT COUNT(1)
      INTO V_EMP_CNT
      FROM ORG_INFO
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID
       AND PARENT_DEPT_NO = V_DEPTNO
       AND ACTIVITY = 1;
    IF V_EMP_CNT > 0 THEN
      V_RET := '此部门下存在活跃的子部门不能删除';
    ELSE
      --判断此部门下是否还存在员工
      SELECT COUNT(1)
        INTO V_EMP_CNT
        FROM ORG_EMPLOYEE
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND DEPTNO = V_DEPTNO
         AND EMP_OFFICE <> '15120';
      IF V_EMP_CNT > 0 THEN
        V_RET := '此部门存在在职员工不能删除';
      ELSE
        --更新部门状态为不使用
        UPDATE ORG_INFO
           SET UPDATE_DATE = SYSDATE,
               UPDATED_BY  = V_PERSON_ID,
               DATE_ENDED  = SYSDATE,
               ACTIVITY    = 0,
               USE_YN      = 'N',
               UPDATED_IP  = V_ADMIN_IP,
               CHANGE_TYPE = '14013939'
         WHERE RESUME_NO = V_RESUME_NO
           AND DEPTNO = V_DEPTNO
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1;
      END IF;
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_QRZZ -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  合并组织
  *************************/
  procedure PR_MERGE_ORG(V_RESUME_NO   IN VARCHAR2,
                         V_PERSON_ID   IN VARCHAR2,
                         V_ADMIN_IP    IN VARCHAR2,
                         V_CPNY_ID     IN VARCHAR2,
                         V_UP_DEPTNOS  IN VARCHAR2,
                         V_DOWN_DEPTNO IN VARCHAR2,
                         V_RET         IN OUT VARCHAR2) IS
    V_IDX       NUMBER := 0;
    V_STRS_LAST VARCHAR2(100) := V_UP_DEPTNOS;
    V_STR       VARCHAR2(100);
  BEGIN
    V_RET := 'OK';
    --判断此部门是否还有正在使用的子部门
    LOOP
      V_IDX := INSTR(V_STRS_LAST, ',');
      EXIT WHEN V_IDX = 0;
      V_STR       := SUBSTR(V_STRS_LAST, 1, V_IDX - 1);
      V_STRS_LAST := SUBSTR(V_STRS_LAST, V_IDX + 1);
      --部门下的人员移动到合并后部门中
      UPDATE ORG_EMPLOYEE
         SET DEPTNO = V_DOWN_DEPTNO
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND DEPTNO <> V_DOWN_DEPTNO
         AND DEPTNO IN (SELECT DEPTNO
                          FROM ORG_INFO
                         WHERE RESUME_NO = V_RESUME_NO
                           AND CPNY_ID = V_CPNY_ID
                         START WITH DEPTNO = V_STR
                                AND RESUME_NO = V_RESUME_NO
                                AND CPNY_ID = V_CPNY_ID
                        CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
      --更新部门状态为不使用
      UPDATE ORG_INFO
         SET UPDATE_DATE = SYSDATE,
             UPDATED_BY  = V_PERSON_ID,
             DATE_ENDED  = SYSDATE,
             ACTIVITY    = 0,
             USE_YN      = 'N',
             UPDATED_IP  = V_ADMIN_IP,
             CHANGE_TYPE = '14013936'
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND DEPTNO <> V_DOWN_DEPTNO
         AND DEPTNO IN (SELECT DEPTNO
                          FROM ORG_INFO
                         WHERE RESUME_NO = V_RESUME_NO
                           AND CPNY_ID = V_CPNY_ID
                         START WITH DEPTNO = V_STR
                                AND RESUME_NO = V_RESUME_NO
                                AND CPNY_ID = V_CPNY_ID
                        CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
    END LOOP;
  
    --最后一个单独处理
    --部门下的人员移动到合并后部门中
    UPDATE ORG_EMPLOYEE
       SET DEPTNO = V_DOWN_DEPTNO
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID
       AND DEPTNO <> V_DOWN_DEPTNO
       AND DEPTNO IN (SELECT DEPTNO
                        FROM ORG_INFO
                       WHERE RESUME_NO = V_RESUME_NO
                         AND CPNY_ID = V_CPNY_ID
                       START WITH DEPTNO = V_STRS_LAST
                              AND RESUME_NO = V_RESUME_NO
                              AND CPNY_ID = V_CPNY_ID
                      CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
    --更新部门状态为不使用
    UPDATE ORG_INFO
       SET UPDATE_DATE = SYSDATE,
           UPDATED_BY  = V_PERSON_ID,
           DATE_ENDED  = SYSDATE,
           ACTIVITY    = 0,
           USE_YN      = 'N',
           UPDATED_IP  = V_ADMIN_IP,
           CHANGE_TYPE = '14013936'
     WHERE RESUME_NO = V_RESUME_NO
       AND CPNY_ID = V_CPNY_ID
       AND DEPTNO <> V_DOWN_DEPTNO
       AND DEPTNO IN (SELECT DEPTNO
                        FROM ORG_INFO
                       WHERE RESUME_NO = V_RESUME_NO
                         AND CPNY_ID = V_CPNY_ID
                       START WITH DEPTNO = V_STRS_LAST
                              AND RESUME_NO = V_RESUME_NO
                              AND CPNY_ID = V_CPNY_ID
                      CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_MERGE_ORG -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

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
                         V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --初始化
    IF V_TYPE = 'INIT' THEN
      --删除以前数据
      DELETE FROM ORG_SPLIT_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND OP_PERSON_ID = V_PERSON_ID;
      --初始化要分割部门的人员信息
      INSERT INTO ORG_SPLIT_TEMP
        (RESUME_NO,
         CPNY_ID,
         DEPTNO,
         OP_PERSON_ID,
         EMPID,
         LOCAL_NAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         EMP_OFFICE,
         EMP_OFFICE_NAME,
         OLD_DEPTNO,
         DUTY_NO,
         POSITION_NO)
        SELECT V_RESUME_NO,
               V_CPNY_ID,
               V_DEPTNO,
               V_PERSON_ID,
               EMPID,
               LOCAL_NAME,
               POST_GRADE_NO,
               get_global_name(POST_GRADE_NO, 'zh'),
               EMP_OFFICE,
               get_global_name(EMP_OFFICE, 'zh'),
               V_DEPTNO,
               DUTY_NO,
               POSITION_NO
          FROM ORG_EMPLOYEE
         WHERE RESUME_NO = V_RESUME_NO
           AND CPNY_ID = V_CPNY_ID
           AND DEPTNO IN
               (SELECT DEPTNO
                  FROM ORG_INFO
                 WHERE RESUME_NO = V_RESUME_NO
                   AND CPNY_ID = V_CPNY_ID
                 START WITH DEPTNO = V_DEPTNO
                        AND RESUME_NO = V_RESUME_NO
                        AND CPNY_ID = V_CPNY_ID
                CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
    ELSIF V_TYPE = 'ADD' THEN
      --初始化目标部门的人员信息
      INSERT INTO ORG_SPLIT_TEMP
        (RESUME_NO,
         CPNY_ID,
         DEPTNO,
         OP_PERSON_ID,
         EMPID,
         LOCAL_NAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         EMP_OFFICE,
         EMP_OFFICE_NAME,
         OLD_DEPTNO,
         DUTY_NO,
         POSITION_NO)
        SELECT V_RESUME_NO,
               V_CPNY_ID,
               V_DEPTNO,
               V_PERSON_ID,
               EMPID,
               LOCAL_NAME,
               POST_GRADE_NO,
               get_global_name(POST_GRADE_NO, 'zh'),
               EMP_OFFICE,
               get_global_name(EMP_OFFICE, 'zh'),
               V_DEPTNO,
               DUTY_NO,
               POSITION_NO
          FROM ORG_EMPLOYEE
         WHERE RESUME_NO = V_RESUME_NO
           AND CPNY_ID = V_CPNY_ID
           AND DEPTNO = V_DEPTNO
           AND (EMPID, LOCAL_NAME) NOT IN
               (SELECT EMPID, LOCAL_NAME
                  FROM ORG_SPLIT_TEMP
                 WHERE RESUME_NO = V_RESUME_NO
                   AND CPNY_ID = V_CPNY_ID);
    ELSIF V_TYPE = 'DELETE' THEN
      --删除目标部门的人员信息
      DELETE FROM ORG_SPLIT_TEMP
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND OLD_DEPTNO = V_DEPTNO;
    ELSIF V_TYPE = 'MOVE' THEN
      EXECUTE IMMEDIATE 'UPDATE ORG_SPLIT_TEMP SET DEPTNO = ''' || V_DEPTNO || '''
                             WHERE RESUME_NO = ''' ||
                        V_RESUME_NO || '''
                               AND CPNY_ID = ''' ||
                        V_CPNY_ID || '''
                               AND OP_PERSON_ID = ''' ||
                        V_PERSON_ID || '''
                               AND EMPID in ( ' ||
                        V_EMPIDS || ')';
    ELSIF V_TYPE = 'SAVE' THEN
      --更新人员的部门信息
      UPDATE ORG_EMPLOYEE A
         SET DEPTNO =
             (SELECT DEPTNO
                FROM ORG_SPLIT_TEMP B
               WHERE B.RESUME_NO = A.RESUME_NO
                 AND B.CPNY_ID = A.CPNY_ID
                 AND B.EMPID = A.EMPID
                 AND B.OP_PERSON_ID = V_PERSON_ID)
       WHERE EXISTS (SELECT 1
                FROM ORG_SPLIT_TEMP C
               WHERE C.RESUME_NO = A.RESUME_NO
                 AND C.CPNY_ID = A.CPNY_ID
                 AND C.EMPID = A.EMPID
                 AND C.OP_PERSON_ID = V_PERSON_ID);
      --更新部门状态为不使用
      UPDATE ORG_INFO
         SET UPDATE_DATE = SYSDATE,
             UPDATED_BY  = V_PERSON_ID,
             DATE_ENDED  = SYSDATE,
             ACTIVITY    = 0,
             USE_YN      = 'N',
             UPDATED_IP  = V_ADMIN_IP,
             CHANGE_TYPE = '14013941'
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND DEPTNO IN (SELECT DEPTNO
                          FROM ORG_INFO
                         WHERE RESUME_NO = V_RESUME_NO
                           AND CPNY_ID = V_CPNY_ID
                         START WITH DEPTNO = V_DEPTNO
                                AND RESUME_NO = V_RESUME_NO
                                AND CPNY_ID = V_CPNY_ID
                        CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_SPLIT_ORG -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
   重新设置部门排序号
  *************************/
  procedure PR_MODIFY_ORG_ORDER(V_RESUME_NO IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) IS
    V_DEPT_LEVEL NUMBER := 0;
    V_INDEX      NUMBER;
    --定义评价对象游标
    CURSOR BATCH_DEPT_OBJECT IS
      SELECT DEPTNO
        FROM ORG_INFO
       WHERE RESUME_NO = V_RESUME_NO
         AND CPNY_ID = V_CPNY_ID
         AND DEPT_LEVEL = V_DEPT_LEVEL
         AND ACTIVITY <> 0
       ORDER BY ORDERNO;
  BEGIN
    --循环dept level
    WHILE V_DEPT_LEVEL < 10 LOOP
      V_DEPT_LEVEL := V_DEPT_LEVEL + 1;
    
      V_INDEX := 0;
      FOR DEPT_OBJECT_ROW IN BATCH_DEPT_OBJECT LOOP
        V_INDEX := V_INDEX + 1;
        UPDATE ORG_INFO
           SET CHANGE_TYPE = CASE
                               WHEN ORDERNO <> V_INDEX THEN
                                '14013942'
                             END,
               ORDERNO     = V_INDEX
         WHERE RESUME_NO = V_RESUME_NO
           AND DEPTNO = DEPT_OBJECT_ROW.DEPTNO
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1;
      END LOOP;
    END LOOP;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_SPLIT_ORG -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
   重新设置部门排序号
  *************************/
  procedure PR_MODIFY_HRD_ORDER(V_CPNY_ID IN VARCHAR2,
                                V_RET     IN OUT VARCHAR2) IS
    V_DEPT_LEVEL NUMBER := 0;
    V_INDEX      NUMBER;
    --定义评价对象游标
    CURSOR BATCH_DEPT_OBJECT IS
      SELECT DEPTNO
        FROM HR_DEPARTMENT
       WHERE CPNY_ID = V_CPNY_ID
         AND DEPT_LEVEL = V_DEPT_LEVEL
         AND ACTIVITY <> 0
       ORDER BY ORDERNO;
  BEGIN
    --循环dept level
    WHILE V_DEPT_LEVEL < 10 LOOP
      V_DEPT_LEVEL := V_DEPT_LEVEL + 1;
    
      V_INDEX := 0;
      FOR DEPT_OBJECT_ROW IN BATCH_DEPT_OBJECT LOOP
        V_INDEX := V_INDEX + 1;
        UPDATE HR_DEPARTMENT
           SET ORDERNO = V_INDEX
         WHERE DEPTNO = DEPT_OBJECT_ROW.DEPTNO
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1;
      END LOOP;
    END LOOP;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_RESUME_PROCESS.PR_SPLIT_ORG -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /******************************
  根据日期获取日期所在的概要NO
  *******************************/
  FUNCTION GET_HISTORY_RESUME_NO(V_CPNY_ID IN VARCHAR2, V_DATE IN VARCHAR2)
    RETURN VARCHAR2 IS
    V_RESUME_NO       VARCHAR2(20);
    V_INDEX           NUMBER := 0;
    V_PRE_RESUME_NO   VARCHAR2(20);
    V_PRE_CHANGE_DATE VARCHAR(20);
    --定义概要游标
    CURSOR CUR_RESUME_NO IS
      SELECT T.NO RESUME_NO, 
             TO_CHAR(TO_DATE(T.CHANGE_DATE, 'DD.MM.YYYY'), 'YYYY.MM.DD') CHANGE_DATE
        FROM ORG_RESUME_INFO T
       WHERE T.ACTIVITY = '14013947'
         AND T.CPNY_ID = V_CPNY_ID
       ORDER BY TO_DATE(T.CHANGE_DATE, 'DD.MM.YYYY');
  BEGIN
    FOR RESUME_NO_ROW IN CUR_RESUME_NO LOOP
      IF V_INDEX = 0 THEN
        --日期小于最早版本的日期，以最小版本为准
        IF RESUME_NO_ROW.CHANGE_DATE >=
           TO_CHAR(TO_DATE(V_DATE, 'DD.MM.YYYY'), 'YYYY.MM.DD') THEN
          V_RESUME_NO := RESUME_NO_ROW.RESUME_NO;
          EXIT;
        END IF;
      ELSE
        --小于本次版本日期，取上次的版本
        IF RESUME_NO_ROW.CHANGE_DATE >
           TO_CHAR(TO_DATE(V_DATE, 'DD.MM.YYYY'), 'YYYY.MM.DD') THEN
          V_RESUME_NO := V_PRE_RESUME_NO;
          EXIT;
        END IF;
      END IF;
      --记录本次版本号  供下次使用
      V_PRE_RESUME_NO   := RESUME_NO_ROW.RESUME_NO;
      V_PRE_CHANGE_DATE := RESUME_NO_ROW.CHANGE_DATE;
      V_INDEX           := V_INDEX + 1;
    END LOOP;
  
    IF V_PRE_CHANGE_DATE <= TO_CHAR(TO_DATE(V_DATE, 'DD.MM.YYYY'), 'YYYY.MM.DD') THEN
      V_RESUME_NO := V_PRE_RESUME_NO;
    END IF;
  
    RETURN V_RESUME_NO;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /******************************
  获取部门下人数
  *******************************/
  FUNCTION GET_EMP_CNT(V_CPNY_ID IN VARCHAR2, V_DEPTNO IN VARCHAR2)
    RETURN VARCHAR2 IS
    V_EMP_CNT VARCHAR2(20);
  BEGIN
    SELECT COUNT(1)
      INTO V_EMP_CNT
      FROM HR_EMPLOYEE
     WHERE EMP_OFFICE <> '15120'
       AND DEPTNO IN (SELECT DEPTNO
                        FROM HR_DEPARTMENT
                       WHERE CPNY_ID = V_CPNY_ID
                       START WITH DEPTNO = V_DEPTNO
                      CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
    RETURN V_EMP_CNT;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  procedure PR_VALID_DEPT_DATA(V_PERSON_ID IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    UPDATE ORG_INFO_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
  
    --1:员工号验证
    UPDATE ORG_INFO_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[部门管理者社号不存在]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.MANAGER_EMP_ID IS NOT NULL
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.MANAGER_EMP_ID
               AND HR.CPNY_ID = A.CPNY_ID);
  
    --2:类型验证
    UPDATE ORG_INFO_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[部门ID重复]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND EXISTS (SELECT 1
              FROM ORG_INFO ORG
             WHERE ORG.RESUME_NO = A.RESUME_NO
               AND ORG.CPNY_ID = A.CPNY_ID
               AND ORG.DEPTNO = A.DEPTNO);
  
    --2:类型验证
    UPDATE ORG_INFO_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[部门ID重复]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND EXISTS (SELECT 1
              FROM ORG_INFO_EXCEL_TEMP ORG
             WHERE ORG.RESUME_NO = A.RESUME_NO
               AND ORG.CPNY_ID = A.CPNY_ID
               AND ORG.DEPTNO = A.DEPTNO
               AND ORG.LINE_ID <> A.LINE_ID
               AND A.CPNY_ID = ORG.CPNY_ID
               AND A.UPLOAD_BY = ORG.UPLOAD_BY);
  
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM ORG_INFO_EXCEL_TEMP A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.RESULT_FLAG = 'E';
    IF V_ERR_CNT > 0 THEN
      V_ERR_CODE := 'NG';
    ELSE
      V_ERR_CODE := 'OK';
    END IF;
  
    v_ret := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_AR_DETAIL_EXCEL_IMP.PR_VALID_DEPT_DATA -- ' ||
               SQLERRM;
  end PR_VALID_DEPT_DATA;
  /******************************************************
  Desc: 休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_DEPT_DATA(V_PERSON_ID IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_DEPT_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      INSERT INTO ORG_INFO
        (RESUME_NO,
         DEPTID,
         CPNY_ID,
         DATE_CREATED,
         MANAGER_EMP_ID,
         DEPTNO,
         PARENT_DEPT_NO,
         DEPT_LEVEL,
         WORK_AREA,
         DEPT_TYPE,
         ORG_NAME_ENG,
         ORG_NAME_LOCAL,
         ORG_LEVEL,
         IS_PART_TIME,
         USE_YN,
         CREATE_DATE,
         CREATED_BY,
         UPDATE_DATE,
         UPDATED_BY,
         ORDERNO,
         CHANGE_TYPE,
         ACTIVITY)
        SELECT ORG.RESUME_NO,
               ORG.DEPTNO,
               ORG.CPNY_ID,
               TO_DATE(ORG.DATE_CREATED, 'YYYYMMDD'),
               HR.PERSON_ID,
               ORG.DEPTNO,
               ORG.PARENT_DEPT_NO,
               NVL((SELECT NVL(DEPT_LEVEL, 0) + 1
                     FROM ORG_INFO
                    WHERE DEPTNO = ORG.PARENT_DEPT_NO
                      AND CPNY_ID = ORG.CPNY_ID
                      AND RESUME_NO = ORG.RESUME_NO
                      AND ACTIVITY = 1),
                   1),
               ORG.WORK_AREA,
               ORG.DEPT_TYPE,
               ORG.ORG_NAME_LOCAL,
               ORG.ORG_NAME_LOCAL,
               ORG.ORG_LEVEL,
               ORG.IS_PART_TIME,
               'Y',
               SYSDATE,
               ORG.UPLOAD_BY,
               SYSDATE,
               ORG.UPLOAD_BY,
               (SELECT NVL(MAX(ORDERNO), 0) + 1
                  FROM ORG_INFO
                 WHERE PARENT_DEPT_NO = ORG.PARENT_DEPT_NO
                   AND CPNY_ID = ORG.CPNY_ID
                   AND RESUME_NO = ORG.RESUME_NO
                   AND ACTIVITY = 1),
               '14013938',
               1
          FROM ORG_INFO_EXCEL_TEMP ORG, HR_EMPLOYEE HR
         WHERE ORG.MANAGER_EMP_ID = HR.EMPID(+)
           AND ORG.CPNY_ID = HR.CPNY_ID(+)
           AND ORG.CPNY_ID = V_CPNY_ID
           AND ORG.UPLOAD_BY = V_PERSON_ID;
    
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM ORG_INFO_EXCEL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
    
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_AR_DETAIL_EXCEL_IMP.PR_IMPORT_DEPT_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_DEPT_DATA;

END PKG_RESUME_PROCESS;
/

