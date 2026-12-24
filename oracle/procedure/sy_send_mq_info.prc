CREATE OR REPLACE PROCEDURE "SY_SEND_MQ_INFO" IS

begin

  /* 向das发送id_card信息 */
  BEGIN
    INSERT INTO MQ_SND_ID_CARD
      (SUBSD_CD,
       EMPNO,
       ID_CARD_NO,
       RGST_DTIME,
       UPDT_DTIME,
       UPDT_USER,
       USE_YN,
       INTERFACE_FLAG,
       INTERFACE_DATE,
       INST_UPDT_FLAG)
      SELECT CPNY_ID,
             EMPID,
             ID_CARD_NO,
             TO_CHAR(UPDATE_DATE, 'YYYYMMDD'),
             TO_CHAR(UPDATE_DATE, 'YYYYMMDD'),
             'CHRS',
             DECODE(ACTIVITY, 1, 'Y', 'N'),
             'N',
             SYSDATE,
             'I'
        FROM HR_EMPLOYEE
       WHERE (CPNY_ID, EMPID, ID_CARD_NO) IN
             (SELECT CPNY_ID, EMPID, ID_CARD_NO
                FROM HR_EMPLOYEE
               WHERE ID_CARD_NO IS NOT NULL
                 AND EMP_OFFICE = '15119' --在职
              MINUS
              SELECT SUBSD_CD, EMPNO, ID_CARD_NO FROM MQ_SND_ID_CARD);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /* 向das发送考勤代码信息 */
  BEGIN
    UPDATE MQ_SND_ATT_CD MQ
       SET (CN_NM,
            EN_NM,
            MNT_UNIT,
            OLD_ATT_CD,
            RGST_DTIME,
            UPDT_DTIME,
            UPDT_USER,
            USE_YN,
            INTERFACE_FLAG,
            INTERFACE_DATE,
            INST_UPDT_FLAG) =
           (SELECT SY1.CONTENT,
                   SY2.CONTENT,
                   SUBSTR(ARP.UNIT, 1, 1),
                   NULL,
                   AR.CREATE_DATE,
                   AR.UPDATE_DATE,
                   AR.UPDATED_BY,
                   AR.ACTIVITY,
                   'N',
                   SYSDATE,
                   'U'
              FROM AR_ITEM        AR,
                   AR_ITEM_PARAM  ARP,
                   SY_GLOBAL_NAME SY1,
                   SY_GLOBAL_NAME SY2
             WHERE AR.ITEM_NO = ARP.ITEM_NO
               AND ARP.ITEM_NO = SY1.NO(+)
               AND SY1.LANGUAGE(+) = 'zh'
               AND ARP.ITEM_NO = SY2.NO(+)
               AND SY2.LANGUAGE(+) = 'en'
               AND ARP.CPNY_ID = MQ.SUBSD_CD
               AND AR.ITEM_ID = MQ.ATT_CD)
     WHERE (SUBSD_CD, ATT_CD) IN
           (SELECT C.CPNY_ID, A.ITEM_ID
              FROM AR_ITEM A, MQ_SND_ATT_CD B, AR_ITEM_PARAM C
             WHERE A.ITEM_NO = C.ITEM_NO
               AND B.SUBSD_CD = C.CPNY_ID
               AND A.ITEM_ID = B.ATT_CD
               AND (A.UPDATE_DATE >= B.INTERFACE_DATE OR
                   C.UPDATE_DATE >= B.INTERFACE_DATE));
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  BEGIN
    INSERT INTO MQ_SND_ATT_CD
      (SUBSD_CD,
       ATT_CD,
       CN_NM,
       EN_NM,
       MNT_UNIT,
       OLD_ATT_CD,
       RGST_DTIME,
       UPDT_DTIME,
       UPDT_USER,
       USE_YN,
       INTERFACE_FLAG,
       INTERFACE_DATE,
       INST_UPDT_FLAG)
      SELECT ARP.CPNY_ID,
             AR.ITEM_ID,
             SY1.CONTENT,
             SY2.CONTENT,
             SUBSTR(ARP.UNIT, 1, 1),
             NULL,
             ARP.CREATE_DATE,
             ARP.UPDATE_DATE,
             ARP.UPDATED_BY,
             AR.ACTIVITY,
             'N',
             SYSDATE,
             'I'
        FROM AR_ITEM        AR,
             AR_ITEM_PARAM  ARP,
             SY_GLOBAL_NAME SY1,
             SY_GLOBAL_NAME SY2
       WHERE AR.ITEM_NO = ARP.ITEM_NO
         AND ARP.ITEM_NO = SY1.NO(+)
         AND SY1.LANGUAGE(+) = 'zh'
         AND ARP.ITEM_NO = SY2.NO(+)
         AND SY2.LANGUAGE(+) = 'en'
         AND (CPNY_ID, ITEM_ID) IN
             (SELECT ARP.CPNY_ID SUBSD_CD, AR.ITEM_ID ATT_CD
                FROM AR_ITEM AR, AR_ITEM_PARAM ARP
               WHERE AR.ITEM_NO = ARP.ITEM_NO
              MINUS
              SELECT SUBSD_CD, ATT_CD FROM MQ_SND_ATT_CD);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /*向das发送假日数据*/
  BEGIN
    UPDATE MQ_SND_HOLDY MQ
       SET (HOLDY_TP,
            CN_NM,
            EN_NM,
            RGST_DTIME,
            UPDT_DTIME,
            UPDT_USER,
            USE_YN,
            INTERFACE_FLAG,
            INTERFACE_DATE,
            INST_UPDT_FLAG) =
           (SELECT DECODE(AR.TYPEID, 1441, 'ZHHH', 'ZHGH'),
                   SY.CONTENT,
                   SY1.CONTENT,
                   AR.CREATE_DATE,
                   AR.UPDATE_DATE,
                   AR.UPDATED_BY,
                   'Y',
                   'N',
                   SYSDATE,
                   'U'
              FROM AR_CALENDER    AR,
                   SY_GLOBAL_NAME SY,
                   SY_GLOBAL_NAME SY1,
                   HR_DEPARTMENT  HRD
             WHERE AR.TYPEID = SY.NO(+)
               AND SY.LANGUAGE(+) = 'zh'
               AND AR.TYPEID = SY1.NO(+)
               AND SY1.LANGUAGE(+) = 'EN'
               AND AR.CPNY_ID = HRD.CPNY_ID
               AND HRD.DEPT_LEVEL = 1
               AND AR.CPNY_ID = MQ.SUBSD_CD
               AND HRD.DEPTNO = MQ.ORG_ID
               AND TO_DATE(AR.DDATE, 'YYYYMMDD') = MQ.HOLDY_DATE)
     WHERE (SUBSD_CD, ORG_ID, HOLDY_DATE) IN
           ( SELECT AR.CPNY_ID, HRD.DEPTNO, TO_CHAR(AR.DDATE, 'YYYYMMDD')
                FROM AR_CALENDER AR, HR_DEPARTMENT HRD, MQ_SND_HOLDY B
                WHERE AR.CPNY_ID = HRD.CPNY_ID
                AND HRD.DEPT_LEVEL = 1
                AND AR.TYPEID in (1441, '1442')
                AND AR.CPNY_ID = B.SUBSD_CD
               AND TO_CHAR(AR.DDATE, 'YYYYMMDD') = B.HOLDY_DATE
               AND HRD.DEPTNO = B.ORG_ID
               AND AR.UPDATE_DATE >= B.INTERFACE_DATE);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  BEGIN
    INSERT INTO MQ_SND_HOLDY
      (SUBSD_CD,
       ORG_ID,
       HOLDY_DATE,
       HOLDY_TP,
       CN_NM,
       EN_NM,
       RGST_DTIME,
       UPDT_DTIME,
       UPDT_USER,
       USE_YN,
       INTERFACE_FLAG,
       INTERFACE_DATE,
       INST_UPDT_FLAG)
      SELECT AR.CPNY_ID,
             HRD.DEPTNO,
             TO_CHAR(AR.DDATE, 'YYYYMMDD'),
             DECODE(AR.TYPEID, 1441, 'ZHHH', 'ZHGH'),
             SY.CONTENT,
             SY1.CONTENT,
             AR.CREATE_DATE,
             AR.UPDATE_DATE,
             AR.UPDATED_BY,
             'Y',
             'N',
             SYSDATE,
             'I'
        FROM AR_CALENDER    AR,
             SY_GLOBAL_NAME SY,
             SY_GLOBAL_NAME SY1,
             HR_DEPARTMENT  HRD
       WHERE AR.TYPEID = SY.NO(+)
         AND SY.LANGUAGE(+) = 'zh'
         AND AR.TYPEID = SY1.NO(+)
         AND SY1.LANGUAGE(+) = 'en'
         AND AR.CPNY_ID = HRD.CPNY_ID
         AND HRD.DEPT_LEVEL = 1
         AND (AR.CPNY_ID, HRD.DEPTNO, TO_CHAR(AR.DDATE, 'YYYYMMDD')) IN
             (SELECT AR.CPNY_ID, HRD.DEPTNO, TO_CHAR(AR.DDATE, 'YYYYMMDD')
                FROM AR_CALENDER AR, HR_DEPARTMENT HRD
                WHERE AR.CPNY_ID = HRD.CPNY_ID
                AND HRD.DEPT_LEVEL = 1
                AND AR.TYPEID in (1441, '1442')
              MINUS
              SELECT SUBSD_CD, ORG_ID, HOLDY_DATE FROM MQ_SND_HOLDY);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;
  BEGIN
     UPDATE MQ_SND_HOLDY MQ
        SET USE_YN = 'N'
     WHERE (MQ.SUBSD_CD, MQ.ORG_ID, MQ.HOLDY_DATE)
           NOT IN (
           SELECT AR.CPNY_ID, HRD.DEPTNO, TO_CHAR(AR.DDATE, 'YYYYMMDD')
                FROM AR_CALENDER AR, HR_DEPARTMENT HRD
                WHERE AR.CPNY_ID = HRD.CPNY_ID
                AND HRD.DEPT_LEVEL = 1
                AND AR.TYPEID in (1441, '1442')
     );
  COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /* 向das发送法令信息 */
  BEGIN
    UPDATE MQ_SND_ASS MQ
       SET ( HEARER,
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
            ASSIGNMENT_START_DATE,
            UPDATE_DATE) =
           (SELECT F.HEADER,
             F.ASSIGNMENT_TYPE_1ST,
             F.ASSIGNMENT_TYPE_2ND,
             F.ASSIGNMENT_REASON,
             F.ORGANIZATION_ID,
             F.ORG_NAME_ENG,
             F.ORG_NAME_LOCAL,
             F.LOCATION_NAME,
             F.ACC_DIV_CODE,
             F.ACC_ORG_CODE,
             F.GRADE_TYPE,
             F.GRADE,
             F.GRADE_TITLE,
             F.GRADE_SENIORITY,
             F.TITLE_SENIORITY,
             F.JOB_FAMILY,
             F.JOB_GROUP,
             F.JOB_DETAIL,
             F.POSITION,
             F.SUPERVISOR,
             F.FSE_YN,
             F.ASSIGNMENT_CATEGORY,
             F.PAY_GRADE,
             F.PAY_STEP,
             F.PAY_STRUCTURE,
             F.ASSIGNMENT_START_DATE,
             SYSDATE
              FROM XGINF_ASSIGNMENT_IF F
             WHERE F.SUBSIDIARY_CODE = MQ.SUBSIDIARY_CODE
               AND F.ASSIGNMENT_START_DATE = MQ.ASSIGNMENT_START_DATE
               AND F.EMPLOYEE_NUMBER = MQ.EMPLOYEE_NUMBER
               AND F.ASSIGNMENT_ID = MQ.ASSIGNMENT_ID
               AND F.LAST_UPDATE_DATE >= MQ.MQ_INTERFACE_DATE)
     WHERE MQ.SUBSIDIARY_CODE IN ('LGECH', 'LGETA')
       AND (MQ.SUBSIDIARY_CODE, MQ.EMPLOYEE_NUMBER, MQ.ASSIGNMENT_START_DATE,
            MQ.ASSIGNMENT_ID) IN
           (SELECT T.SUBSIDIARY_CODE,
                   T.EMPLOYEE_NUMBER,
                   T.ASSIGNMENT_START_DATE,
                   T.ASSIGNMENT_ID
              FROM XGINF_ASSIGNMENT_IF T
             WHERE T.SUBSIDIARY_CODE IN ('LGECH', 'LGETA')
               AND T.SUBSIDIARY_CODE = MQ.SUBSIDIARY_CODE
               AND T.EMPLOYEE_NUMBER = MQ.EMPLOYEE_NUMBER
               AND T.ASSIGNMENT_ID = MQ.ASSIGNMENT_ID
               AND T.ASSIGNMENT_START_DATE = MQ.ASSIGNMENT_START_DATE
               AND T.LAST_UPDATE_DATE >= MQ.MQ_INTERFACE_DATE);
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  BEGIN
    INSERT INTO MQ_SND_ASS
      (SUBSIDIARY_CODE,
       HEARER,
       INTERFACE_CHECK_FLAG,
       INTERFACE_CHECK_DATE,
       MQ_INTERFACE_FLAG,
       MQ_INTERFACE_DATE,
       CREATE_DATE,
       USER_EMP,
       EMPLOYEE_NUMBER,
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
       ASSIGNMENT_START_DATE,
       UPDATE_DATE,
       WEDDINGDATE)
      SELECT F.SUBSIDIARY_CODE,
             F.HEADER,
             'N',
             SYSDATE,
             'N',
             SYSDATE,
             SYSDATE,
             'CHRS',
             F.EMPLOYEE_NUMBER,
             F.ASSIGNMENT_ID,
             F.ASSIGNMENT_TYPE_1ST,
             F.ASSIGNMENT_TYPE_2ND,
             F.ASSIGNMENT_REASON,
             F.ORGANIZATION_ID,
             F.ORG_NAME_ENG,
             F.ORG_NAME_LOCAL,
             F.LOCATION_NAME,
             F.ACC_DIV_CODE,
             F.ACC_ORG_CODE,
             F.GRADE_TYPE,
             F.GRADE,
             F.GRADE_TITLE,
             F.GRADE_SENIORITY,
             F.TITLE_SENIORITY,
             F.JOB_FAMILY,
             F.JOB_GROUP,
             F.JOB_DETAIL,
             F.POSITION,
             F.SUPERVISOR,
             F.FSE_YN,
             F.ASSIGNMENT_CATEGORY,
             F.PAY_GRADE,
             F.PAY_STEP,
             F.PAY_STRUCTURE,
             F.ASSIGNMENT_START_DATE,
             SYSDATE,
             I.WEDDINGDATE --LGETA法人要增加结婚纪念日的显示,LGEQH不用   20091216
        FROM XGINF_ASSIGNMENT_IF F, XGINF_PERSON_INFO_IF I
       WHERE F.SUBSIDIARY_CODE IN ('LGECH', 'LGETA')
         AND F.SUBSIDIARY_CODE = I.SUBSIDIARY_CODE(+)
         AND F.EMPLOYEE_NUMBER = I.EMPLOYEE_NUMBER(+)
         AND (F.SUBSIDIARY_CODE, F.EMPLOYEE_NUMBER, F.ASSIGNMENT_START_DATE,
              F.ASSIGNMENT_ID) IN
             (SELECT T.SUBSIDIARY_CODE,
                     T.EMPLOYEE_NUMBER,
                     T.ASSIGNMENT_START_DATE,
                     T.ASSIGNMENT_ID
                FROM XGINF_ASSIGNMENT_IF T
               WHERE T.SUBSIDIARY_CODE IN ('LGECH', 'LGETA')
              MINUS
              SELECT U.SUBSIDIARY_CODE,
                     U.EMPLOYEE_NUMBER,
                     U.ASSIGNMENT_START_DATE,
                     U.ASSIGNMENT_ID
                FROM MQ_SND_ASS U
               WHERE U.SUBSIDIARY_CODE IN ('LGECH', 'LGETA'));
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /*向das发送人事信息*/
  BEGIN
  UPDATE MQ_SND_EMP_MASTER MQ
    SET    (L_ABBR_NAME,
              L_FULL_NAME,
              E_ABBR_NAME,
              E_FULL_NAME,
              DIV_CD,
              DEPT_CD,
              DAS_DEPT_CD,
              DEPT_NM,
              OLD_EMPNO,
              ENTRANCE_TYPE,
              JOB_FLAG,
              PAY_GRADE,
              PAY_STEP,
              JOB_POSITION_CD,
              JOB_POSITION_NM,
              JOB_GRADE_CD,
              JOB_GRADE_NM,
              JOB_NAME_CD,
              JOB_NAME_NM,
              STATUS,
              FSE_YN,
              SCHOOL_CAREER,
              SCHOOL_NAME,
              SHIFT_NO,
              GENDER,
              BIRTHDAY,
              SSN,
              SWN,
              NATIONALITY,
              RACE,
              PARTY,
              HOUSING,
              TAXPAYER_CD,
              CURR_SIGN,
              SALARY_TYPE,
              BANK_CD,
              BANK_NM,
              BANK_ACCT,
              EXPENSE_ACCT,
              ZIP_CD,
              BORN_ADDR,
              CURRENT_ADDR1,
              CURRENT_ADDR2,
              CURRENT_ADDR3,
              PHONE_OFFICE,
              PHONE,
              PAGER,
              HANDPHONE,
              MAIL_ADDR,
              DATE_GROUP_HIRED,
              DATE_HIRED,
              DATE_PROB_CANCEL,
              DATE_RETIRED,
              DATE_WEDD,
              MARRIAGE_STS,
              APPROVAL_CAREER,
              HOMETOWN,
              GROWINGTOWN,
              RELIGION,
              HOBBY,
              TALENT,
              HEIGHT,
              WEIGHT,
              R_SIGHT,
              L_SIGHT,
              BLOOD_TYPE,
              COLOR_BLIND,
              ID_CARD,
              BASIC_PAY,
              RET_PAY_FLAG,
              RET_PAY_RATE,
              JOB_GRADE_CD_KOR,
              PENALTY_FLAG,
              PENALTY_RATE,
              CONTRACT_FLAG,
              LABOR_UNION_FLAG,
              WORK_AREA,
              CREATE_DATE,
              UPDATE_DATE,
              USER_EMP,
              INTERFACE_FLAG,
              INTERFACE_DATE,
              INST_UPDT_FLAG) =
           (SELECT EMP.LOCAL_NAME,
               EMP.LOCAL_NAME,
               EMP.ENGLISH_NAME,
               EMP.ENGLISH_NAME,
               ORG.ACC_DIV_CODE,
               ORG.ACC_ORG_CODE,
               EMP.DEPTNO,
               GET_DEPT_NAME(EMP.DEPTNO,'zh'),
               EMP.EMPID,
               'Y',
               EMP.EMP_TYPE_CODE,
               EMP_PA.PAY_GRADE,
               EMP_PA.PAY_STEP,
               SUBSTRB(EMP.POSITION_NO, 1, 60),
               SUBSTRB(EMP.POSITION_NO, 1, 100),
               SUBSTRB(EMP.JOB_TITLE_CD, 1, 60),
               SUBSTRB(EMP.JOB_TITLE_CD, 1, 100),
               SUBSTRB(EMP.DUTY_NO, 1, 60),
               SUBSTRB(EMP.DUTY_NO, 1, 100),
               EMP.TENU_STAT,
               EMP.FSE_YN,
               HRP.FINAL_DEGREE_CODE,
               '',
               SUBSTR(EMP.SHIFT_NO, 1, 6),
               HRP.SEXCODE,
               TO_DATE(HRP.DOB, 'YYYYMMDD'),
               SUBSTRB(HRP.IDCARD_NO, 1, 18),
               '',
               SUBSTRB(HRP.NATION_CODE, 1, 3),
               '',
               '',
               '',
               '',
               '',
               '',
               SUBSTR(get_global_name(EMP_PA.BANK_ID,'en'), 1, 4),
               EMP_PA.CARD_NAME,
               EMP_PA.CARD_NO,
               EMP_PA.EXPNS_BANK_ACCT_NO,
               '',
               HRP.IDCARD_ADDR,
               HRP.HOME_ADDRESS,
               '',
               '',
               HRP.OFFICE_PHONE,
               HRP.HOME_PHONE,
               ORG.MANAGER_EMP_ID,
               SUBSTR(HRP.CELLPHONE, 1, 13),
               HRP.EMAIL,
               TO_DATE(EMP.JOIN_BLOC_DATE, 'YYYYMMDD'),
               TO_DATE(EMP.DATE_STARTED, 'YYYYMMDD'),
               TO_DATE(EMP.END_PROBATION_DATE, 'YYYYMMDD'),
               TO_DATE(EMP.DATE_LEFT, 'YYYYMMDD'),
               TO_DATE(HRP.WEDD_DATE, 'YYYYMMDD'),
               '',
               0,
               '',
               '',
               HRP.RELIGION_CODE,
               '',
               '',
               HRP.HEIGHT,
               HRP.WEIGHT,
               '',
               '',
               get_global_name(HRP.BLOOD_TYPE,'zh'),
               '',
               EMP.ID_CARD_NO,
               EMP_PA.BASE_PAY,
               'Y',
               0,
               '',
               '',
               0,
               'Y',
               EMP.WHETHER_THE_UNION_MEMBERS,
               '',
               EMP.UPDATE_DATE,
               SYSDATE,
               EMP.UPDATED_BY,
               'N',
               SYSDATE,
               'U'
            FROM   HR_EMPLOYEE EMP,
               HR_PERSONAL_INFO HRP,
               HR_DEPARTMENT ORG,
               HR_EMP_PA_INFO EMP_PA
        WHERE  EMP.PERSON_ID = HRP.PERSON_ID
        AND    EMP.PERSON_ID = EMP_PA.PERSON_ID
        AND    EMP.DEPTNO = ORG.DEPTNO
        AND    EMP.CPNY_ID = MQ.COM_CD
        and    EMP.EMPID = MQ.EMPNO)
    WHERE  (COM_CD, EMPNO) IN
           (SELECT EMP.CPNY_ID, EMP.EMPID
            FROM   HR_EMPLOYEE EMP,
                   HR_PERSONAL_INFO HRP,
                   HR_DEPARTMENT ORG,
                   HR_EMP_PA_INFO EMP_PA,
                   MQ_SND_EMP_MASTER MQSND
            WHERE  EMP.CPNY_ID = MQSND.COM_CD
            AND    EMP.EMPID = MQSND.EMPNO
            AND    EMP.PERSON_ID = HRP.PERSON_ID
            AND    EMP.PERSON_ID = EMP_PA.PERSON_ID
            AND    EMP.DEPTNO = ORG.DEPTNO
            AND    MONTHS_BETWEEN(SYSDATE,
                                  TO_DATE(NVL(EMP.DATE_LEFT, '99991231'),
                                          'yyyymmdd')) < 3
            AND    (EMP.UPDATE_DATE >= MQSND.UPDATE_DATE OR
                  HRP.UPDATE_DATE >= MQSND.UPDATE_DATE OR
                  ORG.UPDATE_DATE >= MQSND.UPDATE_DATE OR
                  EMP_PA.UPDATE_DATE >= MQSND.UPDATE_DATE));
   COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  BEGIN
    INSERT INTO Mq_Snd_Emp_Master
        (COM_CD,
         EMPNO,
         L_ABBR_NAME,
         L_FULL_NAME,
         E_ABBR_NAME,
         E_FULL_NAME,
         DIV_CD,
         DEPT_CD,
         DAS_DEPT_CD,
         DEPT_NM,
         OLD_EMPNO,
         ENTRANCE_TYPE,
         JOB_FLAG,
         PAY_GRADE,
         PAY_STEP,
         JOB_POSITION_CD,
         JOB_POSITION_NM,
         JOB_GRADE_CD,
         JOB_GRADE_NM,
         JOB_NAME_CD,
         JOB_NAME_NM,
         STATUS,
         FSE_YN,
         SCHOOL_CAREER,
         SCHOOL_NAME,
         SHIFT_NO,
         GENDER,
         BIRTHDAY,
         SSN,
         SWN,
         NATIONALITY,
         RACE,
         PARTY,
         HOUSING,
         TAXPAYER_CD,
         CURR_SIGN,
         SALARY_TYPE,
         BANK_CD,
         BANK_NM,
         BANK_ACCT,
         EXPENSE_ACCT,
         ZIP_CD,
         BORN_ADDR,
         CURRENT_ADDR1,
         CURRENT_ADDR2,
         CURRENT_ADDR3,
         PHONE_OFFICE,
         PHONE,
         PAGER,
         HANDPHONE,
         MAIL_ADDR,
         DATE_GROUP_HIRED,
         DATE_HIRED,
         DATE_PROB_CANCEL,
         DATE_RETIRED,
         DATE_WEDD,
         MARRIAGE_STS,
         APPROVAL_CAREER,
         HOMETOWN,
         GROWINGTOWN,
         RELIGION,
         HOBBY,
         TALENT,
         HEIGHT,
         WEIGHT,
         R_SIGHT,
         L_SIGHT,
         BLOOD_TYPE,
         COLOR_BLIND,
         ID_CARD,
         BASIC_PAY,
         RET_PAY_FLAG,
         RET_PAY_RATE,
         JOB_GRADE_CD_KOR,
         PENALTY_FLAG,
         PENALTY_RATE,
         CONTRACT_FLAG,
         LABOR_UNION_FLAG,
         WORK_AREA,
         CREATE_DATE,
         UPDATE_DATE,
         USER_EMP,
         INTERFACE_FLAG,
         INTERFACE_DATE,
         INST_UPDT_FLAG)
        SELECT EMP.CPNY_ID,
               EMP.EMPID,
               EMP.LOCAL_NAME,
               EMP.LOCAL_NAME,
               EMP.ENGLISH_NAME,
               EMP.ENGLISH_NAME,
               ORG.ACC_DIV_CODE,
               ORG.ACC_ORG_CODE,
               EMP.DEPTNO,
               GET_DEPT_NAME(EMP.DEPTNO,'zh'),
               EMP.EMPID,
               'Y',
               EMP.EMP_TYPE_CODE,
               EMP_PA.PAY_GRADE,
               EMP_PA.PAY_STEP,
               SUBSTRB(EMP.POSITION_NO, 1, 60),
               SUBSTRB(EMP.POSITION_NO, 1, 100),
               SUBSTRB(EMP.JOB_TITLE_CD, 1, 60),
               SUBSTRB(EMP.JOB_TITLE_CD, 1, 100),
               SUBSTRB(EMP.DUTY_NO, 1, 60),
               SUBSTRB(EMP.DUTY_NO, 1, 100),
               EMP.TENU_STAT,
               EMP.FSE_YN,
               HRP.FINAL_DEGREE_CODE,
               '',
               SUBSTR(EMP.SHIFT_NO, 1, 6),
               HRP.SEXCODE,
               TO_DATE(HRP.DOB, 'YYYYMMDD'),
               SUBSTRB(HRP.IDCARD_NO, 1, 18),
               '',
               SUBSTRB(HRP.NATION_CODE, 1, 3),
               '',
               '',
               '',
               '',
               '',
               '',
               SUBSTR(get_global_name(EMP_PA.BANK_ID,'en'), 1, 4),
               EMP_PA.CARD_NAME,
               EMP_PA.CARD_NO,
               EMP_PA.EXPNS_BANK_ACCT_NO,
               '',
               HRP.IDCARD_ADDR,
               HRP.HOME_ADDRESS,
               '',
               '',
               HRP.OFFICE_PHONE,
               HRP.HOME_PHONE,
               ORG.MANAGER_EMP_ID,
               SUBSTR(HRP.CELLPHONE, 1, 13),
               HRP.EMAIL,
               TO_DATE(EMP.JOIN_BLOC_DATE, 'YYYYMMDD'),
               TO_DATE(EMP.DATE_STARTED, 'YYYYMMDD'),
               TO_DATE(EMP.END_PROBATION_DATE, 'YYYYMMDD'),
               TO_DATE(EMP.DATE_LEFT, 'YYYYMMDD'),
               TO_DATE(HRP.WEDD_DATE, 'YYYYMMDD'),
               '',
               0,
               '',
               '',
               HRP.RELIGION_CODE,
               '',
               '',
               HRP.HEIGHT,
               HRP.WEIGHT,
               '',
               '',
               get_global_name(HRP.BLOOD_TYPE,'zh'),
               '',
               EMP.ID_CARD_NO,
               EMP_PA.BASE_PAY,
               'Y',
               0,
               '',
               '',
               0,
               'Y',
               EMP.WHETHER_THE_UNION_MEMBERS,
               '',
               EMP.UPDATE_DATE,
               SYSDATE,
               EMP.UPDATED_BY,
               'N',
               SYSDATE,
               'I'
        FROM   HR_EMPLOYEE EMP,
               HR_PERSONAL_INFO HRP,
               HR_DEPARTMENT ORG,
               HR_EMP_PA_INFO EMP_PA
        WHERE  EMP.PERSON_ID = HRP.PERSON_ID
        AND    EMP.PERSON_ID = EMP_PA.PERSON_ID
        AND    EMP.DEPTNO = ORG.DEPTNO
				AND    EMP.MGT_SYSTEM = 'C'
				AND    EMP.UPDATED_BY != 'CHRS'
        AND    (EMP.CPNY_ID, EMP.EMPID) IN
               (SELECT CPNY_ID, EMPID
                 FROM   HR_EMPLOYEE
                 MINUS
                 SELECT COM_CD, EMPNO FROM MQ_SND_EMP_MASTER);
  COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

end SY_SEND_MQ_INFO;
/

