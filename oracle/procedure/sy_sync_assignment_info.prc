CREATE OR REPLACE PROCEDURE "SY_SYNC_ASSIGNMENT_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(500);
  I INT := 0;
  START_DATE DATE;
  V_ORGANIZATION_ID VARCHAR2(50);
  V_POSITION VARCHAR2(100);
  V_PAY_GRADE VARCHAR2(50);
  V_PAY_STEP VARCHAR2(50);
  V_EMPLOYEE_NUMBER VARCHAR2(50);
  V_SUBSIDIARY_CODE VARCHAR2(50);
  V_ASSIGNMENT_START_DATE DATE;
  V_GET_LOCK_FLAG_SQL VARCHAR2(3000);
  V_MO_LOCK_FLAG char(1) := '0';

  --定义发令修改过的人的游标
  CURSOR CUR_EMP IS
    SELECT EMPLOYEE_NUMBER, SUBSIDIARY_CODE
      FROM XGINF_ASSIGNMENT_IF A
     WHERE TRANSFER_FLAG = '0'
     GROUP BY A.EMPLOYEE_NUMBER,A.SUBSIDIARY_CODE;

  --发令游标
  CURSOR CUR_EMP_ASSIGNMENT(EMPID VARCHAR2,CPNY_ID VARCHAR2) IS
    SELECT *
       FROM XGINF_ASSIGNMENT_IF T
      WHERE T.ASSIGNMENT_START_DATE BETWEEN ADD_MONTHS(SYSDATE,-3) AND SYSDATE
      AND T.EMPLOYEE_NUMBER = EMPID
      AND T.SUBSIDIARY_CODE = CPNY_ID
      AND T.HEADER <> 'D'
      ORDER BY ASSIGNMENT_START_DATE;

  --定义发令修改过的人的游标(考勤结束日前)
  CURSOR CUR_EMP_CAL IS
    SELECT EMPLOYEE_NUMBER, SUBSIDIARY_CODE,to_char(add_months(to_date(get_ar_month_lge(SYSDATE,A.SUBSIDIARY_CODE,GET_AR_STATNO((
                                              SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE A.EMPLOYEE_NUMBER = B.EMPID AND A.SUBSIDIARY_CODE = B.CPNY_ID
                                            ), A.SUBSIDIARY_CODE)) ,'yyyymm'),-1),'yyyymm') AR_MONTH
      FROM XGINF_ASSIGNMENT_IF A
     WHERE TRANSFER_FLAG = '0'
       AND A.ASSIGNMENT_START_DATE <= add_months(get_ar_end_date(get_ar_month_lge(SYSDATE,A.SUBSIDIARY_CODE,GET_AR_STATNO((
                                              SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE A.EMPLOYEE_NUMBER = B.EMPID AND A.SUBSIDIARY_CODE = B.CPNY_ID
                                            ), A.SUBSIDIARY_CODE)),
                                             A.SUBSIDIARY_CODE,
                                            GET_AR_STATNO((
                                              SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE A.EMPLOYEE_NUMBER = B.EMPID AND A.SUBSIDIARY_CODE = B.CPNY_ID
                                            ), A.SUBSIDIARY_CODE)),-1)
      AND SYSDATE >  add_months(get_ar_end_date(get_ar_month_lge(SYSDATE,A.SUBSIDIARY_CODE,GET_AR_STATNO((
                                              SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE A.EMPLOYEE_NUMBER = B.EMPID AND A.SUBSIDIARY_CODE = B.CPNY_ID
                                            ), A.SUBSIDIARY_CODE)),
                                             A.SUBSIDIARY_CODE,
                                            GET_AR_STATNO((
                                              SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE A.EMPLOYEE_NUMBER = B.EMPID AND A.SUBSIDIARY_CODE = B.CPNY_ID
                                            ), A.SUBSIDIARY_CODE)),-1)
     GROUP BY A.EMPLOYEE_NUMBER,A.SUBSIDIARY_CODE;


  --发令游标(考勤结束日前)
  CURSOR CUR_EMP_ASSIGNMENT_CAL(EMPID VARCHAR2,CPNY_ID VARCHAR2) IS
    SELECT *
    FROM ( SELECT T.*,
               ROW_NUMBER() OVER(PARTITION BY SUBSIDIARY_CODE,EMPLOYEE_NUMBER ORDER BY ASSIGNMENT_START_DATE DESC) CN
           FROM XGINF_ASSIGNMENT_IF T
          WHERE T.ASSIGNMENT_START_DATE BETWEEN ADD_MONTHS(SYSDATE,-3) AND SYSDATE
          AND T.EMPLOYEE_NUMBER = EMPID
          AND T.SUBSIDIARY_CODE = CPNY_ID
          AND T.HEADER <> 'D'
          AND T.ASSIGNMENT_START_DATE <= add_months(get_ar_end_date(get_ar_month_lge(SYSDATE,T.SUBSIDIARY_CODE,GET_AR_STATNO((
                                                  SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE T.EMPLOYEE_NUMBER = B.EMPID AND T.SUBSIDIARY_CODE = B.CPNY_ID
                                                ), T.SUBSIDIARY_CODE)),
                                                 T.SUBSIDIARY_CODE,
                                                GET_AR_STATNO((
                                                  SELECT PERSON_ID FROM HR_EMPLOYEE B WHERE T.EMPLOYEE_NUMBER = B.EMPID AND T.SUBSIDIARY_CODE = B.CPNY_ID
                                                ), T.SUBSIDIARY_CODE)),-1))
   WHERE CN = 1;
BEGIN

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM XGINF_ASSIGNMENT_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
    RETURN;
  END IF;

  BEGIN
  UPDATE XGINF_ASSIGNMENT_IF
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  /* 部分临时职人员不需要更新 */
	UPDATE XGINF_ASSIGNMENT_IF A
     SET TRANSFER_FLAG = 'Y',
		     TRANSFER_DATE = SYSDATE
   WHERE TRANSFER_FLAG = '0'
	   AND EXISTS
		     (SELECT 'X'
				    FROM TEMP_EMP_EXTRA
					 WHERE CPNY_ID = A.SUBSIDIARY_CODE
					   AND EMPID = A.EMPLOYEE_NUMBER);

   EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*修改发令*/
    UPDATE HR_ASSIGNMENT HRE
       SET (ASSIGNMENT_START_DATE,
             ASSIGNMENT_TYPE_1ST,
             ASSIGNMENT_TYPE_2ND,
             ASSIGNMENT_REASON,
             ORGANIZATION_ID,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             LOCATION_NAME,
             ACC_DIV_CODE,
             ACC_ORG_CODE,
             GRADE_TYPE,
             GRADE,
             GRADE_TITLE,
             GRADE_SENIORITY,
             TITLE_SENIORITY,
             JOB_FAMILY,
             JOB_GROUP,
             JOB_DETAIL,
             POSITION,
             SUPERVISOR,
             FSE_YN,
             ASSIGNMENT_CATEGORY,
             PAY_GRADE,
             PAY_STEP,
             PAY_STRUCTURE,
             SALARY_ANNUAL,
             BASE_SALARY_MONTH,
             VARIABLE_SALARY_MONTH,
             BASE_PAY,
             UPDATE_DATE,
             UPDATED_BY) =
           (SELECT ASSIGNMENT_START_DATE,
             ASSIGNMENT_TYPE_1ST,
             ASSIGNMENT_TYPE_2ND,
             ASSIGNMENT_REASON,
             ORGANIZATION_ID,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             LOCATION_NAME,
             ACC_DIV_CODE,
             ACC_ORG_CODE,
             GRADE_TYPE,
             GRADE,
             GRADE_TITLE,
             GRADE_SENIORITY,
             TITLE_SENIORITY,
             JOB_FAMILY,
             JOB_GROUP,
             JOB_DETAIL,
             POSITION,
             SUPERVISOR,
             FSE_YN,
             ASSIGNMENT_CATEGORY,
             PAY_GRADE,
             PAY_STEP,
             PAY_STRUCTURE,
             SALARY_ANNUAL,
             BASE_SALARY_MONTH,
             VARIABLE_SALARY_MONTH,
             BASE_PAY,
             SYSDATE,
             'INTERFACE'
              FROM XGINF_ASSIGNMENT_IF XX
             WHERE XX.SUBSIDIARY_CODE = HRE.SUBSIDIARY_CODE
               AND XX.EMPLOYEE_NUMBER = HRE.EMPLOYEE_NUMBER
               AND XX.ASSIGNMENT_ID = HRE.ASSIGNMENT_ID
               AND XX.ASSIGNMENT_START_DATE = HRE.ASSIGNMENT_START_DATE)
           WHERE (HRE.SUBSIDIARY_CODE, HRE.EMPLOYEE_NUMBER, HRE.ASSIGNMENT_ID,HRE.ASSIGNMENT_START_DATE) IN (
           SELECT XX.SUBSIDIARY_CODE, XX.EMPLOYEE_NUMBER, XX.ASSIGNMENT_ID, XX.ASSIGNMENT_START_DATE
           FROM XGINF_ASSIGNMENT_IF XX
       WHERE XX.TRANSFER_FLAG = '0'
               AND XX.HEADER = 'U');

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /*新增发令信息*/
    INSERT INTO HR_ASSIGNMENT
            (SUBSIDIARY_CODE,
             EMPLOYEE_NUMBER,
             ASSIGNMENT_START_DATE,
             ASSIGNMENT_ID,
             ASSIGNMENT_TYPE_1ST,
             ASSIGNMENT_TYPE_2ND,
             ASSIGNMENT_REASON,
             ORGANIZATION_ID,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             LOCATION_NAME,
             ACC_DIV_CODE,
             ACC_ORG_CODE,
             GRADE_TYPE,
             GRADE,
             GRADE_TITLE,
             GRADE_SENIORITY,
             TITLE_SENIORITY,
             JOB_FAMILY,
             JOB_GROUP,
             JOB_DETAIL,
             POSITION,
             SUPERVISOR,
             FSE_YN,
             ASSIGNMENT_CATEGORY,
             PAY_GRADE,
             PAY_STEP,
             PAY_STRUCTURE,
             SALARY_ANNUAL,
             BASE_SALARY_MONTH,
             VARIABLE_SALARY_MONTH,
             BASE_PAY,
             CREATE_DATE,
             CREATED_BY,
             ACTIVITY)
           SELECT SUBSIDIARY_CODE,
             EMPLOYEE_NUMBER,
             ASSIGNMENT_START_DATE,
             ASSIGNMENT_ID,
             ASSIGNMENT_TYPE_1ST,
             ASSIGNMENT_TYPE_2ND,
             ASSIGNMENT_REASON,
             ORGANIZATION_ID,
             ORG_NAME_ENG,
             ORG_NAME_LOCAL,
             LOCATION_NAME,
             ACC_DIV_CODE,
             ACC_ORG_CODE,
             GRADE_TYPE,
             GRADE,
             GRADE_TITLE,
             GRADE_SENIORITY,
             TITLE_SENIORITY,
             JOB_FAMILY,
             JOB_GROUP,
             JOB_DETAIL,
             POSITION,
             SUPERVISOR,
             FSE_YN,
             ASSIGNMENT_CATEGORY,
             PAY_GRADE,
             PAY_STEP,
             PAY_STRUCTURE,
             SALARY_ANNUAL,
             BASE_SALARY_MONTH,
             VARIABLE_SALARY_MONTH,
             BASE_PAY,
             SYSDATE,
             'INTERFACE',
             1
           FROM XGINF_ASSIGNMENT_IF
         WHERE TRANSFER_FLAG = '0'
           AND HEADER IN ('I', 'U')
         AND (SUBSIDIARY_CODE, EMPLOYEE_NUMBER,ASSIGNMENT_ID,ASSIGNMENT_START_DATE) NOT IN
             (SELECT SUBSIDIARY_CODE, EMPLOYEE_NUMBER,ASSIGNMENT_ID,ASSIGNMENT_START_DATE
                FROM HR_ASSIGNMENT );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT 失败!' || SQLCODE || SQLERRM);
  END;

  /* 删除发令 */
  BEGIN
    UPDATE HR_ASSIGNMENT A
       SET ACTIVITY = 0,
       A.UPDATE_DATE = SYSDATE,
       A.UPDATED_BY = 'INTERFACE'
     WHERE (A.SUBSIDIARY_CODE, A.EMPLOYEE_NUMBER, A.ASSIGNMENT_ID,A.ASSIGNMENT_START_DATE) IN (
           SELECT XX.SUBSIDIARY_CODE, XX.EMPLOYEE_NUMBER, XX.ASSIGNMENT_ID, XX.ASSIGNMENT_START_DATE
           FROM XGINF_ASSIGNMENT_IF XX
       WHERE XX.TRANSFER_FLAG = '0'
               AND XX.HEADER = 'D');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT 失败!' || SQLCODE || SQLERRM);
  END;
  --按发令日期排序更新
  BEGIN
    FOR EMP IN CUR_EMP LOOP
      I := 0;
      FOR ASSIGNMENT IN CUR_EMP_ASSIGNMENT(EMP.EMPLOYEE_NUMBER,
                                           EMP.SUBSIDIARY_CODE) LOOP
        IF I = 0 THEN
          --记录更新时间段的开始日期
          START_DATE := ASSIGNMENT.ASSIGNMENT_START_DATE;
        ELSE
          UPDATE HR_EMP_HISTORY_STATUS A
             SET A.DEPTNO      = V_ORGANIZATION_ID,
                 A.PAY_AREA_CD = get_pay_area_cd_no(V_ORGANIZATION_ID),
                 A.DUTY_NO     = V_POSITION,
                 A.PAY_GRADE   = V_PAY_GRADE,
                 A.PAY_STEP    = V_PAY_STEP
           WHERE A.EMPID = V_EMPLOYEE_NUMBER
             AND A.CPNY_ID = V_SUBSIDIARY_CODE
             AND A.DATE_STR BETWEEN TO_CHAR(START_DATE, 'YYYY/MM/DD') AND
                 TO_CHAR(ASSIGNMENT.ASSIGNMENT_START_DATE, 'YYYY/MM/DD');
          --重置开始日期
          START_DATE := ASSIGNMENT.ASSIGNMENT_START_DATE;
        END IF;
        V_ORGANIZATION_ID       := ASSIGNMENT.ORGANIZATION_ID;
        V_POSITION              := ASSIGNMENT.POSITION;
        V_PAY_GRADE             := ASSIGNMENT.PAY_GRADE;
        V_PAY_STEP              := ASSIGNMENT.PAY_STEP;
        V_EMPLOYEE_NUMBER       := ASSIGNMENT.EMPLOYEE_NUMBER;
        V_SUBSIDIARY_CODE       := ASSIGNMENT.SUBSIDIARY_CODE;
        V_ASSIGNMENT_START_DATE := ASSIGNMENT.ASSIGNMENT_START_DATE;

        I := I +1;
      END LOOP;
      --更新最后一次发令到当前日期的状态
      UPDATE HR_EMP_HISTORY_STATUS A
         SET A.DEPTNO      = V_ORGANIZATION_ID,
             A.PAY_AREA_CD = get_pay_area_cd_no(V_ORGANIZATION_ID),
             A.DUTY_NO     = V_POSITION,
             A.PAY_GRADE   = V_PAY_GRADE,
             A.PAY_STEP    = V_PAY_STEP
       WHERE A.EMPID = V_EMPLOYEE_NUMBER
         AND A.CPNY_ID = V_SUBSIDIARY_CODE
         AND A.DATE_STR BETWEEN TO_CHAR(START_DATE, 'YYYY/MM/DD') AND
             TO_CHAR(SYSDATE, 'YYYY/MM/DD');
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败HR_EMP_HISTORY_STATUS';
      DBMS_OUTPUT.PUT_LINE('操作失败HR_EMP_HISTORY_STATUS 失败!' || SQLCODE || SQLERRM);
  END;

  --更新月备份人员信息表
  BEGIN
    FOR EMP IN CUR_EMP_CAL LOOP
      --月考勤锁定后不能再更新
      begin
        V_GET_LOCK_FLAG_SQL := 'SELECT ATT_MO_LOCK_FLAG FROM PA_PROGRESS A' ||
                 ' WHERE A.PA_MONTH_STR = TO_CHAR( TO_DATE(:var_current_ar_month,''YYYYMM''),''YYYYMM'')' ||
                 ' AND A.CPNY_ID = :V_CPNY_ID ';
         IF EMP.SUBSIDIARY_CODE = 'LGECH' THEN
           V_GET_LOCK_FLAG_SQL := V_GET_LOCK_FLAG_SQL || ' AND A.AR_DEPT_NO = get_divcode_by_deptno( (SELECT DEPTNO FROM HR_EMPLOYEE WHERE EMPID = :V_EMP_ID AND CPNY_ID = :V_CPNY_ID2))';
         END IF;
         EXECUTE IMMEDIATE V_GET_LOCK_FLAG_SQL
                 INTO V_MO_LOCK_FLAG
                 USING EMP.AR_MONTH,EMP.SUBSIDIARY_CODE,EMP.EMPLOYEE_NUMBER ,EMP.SUBSIDIARY_CODE;
      EXCEPTION
        WHEN OTHERS THEN
          V_MO_LOCK_FLAG := 0;
      END;
      IF V_MO_LOCK_FLAG = 0 THEN
        FOR ASSIGNMENT IN CUR_EMP_ASSIGNMENT_CAL(EMP.EMPLOYEE_NUMBER,
                                             EMP.SUBSIDIARY_CODE) LOOP
            UPDATE HR_EMPLOYEE_FOR_CAL A
               SET A.DEPTNO      = ASSIGNMENT.ORGANIZATION_ID,
                   A.PAY_AREA_CD = get_pay_area_cd_no(ASSIGNMENT.ORGANIZATION_ID),
                   A.POST_GRADE_NO = ASSIGNMENT.GRADE,
                   A.DUTY_NO     = ASSIGNMENT.JOB_DETAIL,
                   A.POSITION_NO = ASSIGNMENT.POSITION,
                   A.FSE_YN      = DECODE(SUBSTR(ASSIGNMENT.FSE_YN, 1, 1), 'Y', 'Y', 'N')
             WHERE A.EMPID = ASSIGNMENT.EMPLOYEE_NUMBER
               AND A.CPNY_ID = ASSIGNMENT.SUBSIDIARY_CODE;
        END LOOP;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败HR_EMPLOYEE_FOR_CAL';
      DBMS_OUTPUT.PUT_LINE('操作失败HR_EMPLOYEE_FOR_CAL 失败!' || SQLCODE || SQLERRM);
  END;

  IF OUT_STR = '操作成功' THEN
    UPDATE XGINF_ASSIGNMENT_IF
       SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
    COMMIT;
  END IF;
end SY_SYNC_ASSIGNMENT_INFO;
/

