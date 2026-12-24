CREATE OR REPLACE PROCEDURE SY_INIT_MANAGER_ROLEGROUP_P(IN_CPNY_ID    VARCHAR2,
                                                        IN_CREATED_BY VARCHAR2)
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       SY_INIT_MANAGER_ROLEGROUP_P
     PURPOSE:    组织负责人发生变化需要重新初始化管理者的权限
  
     REVISIONS:
     VER        DATE        AUTHOR           DESCRIPTION
     ---------  ----------  ---------------  ------------------------------------
     1.0        19/10/2015   ESPRINCE       1. CREATED THIS PROCEDURE.
  
  ******************************************************************************/
  V_ROLE_GROUP_NO  VARCHAR2(20);
  V_ROLE_GROUP_NO2 VARCHAR2(20);
  
     CURSOR CUR_AR_SU IS

        SELECT AR.PERSON_ID
        FROM  AR_SUPERVISOR AR, HR_EMPLOYEE HR
         WHERE AR.PERSON_ID = HR.PERSON_ID
        AND HR.CPNY_ID = IN_CPNY_ID;
  
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';

  --部门长权限  20160922
  SELECT T.ROLE_GROUP_NO
    INTO V_ROLE_GROUP_NO
    FROM SY_ROLE_GROUP T
   WHERE T.SYS_TYPE = '1'
     AND T.ROLE_GROUP_ID = '00004'
     AND T.CPNY_ID = IN_CPNY_ID;

  /*SELECT T.ROLE_GROUP_NO
    INTO V_ROLE_GROUP_NO2
    FROM SY_ROLE_GROUP T
   WHERE T.SYS_TYPE = '0'
     AND T.ROLE_GROUP_ID = '00055'
     AND T.CPNY_ID = IN_CPNY_ID;*/

  --插入新组织负责人，没有权限的人员到SY_USER_RELATION
  INSERT INTO SY_USER_RELATION
    (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
    select distinct su.user_no, V_ROLE_GROUP_NO, sysdate, IN_CREATED_BY, 1
      from sy_user su, hr_department hrd
     where su.person_id = hrd.manager_emp_id
       and hrd.cpny_id = IN_CPNY_ID
       and su.user_no not in
           (select sur.user_no
              from sy_user_relation sur
             where sur.role_group_no = V_ROLE_GROUP_NO);
  -- 免职的人员，去掉该员工的管理者权限
  DELETE FROM SY_USER_RELATION SUR
   WHERE (SUR.USER_NO, SUR.ROLE_GROUP_NO) IN
         (select t.user_no, t.role_group_no
            from sy_user_relation t
           where t.role_group_no = V_ROLE_GROUP_NO
             and t.user_no not like '1111%'
             and t.user_no not in
                 (select su.user_no
                    from sy_user su, hr_department hrd
                   where su.person_id = hrd.manager_emp_id
                     and hrd.cpny_id = IN_CPNY_ID
                  /*UNION ALL
                  SELECT USER_NO
                    FROM SY_USER_RELATION
                   WHERE ROLE_GROUP_NO = V_ROLE_GROUP_NO2*/));

  DELETE FROM AR_SUPERVISOR_INFO WHERE PERSON_ID IS NULL;

  DELETE FROM AR_SUPERVISOR
   WHERE PERSON_ID NOT IN (SELECT PERSON_ID FROM AR_SUPERVISOR_INFO)
     AND PERSON_ID IN
         (SELECT PERSON_ID FROM HR_EMPLOYEE WHERE CPNY_ID = IN_CPNY_ID);

  --部门长 默认考勤员 上海
  IF IN_CPNY_ID = 'SPC_SH' THEN
    INSERT INTO AR_SUPERVISOR
      (PERSON_ID, CREATE_DATE, ACTIVITY)
      SELECT DISTINCT HRD.MANAGER_EMP_ID, SYSDATE, 1
        FROM HR_DEPARTMENT HRD
       WHERE HRD.MANAGER_EMP_ID IS NOT NULL
         AND HRD.CPNY_ID = IN_CPNY_ID
         AND HRD.MANAGER_EMP_ID NOT IN
             (SELECT PERSON_ID FROM AR_SUPERVISOR);
  END IF;

  --人事权限
  INSERT INTO SY_USER_DEPT
    (USER_NO, DEPTNO, CPNY_ID, CREATE_DATE, CREATED_BY, ACTIVITY)
    SELECT USER_NO, DEPTNO, CPNY_ID, SYSDATE, 'AUTO', 1
      FROM HR_DEPARTMENT HRD,
           (SELECT DISTINCT SY.USER_NO
              FROM SY_USER_RELATION SY, SY_ROLE_GROUP GR, SY_USER US
             WHERE US.USER_NO = SY.USER_NO
               AND SY.ROLE_GROUP_NO = GR.ROLE_GROUP_NO
               AND US.CPNY_ID = IN_CPNY_ID
               AND GR.ROLE_GROUP_ID IN
                   ('00001', '14014354', '00030', '00031', '14014425')) A
     WHERE (DEPTNO, USER_NO) NOT IN
           (SELECT DEPTNO, USER_NO FROM SY_USER_DEPT)
       AND HRD.CPNY_ID = IN_CPNY_ID;

  --考勤担当
  INSERT INTO AR_SUPERVISOR_INFO
    (AR_SUPERVISOR_NO,
     PERSON_ID,
     DEPTNO,
     CREATE_DATE,
     CREATED_BY,
     ACTIVITY)
    SELECT AR_SUPERVISOR_NO_SEQ.NEXTVAL,
           PERSON_ID,
           DEPTNO,
           SYSDATE,
           'AUTO',
           1
      FROM HR_DEPARTMENT HRD,
           (SELECT DISTINCT US.PERSON_ID
              FROM SY_USER_RELATION SY, SY_ROLE_GROUP GR, SY_USER US
             WHERE US.USER_NO = SY.USER_NO
               AND SY.ROLE_GROUP_NO = GR.ROLE_GROUP_NO
               AND US.CPNY_ID = IN_CPNY_ID
               AND GR.ROLE_GROUP_ID IN ('00001', '14014354', '14014425')) A
     WHERE (DEPTNO, PERSON_ID) NOT IN
           (SELECT DEPTNO, PERSON_ID FROM AR_SUPERVISOR_INFO)
       AND HRD.CPNY_ID = IN_CPNY_ID;
       
      IF IN_CPNY_ID = 'SPC_SH' THEN
   ---新增组织时，获取新增的部门权限，游标在上面
   FOR AR_SU_ROW IN CUR_AR_SU LOOP
     INSERT INTO AR_SUPERVISOR_INFO
      (AR_SUPERVISOR_NO,
       PERSON_ID,
       DEPTNO,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY)
      SELECT AR_SUPERVISOR_NO_SEQ.NEXTVAL,
             AR_SU_ROW.PERSON_ID,
             DEPTNO,
             SYSDATE,
             'AUTO',
             1
        FROM (SELECT DISTINCT HRD.DEPTNO
                 FROM HR_DEPARTMENT HRD
                WHERE CPNY_ID = IN_CPNY_ID
                START WITH HRD.DEPTNO IN (
                   SELECT ASI.DEPTNO 
                     FROM AR_SUPERVISOR_INFO ASI
                    WHERE ASI.PERSON_ID = AR_SU_ROW.PERSON_ID) 
                    CONNECT BY PRIOR HRD.DEPTNO = HRD.PARENT_DEPT_NO) A
            WHERE DEPTNO NOT IN (SELECT DEPTNO FROM AR_SUPERVISOR_INFO WHERE PERSON_ID = AR_SU_ROW.PERSON_ID);         
          
   END LOOP;
END IF;
  --工资担当
  INSERT INTO PA_SUPERVISOR_INFO
    (PA_SUPERVISOR_NO,
     PERSON_ID,
     DEPTNO,
     CREATE_DATE,
     CREATED_BY,
     ACTIVITY)
    SELECT PA_SUPERVISOR_SEQ.NEXTVAL, PERSON_ID, DEPTNO, SYSDATE, 'AUTO', 1
      FROM HR_DEPARTMENT HRD,
           (SELECT DISTINCT US.PERSON_ID
              FROM SY_USER_RELATION SY, SY_ROLE_GROUP GR, SY_USER US
             WHERE US.USER_NO = SY.USER_NO
               AND SY.ROLE_GROUP_NO = GR.ROLE_GROUP_NO
               AND US.CPNY_ID = IN_CPNY_ID
               AND GR.ROLE_GROUP_ID IN
                   ('00001', '00032', '00037', '14014354')) A
     WHERE (DEPTNO, PERSON_ID) NOT IN
           (SELECT DEPTNO, PERSON_ID FROM PA_SUPERVISOR_INFO)
       AND HRD.CPNY_ID = IN_CPNY_ID;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

