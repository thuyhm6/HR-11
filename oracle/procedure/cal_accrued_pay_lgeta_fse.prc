CREATE OR REPLACE PROCEDURE "CAL_ACCRUED_PAY_LGETA_FSE" (AS_JOB_FLAG     IN CHAR,
                                                      AS_YYYYMM       IN CHAR,
                                                      AS_COM          IN CHAR,

                                                      AS_REWARD_MONTH IN INTEGER) IS
  /******************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
       1.0        2012-10-29     DaiHuiBin        1. Add error monitoring , CSR:C20120903_75618
        1.0        2014-07-4     Wang Qiang        1. FSE职  预提计算
  ***********************************************************************************/
  --TIME_OFFICER  NUMBER := 30;
  --TIME_OTHERS   NUMBER := 20.92;
  --T_MINIMUM_PAY NUMBER := 670;
  --LI_CNT        INTEGER := 0; /* Check */
  INIT_STR_DATE DATE;
  INIT_END_DATE DATE;
  INIT_STR_DAY  NUMBER := 0;
  INIT_END_DAY  NUMBER := 0;
  BEFORE_2M     VARCHAR2(6);
  BEFORE_3M     VARCHAR2(6);


 --V_pay_pay_hist_20141105  VARCHAR2(30) := 'PA_SUMMARY_' || AS_CPNY;



  --THIS_MM       NUMBER;
  LAST_DAY      NUMBER;

BEGIN

  DELETE FROM PAY_PAY_HIST_BY_PAY_ITM
  WHERE  SUBSD_CD = AS_COM
  AND    PAYMNT_MON = AS_YYYYMM
   AND    EMPNO IN
         (SELECT EMPid
           FROM   hr_employee   ---by: wangqiang 2014/07/4
           WHERE  cpny_id = AS_COM
           AND    emp_type_code IN
         (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=  AS_COM   )   );


  DELETE FROM PAY_BACK_PAY
  WHERE  SUBSD_CD = AS_COM
  AND    PAYMNT_MON = AS_YYYYMM

  and  EMP_TP  in     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=  AS_COM   ) ;


  DELETE FROM XXACF_CHRS_SALARY_S_IF
  WHERE  LEGAL_ENTITY_NAME = AS_COM
  AND    ATTRIBUTE3 = AS_COM
  AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
  AND    PERIOD_NAME =
         SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM, 'YYYYMM'), 0),
                         'YYYYMM'),
                 1,
                 4) || '-' ||
         SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM, 'YYYYMM'), 0),
                         'YYYYMM'),
                 5,
                 2)
   AND   ATTRIBUTE1 IN
     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
       AS_JOB_FLAG)
      and up.cpny_id=  'LGETA'   );

  COMMIT;
select DISTINCT b.start_date,
       to_date(substr(to_char(add_months(b.start_date, a.end_month_offset),
                              'yyyymmdd'),
                      1,
                      6) || a.end_day,
               'yyyy/mm/dd'),


       a.start_day,
       a.end_day

         INTO   INIT_STR_DATE, INIT_END_DATE, INIT_STR_DAY, INIT_END_DAY
  from AR_STATISTIC_DATE a, AR_STATISTIC_DATE_PARAM b,ar_statistic_emptype e
 where a.stat_no = b.stat_no
 and a.stat_no=e.stat_no
 AND b.cpny_id=AS_COM
 and e.emp_type_code  in     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      DECODE(AS_JOB_FLAG,'211809','211809', '211808')) --临时职 正规职    T ,T  R
      and up.cpny_id=  AS_COM   ) ;


  DBMS_OUTPUT.PUT_LINE('=> Str Date Check:' ||
                       TO_CHAR(INIT_STR_DATE, 'rrrr-mm-dd'));
  DBMS_OUTPUT.PUT_LINE('=> End Date Check:' ||
                       TO_CHAR(INIT_END_DATE, 'rrrr-mm-dd'));
  DBMS_OUTPUT.PUT_LINE('=> Str Day Check :' || INIT_STR_DAY);
  DBMS_OUTPUT.PUT_LINE('=> End Day Check :' || INIT_END_DAY);

  SELECT TO_CHAR(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd') - 1, 'yyyymm') BEFORE_2M,
         TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd'), -2),
                 'yyyymm') BEFORE_3M,
         TO_NUMBER(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd'),
                                      1) - 1,
                           'dd')) LAST_DAY

  INTO   BEFORE_2M, BEFORE_3M, LAST_DAY
  FROM   DUAL;

  DBMS_OUTPUT.PUT_LINE('=> Month2:' || BEFORE_2M);
  DBMS_OUTPUT.PUT_LINE('=> Month3:' || BEFORE_3M);
  DBMS_OUTPUT.PUT_LINE('=> LastDay:' || LAST_DAY);

  DBMS_OUTPUT.PUT_LINE('22. Insert New Data To PAY_PAY_HIST_BY_PAY_ITM....');
  BEGIN
      INSERT INTO PAY_PAY_HIST_BY_PAY_ITM
      (SUBSD_CD,
       PAYMNT_MON,
       EMPNO,
       AA01,
       AA02,
       AA03,
       AA04,
       AA05,
       AA06,
       AA17,
       AB01,
       AB02,
       AB03,
       AC01,
       AC02,
       AC03,
       AC04,
       AC05,
       AC10,
       AC12,
       AD02,
       AD05,
       AD06,
       AD07,
       AD10,
       AD13,
       AD14,
       AD18,
       AD19,
       AD99,
       AI01,
       AI03,
       AI08,
       DC01,
       DC02,
       DC03,
       DC04,
       DC05,
       DC11,
       DC15,
       DC18,
       DC20,
       DC22,
       DD04,
       DD05,
       DD10,
       DD99,
       DF20,
       DF21,
       DF22,
       DF23,
       DG02,
       DT01,
       ZA01,
       ZB01,
       RGST_DTIME,
       UPDT_DTIME,
       UPDT_USER,
       USE_YN,
       PAY_AREA_CD)
      (SELECT SUBSD_CD,
              PAYMNT_MON,
              EMPNO,
              SUM(DECODE(PAY_CD, 'AA01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA03', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA04', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA05', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA06', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AA17', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AB01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AB02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AB03', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC03', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC04', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC05', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC10', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AC12', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD05', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD06', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD07', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD10', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD13', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD14', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD18', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD19', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AD99', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AI01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AI03', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'AI08', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC03', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC04', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC05', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC11', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC15', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC18', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC20', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DC22', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DD04', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DD05', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DD10', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DD99', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DF20', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DF21', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DF22', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DF23', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DG02', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'DT01', NVL(PAYMNT_AMT, 0), 0)),
              SUM(DECODE(PAY_CD, 'ZA01', NVL(PAYMNT_AMT, 0), 0)) -
              SUM(DECODE(PAY_CD, 'AI02', NVL(PAYMNT_AMT, 0), 0)), --modify guwq 2010.5.15,
              SUM(DECODE(PAY_CD, 'ZB01', NVL(PAYMNT_AMT, 0), 0)),
              SYSDATE,
              SYSDATE,
              'e-HR',
              'Y',
              PAY_AREA_CD
       FROM   PAY_PAY_HIST
       WHERE  SUBSD_CD = AS_COM
       AND    PAYMNT_MON = AS_YYYYMM
       AND    JOB_TP IN  (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
    AS_JOB_FLAG)
     and up.cpny_id=AS_COM   )
       GROUP  BY SUBSD_CD, PAY_AREA_CD, PAYMNT_MON, EMPNO);



  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'PAY_PAY_HIST_BY_PAY_ITM',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;
  DBMS_OUTPUT.PUT_LINE('23. Insert ZA02 To PAY_PAY_HIST....');

  BEGIN
    INSERT INTO PAY_BACK_PAY
      (PAYMNT_MON,
       SUBSD_CD,
       DIV_CD,
       DEPT_ID,
       TEAM_ID,
       EMPNO,
       EMP_TP,
       DEPT_TP,
       TENU_YY,
       YY_VAC_TOT_DAY,
       YY_VAC_USE_DAY,
       DAYSAL,
       YY_VAC_BACK_PAY_AMT,
       JOB_POSI_CD,
       JOB_POSI_ALOWN,
       BACK_PAY_MON_CNT,
       BACK_PAY_JOB_POSI_ALOWN,
       CURR_MON_PAY,
       BEFO_ONE_MON_PAY,
       BEFO_TWO_MON_PAY,
       BACK_PAY,
       BASE_PAY,
       VARB_PAY,
       WEL_PAY,
       INDIV_ALOWN,
       ORG_ALOWN,
       FULWK_ALOWN,
       GROS_PAY,
       ACT_PAY,
       INCTAX,
       RGST_DTIME,
       UPDT_USER,
       UPDT_DTIME,
       PAY_AREA_CD)

      SELECT HIS.PAYMNT_MON YYYYMM,
             E.cpny_id     COM_CD,
       o.acc_div_code         DIV_CD,
       o.acc_org_code     DEPT_CD,
             NULL           TEAM_CD,
             E.empid        EMPNO,
             --        decode(SUBSTR(a.job_tp,1,1) , 'R', 'REGU', 'TEMP' )  EMP_TYPE ,
             e.emp_type_code EMP_TYPE,
             DECODE(o.acc_org_exp_type,
                    '1',
                    'ADMIN',
                    '2',
                    'SELL',
                    '3',
                    'MFG',
                    '4',
                    'RND',
                    '7',
                    'SVC',
                    'Err') DEPT_TYPE,


             0 ANNUAL_YEARS,


             0 ANNUAL_DAY,

             0 ANNUAL_DAY_USE,

             (HIS.ZA01) ANNUAL_STD_PAY,
             0 ANNUAL_AMT,
             /*--    REWARD_POS_CD    ,REWARD_ALLOWANCE ,REWARD_MONTH     ,REWARD_AMT       , */
             E.Position_No REWARD_POS_CD,
             DECODE(E.Position_No, 'Group Leader', 0, 'Part Leader', 0, 0) REWARD_ALLOWANCE,
             AS_REWARD_MONTH REWARD_MONTH,
             0 REWARD_AMT,
             /*    PAYROLL_1M       ,PAYROLL_2M       ,PAYROLL_3M       ,PAYROLL_AMT      , */
             HIS.ZA01 PAYROLL_1M, -- ????
             F_GET_GROSSPAY(AS_COM, BEFORE_2M, E.empid) PAYROLL_2M, -- ????
             F_GET_GROSSPAY(AS_COM, BEFORE_3M, E.empid) PAYROLL_3M, -- ????
             0 PAYROLL_AMT,
             HIS.AA01 NATTRIBUTE1,
             HIS.AA02 NATTRIBUTE2,
             HIS.AA03 NATTRIBUTE3,
             HIS.AA04 NATTRIBUTE4,
             HIS.AA05 NATTRIBUTE5,
             HIS.AA06 NATTRIBUTE6,
             HIS.ZA01 NATTRIBUTE7,
             HIS.ZB01 NATTRIBUTE8,
             HIS.DT01 NATTRIBUTE9,
             SYSDATE CREATION_DATE,
             'e-HR' LAST_UPDATED_BY,
             SYSDATE LAST_UPDATE_DATE,
             HIS.PAY_AREA_CD
      FROM   PAY_PAY_HIST_BY_PAY_ITM HIS,
             HR_EMPLOYEE                 E,
             HR_DEPARTMENT                 O
      WHERE  HIS.SUBSD_CD = AS_COM
      AND    HIS.PAYMNT_MON = AS_YYYYMM
      AND    HIS.SUBSD_CD = E.CPNY_ID
      AND    HIS.EMPNO = E.empid
      AND    HIS.SUBSD_CD = e.cpny_id(+)

      AND    e.emp_type_code IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=  'LGETA'   )

      AND    HIS.EMPNO = e.empid

      AND    E.cpny_id = O.cpny_id
      AND    e.deptno = O.deptno
      --and   o.ACCT_ORG_USE_YN = 'Y'
      ;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'PAY_BACK_PAY',
                        'INSERT1',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;

  DBMS_OUTPUT.PUT_LINE('3. UPDATE R2 PAY_BACK_PAY...');
  BEGIN
    UPDATE PAY_BACK_PAY P
    SET    DAYSAL = ROUND((P.CURR_MON_PAY + P.BEFO_ONE_MON_PAY +
                          P.BEFO_TWO_MON_PAY / 3) / 20.92,
                          2)
    WHERE  P.SUBSD_CD = AS_COM
    AND    P.PAYMNT_MON = AS_YYYYMM
    AND    P.EMP_TP = '211791';  ---FSE
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'PAY_BACK_PAY',
                        'UPDATE1',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;

  DELETE PAY_BACK_PAY P
  WHERE  P.SUBSD_CD = AS_COM
  AND    P.PAYMNT_MON = AS_YYYYMM
  AND    P.EMP_TP = '211791'  ---FSE
  AND    (DECODE(CURR_MON_PAY, 0, 0, 1) +
        DECODE(BEFO_ONE_MON_PAY, 0, 0, 1) +
        DECODE(BEFO_TWO_MON_PAY, 0, 0, 1)) = 0;

  /* 2. ????? ??? ?? */
  --THIS_MM := TO_NUMBER(SUBSTR(AS_YYYYMM, -2)); -- ??

  DBMS_OUTPUT.PUT_LINE('8. UPDATE TEAM_ID   PAY_BACK_PAY...');
  BEGIN
    UPDATE PAY_BACK_PAY A
    SET    TEAM_ID  = F_GET_TEAM_CODE(A.DIV_CD, A.DEPT_ID, A.DEPT_TP),
           BACK_PAY = ROUND(((LAST_DAY - INIT_END_DAY) *
                            (CURR_MON_PAY + BEFO_ONE_MON_PAY +
                            BEFO_TWO_MON_PAY)) /
                            (DECODE(CURR_MON_PAY, 0, 0, 1) +
                            DECODE(BEFO_ONE_MON_PAY, 0, 0, 1) +
                            DECODE(BEFO_TWO_MON_PAY, 0, 0, 1)) / LAST_DAY,
                            2) /* =(31-20+1)*BM89/31 */
    WHERE  A.SUBSD_CD = AS_COM
    AND    A.PAYMNT_MON = AS_YYYYMM
    AND    (DECODE(CURR_MON_PAY, 0, 0, 1) +
          DECODE(BEFO_ONE_MON_PAY, 0, 0, 1) +
          DECODE(BEFO_TWO_MON_PAY, 0, 0, 1)) <> 0
    AND    A.EMP_TP IN (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=  'LGETA'   );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'PAY_BACK_PAY',
                        'UPDATE2',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;
  /* 3. CAC ???? TEAM CODE? ??? ???. */
  DBMS_OUTPUT.PUT_LINE('9. UPDATE T3  PAY_BACK_PAY...');
  BEGIN
    UPDATE PAY_BACK_PAY A
    SET    TEAM_ID = 'S0000'
    WHERE  A.SUBSD_CD = AS_COM
    AND    A.PAYMNT_MON = AS_YYYYMM
    AND    A.EMP_TP IN
   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
   AS_JOB_FLAG)
      and up.cpny_id=  'LGETA'   ) --decode(as_job_flag, 'R', 'REGU', 'TEMP' )
    AND    A.DEPT_ID IN
          (SELECT ORG_ID
             FROM   ((SELECT FOL.ACC_ORG_CODE ORG_ID, FOL.ORG_NAME_LOCAL ORG_NAME
                      FROM   (SELECT *
                              FROM   (SELECT *
                                      FROM   HR_DEPARTMENT T
                                      WHERE  T.ACC_ORG_USE_YN = 'Y')
                              START  WITH DEPTID = '110371' --   未确认
                              CONNECT BY PARENT_DEPT_NO = PRIOR (DEPTID)) LNK,
                             HR_DEPARTMENT FOL
                      WHERE  LNK.DEPTID = FOL.PARENT_DEPT_NO
                      AND    FOL.ACC_ORG_USE_YN = 'Y') UNION ALL
                     (SELECT '110371' DEPT_CD, 'CAC Dandang' DEPT_NAME
                      FROM   DUAL)));
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'PAY_BACK_PAY',
                        'UPDATE3',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;
  BEGIN
    INSERT INTO XXACF_CHRS_SALARY_S_IF
      (LEGAL_ENTITY_NAME,
       PERIOD_NAME,
       CURRENCY_CODE,
       USER_JE_CATEGORY_NAME,
       AC_SUB_CATEGORY_NAME,
       ACCOUNTING_UNIT_CODE,
       TARGET_ACCOUNTING_UNIT_CODE,
       DEPARTMENT_CODE,
       TARGET_DEPARTMENT_CODE,
       JOB_GRADE_CODE,
       EMPLOYEE_NO,
       SALARY_AMOUNT,
       ACTUAL_OTHER_AMOUNT,
       INCENTIVE_AMOUNT,
       TRANSFER_FLAG,
       TRANSFER_DATE,
       GLOBAL_UNIQUE_ID,
       BAM_SEQUENCE_ID,
       OLD_GLOBAL_UNIQUE_ID,
       CONTEXT,
       ATTRIBUTE1,
       ATTRIBUTE2,
       ATTRIBUTE3,
       ATTRIBUTE4,
       ATTRIBUTE5,
       ATTRIBUTE6,
       ATTRIBUTE7,
       ATTRIBUTE8,
       ATTRIBUTE9,
       ATTRIBUTE10,
       ATTRIBUTE11,
       ATTRIBUTE12,
       ATTRIBUTE13,
       ATTRIBUTE14,
       ATTRIBUTE15,
       CREATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATED_BY,
       CREATION_DATE,
       LAST_UPDATE_LOGIN)
      SELECT ST.SUBSD_CD,
             SUBSTR(ST.PAYMNT_MON, 1, 4) || '-' ||
             SUBSTR(ST.PAYMNT_MON, 5, 2),
             'CNY',
             'SALARY_TOTAL_SUBSIDIARY',
             ST.DEPT_TP,
             ST.DIV_CD,
             '',
             ST.DEPT_ID,
             '',
             '',
             ST.EMPNO,
             ST.BACK_PAY,
             '',
             '',
             'X',
             SYSDATE,
             '',
             '',
             '',
             '',
             get_description_code(I.EMP_TYPE_CODE),
             '*',
             ST.PAY_AREA_CD,
             '*',
             '*',
             '',
             '',
             '',
             '',
             '',
             '',
             '',
             '',
             ST.DIV_CD,
             ST.DEPT_ID,
             '-1',
             SYSDATE,
             '-1',
             SYSDATE,
             '-2'

      FROM   PAY_BACK_PAY ST, HR_EMPLOYEE I
      WHERE  ST.SUBSD_CD =
             DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
      AND    ST.PAY_AREA_CD = AS_COM
      AND    ST.EMPNO NOT IN
             (SELECT EMPLOYEE_NO
               FROM   XXACF_CHRS_SALARY_S_IF K
               WHERE  K.LEGAL_ENTITY_NAME =
                      DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
               AND    K.PERIOD_NAME = SUBSTR(AS_YYYYMM, 1, 4) || '-' ||
                      SUBSTR(AS_YYYYMM, 5, 2)
               AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
               AND    K.ATTRIBUTE3 = AS_COM)
      AND    ST.PAYMNT_MON = AS_YYYYMM
      AND    ST.SUBSD_CD = I.CPNY_ID
      AND    ST.EMPNO = I.EMPID;


    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR('LGETA',
                        'CAL_ACCRUED_PAY_LGETA_FSE',
                        'XXACF_CHRS_SALARY_S_IF',
                        'INSERT1',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;
  DBMS_OUTPUT.PUT_LINE('4. ACCRULE PAY CALCULATION Complited.........');

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Data Not Found');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(TO_CHAR(SQLCODE) || ' | ' || SQLERRM);
    ROLLBACK;

END;
/

