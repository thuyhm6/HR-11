CREATE OR REPLACE PROCEDURE "CAL_ACCRUED_PAY_LGETA" (AS_JOB_FLAG     IN CHAR,  --人员类型组
                                                  AS_YYYYMM       IN CHAR, --工资月
                                                  AS_COM          IN CHAR,--工资地区类型(法人)

                                                  AS_REWARD_MONTH IN INTEGER,
                                                  AS_OUT_CD       OUT VARCHAR2,
                                                  AS_OUT_MSG      OUT VARCHAR2) IS
  /******************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
          2.0        2014-7-7     Wang qiang        1. 正规职预提计算 每月一号运行。
  ***********************************************************************************/
 -- TIME_OFFICER  NUMBER := 30;
  TIME_OTHERS   NUMBER := 20.92;
  T_MINIMUM_PAY NUMBER := 670;
 -- LI_CNT        INTEGER := 0; /* Check */
  INIT_STR_DATE DATE; /* 考勤开始日期 */
  INIT_END_DATE DATE; /* 考勤结束日期*/
  INIT_STR_DAY  NUMBER := 0;  /* 考勤开始日 */
  INIT_END_DAY  NUMBER := 0;  /* 考勤结束日*/
  BEFORE_2M     VARCHAR2(6);  --查询上月
  BEFORE_3M     VARCHAR2(6); --上上月

 --V_PAY_PAY_HIST   VARCHAR2(30) := 'PA_SUMMARY_' || AS_CPNY;
  PAY_MONTH     VARCHAR2(6) := TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM,
                                                          'YYYYMM'),
                                                  1),
                                       'YYYYMM');
  THIS_MM       NUMBER; --月份
  LAST_DAY      NUMBER; -- 本月最后一天的日期
  /*v_as_yyyymm      VARCHAR2(6);*/

BEGIN
     ---若本月有，则先删除中间表的数据
  DELETE FROM PAY_PAY_HIST_BY_PAY_ITM
  WHERE  SUBSD_CD = DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
  AND    PAYMNT_MON = AS_YYYYMM
  AND    PAY_AREA_CD = AS_COM
  AND    EMPNO IN
         (SELECT empid
           FROM   hr_employee_for_cal
           WHERE  cpny_id =
                  DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
           AND    emp_type_code IN (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH')));  --JOB_TP_GR  员工类型区分组

  --删除临时表的数据
  DELETE FROM PAY_BACK_PAY
  WHERE  SUBSD_CD = DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
  AND    PAYMNT_MON = AS_YYYYMM
  AND    PAY_AREA_CD = AS_COM
  AND    EMP_TP IN
         (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
       AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH'));

  --modify guwq 2010.5.28
  --根据PERIOD_NAME批次删除接口表的数据
  IF SUBSTR(AS_COM, 1, 3) = 'LGE'
  THEN
    DELETE FROM XXACF_CHRS_SALARY_S_IF F
    WHERE  LEGAL_ENTITY_NAME = AS_COM
    AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
    AND    ATTRIBUTE3 = AS_COM
    AND    PERIOD_NAME =
           SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM, 'YYYYMM'), 0),
                           'YYYYMM'),
                   1,
                   4) || '-' ||
           SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM, 'YYYYMM'), 0),
                           'YYYYMM'),
                   5,
                   2)
          --SUBSTR(as_yyyymm,1,4)|| '-' || SUBSTR(as_yyyymm,5,2)
          --SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(ST.PAYMNT_MON,'YYYYMM'),1),'YYYYMM'),1,4)|| '-' || SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(ST.PAYMNT_MON,'YYYYMM'),1),'YYYYMM'),5,2)
    AND    ATTRIBUTE1 IN
         (select  get_description_code(up.jobtype_no) from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
     AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH'));
  ELSE
    DELETE FROM XXACF_CHRS_SALARY_S_IF
    WHERE  LEGAL_ENTITY_NAME = DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH')
    AND    ATTRIBUTE3 = AS_COM
   AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
    AND    PERIOD_NAME =
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
    AND    ATTRIBUTE1 IN
                   (select  get_description_code( up.jobtype_no) from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
       AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH'));
  END IF;
  --查询考勤的开始日期 考勤结束日期  考勤开始日  考勤结束日
   BEGIN
   select DISTINCT b.start_date,
           to_date(substr(to_char(add_months(b.start_date, a.end_month_offset),
                                  'yyyymmdd'),
                          1,
                          6) || a.end_day,
                   'yyyy/mm/dd'),
                     a.start_day,
           a.end_day
   INTO INIT_STR_DATE, INIT_END_DATE, INIT_STR_DAY, INIT_END_DAY
      from AR_STATISTIC_DATE       a,
           AR_STATISTIC_DATE_PARAM b,
           ar_statistic_emptype    e
     where a.stat_no = b.stat_no
       and a.stat_no = e.stat_no
       and b.cpny_id= DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
       and e.emp_type_code in
           (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no IN (AS_JOB_FLAG)
               and up.cpny_id =
                   DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH'));

  EXCEPTION
      WHEN NO_DATA_FOUND THEN
       DBMS_OUTPUT.PUT_LINE(TO_CHAR(SQLCODE) || ' | ' || SQLERRM);
    END;

--查询上月  和上上月   和本月最后一天的日期
  SELECT TO_CHAR(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd') - 1, 'yyyymm') BEFORE_2M,
         TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd'), -2),
                 'yyyymm') BEFORE_3M,
         TO_NUMBER(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM || '01', 'yyyymmdd'),
                                      1) - 1,
                           'dd')) LAST_DAY

  INTO   BEFORE_2M, BEFORE_3M, LAST_DAY
  FROM   DUAL;
  IF SUBSTR(AS_COM, 1, 3) = 'LGE'
  THEN
    BEGIN

    ---查工资表临时表的数据插入  中间表PAY_PAY_HIST_BY_PAY_ITM
    ---工资临时表的数据行转列来的，也可直接插入到中间表，目前未采用此方法
    --以下工资代码可从视图中查找对应名称pa_item_map_v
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
        (SELECT  SUBSD_CD,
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
                SUM(DECODE(PAY_CD, 'AI02', NVL(PAYMNT_AMT, 0), 0)), --modify guwq 2010.5.15
                SUM(DECODE(PAY_CD, 'ZB01', NVL(PAYMNT_AMT, 0), 0)),
                SYSDATE,
                SYSDATE,
                'e-HR',
                'Y',
                PAY_AREA_CD
         FROM   PAY_PAY_HIST
         WHERE  SUBSD_CD =
                DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
         AND    PAYMNT_MON = AS_YYYYMM
         AND    PAY_AREA_CD = AS_COM
         AND    EMPNO NOT IN
                (SELECT EMPNO
                  FROM   PAY_PAY_HIST_BY_PAY_ITM K
                  WHERE  K.SUBSD_CD =
                         DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
                  AND    K.PAYMNT_MON = AS_YYYYMM
                  AND    K.PAY_AREA_CD = AS_COM)
         AND    JOB_TP IN
           (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
    AS_JOB_FLAG)
      and up.cpny_id=    DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')   )

         GROUP  BY SUBSD_CD, PAY_AREA_CD, PAYMNT_MON, EMPNO);
      COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
        SYS_PROCESS_ERROR('LGETA',
                          'CAL_ACCRUED_PAY_LGETA',
                          'PAY_PAY_HIST_BY_PAY_ITM',
                          'INSERT',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
        /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    END;
    /*DBMS_OUTPUT.PUT_LINE( '23. Insert ZA02 To PAY_PAY_HIST....');*/

    /*Insert ZA02 PAY_CD IN PAY_PAY_HIST */

    --INSERT PAY AMOUNT PER EMPNO--

    /*DBMS_OUTPUT.PUT_LINE( '2. Insert New Data TO PAY_BACK_PAY...');*/

    --查询中间的表的应发工资数据 插入到临时表PAY_BACK_PAY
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
         CURR_MON_PAY, --当月应付工资
         BEFO_ONE_MON_PAY,--上月应付工资
         BEFO_TWO_MON_PAY,--上上月应付工资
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

     SELECT /*+ordered */ HIS.PAYMNT_MON  YYYYMM,
            E.CPNY_ID       COM_CD,
            O.ACC_DIV_CODE  DIV_CD,
            O.ACC_ORG_CODE  DEPT_CD,
            NULL            TEAM_CD,
            E.EMPID         EMPNO,
            E.EMP_TYPE_CODE EMP_TYPE,

            DECODE(O.ACC_ORG_EXP_TYPE,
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
                   'Err'),
            0,
            0,
            0,
            0,
            0,
            /*--    REWARD_POS_CD    ,REWARD_ALLOWANCE ,REWARD_MONTH     ,REWARD_AMT       , */
            E.POSITION_NO REWARD_POS_CD,
            DECODE(E.POSITION_NO,
                   'Group Leader',
                   2000,
                   'Part Leader',
                   1000,
                   0) REWARD_ALLOWANCE,
            AS_REWARD_MONTH REWARD_MONTH,
            0 REWARD_AMT,
            /*    PAYROLL_1M       ,PAYROLL_2M       ,PAYROLL_3M       ,PAYROLL_AMT      , */
            HIS.ZA01 PAYROLL_1M, --  当月应付工资
            F_GET_GROSSPAY(AS_COM, BEFORE_2M, E.EMPID) PAYROLL_2M, -- 上月应付工资
            F_GET_GROSSPAY(AS_COM, BEFORE_3M, E.EMPID) PAYROLL_3M, -- 上上月月应付工资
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
       FROM PAY_PAY_HIST_BY_PAY_ITM HIS, hr_employee_for_cal  E, hr_department O,hr_employee he
       --这里用hr_employee_for_cal 表的原因是 人员类型要用当时算工资用的
      WHERE  HIS.SUBSD_CD = e.cpny_id
       AND HIS.SUBSD_CD =
            DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
        AND HIS.PAYMNT_MON = AS_YYYYMM
        AND HIS.PAY_AREA_CD = AS_COM
        AND HIS.SUBSD_CD=HE.CPNY_ID
       AND HIS.EMPNO=HE.EMPID
       AND HE.CPNY_ID=O.CPNY_ID
       AND HE.DEPTNO = O.DEPTNO
        AND HIS.EMPNO = E.EMPid
         AND E.EMP_TYPE_CODE IN
            (select up.jobtype_no
               from HR_JOB_TYPE_SETUP up
              where up.jobtype_group_no =AS_JOB_FLAG
                and up.cpny_id =
                    DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH'))

        AND HIS.EMPNO NOT IN
            (SELECT EMPNO
               FROM PAY_BACK_PAY K
              WHERE K.SUBSD_CD = AS_COM
                AND K.PAYMNT_MON = AS_YYYYMM);
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
        SYS_PROCESS_ERROR('LGECH',
                          'CAL_ACCRUED_PAY_LGETA',
                          'PAY_BACK_PAY',
                          'INSERT',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
        /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    END;

    /*DBMS_OUTPUT.PUT_LINE( '3. UPDATE R2 PAY_BACK_PAY...');*/
  /*  IF AS_JOB_FLAG = '211808'                ---正规职   获取的daysal
    THEN
      \* O0 -  OFFICE EMPLOYEE *\

    ELSE


    END IF;*/

    /* 2. ????? ??? ?? */
    THIS_MM := TO_NUMBER(SUBSTR(AS_YYYYMM, -2)); --  当月月份

    /*DBMS_OUTPUT.PUT_LINE( '8. UPDATE TEAM_ID   PAY_BACK_PAY...'); */

    ---算出预提工资
    BEGIN
      UPDATE PAY_BACK_PAY A
      SET    TEAM_ID = F_GET_TEAM_CODE(A.DIV_CD, A.DEPT_ID, A.DEPT_TP)

            ,
             /*YY_VAC_BACK_PAY_AMT = ROUND(DECODE(SIGN(YY_VAC_TOT_DAY -         ---未确认,似是求年假预提，用到DAYSAL已去掉
                                                     YY_VAC_USE_DAY),
                                                1,
                                                ((YY_VAC_TOT_DAY -
                                                YY_VAC_USE_DAY) * DAYSAL * 2) *
                                                THIS_MM / 12,
                                                0),
                                         2)  ,*/
             BACK_PAY_JOB_POSI_ALOWN = BACK_PAY_MON_CNT *
                                       BACK_PAY_JOB_POSI_ALOWN
             ,

             ---((当月最后一日 --考勤结束日)*最近三个月的工资和）/最后一日   -预提天数中的日平均工资
             BACK_PAY = ROUND(((LAST_DAY - INIT_END_DAY) *                  -----求出预提数据值  预提天数   --  最近三个月平均工资/月天数（即是日平均工资）
                              (CURR_MON_PAY + BEFO_ONE_MON_PAY +
                              BEFO_TWO_MON_PAY)) /
                              (DECODE(CURR_MON_PAY, 0, 0, 1) +
                              DECODE(BEFO_ONE_MON_PAY, 0, 0, 1) +
                              DECODE(BEFO_TWO_MON_PAY, 0, 0, 1)) / LAST_DAY,
                              2) /* =(31-20+1)*BM89/31 */
      WHERE  A.SUBSD_CD =
             DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
      AND    A.PAYMNT_MON = AS_YYYYMM
      AND    (DECODE(CURR_MON_PAY, 0, 0, 1) +
            DECODE(BEFO_ONE_MON_PAY, 0, 0, 1) +
            DECODE(BEFO_TWO_MON_PAY, 0, 0, 1)) <> 0
      AND    A.EMP_TP IN
                     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
     AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH')) --AND SUBSD_CD ='LGETA')    modify by guwq 2010.5.15
      ;

    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGECH',
                          'CAL_ACCRUED_PAY_LGETA',
                          'PAY_BACK_PAY',
                          'UPDATE6',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;
    /* 3. CAC ???? TEAM CODE? ??? ???. */
    /*DBMS_OUTPUT.PUT_LINE( '9. UPDATE T3  PAY_BACK_PAY...');*/
    BEGIN
    --根据条件设置TEAM_ID
      UPDATE PAY_BACK_PAY A
      SET    TEAM_ID = 'S0000'
      WHERE  A.SUBSD_CD =
             DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
      AND    A.PAYMNT_MON = AS_YYYYMM
      AND    A.EMP_TP IN
                     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=DECODE(SUBSTR(AS_COM, 1, 3),
                                                      'LGE',
                                                      AS_COM,
                                                      'LGECH')) --decode(as_job_flag, 'R', 'REGU', 'TEMP' )      AND SUBSD_CD ='LGETA')    modify by guwq 2010.5.15
      AND    A.DEPT_ID IN
             (SELECT ORG_ID
             FROM   ((SELECT FOL.ACC_ORG_CODE ORG_ID, FOL.ORG_NAME_LOCAL ORG_NAME
                      FROM   (SELECT *
                              FROM   (SELECT *
                                      FROM   HR_DEPARTMENT T
                                      WHERE  T.ACC_ORG_USE_YN = 'Y')
                              START  WITH DEPTID = '113271' --???
                              CONNECT BY PARENT_DEPT_NO = PRIOR (DEPTID)) LNK,
                             HR_DEPARTMENT FOL
                      WHERE  LNK.DEPTID = FOL.PARENT_DEPT_NO
                      AND    FOL.ACC_ORG_USE_YN = 'Y') UNION ALL
                     (SELECT '113271' DEPT_CD, 'CAC Dandang' DEPT_NAME
                      FROM   DUAL)));

    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGECH',
                          'CAL_ACCRUED_PAY_LGETA',
                          'PAY_BACK_PAY',
                          'UPDATE7',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;
    /*COMMIT;*/
    BEGIN

    --预提的工资插入到接口表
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
               SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(ST.PAYMNT_MON, 'YYYYMM'),
                                         0),
                              'YYYYMM'),
                      1,
                      4) || '-' ||
               SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(ST.PAYMNT_MON, 'YYYYMM'),
                                         0),
                              'YYYYMM'),
                      5,
                      2),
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
               'X',-- 测试时候为了不更新到财务系统，此处把X（中间状态） 先改成Y （已经传送状态）
               SYSDATE,
               '',
               '',
               '',
               '',
              get_description_code(I.Emp_Type_Code),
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
               '-1'

        FROM   PAY_BACK_PAY ST, hr_employee  I
        WHERE  ST.SUBSD_CD =
               DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
        AND    ST.PAY_AREA_CD = AS_COM
        AND    ST.EMPNO NOT IN
               (SELECT EMPLOYEE_NO
                 FROM   XXACF_CHRS_SALARY_S_IF K
                 WHERE  K.LEGAL_ENTITY_NAME =
                        DECODE(SUBSTR(AS_COM, 1, 3), 'LGE', AS_COM, 'LGECH')
                   AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
                 AND    K.PERIOD_NAME = SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM,
                                                                          'YYYYMM'),
                                                                  0),
                                                       'YYYYMM'),
                                               1,
                                               4) || '-' ||
                        SUBSTR(TO_CHAR(ADD_MONTHS(TO_DATE(AS_YYYYMM,
                                                                          'YYYYMM'),
                                                                  0),
                                                       'YYYYMM'),
                                               5,
                                               2)
                 AND    K.ATTRIBUTE3 = AS_COM)
        AND    ST.PAYMNT_MON = AS_YYYYMM
        AND    ST.EMPNO = i.empid
              AND    ST.SUBSD_CD = i.cpny_id;
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGECH',
                          'CAL_ACCRUED_PAY_LGETA',
                          'XXACF_CHRS_SALARY_S_IF',
                          'INSERT1',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;
  ELSE
--根据LGECH 法人管理职的预提计算
    IF AS_JOB_FLAG = '211811'   ---管理职
    THEN
      DELETE FROM XXACF_CHRS_SALARY_S_IF S
      WHERE  S.PERIOD_NAME =
             SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
         AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
      AND    S.LEGAL_ENTITY_NAME = DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH')
      AND    S.ATTRIBUTE3 = AS_COM
      AND    S.ATTRIBUTE2 IN   ('A', 'I', 'B', 'C', 'G');

      --('210744','210925','210926','210927','211542') ; --('210744','210925','210926','210927','211542')
      ---劳务工1,情报通信PS,情报通信EVENT,情报通信H/C,情报通信营业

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
          SELECT /*+NO_MERGE(EMP1) */
           DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH'),
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.ACC_ORG_EXP_TYPE,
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           /*ROUND(sum(PAY.PAYMNT_AMT)/3,2),*/
           ROUND(SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,   --实发工资的
                                   'ZB01',
                                   'D',
                                   MAP.ALOWN_DEDUT_TP),
                            'A',
                            PAY.PAYMNT_AMT,
                            0)) / 3,
                 2),
           '',
           '',
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N
                --测试时候为了不更新到财务系统，此处把X（中间状态） 先改成Y （已经传送状态）
           SYSDATE,
           '',
           '',
           '',
           '',
           get_description_code(PAY.JOB_TP),

           get_description_code(MAP.JOB_TP_GR),
           PAY.PAY_AREA_CD,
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
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,

           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1'
          FROM   PAY_PAY_HIST  PAY,
                 PAY_PAY_CD_MAP MAP,
                 hr_department ORG,
                 HR_EMPLOYEE  EMP1,
                 hr_personal_info info

          WHERE  PAY.SUBSD_CD = 'LGECH'

          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = AS_YYYYMM
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=  'LGECH' )
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR =
                 DECODE(NVL(info.nationality_code,'CHI'),
                         'CHI',
                         DECODE(EMP1.deptno, '116047', '210926', '210927'),   ---210926 情报通信EVENT    210927情报通信H/C  210925 情报通信PS
                         '210925')
          AND    MAP.ALOWN_DEDUT_TP = 'A' --
          AND    MAP.ACCURAL_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
           and emp1.person_id=info.person_id
          AND    EMP1.CPNY_ID = ORG.CPNY_ID
          AND    EMP1.deptno = ORG.DEPTID

          GROUP  BY ORG.ACC_ORG_EXP_TYPE,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      BEGIN
      --更新人员类型组
        UPDATE XXACF_CHRS_SALARY_S_IF F
         SET    F.ATTRIBUTE2 = DECODE(ATTRIBUTE2, 'C', 'G', 'A', 'I') -----劳务工1，情报通信PS，情报通信H/C，情报通信营业
        WHERE  F.PERIOD_NAME =
               SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
        AND    F.LEGAL_ENTITY_NAME = 'LGECH'
           AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
        AND    F.ATTRIBUTE3 = AS_COM
        AND    F.ATTRIBUTE2 IN ('C', 'A') --情报通信H/C，情报通信PS
        AND    F.DEPARTMENT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGINF_ORGANIZATION_IF
                 WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 );
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'UPDATE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      /* RETURN;*/
      /*END IF;

      IF */
    ELSIF AS_COM = 'HHC' AND
          AS_JOB_FLAG = '211813'   --讲师
    THEN
      DELETE FROM XXACF_CHRS_SALARY_S_IF S
      WHERE  S.PERIOD_NAME =
             SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
      AND    S.LEGAL_ENTITY_NAME = 'LGECH'
         AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
      AND    S.ATTRIBUTE3 = AS_COM
         AND    S.ATTRIBUTE2 IN ('3', 'E');--   AND    S.ATTRIBUTE2 IN ('211813','211573');   --IT营业,讲师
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
          SELECT /*+NO_MERGE(EMP) */
           'LGECH',
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.ACC_ORG_EXP_TYPE,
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           SUM(PAY.PAYMNT_AMT),
           '',
           '',
           --测试时候为了不更新到财务系统，此处把X（中间状态） 先改成Y （已经传送状态）
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N
           SYSDATE,
           '',
           '',
           '',
           '',
           get_description_code(PAY.JOB_TP),
          get_description_code(MAP.JOB_TP_GR),
           PAY.PAY_AREA_CD,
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
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,
           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1'
          FROM   PAY_PAY_HIST  PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 hr_employee  EMP1

          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = PAY_MONTH
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=       'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.ALOWN_DEDUT_TP = 'A'
          AND    MAP.JOB_TP_GR = '*'
          AND    MAP.ACCURAL_FLAG = 'Y'


          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
          GROUP  BY ORG.ACC_ORG_EXP_TYPE,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT3',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      BEGIN
        UPDATE XXACF_CHRS_SALARY_S_IF F
           SET    F.ATTRIBUTE2 = 'E'
       -- SET    F.ATTRIBUTE2 = '211573'     --IT营业
        WHERE  F.PERIOD_NAME =
               SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
        AND    F.LEGAL_ENTITY_NAME = 'LGECH'
           AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
        AND    F.ATTRIBUTE3 = AS_COM
             AND    F.ATTRIBUTE2 = '3'
       -- AND    F.ATTRIBUTE2 = '211813'  --讲师  人员类型组
        AND    F.DEPARTMENT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGINF_ORGANIZATION_IF   --未确认
                  WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 );
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'UPDATE2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      /*RETURN;*/
      /*END IF;

      IF */
    ELSIF AS_JOB_FLAG = '211815'   --FSE
    THEN
      DELETE FROM XXACF_CHRS_SALARY_S_IF F
      WHERE  F.PERIOD_NAME =
             SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
      AND    F.LEGAL_ENTITY_NAME = DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH')
         AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
      AND    F.ATTRIBUTE3 = AS_COM
         AND    F.ATTRIBUTE2 IN ('6', 'D', 'F', 'H');
    --  AND    F.ATTRIBUTE2 IN ('210742','210928','211018','211815');   --LGESH劳务工.情报通信OTHER.FSE.FSE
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
          SELECT /*+NO_MERGE(EMP) */
           DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH'),
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.Acc_Org_Exp_Type,   --未确认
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           SUM(ROUND(PAY.PAYMNT_AMT / 3, 2) *
               DECODE(MAP.UPDT_USER, '-1', -1, 1)),
           '',
           '',
            --测试时候为了不更新到财务系统，此处把X（中间状态） 先改成Y （已经传送状态）
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N
           SYSDATE,
           '',
           '',
           '',
           '',
           get_description_code(PAY.JOB_TP),
          get_description_code( MAP.JOB_TP_GR),
           PAY.PAY_AREA_CD,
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
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,
           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1'
          FROM   PAY_PAY_HIST  PAY,
                 PAY_PAY_CD_MAP MAP,
                 hr_department ORG,
                 hr_employee EMP
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = AS_YYYYMM
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
    AS_JOB_FLAG)
      and up.cpny_id= 'LGECH' )
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR IN ('210928','211815')    --情报通信OTHER,FSE
          AND    MAP.ALOWN_DEDUT_TP = 'A'
          AND    MAP.ACCURAL_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP.cpny_id
          AND    PAY.EMPNO = EMP.empid
          AND    EMP.cpny_id = ORG.cpny_id
          AND    EMP.deptno = ORG.deptno
          AND    EMP.empid NOT IN ('CH211762',
                                   'CH225402',
                                   'CH230874',
                                   /*'CH200140',*/
                                   'CH220140',
                                   'CH230481',
                                   'CH256779',
                                   'CH259248',
                                   'CH260308',
                                   'CH260344',
                                   'CH260342',
                                   'CH260360')
          GROUP  BY ORG.Acc_Org_Exp_Type,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT4',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      BEGIN
        UPDATE XXACF_CHRS_SALARY_S_IF F
            SET    F.ATTRIBUTE2 = DECODE(ATTRIBUTE2, '6', 'F', 'D', 'H')
     --   SET    F.ATTRIBUTE2 = DECODE(ATTRIBUTE2, '211815','211018','210928','210742')   -- --LGECH FSE,LGETA  FSE,情报通信OTHER,LGESH劳务工
        WHERE  F.PERIOD_NAME =
               SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
        AND    F.LEGAL_ENTITY_NAME = 'LGECH'
           AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
        AND    F.ATTRIBUTE3 = AS_COM
               AND    F.ATTRIBUTE2 IN ('D', '6')
       -- AND    F.ATTRIBUTE2 IN ('210928','211815')   --情报通信OTHER,FSE
        AND    F.DEPARTMENT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGINF_ORGANIZATION_IF   --未确认
                 WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 );
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'UPDATE3',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      /*RETURN;*/
      /*END IF;

      IF */
    ELSIF AS_JOB_FLAG = '211816'    --Service
    THEN
      DELETE FROM XXACF_CHRS_SALARY_S_IF F
      WHERE  F.PERIOD_NAME =
             SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2)
      AND    F.LEGAL_ENTITY_NAME = DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH')
         AND  AC_SUB_CATEGORY_NAME = 'SALARY_TOTAL_SUBSIDIARY'
      AND    F.ATTRIBUTE3 = AS_COM
        AND    F.ATTRIBUTE2 IN ('6', 'D', 'F', 'H');
  --   AND    F.ATTRIBUTE2 IN ('211815','211018','210928','210742');   -- --LGECH FSE,LGETA  FSE,情报通信OTHER,LGESH劳务工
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
          SELECT /*+NO_MERGE(EMP) */
           DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH'),
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.Acc_Org_Exp_Type,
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           ROUND(SUM(PAY.PAYMNT_AMT) / 3, 2),
           '',
           '',
            --测试时候为了不更新到财务系统，此处把X（中间状态） 先改成Y （已经传送状态）
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N
           SYSDATE,
           '',
           '',
           '',
           '',
           get_description_code(PAY.JOB_TP),
           get_description_code(MAP.JOB_TP_GR),
           PAY.PAY_AREA_CD,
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
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,
           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1'
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT        ORG,
                 /* INF_EMP         EMP, */
               hr_employee   EMP
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = AS_YYYYMM
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
       AS_JOB_FLAG)
      and up.cpny_id=   'LGECH' )
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR = DECODE(AS_JOB_FLAG,'211818','211809', '*')   --EVENT,临时职
          AND    MAP.ALOWN_DEDUT_TP = 'A'
          AND    MAP.ACCURAL_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP.cpny_id
          AND    PAY.EMPNO = EMP.empid
          AND    EMP.cpny_id = ORG.CPNY_ID
          AND    EMP.deptno = ORG.DEPTNO
          GROUP  BY ORG.Acc_Org_Exp_Type,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT5',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      /*RETURN;*/
      /*END IF;*/

      /*  DELETE
       FROM XXACF_CHRS_SALARY_S_IF F
      WHERE F.PERIOD_NAME = SUBSTR(as_yyyymm,1,4)|| '-' || SUBSTR(as_yyyymm,5,2)
        AND F.LEGAL_ENTITY_NAME = DECODE( as_com,'CCO','LGERD', 'LGECH' )
        AND F.ATTRIBUTE3 = as_com
        AND F.ATTRIBUTE2 = as_job_flag
        ;*/

      /*IF*/
    ELSIF AS_JOB_FLAG = '211814'   ---一般家电促销员
    THEN

      /*根据申次长的指示，促销员的预提数据不再放在XXACF_CHRS_SALARY_S_IF接口表中，另外使用新的接口表，需要片海东修改逻辑，8月份
      的预提数据手工下载后提供给GERP*/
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
          SELECT /*+NO_MERGE(EMP) */
           DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH'),
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.Acc_Org_Exp_Type,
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           SUM(PAY.PAYMNT_AMT),
           '',
           '',
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N,促销员的不需要传送，因此改一个中间状态F.
           SYSDATE,
           '',
           '',
           '',
           '',
          get_description_code(PAY.JOB_TP),
           get_description_code(MAP.JOB_TP_GR),
           PAY.PAY_AREA_CD,
           emp.PROD_TP,
           '*',
           '',
           '',
           '',
           '',
           '',
           '',
           '',
           '',
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,
           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1' --T4促销员的增加产品  PG.PROD_TP  add guwq 2010.8.10
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT        ORG,
                 hr_employee   EMP/*,
                 INC_PROD_TP_BY_PROMTR PG,
                 (SELECT CUST_ID CUST_CD, BILL_CUST_ID BILL_TO
                  FROM   INF_CUST
                  WHERE  PAY_AREA_CD = AS_COM) CUST */
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = PAY_MONTH
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=   'LGECH' )
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR = '211809'  ---临时职

          AND    MAP.ALOWN_DEDUT_TP = 'A'
          AND    MAP.ACCURAL_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP.cpny_id
          AND    PAY.EMPNO = EMP.empid
          AND    EMP.cpny_id = ORG.cpny_id
          AND    EMP.deptno = ORG.DEPTNO
         -- AND    EMP.cpny_id = PG.SUBSD_CD
       ---   AND    EMP.empid = PG.EMPNO
         -- AND    PG.CUST_ID = CUST.CUST_CD(+)
          GROUP  BY ORG.Acc_Org_Exp_Type,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    emp.PROD_TP,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT6',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      --正式使用时开通
      /* Insert  Into inf_chrs.mq_snd_pay_spms
      Select \*+ INDEX(PAY PAY_PAY_HIST_N01) *\
             pay.paymnt_mon,
             pay.subsd_cd,
             emp.ORG_ID,
             pay.empno,
             pay.pay_cd,
             cd.cn_cd_nm,
             PAY.job_tp,
             decode(PAY.job_tp,'T4','一般家电促销员','T8','MC促销员'),
             substr(pay.pay_cd,1,1),
             PAY.pay_area_cd,
             Sysdate,Sysdate,'chrs','RMB',0,PAY.PAYMNT_AMT,'Y','BANK','M',PRINF.CUST_ID,PRINF.PROD_TP,'N',Null,'I'
        From PAY_PAY_HIST  pay,
        (
               SELECT SUBSD_CD, EMPNO, SUBSTR( MAX( ATT_NO||ORG_ID),LENGTH( MAX(ATT_NO) ) + 1 ) ORG_ID
             FROM ATT_MON_ATT
            WHERE ATT_MON  = as_yyyymm
              AND SUBSD_CD = 'LGECH'
              AND job_tp In ('T4','T8')
              GROUP BY SUBSD_CD, EMPNO
             )               EMP,
        sys_com_cd cd ,
        inc_prod_tp_by_promtr PRINF
        Where pay.subsd_cd = emp.subsd_Cd
        And PAY.SUBSD_CD    = 'LGECH'
        And pay.empno = emp.empno
        AND PAY.PAY_AREA_CD = as_com
        And pay.paymnt_mon = as_yyyymm
        And pay.paymnt_mon = ( Select Distinct yyyymm From inf_chrs.mq_rcv_pay_m
        Where accrual_yn ='N'
        And post_flag ='Y'
        And div_cd = as_com
        And yyyymm =as_yyyymm )
        And cd.gr_Cd='PC005'
        And CD.CD = PAY.PAY_CD
        And EMP.SUBSD_CD = PRINF.SUBSD_CD
        And EMP.EMPNO = PRINF.EMPNO;*/

    ELSE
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
          SELECT /*+NO_MERGE(EMP) */
           DECODE(AS_COM, 'CCO', 'LGERD', 'LGECH'), --modify guwq  2010.09.03  根据GERP的要求,SBJ不再单独生成LBTSC法人，放在LGECH法人下    DECODE(as_com, 'SBJ','LBTSC','CCO','LGERD', 'LGECH' )
           SUBSTR(AS_YYYYMM, 1, 4) || '-' || SUBSTR(AS_YYYYMM, 5, 2),
           'CNY',
           'SALARY_TOTAL_SUBSIDIARY',
           DECODE(ORG.Acc_Org_Exp_Type,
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
           ORG.ACC_DIV_CODE,
           '',
           ORG.ACC_ORG_CODE,
           '',
           '',
           PAY.EMPNO,
           SUM(PAY.PAYMNT_AMT),
           '',
           '',
           'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态，等各分公司预提数据都全后，改成N
           SYSDATE,
           '',
           '',
           '',
           '',
           PAY.JOB_TP,
           MAP.JOB_TP_GR,
           PAY.PAY_AREA_CD,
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
           ORG.ACC_DIV_CODE,
           ORG.ACC_ORG_CODE,
           '-1',
           SYSDATE,
           '-1',
           SYSDATE,
           '-1'
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 hr_department        ORG,
                 /* INF_EMP         EMP, */
                 hr_employee   EMP
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = AS_COM
          AND    PAY.PAYMNT_MON = PAY_MONTH
          AND    PAY.JOB_TP IN          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN (
      AS_JOB_FLAG)
      and up.cpny_id=    'LGECH' )
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR = DECODE(AS_JOB_FLAG,'211818','211809', '*')   --临时职,EVENT
          AND    MAP.ALOWN_DEDUT_TP = 'A'
          AND    MAP.ACCURAL_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP.cpny_id
          AND    PAY.EMPNO = EMP.empid
          AND    EMP.cpny_id = ORG.cpny_id
          AND    EMP.deptno = ORG.DEPTNO
          GROUP  BY ORG.Acc_Org_Exp_Type,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.PAY_AREA_CD,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    PAY.EMPNO;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGECH',
                            'CAL_ACCRUED_PAY_LGETA',
                            'XXACF_CHRS_SALARY_S_IF',
                            'INSERT7',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
    END IF;




  END IF;


  COMMIT;

  /*DBMS_OUTPUT.PUT_LINE( '4. ACCRULE PAY CALCULATION Complited.........');*/

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Data Not Found');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(TO_CHAR(SQLCODE) || ' | ' || SQLERRM);
    ROLLBACK;

END;
/

