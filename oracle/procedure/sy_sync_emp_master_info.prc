CREATE OR REPLACE PROCEDURE "SY_SYNC_EMP_MASTER_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(50);

begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM XGINF_EMP_MASTER_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';
  --更新TA工资计算标示
  IF SYSDATE > TO_DATE(TO_CHAR(SYSDATE,'YYYYMM') || '02 02:00','YYYYMMDD HH24:MI')
     AND SYSDATE < TO_DATE(TO_CHAR(SYSDATE,'YYYYMM') || '02 05:00','YYYYMMDD HH24:MI') THEN
     UPDATE HR_EMP_PA_INFO HR SET HR.CALC_FLAG = 'Y'
      WHERE PERSON_ID IN
             (SELECT PERSON_ID
                FROM HR_EMPLOYEE
               WHERE CPNY_ID = 'LGETA'
                 AND (DATE_LEFT IS NULL OR
                     DATE_LEFT >=
                     GET_AR_START_DATE(TO_CHAR(SYSDATE, 'YYYYMM'),
                                        'LGETA',
                                        GET_AR_STATNO(PERSON_ID, 'LGETA'))));
     COMMIT;
  END IF;
  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
  END IF;

  UPDATE XGINF_EMP_MASTER_IF
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

	/* 部分临时职人员不需要更新 */
	UPDATE XGINF_EMP_MASTER_IF A
     SET TRANSFER_FLAG = 'Y',
		     TRANSFER_DATE = SYSDATE
   WHERE TRANSFER_FLAG = '0'
	   AND EXISTS
		     (SELECT 'X'
				    FROM TEMP_EMP_EXTRA
					 WHERE CPNY_ID = A.SUBSIDIARY_CODE
					   AND EMPID = A.EMPLOYEE_NUMBER);

  BEGIN
    /* 修改人员基本信息 */
    UPDATE HR_EMPLOYEE A
       SET (CHINESE_PINYIN,
            ENGLISH_NAME,
            POSITION_NO,
            DUTY_NO,
            POST_GRADE_NO,
            DATE_STARTED,
            DATE_LEFT,
            END_PROBATION_DATE,
            UPDATE_DATE,
            UPDATED_BY,
            CPNY_ID,
            DEPTNO,
            LOCAL_NAME,
            BEFORE_END_PROBATION_DATE,
            EMP_TP,
            FSE_YN,
            JOB_FAM,
            JOB_TITLE_CD,
            PROB_STRT_DATE,
            WHETHER_THE_UNION_MEMBERS,
            JOIN_BLOC_DATE,
            join_company_date,
            STATUS_CODE,
            EMP_OFFICE,
            PAY_AREA_CD,
            JOB_GR,
            --YY_VAC_STD_DATE,
            ASSIGNMENT_CATEGORY) =
           (SELECT NVL(LASTNAME_ENG, ' ') || NVL(FIRSTNAME_ENG, ' '),
                   NVL(LASTNAME_ENG, ' ') || ' ' || NVL(FIRSTNAME_ENG, ' '),
                   POSITION,
                   JOB_DETAIL,
                   GRADE,
                   DATE_HIRE_SUBSIDIARY,
                   DATE_RETIRE,
                   PROBATION_END_DATE,
                   SYSDATE,
                   'GERP',
                   SUBSIDIARY_CODE,
                   ORGANIZATION_ID,
                   NVL(LASTNAME_LOCAL, '') || NVL(FIRSTNAME_LOCAL, ''),
                   PROBATION_END_DATE + 1,
                   PERSON_TYPE,
                   DECODE(SUBSTR(FSE_YN, 1, 1), 'Y', 'Y', 'N'),
                   JOB_FAMILY,
                   SUBSTR(GRADE_TITLE, 1, 10),
                   PROBATION_START_DATE,
                   LABOUR_UNION_FLAG,
                   DATE_HIRE_LGE,
                   DATE_HIRE_SUBSIDIARY,
                   CASE
                     WHEN SYSDATE <= PROBATION_END_DATE AND
                          SYSDATE >= PROBATION_START_DATE AND
                          SUBSTR(STATUS, 1, 1) = 'E' THEN
                      '1374'
                     --WHEN B.PERSON_TYPE = 'Intern / Trainee' THEN --实习职
                     -- '1373'
                     ELSE
                      DECODE(SUBSTR(STATUS, 1, 1),
                             'E',
                             '14891',
                             'R',
                             '1375',
                             '1377')
                   END,
                   DECODE(SUBSTR(STATUS, 1, 1),
                          'E',
                          '15119',
                          'R',
                          '15120',
                          '123450'),
                   get_pay_area_cd_no(ORGANIZATION_ID),
                   JOB_GROUP,
                   --DATE_HIRE_SUBSIDIARY,
                   ASSIGNMENT_CATEGORY
              FROM XGINF_EMP_MASTER_IF B
             WHERE A.EMPID = B.EMPLOYEE_NUMBER
               AND A.CPNY_ID = B.SUBSIDIARY_CODE)
     WHERE EXISTS (
           SELECT 1 FROM XGINF_EMP_MASTER_IF T
           WHERE T.EMPLOYEE_NUMBER = A.EMPID
             AND T.SUBSIDIARY_CODE = A.CPNY_ID
             AND HEADER = 'U'
             AND TRANSFER_FLAG = '0'
     );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMPLOYEE 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /* 添加人员基本信息 */
    INSERT INTO HR_EMPLOYEE A
      (EMPID,
       CHINESE_PINYIN,
       ENGLISH_NAME,
       POSITION_NO,
       DUTY_NO,
       POST_GRADE_NO,
       DATE_STARTED,
       DATE_LEFT,
       END_PROBATION_DATE,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY,
       CPNY_ID,
       PERSON_ID,
       DEPTNO,
       LOCAL_NAME,
       BEFORE_END_PROBATION_DATE,
       EMP_TP,
       FSE_YN,
       JOB_FAM,
       JOB_TITLE_CD,
       PROB_STRT_DATE,
       WHETHER_THE_UNION_MEMBERS,
       JOIN_BLOC_DATE,
       join_company_date,
       STATUS_CODE,
       EMP_OFFICE,
       PAY_AREA_CD,
       YY_VAC_STD_DATE,
       JOB_GR,
       ASSIGNMENT_CATEGORY,
       EMP_TYPE_CODE,
       EMP_TYPE_START_DATE,
       INSRAREA_ID,
       INSRAREA_ID_INS,
       MGT_SYSTEM,
       SHIFT_NO)
      SELECT EMPLOYEE_NUMBER,
             NVL(LASTNAME_ENG, ' ') || NVL(FIRSTNAME_ENG, ' '),
             NVL(LASTNAME_ENG, ' ') || ' ' || NVL(FIRSTNAME_ENG, ' '),
             POSITION,
             JOB_DETAIL,
             GRADE,
             DATE_HIRE_SUBSIDIARY,
             DATE_RETIRE,
             PROBATION_END_DATE,
             SYSDATE,
             'GERP',
             1,
             SUBSIDIARY_CODE,
             HR_PERSON_ID_SEQ.NEXTVAL,
             ORGANIZATION_ID,
             NVL(LASTNAME_LOCAL, '') || NVL(FIRSTNAME_LOCAL, ''),
             PROBATION_END_DATE + 1,
             PERSON_TYPE,
             DECODE(SUBSTR(FSE_YN, 1, 1), 'Y', 'Y', 'N'),
             JOB_FAMILY,
             SUBSTR(GRADE_TITLE, 1, 10),
             PROBATION_START_DATE,
             LABOUR_UNION_FLAG,
             DATE_HIRE_LGE,
             DATE_HIRE_SUBSIDIARY,
             CASE
               WHEN SYSDATE <= PROBATION_END_DATE AND
                    SYSDATE >= PROBATION_START_DATE AND
                    SUBSTR(STATUS, 1, 1) = 'E' THEN
                '1374'
               --WHEN B.PERSON_TYPE = 'Intern / Trainee' THEN --实习职
               -- '1373'
               ELSE
                DECODE(SUBSTR(STATUS, 1, 1),
                       'E',
                       '14891',
                       'R',
                       '1375',
                       '1377')
             END,
             DECODE(SUBSTR(STATUS, 1, 1),
                    'E',
                    '15119',
                    'R',
                    '15120',
                    '123450'),
             get_pay_area_cd_no(ORGANIZATION_ID),
             DATE_HIRE_SUBSIDIARY,
             JOB_GROUP,
             ASSIGNMENT_CATEGORY,
             CASE WHEN B.SUBSIDIARY_CODE = 'LGECH' THEN
                DECODE(SUBSTR(B.EMPLOYEE_NUMBER,1,1),'Y','211804','211792')
             ELSE
               ''
             END,
             DATE_HIRE_SUBSIDIARY,
             DECODE(B.SUBSIDIARY_CODE,'LGEHN','216782',
                                      --'LGETA','216800','LGEHZ','216783',
                                      --'LGEKS','216786','LGEND','216790','LGEPN','216790',
                                      --'LGEQA','216793','LGEQD','216793','LGEQH','216794',
                                      --'LGESY','216797','LGETR','216803','LGEYT','216812',
                                      ''),
             DECODE(B.SUBSIDIARY_CODE,'LGEHN','216782',
                                      --'LGETA','216800','LGEHZ','216783',
                                      --'LGEKS','216786','LGEND','216790','LGEPN','216790',
                                      --'LGEQA','216793','LGEQD','216793','LGEQH','216794',
                                      --'LGESY','216797','LGETR','216803','LGEYT','216812',
                                      ''),
             'G',
             DECODE(B.SUBSIDIARY_CODE,
                     'LGECH',DECODE(SUBSTR(B.EMPLOYEE_NUMBER,1,1),'Y','CH_W2','CH_A1'),
                     'LGETA','TA_51',
                     '')
        FROM XGINF_EMP_MASTER_IF B
       WHERE B.HEADER IN ('I', 'U')
         AND B.TRANSFER_FLAG = '0'
         AND (EMPLOYEE_NUMBER, SUBSIDIARY_CODE) NOT IN
             (SELECT EMPID, CPNY_ID FROM HR_EMPLOYEE);

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_EMPLOYEE 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /* 添加人员基本信息 */
    INSERT INTO HR_EMPLOYEE_FOR_CAL
        (EMPID,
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
         JOIN_COMPANY_DATE,
         OUTER_WORK_YEAR,
         WORK_AREA,
         JOIN_BLOC_DATE,
         EMP_TP,
         FSE_YN,
         ID_CARD_NO,
         JOB_FAM,
         JOB_GR,
         JOB_TITLE_CD,
         PROB_STRT_DATE,
         SHIFT_GR,
         SHIFT_NO,
         COMM_YN,
         INSRAREA_ID,
         PART_TIME_YN,
         PAY_AREA_CD,
         PROD_TP,
         PROMTR_TP,
         PROMTR_WORK_TP,
         STAR_TP,
         YY_VAC_STD_DATE,
         MANUAL_NUM,
         EMP_OFFICE,
         WHETHER_COMMUNIST,
         WHETHER_THE_UNION_MEMBERS,
         BEFORE_END_PROBATION_DATE,
         DATE_RETIRE,
         EVS_TYPE_CODE,
         ASSIGNMENT_CATEGORY,
         INSRAREA_ID_INS,
         CREATE_DATE,
         CREATED_BY,
         UPDATE_DATE,
         UPDATED_BY,
         ACTIVITY,
         MGT_SYSTEM)
        SELECT EMPID,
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
               JOIN_COMPANY_DATE,
               OUTER_WORK_YEAR,
               WORK_AREA,
               JOIN_BLOC_DATE,
               EMP_TP,
               FSE_YN,
               ID_CARD_NO,
               JOB_FAM,
               JOB_GR,
               JOB_TITLE_CD,
               PROB_STRT_DATE,
               SHIFT_GR,
               SHIFT_NO,
               COMM_YN,
               INSRAREA_ID,
               PART_TIME_YN,
               PAY_AREA_CD,
               PROD_TP,
               PROMTR_TP,
               PROMTR_WORK_TP,
               STAR_TP,
               YY_VAC_STD_DATE,
               MANUAL_NUM,
               EMP_OFFICE,
               WHETHER_COMMUNIST,
               WHETHER_THE_UNION_MEMBERS,
               BEFORE_END_PROBATION_DATE,
               DATE_RETIRE,
               EVS_TYPE_CODE,
               ASSIGNMENT_CATEGORY,
               INSRAREA_ID_INS,
               CREATE_DATE,
               CREATED_BY,
               UPDATE_DATE,
               UPDATED_BY,
               ACTIVITY,
               MGT_SYSTEM
          FROM HR_EMPLOYEE
         WHERE PERSON_ID NOT IN (
               SELECT PERSON_ID FROM HR_EMPLOYEE_FOR_CAL
         ) AND CREATE_DATE > SYSDATE -1;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_EMPLOYEE_FOR_CAL 失败!' || SQLCODE || SQLERRM);
  END;

  /* 删除人员工资相关的基本信息 */
  BEGIN
    UPDATE HR_EMPLOYEE A
       SET ACTIVITY      = 0,
           A.UPDATE_DATE = SYSDATE,
           A.UPDATED_BY  = 'GERP',
           A.EMP_OFFICE  = 15120,
           A.STATUS_CODE = 1375,
           A.DATE_LEFT   = DATE_RETIRE
     WHERE (A.EMPID, A.CPNY_ID) IN
           (SELECT EMPLOYEE_NUMBER, SUBSIDIARY_CODE
              FROM XGINF_EMP_MASTER_IF
             WHERE HEADER = 'D'
               AND TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMPLOYEE 失败!' || SQLCODE || SQLERRM);
  END;

  --修改营业员评价状态
  BEGIN
    UPDATE HR_EMPLOYEE HRE
       SET HRE.EVS_TYPE_CODE =
           (SELECT A.DESCRIPTION
              FROM SY_CODE A
             WHERE A.CODE_NO = HRE.EMP_TYPE_CODE
               AND A.PARENT_CODE_NO = '1368')
     WHERE EXISTS (SELECT 1
              FROM HR_JOB_TYPE_SETUP A
             WHERE A.JOBTYPE_NO = HRE.EMP_TYPE_CODE
               AND A.JOBTYPE_GROUP_NO = '211812')
       AND NOT EXISTS (SELECT 1
              FROM HR_PERSONAL_INFO A
             WHERE HRE.PERSON_ID = A.PERSON_ID);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE(SQLCODE || SQLERRM);
  END;

  BEGIN
    /* 修改人员工资相关的基本信息 */
    UPDATE HR_EMP_PA_INFO A
       SET (BANK_ID,
            CARD_NO,
            CARD_NAME,
            UPDATE_DATE,
            UPDATED_BY,
            ANSAL,
            BASE_PAY,
            EXPNS_BANK_ACCT_NO,
            EXPNS_BANK_BRNCH_NM,
            EXPNS_BANK_CD,
            PAY_GRADE,
            PAY_STEP,
            PAYMNT_TERM,
            PAYMNT_TP,
            VARB_PAY,
            PROB_PAY_RAT) =
           (SELECT BANK_CODE,
                   ACCOUNT_NUMBER,
                   BANK_NAME,
                   SYSDATE,
                   'GERP',
                   SALARY_ANNUAL,
                   BASE_SALARY_MONTH,
                   EXPENSE_ACCOUNT_NUMBER,
                   EXPENSE_BANK_NAME,
                   EXPENSE_BANK_CODE,
                   PAY_GRADE,
                   B.PAY_STEP,
                   PAY_STRUCTURE,
                   PAYMENT_TYPE,
                   VARIABLE_SALARY_MONTH,
                   /*DECODE(SIGN(PROBATION_PAY_RATE - 1),
                            1,
                            1,
                            PROBATION_PAY_RATE)*/
                   (CASE WHEN REPLACE(PROBATION_PAY_RATE,'%','') >1 AND REPLACE(PROBATION_PAY_RATE,'%','') < 2 THEN
											   1
											 WHEN REPLACE(PROBATION_PAY_RATE,'%','') >= 2 THEN
												 TO_NUMBER(REPLACE(PROBATION_PAY_RATE,'%',''))/100
											 WHEN REPLACE(PROBATION_PAY_RATE,'%','') >= 0 AND REPLACE(PROBATION_PAY_RATE,'%','') <= 1 THEN
												TO_NUMBER(REPLACE(PROBATION_PAY_RATE,'%',''))
											 ELSE
												 TO_NUMBER(PROBATION_PAY_RATE)
										  END)
              FROM XGINF_EMP_MASTER_IF B, HR_EMPLOYEE C
             WHERE B.EMPLOYEE_NUMBER = C.EMPID
               AND B.SUBSIDIARY_CODE = C.Cpny_Id
               AND A.PERSON_ID = C.PERSON_ID)
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
                            WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
                              AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
                              AND XG.HEADER = 'U'
                              AND TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMP_PA_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  /* 新增人员工资相关的基本信息 */
  BEGIN
    INSERT INTO HR_EMP_PA_INFO
      (PERSON_ID,
       BANK_ID,
       CARD_NO,
       CARD_NAME,
       CALC_FLAG,
       ACTIVITY,
       CREATE_DATE,
       CREATED_BY,
       IS_CALC_FLAG,
       BN_CALC_FLAG,
       ANSAL,
       BASE_PAY,
       EXPNS_BANK_ACCT_NO,
       EXPNS_BANK_BRNCH_NM,
       EXPNS_BANK_CD,
       PAY_GRADE,
       PAY_STEP,
       PAYMNT_TERM,
       PAYMNT_TP,
       VARB_PAY,
       PROB_PAY_RAT,
       IF_PAYMENT_RENT)
      SELECT HR.PERSON_ID,
             BANK_CODE,
             ACCOUNT_NUMBER,
             BANK_NAME,
             'Y',
             1,
             SYSDATE,
             'GERP',
             'Y',
             'Y',
             SALARY_ANNUAL,
             BASE_SALARY_MONTH,
             EXPENSE_ACCOUNT_NUMBER,
             EXPENSE_BANK_NAME,
             EXPENSE_BANK_CODE,
             PAY_GRADE,
             XG.PAY_STEP,
             PAY_STRUCTURE,
             PAYMENT_TYPE,
             VARIABLE_SALARY_MONTH,
                   /*DECODE(SIGN(PROBATION_PAY_RATE - 1),
                            1,
                            1,
                            PROBATION_PAY_RATE)*/
                   (CASE WHEN REPLACE(PROBATION_PAY_RATE,'%','') >1 AND REPLACE(PROBATION_PAY_RATE,'%','') < 2 THEN
											   1
											 WHEN REPLACE(PROBATION_PAY_RATE,'%','') >= 2 THEN
												 TO_NUMBER(REPLACE(PROBATION_PAY_RATE,'%',''))/100
											 WHEN REPLACE(PROBATION_PAY_RATE,'%','') >= 0 AND REPLACE(PROBATION_PAY_RATE,'%','') <= 1 THEN
												TO_NUMBER(REPLACE(PROBATION_PAY_RATE,'%',''))
											 ELSE
												 TO_NUMBER(PROBATION_PAY_RATE)
										  END),
            DECODE(XG.SUBSIDIARY_CODE,'LGECH',DECODE(DECODE(SUBSTR(XG.FSE_YN, 1, 1), 'Y', 'Y', 'N'),
                    'Y',
                    'E',
                    ''),'')
        FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
       WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
         AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
         AND HEADER IN ('I', 'U')
         AND XG.TRANSFER_FLAG = '0'
         AND HR.PERSON_ID NOT IN (SELECT PERSON_ID FROM HR_EMP_PA_INFO);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_EMP_PA_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  /* 删除人员工资基本信息 */
  BEGIN
    UPDATE HR_EMP_PA_INFO A
       SET ACTIVITY = 0, A.UPDATE_DATE = SYSDATE, A.UPDATED_BY = 'GERP'
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
                            WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
                              AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
                              AND XG.HEADER = 'D'
                              AND XG.TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMP_PA_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /* 修改人员基本信息 */
    UPDATE HR_PERSONAL_INFO A
       SET (EMAIL, SEXCODE, UPDATE_DATE, UPDATED_BY) =
           (SELECT EMAIL, GENDER, SYSDATE, 'GERP'
              FROM XGINF_EMP_MASTER_IF B, HR_EMPLOYEE C
             WHERE B.EMPLOYEE_NUMBER = C.EMPID
               AND B.SUBSIDIARY_CODE = C.Cpny_Id
               AND A.PERSON_ID = C.PERSON_ID)
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
                            WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
                              AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
                              AND XG.HEADER = 'U'
                              AND XG.TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_PERSONAL_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  /* 新增人员基本信息 */
  BEGIN
    INSERT INTO HR_PERSONAL_INFO
      (PERSON_ID,NATIONALITY_CODE, EMAIL, SEXCODE, ACTIVITY, CREATE_DATE, CREATED_BY)
      SELECT HR.PERSON_ID,'CHI', EMAIL, GENDER, 1, SYSDATE, 'GERP'
        FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
       WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
         AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
         AND HEADER IN ('I', 'U')
         AND XG.TRANSFER_FLAG = '0'
         AND HR.PERSON_ID NOT IN (SELECT PERSON_ID FROM HR_PERSONAL_INFO);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_PERSONAL_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  /* 删除人员基本信息 */
  BEGIN
    UPDATE HR_PERSONAL_INFO A
       SET ACTIVITY = 0, A.UPDATE_DATE = SYSDATE, A.UPDATED_BY = 'GERP'
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XGINF_EMP_MASTER_IF XG, HR_EMPLOYEE HR
                            WHERE XG.EMPLOYEE_NUMBER = HR.EMPID
                              AND XG.SUBSIDIARY_CODE = HR.CPNY_ID
                              AND XG.HEADER = 'D'
                              AND XG.TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_PERSONAL_INFO 失败!' || SQLCODE || SQLERRM);
  END;

  /* 新增人员登录信息 */
  BEGIN
    INSERT INTO SY_USER
      (USER_NO,
       PERSON_ID,
       CPNY_ID,
       USER_NAME,
       PASSWORD,
       special_param,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY)
      SELECT SY_USER_SEQ.NEXTVAL,
             HR.PERSON_ID,
             HR.CPNY_ID,
             HR.EMPID,
             GET_RANDOM_PWD() ,
             'general',
             SYSDATE,
             'GERP',
             1
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID NOT IN (SELECT PERSON_ID FROM SY_USER);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT SY_USER 失败!' || SQLCODE || SQLERRM);
  END;

  /* 新增人员登录权限信息 */
	--comment in 2014.11.28
  BEGIN

  INSERT INTO SY_USER_RELATION
    (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
     SELECT USER_NO,
        (SELECT A.ROLE_GROUP_NO
           FROM SY_ROLE_GROUP A
          WHERE A.ROLE_GROUP_ID = '218729'
            AND A.CPNY_ID = HR.CPNY_ID),
        SYSDATE,
        'GERP',
        1
   FROM SY_USER SY, HR_EMPLOYEE HR
  WHERE SY.PERSON_ID = HR.PERSON_ID
    AND NOT EXISTS
  (SELECT USER_NO FROM SY_USER_RELATION WHERE USER_NO = SY.USER_NO)
    AND HR.CPNY_ID NOT IN ('LGERD', 'LGESH', 'LGENP')
		;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT SY_USER 失败!' || SQLCODE || SQLERRM);
  END;

  /* 新增HR_CHANGE_STATUS信息
  BEGIN
    INSERT INTO HR_CHANGE_STATUS HRC
      (PERSON_ID, START_DATE, STATUS_CODE)
      SELECT HR.PERSON_ID, HR.DATE_STARTED, STATUS_CODE
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID NOT IN (SELECT PERSON_ID FROM HR_CHANGE_STATUS);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_CHANGE_STATUS 失败!');
  END;*/

	/*删除HR_EMPLOYEE里存在的备份的人员 */
	DELETE FROM HR_EMPLOYEE_HIST
   WHERE (CPNY_ID, EMPID) IN
	 (SELECT CPNY_ID, EMPID FROM HR_EMPLOYEE);

  IF OUT_STR = '操作成功' THEN
    UPDATE XGINF_EMP_MASTER_IF
       SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
    COMMIT;
  END IF;

  /***************************
       XGINF_PERSON_INFO_IF
       人员辅助信息接口
  ****************************/
  SELECT COUNT(1)
    INTO V_RET
    FROM XGINF_PERSON_INFO_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
    --RETURN;
  END IF;

  BEGIN
    UPDATE XGINF_PERSON_INFO_IF
       SET TRANSFER_FLAG = '0'
     WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

		/* 部分临时职人员不需要更新 */
	/*UPDATE XGINF_PERSON_INFO_IF A
     SET TRANSFER_FLAG = 'Y',
		     TRANSFER_DATE = SYSDATE
   WHERE TRANSFER_FLAG = '0'
	   AND EXISTS
		     (SELECT 'X'
				    FROM TEMP_EMP_EXTRA
					 WHERE CPNY_ID = A.SUBSIDIARY_CODE
					   AND EMPID = A.EMPLOYEE_NUMBER);*/

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*修改id_card_no*/
    UPDATE HR_EMPLOYEE HR
       SET (ID_CARD_NO, UPDATE_DATE, UPDATED_BY) =
           (SELECT IDCARD_NUMBER, SYSDATE, 'GERP'
              FROM XGINF_PERSON_INFO_IF XX
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID)
     WHERE (HR.CPNY_ID, HR.EMPID) IN
           (SELECT SUBSIDIARY_CODE, EMPLOYEE_NUMBER
              FROM XGINF_PERSON_INFO_IF
             WHERE TRANSFER_FLAG = '0'
               AND HEADER IN ('U', 'I'));

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMPLOYEE 2 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /*修改员工基本信息*/
    UPDATE HR_PERSONAL_INFO HRE
       SET (DOB,
            RELIGION_CODE,
            NATIONALITY_CODE,
            --BORNPLACE_CODE,
            --POLITY_CODE,
            WEDD_DATE,
            IDCARD_NO,
            REG_TYPE_CODE,
            REG_PLACE,
            HOME_ADDRESS,
            POSTALCODE,
            HOME_PHONE,
            OFFICE_PHONE,
            CELLPHONE,
            FINAL_DEGREE_CODE,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT BIRTHDAY,
                   RELIGION,
                   DECODE(SUBSTR(NATIONALITY,1,4),'GHRS','CHI',NVL(NATIONALITY,'CHI')),
                   WEDDINGDATE,
                   SOCIAL_SECURITY_ID,
                   HUKOU,
                   BORN_ADDRESS_LINE,
                   CURRENT_ADDRESS_LINE,
                   CURRENT_ADDRESS_POSTAL,
                   HOME_TEL,
                   OFFICE_TEL,
                   MOBILE_NUMBER,
                   ATTRIBUTE1,
                   SYSDATE,
                   'GERP'
              FROM XGINF_PERSON_INFO_IF XX, HR_EMPLOYEE HR
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND HR.PERSON_ID = HRE.PERSON_ID)
     WHERE (HRE.PERSON_ID) IN
           (SELECT HR.PERSON_ID
              FROM XGINF_PERSON_INFO_IF XX, HR_EMPLOYEE HR
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND XX.TRANSFER_FLAG = '0'
               AND XX.HEADER IN ('U', 'I'));

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_PERSONAL_INFO 2 失败!' || SQLCODE || SQLERRM);
  END;

  BEGIN
    /*试用期结束更新人员状态*/
    UPDATE HR_EMPLOYEE HRE
       SET STATUS_CODE = '14891',
           UPDATE_DATE = SYSDATE,
           UPDATED_BY  = 'GERP'
     WHERE HRE.STATUS_CODE = '1374'
       AND HRE.EMP_OFFICE <> '15120'
       AND HRE.BEFORE_END_PROBATION_DATE < SYSDATE;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('试用期结束更新人员状态 失败!' || SQLCODE || SQLERRM);
  END;

  IF OUT_STR = '操作成功' THEN
    UPDATE XGINF_PERSON_INFO_IF
       SET TRANSFER_FLAG = 'Y', TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
      --人员信息同步完 同步其他信息
      SY_SYNC_EMP_SHIFT_INFO;
      SY_SYNC_ALLOWANCE_INFO;
      SY_SYNC_ASSIGNMENT_INFO;
      SY_SYNC_EDUCATION_INFO;
      SY_SYNC_FAMILY_INFO;
    COMMIT;
  END IF;

end SY_SYNC_EMP_MASTER_INFO;
/

