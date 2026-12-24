CREATE OR REPLACE PROCEDURE "SY_CONV_EMP_MASTER_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(50);

begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM CONV_EMPLOYEE
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N'
     AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD');

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
  END IF;

  UPDATE CONV_EMPLOYEE
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N'
	   AND CPNY_ID NOT IN ('LGECH','LGEND','LGEHZ','LGEHN','LGEKS','LGEPN','LGEQD','LGESY','LGEYT','LGETA','LGEQA','LGEQH')
     AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD');

  BEGIN
    /* 修改人员基本信息 */
    UPDATE HR_EMPLOYEE A
       SET (
           LOCAL_NAME,
           EMP_TYPE_CODE,
            EMP_TYPE_START_DATE,
            INSRAREA_ID,
            INSRAREA_ID_INS,
            YY_VAC_STD_DATE,
            PROD_TP,
            PROMTR_TP,
            STAR_TP,
            PART_TIME_YN,
            COMM_YN,
            EVS_TYPE_CODE,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT
                        LOCAL_NAME,
                        CASE WHEN B.PROMTR_TP = 'LG现场督导' THEN
                        '300000'
                   ELSE
                        GET_CODE_NO_BY_NAME(TRIM(B.EMP_TYPE_CODE), 1368)
                   END,
               CASE WHEN B.EMP_TYPE_CODE IS NOT NULL THEN
                 DECODE (B.EMP_TYPE_START_DATE,NULL,TO_DATE('20140101','YYYYMMDD'),B.EMP_TYPE_START_DATE)
               ELSE
                 B.EMP_TYPE_START_DATE
               END,
               DECODE(B.CPNY_ID,
                        'LGEYT',NVL(GET_CODE_NO_BY_NAME(B.INSRAREA_ID, 216736),A.INSRAREA_ID),
                        GET_CODE_NO_BY_NAME(B.INSRAREA_ID, 216736)),
               DECODE(B.CPNY_ID,
                        'LGEYT',NVL(GET_CODE_NO_BY_NAME(B.INSRAREA_ID_INS, 216736),A.INSRAREA_ID_INS),
                        GET_CODE_NO_BY_NAME(B.INSRAREA_ID_INS, 216736)),
               YY_VAC_STD_DATE,
               B.PROD_TP,
               GET_CODE_NO_BY_NAME(DECODE(B.PROMTR_TP,'LG所属','LG促销员',B.PROMTR_TP), 211837),
               STAR_TP,
               GET_CODE_NO_BY_NAME(B.PART_TIME_YN, 123224),
               GET_CODE_NO_BY_NAME(B.COMM_YN, 123224),
               (SELECT A.DESCRIPTION
                  FROM SY_CODE A, SY_GLOBAL_NAME B
                 WHERE A.CODE_NO = B.NO
                   AND B.LANGUAGE = 'zh'
                   AND B.CONTENT = B.EVS_TYPE_CODE
                   AND A.PARENT_CODE_NO = '14895'),
               SYSDATE,
               'CHRS'
              FROM CONV_EMPLOYEE B
             WHERE A.EMPID = B.EMPID
               AND A.CPNY_ID = B.CPNY_ID
               AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'))
     WHERE EXISTS
           (SELECT 1
              FROM CONV_EMPLOYEE C
             WHERE A.EMPID = C.EMPID
               AND A.CPNY_ID = C.CPNY_ID
               AND TRANSFER_FLAG = '0'
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'));
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMPLOYEE 失败!' + SQLERRM);
  END;

  BEGIN
    /* 修改人员基本信息 */
    INSERT INTO HR_EMPLOYEE A
       (   EMPID,
           LOCAL_NAME,
           CPNY_ID,
           PERSON_ID,
           EMP_TYPE_CODE,
            EMP_TYPE_START_DATE,
            INSRAREA_ID,
            INSRAREA_ID_INS,
            YY_VAC_STD_DATE,
            PROD_TP,
            PROMTR_TP,
            STAR_TP,
            PART_TIME_YN,
            COMM_YN,
            EVS_TYPE_CODE,
            CREATE_DATE,
            CREATED_BY,
            MGT_SYSTEM,
            POSITION_NO,
            DUTY_NO,
            DATE_STARTED,
            JOIN_COMPANY_DATE,
            JOIN_BLOC_DATE,
            EMP_TP,
            FSE_YN,
            JOB_FAM,
            JOB_GR,
            JOB_TITLE_CD,
            ACTIVITY
             )
           (SELECT EMPID,
                   LOCAL_NAME,
                   CPNY_ID,
                   HR_PERSON_ID_SEQ.NEXTVAL,
                   CASE WHEN B.PROMTR_TP = 'LG现场督导' THEN
                        '300000'
                   ELSE
                        GET_CODE_NO_BY_NAME(TRIM(B.EMP_TYPE_CODE), 1368)
                   END,
               CASE WHEN B.EMP_TYPE_CODE IS NOT NULL THEN
                 DECODE (B.EMP_TYPE_START_DATE,NULL,TO_DATE('20140101','YYYYMMDD'),B.EMP_TYPE_START_DATE)
               ELSE
                 B.EMP_TYPE_START_DATE
               END,
               GET_CODE_NO_BY_NAME(B.INSRAREA_ID, 216736),
               GET_CODE_NO_BY_NAME(B.INSRAREA_ID_INS, 216736),
               YY_VAC_STD_DATE,
               B.PROD_TP,
               GET_CODE_NO_BY_NAME(DECODE(B.PROMTR_TP,'LG所属','LG促销员',B.PROMTR_TP), 211837),
               STAR_TP,
               GET_CODE_NO_BY_NAME(B.PART_TIME_YN, 123224),
               GET_CODE_NO_BY_NAME(B.COMM_YN, 123224),
               (SELECT A.DESCRIPTION
                  FROM SY_CODE A, SY_GLOBAL_NAME B
                 WHERE A.CODE_NO = B.NO
                   AND B.LANGUAGE = 'zh'
                   AND B.CONTENT = B.EVS_TYPE_CODE
                   AND A.PARENT_CODE_NO = '14895'),
               SYSDATE,
               'CHRS',
               SYSTEM_FLAG,
               POSITION_NO,
                DUTY_NO,
                DATE_STARTED,
                DATE_STARTED,
                DATE_STARTED_LGE,
                EMP_TP,
                FSE_YN,
                JOB_FAM,
                JOB_GR,
                JOB_TITLE_CD,
                1
              FROM CONV_EMPLOYEE B
             WHERE (B.EMPID,B.CPNY_ID) NOT IN (
                   SELECT EMPID,CPNY_ID FROM HR_EMPLOYEE
             ) AND TRANSFER_FLAG = '0'
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'));
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('insert HR_EMPLOYEE 失败!' + SQLERRM);
  END;

  BEGIN
    /* 修改人员工资相关的基本信息 */
     UPDATE /*+ INDEX(A PK_HR_EMP_PA_INFO) */ HR_EMP_PA_INFO A
				SET (LOVE_FUND_PAYMENT_TYPE,
						 IF_PAYMENT_RENT,
						 IF_PAYMENT_MEDICAL,
						 IF_PAYMENT_EDUCATION,
						 A.PROB_PAY_RAT,
						 A.CALC_FLAG,
						 UPDATE_DATE,
						 UPDATED_BY) =
						(SELECT /*+ INDEX(B PK_CONV_EMPLOYEE) */
							GET_CODE_NO_BY_NAME(B.LOVE_FUND_PAYMENT_TYPE, 211654),
							DECODE(B.IF_PAYMENT_RENT, '个人', 'E', '公司', 'C'),
							GET_CODE_NO_BY_NAME(B.IF_PAYMENT_MEDICAL, 123224),
							GET_CODE_NO_BY_NAME(B.IF_PAYMENT_EDUCATION, 123224),
							B.PROB_RATIO,
							DECODE(B.CPNY_ID,'LGETA',A.CALC_FLAG,B.SALARY_CALC_FLAG),
							SYSDATE,
							'CHRS'
							 FROM CONV_EMPLOYEE B
							WHERE B.CPNY_ID = GET_CPNY_ID(A.PERSON_ID)
								AND B.EMPID = GET_EMPID(A.PERSON_ID)
								AND B.YYYYMMDD = TO_CHAR(SYSDATE - 1, 'YYYYMMDD'))
			WHERE PERSON_ID IN
						(SELECT /*+ INDEX(C PK_CONV_EMPLOYEE) */
							      D.PERSON_ID
							 FROM CONV_EMPLOYEE C, HR_EMPLOYEE D
							WHERE C.EMPID = D.EMPID
								AND C.CPNY_ID = D.CPNY_ID
								AND A.PERSON_ID = D.PERSON_ID
								AND C.TRANSFER_FLAG = '0'
								AND YYYYMMDD = TO_CHAR(SYSDATE - 1, 'YYYYMMDD'));

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMP_PA_INFO 失败!' + SQLERRM);
  END;

  BEGIN
    /* 修改人员工资相关的基本信息 */
    INSERT INTO HR_EMP_PA_INFO A
        (  PERSON_ID,
           LOVE_FUND_PAYMENT_TYPE,
            IF_PAYMENT_RENT,
            IF_PAYMENT_MEDICAL,
            IF_PAYMENT_EDUCATION,
            a.prob_pay_rat,
            a.calc_flag,
            CREATE_DATE,
            CREATED_BY)
           (SELECT E.PERSON_ID,
                GET_CODE_NO_BY_NAME(B.LOVE_FUND_PAYMENT_TYPE, 211654),
               decode(b.if_payment_rent,'个人','E','公司','C'),
               GET_CODE_NO_BY_NAME(B.IF_PAYMENT_MEDICAL, 123224),
               GET_CODE_NO_BY_NAME(B.IF_PAYMENT_EDUCATION, 123224),
               b.prob_ratio,
               B.SALARY_CALC_FLAG,
               SYSDATE,
               'CHRS'
              FROM CONV_EMPLOYEE B,
                   HR_EMPLOYEE E
             WHERE E.EMPID = B.EMPID
               AND E.CPNY_ID = B.CPNY_ID
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD')
             AND B.TRANSFER_FLAG = '0'
             AND PERSON_ID NOT IN (
                 SELECT PERSON_ID FROM HR_EMP_PA_INFO
             ));
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_EMP_PA_INFO 失败!' + SQLERRM);
  END;

  BEGIN
    /* 修改人员基本信息 */
    UPDATE HR_EMPLOYEE A
       SET (DATE_LEFT,
            STATUS_CODE,
            EMP_OFFICE,
            DEPTNO,
            PROB_STRT_DATE,
            END_PROBATION_DATE,
            BEFORE_END_PROBATION_DATE,
            SHIFT_NO,
            ID_CARD_NO,
            JOIN_COMPANY_DATE,
            JOIN_BLOC_DATE,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT DATE_LEFT,
               CASE
                 WHEN SYSDATE <= PROB_END_DATE AND
                      SYSDATE >= PROB_START_DATE AND
                      SUBSTR(STATUS, 1, 1) = 'E' THEN
                  '1374'
                 ELSE
                  DECODE(SUBSTR(STATUS, 1, 1),
                         'W',
                         '14891',
                         'R',
                         '1375',
                         '1377')
               END,
               DECODE(SUBSTR(STATUS, 1, 1),
                      'W',
                      '15119',
                      'R',
                      '15120',
                      '123450'),
               DEPTNO,
               PROB_START_DATE,
               PROB_END_DATE,
               PROB_END_DATE + 1,
               SHIFT_NO,
               IDCARD_NO,
               DATE_STARTED,
               DATE_STARTED,
               SYSDATE,
               'CHRS'
              FROM CONV_EMPLOYEE B
             WHERE B.EMPID = A.EMPID
               AND B.CPNY_ID = A.CPNY_ID
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'))
     WHERE EXISTS (SELECT 1
              FROM CONV_EMPLOYEE C
             WHERE A.EMPID = C.EMPID
               AND A.CPNY_ID = C.CPNY_ID
               AND TRANSFER_FLAG = '0'
               AND SYSTEM_FLAG = 'C'
               AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD')
            /* UNION
             SELECT 1
						   FROM TEMP_EMP_EXTRA TEMP
							WHERE A.EMPID = TEMP.EMPID
               AND A.CPNY_ID = TEMP.CPNY_ID
               AND TEMP.CPNY_ID = 'LGETA'*/
             );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMPLOYEE 失败!' + SQLERRM);
  END;

  BEGIN
    /*修改员工基本信息*/
    UPDATE HR_PERSONAL_INFO A
       SET (IDCARD_NO,
            DOB,
            EMAIL,
            SEXCODE,
            NATIONALITY_CODE,
            HOME_PHONE,
            OFFICE_PHONE,
            CELLPHONE,
            FINAL_DEGREE_CODE,
            FINAL_SCHOOL,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT  B.ID_CARD_NO,
                    DOB,
                    EMAIL,
                    SEXCODE,
                    DECODE(SUBSTR(NATIONALITY_CODE,1,4),'GHRS','CHI',NVL(NATIONALITY_CODE,'CHI')),
                    HOME_PHONE,
                    OFFICE_PHONE,
                    CELLPHONE,
                    FINAL_DEGREE_CODE,
                    FINAL_SCHOOL,
                    SYSDATE,
                    'CERP'
              FROM CONV_EMPLOYEE B
             WHERE B.CPNY_ID = GET_CPNY_ID(A.PERSON_ID)
							 AND B.EMPID = GET_EMPID(A.PERSON_ID)
               AND B.YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'))
     WHERE EXISTS (SELECT 1
              FROM CONV_EMPLOYEE C,
                   HR_EMPLOYEE D
             WHERE C.EMPID = D.EMPID
               AND C.CPNY_ID = D.CPNY_ID
               AND A.PERSON_ID = D.PERSON_ID
               AND TRANSFER_FLAG = '0'
               AND SYSTEM_FLAG = 'C'
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD')
            /* UNION
             SELECT 1 FROM TEMP_EMP_EXTRA TEMP,
                   HR_EMPLOYEE D
              WHERE D.EMPID = TEMP.EMPID
               AND D.CPNY_ID = TEMP.CPNY_ID
               AND A.PERSON_ID = D.PERSON_ID
               AND TEMP.CPNY_ID = 'LGETA'*/
             );

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_PERSONAL_INFO 2 失败!' + SQLERRM);
  END;

  BEGIN
    /*修改员工基本信息*/
    INSERT INTO HR_PERSONAL_INFO A
        (  PERSON_ID,
           IDCARD_NO,
            DOB,
            EMAIL,
            SEXCODE,
            NATIONALITY_CODE,
            HOME_PHONE,
            OFFICE_PHONE,
            CELLPHONE,
            FINAL_DEGREE_CODE,
            FINAL_SCHOOL,
            CREATE_DATE,
            CREATED_BY)
           (SELECT  E.PERSON_ID,
                   B.ID_CARD_NO,
                    DOB,
                    EMAIL,
                    SEXCODE,
                    DECODE(SUBSTR(NATIONALITY_CODE,1,4),'GHRS','CHI',NVL(NATIONALITY_CODE,'CHI')),
                    HOME_PHONE,
                    OFFICE_PHONE,
                    CELLPHONE,
                    FINAL_DEGREE_CODE,
                    FINAL_SCHOOL,
                    SYSDATE,
                    'CERP'
              FROM CONV_EMPLOYEE B,
                   HR_EMPLOYEE E
             WHERE E.EMPID = B.EMPID
               AND E.CPNY_ID = B.CPNY_ID
               AND TRANSFER_FLAG = '0'
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD')
             AND PERSON_ID NOT IN (
                 SELECT PERSON_ID FROM HR_PERSONAL_INFO
             ));
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_PERSONAL_INFO 2 失败!' + SQLERRM);
  END;

  BEGIN
    /* 修改人员工资相关的基本信息 */
    UPDATE HR_EMP_PA_INFO A
       SET (CARD_NAME,
            CARD_NO,
            ANSAL,
            BASE_PAY,
            EXPNS_BANK_ACCT_NO,
            EXPNS_BANK_BRNCH_NM,
            PAY_GRADE,
            PAY_STEP,
            PAYMNT_TERM,
            VARB_PAY,
            A.PROB_PAY_RAT,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT BANK_NAME,
                   CARD_NO,
                   ANSAL,
                   BASE_PAY,
                   EXPNS_BANK_ACCT_NO,
                   EXPNS_BANK_BRNCH_NM,
                   PAY_GRADE,
                   PAY_STEP,
                   PAYMNT_TERM,
                   VARB_PAY,
                   PROB_RATIO,
                   SYSDATE,
                   'CHRS'
              FROM CONV_EMPLOYEE B
             WHERE B.CPNY_ID = GET_CPNY_ID(A.PERSON_ID)
							 AND B.EMPID = GET_EMPID(A.PERSON_ID)
               AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD'))
     WHERE EXISTS (SELECT 1
              FROM CONV_EMPLOYEE C,
                   HR_EMPLOYEE D
             WHERE C.EMPID = D.EMPID
               AND C.CPNY_ID = D.CPNY_ID
               AND A.PERSON_ID = D.PERSON_ID
               AND TRANSFER_FLAG = '0'
               AND SYSTEM_FLAG = 'C'
             AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD')
             /*UNION
             SELECT 1 FROM TEMP_EMP_EXTRA TEMP,
                   HR_EMPLOYEE D
              WHERE D.EMPID = TEMP.EMPID
               AND D.CPNY_ID = TEMP.CPNY_ID
               AND A.PERSON_ID = D.PERSON_ID
               AND TEMP.CPNY_ID = 'LGETA'*/
             );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EMP_PA_INFO 失败!' + SQLERRM);
  END;

  IF OUT_STR = '操作成功' THEN
    UPDATE CONV_EMPLOYEE
       SET TRANSFER_FLAG = 'Y', TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0'
     AND YYYYMMDD = TO_CHAR(SYSDATE - 1,'YYYYMMDD');
    COMMIT;
  END IF;

end SY_CONV_EMP_MASTER_INFO;
/

