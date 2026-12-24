CREATE OR REPLACE PROCEDURE "MQ_SND_PAY_GHRS_LBTSC" (V_PAY_AREA_CD    IN VARCHAR2,
                                  V_PAY_AREA_NO    IN VARCHAR2,
                                  V_YYYYMM         IN VARCHAR2,
                                  V_JOB_TP_GR      IN VARCHAR2, /*CCO 工资传送逻辑*/
                                  V_PROVISION_FLAG IN VARCHAR2,V_OUTPUT_STR     OUT VARCHAR2)  IS
    --TMPVAR       NUMBER;
    S_YYYYMM     VARCHAR2(6);
    V_CNT        VARCHAR2(100);
    V_START_DATE VARCHAR2(6);
    P_YYYYMM     VARCHAR2(6);
  BEGIN
    SYS_BATCH_JOB_MONITOR('LGECH',
                          'START',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                          'any time');


    SELECT PAY_PAY_SND_ERP_SEQ.NEXTVAL INTO V_CNT FROM DUAL;


   BEGIN
     select DISTINCT SUBSTR(to_char(TO_DATE(a.start_day, 'dd'), 'YYYYMMDD'),
                            7,
                            9)
       INTO V_START_DATE
       from AR_STATISTIC_DATE       a,
            AR_STATISTIC_DATE_PARAM b,
            ar_statistic_emptype    e
      where a.stat_no = b.stat_no
        and a.stat_no = e.stat_no
        and b.cpny_id =
            DECODE(SUBSTR('LGECH', 1, 3), 'LGE', 'LGECH', 'LGECH')

        AND ROWNUM = 1
        and e.emp_type_code in
            (select up.jobtype_no
               from HR_JOB_TYPE_SETUP up
              where up.jobtype_group_no = V_JOB_TP_GR
                and up.cpny_id = 'LGECH');
   EXCEPTION
     WHEN NO_DATA_FOUND THEN
       V_START_DATE := NULL;
   END;

    IF V_START_DATE = '01'
    THEN


     P_YYYYMM := V_YYYYMM;
     /* SELECT TO_CHAR(ADD_MONTHS(TO_DATE(V_YYYYMM, 'yyyymm'), -1), 'yyyymm')
      INTO   P_YYYYMM
      FROM   DUAL;*/
    ELSE
      S_YYYYMM := V_YYYYMM;
    END IF;
    BEGIN
      INSERT INTO pay_pay_hist
        (SUBSD_CD,
         EMPNO,
         PAYMNT_MON,
         JOB_TP,
         PAY_AREA_CD,
         GR_CD,
         PAY_CD,
         PAYMNT_AMT,
         REMK,
         RGST_DTIME,
         UPDT_DTIME,
         UPDT_USER,
         USE_YN,pay_area_no)
        SELECT DISTINCT T.SUBSD_CD,
                        T.EMPNO,
                        T.PAYMNT_MON,
                        T.JOB_TP,
                        V_PAY_AREA_CD,
                        'PC005',
                        'ZA01',
                        0,
                        '',
                        SYSDATE,
                        SYSDATE,
                        'CHRS',
                        'Y',t.pay_area_no
        FROM   pay_pay_hist    T
        WHERE  T.SUBSD_CD = 'LGECH'
        AND    T.PAYMNT_MON = S_YYYYMM
        AND    T.EMPNO IN
               (SELECT DISTINCT EMPNO
                 FROM   pay_pay_hist    A
                 WHERE  PAYMNT_MON = S_YYYYMM
                 AND    SUBSD_CD = 'LGECH'
                 AND    PAY_AREA_CD = V_PAY_AREA_CD
                 AND    PAY_AREA_NO = V_PAY_AREA_NO
                 AND    JOB_TP IN  (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
                 AND    PAY_CD <> 'FREETAX'
                 AND    NOT EXISTS
                  (SELECT 'X'
                         FROM   pay_pay_hist
                         WHERE  PAYMNT_MON = S_YYYYMM
                         AND    SUBSD_CD = 'LGECH'
                         AND    PAY_AREA_CD = V_PAY_AREA_CD
                         AND    PAY_AREA_NO = V_PAY_AREA_NO
                         AND    JOB_TP IN
                                 (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
                         AND    EMPNO = A.EMPNO
                         AND    PAY_CD = 'ZA01'));

      DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP    F

      WHERE  F.SUBSIDIARY = 'LGERD'
      AND    F.BRANCH = V_PAY_AREA_CD
      AND    F.PAY_AREA_NO = V_PAY_AREA_NO
      AND    F.YYYYMM = DECODE(V_START_DATE, '01',
        DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM),
       DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)

      )

      AND    F.ATTRIBUTE1 IN
             (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGE',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                          'pay_pay_hist   ',
                          'INSERT1',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;



    IF V_JOB_TP_GR = '211815'  --6  fse
    THEN
      BEGIN
        INSERT INTO Xginf_Pay_Ghrs_History_If_Temp
          SELECT /*+NO_MERGE(EMP) */
           'LGERD' SUBSIDIARY,
           DECODE(V_START_DATE, '01',
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM),
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)

             ) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(
                    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM)

                  || '15', 'YYYYMMDD'),
                  TO_DATE(
                       DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM)
                   || '25', 'YYYYMMDD')) PAYMENT_DATE,
           PAY.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           PAY.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           V_PAY_AREA_CD ACCOUNT_UNIT,
           ORG.ACC_ORG_CODE ACCOUNT_CODE,
           MAP.ACCT_PAY_CD SALARY_TYPE,
           '' GL_ACCOUNT,
           '' REMARK,
           SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                             'ZB01',
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'A',
                      (PAY.PAYMNT_AMT * DECODE(MAP.UPDT_USER, '-1', -1, 1)),
                      0)) DEBIT,
           SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                             'ZB01',
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'D',
                      (PAY.PAYMNT_AMT * DECODE(MAP.UPDT_USER, '-1', -1, 1)),
                      0)) CREDIT,
           'CNY' CURRENCY,
           '' EXCHANGE_RATE,
           '' RATE_DATE,
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD') -
                       TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                               'YYYYMMDD')),
                  1,
                  'N',
                  0,
                  'N',
                  'Y') RETIRE_PAY_FLAG,
           PAY.JOB_TP,
           MAP.JOB_TP_GR,
           '',
           '*',
           'LGECH' || V_PAY_AREA_CD ||     DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM) || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N', --2011.6.2  5月份LGECH改过pay_pay_cd_map对应关系，先将生成的数据状态变为'X',待确认借贷平衡后再手工修改成'N'
           SYSDATE,
           SYSDATE,
           '',
           PAY.PAY_AREA_NO
          FROM   PAY_PAY_HIST PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 HR_EMPLOYEE EMP1,
                 (SELECT G.SUBSD_CD,
                         G.PAYMNT_MON,
                         G.JOB_TP,
                         G.PAY_AREA_CD,
                         G.EMPNO,
                         SUM(DECODE(G.PAY_CD,
                                    'ZA01',
                                    G.PAYMNT_AMT,
                                    G.PAYMNT_AMT * -1 *
                                    DECODE(SIGN(G.PAYMNT_AMT - 0), -1, -1, 1))) AMT
                  FROM   PAY_PAY_HIST G
                  WHERE  G.SUBSD_CD = 'LGECH'
                  AND    G.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    G.PAY_AREA_NO = V_PAY_AREA_NO
                  AND    G.JOB_TP IN  (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
                  AND    G.PAYMNT_MON = S_YYYYMM
                  AND    G.PAY_CD IN ('ZA01',
                                      'AB04',
                                      'AB01',
                                      'AD29',
                                      'AC01',
                                      'AC02',
                                      'AC03',
                                      'AC04',
                                      'AD10',
                                      'AD11')
                  GROUP  BY G.SUBSD_CD,
                            G.PAYMNT_MON,
                            G.JOB_TP,
                            G.PAY_AREA_CD,
                            G.EMPNO) S,
              PA_MASTER C
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = S_YYYYMM
          AND    PAY.JOB_TP IN (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR IN ('211815', '210928')
          AND    MAP.USE_YN = 'Y' --modify guwq 2010.6.9
          AND    MAP.PAY_FLAG = 'Y'

          AND    PAY.SUBSD_CD = C.SUBSD_CD
          AND    PAY.PAY_CD = C.PAY_CD
          AND    PAY.SUBSD_CD = S.SUBSD_CD
          AND    PAY.EMPNO = S.EMPNO
          AND    PAY.PAY_AREA_CD = S.PAY_AREA_CD
          AND    PAY.PAYMNT_MON = S.PAYMNT_MON
          AND    PAY.JOB_TP = S.JOB_TP
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
          AND    EMP1.CPNY_ID = ORG.CPNY_ID
          AND    EMP1.DEPTNO = ORG.DEPTNO
          AND    EMP1.EMPID NOT IN ('CH211762',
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
          GROUP  BY PAY.EMPNO,
                    EMP1.LOCAL_NAME,
                    PAY.PAY_AREA_CD,
                    PAY.PAY_AREA_NO,
                    V_PAY_AREA_CD,
                    ORG.ACC_ORG_CODE,
                    MAP.ACCT_PAY_CD,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR
          /* GROUP BY ORG.ACCT_ORG_CD,PAY.EMPNO,MAP.ACCT_PAY_CD,MAP.JOB_TP_GR ,MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                            'XGINF_PAY_GHRS_HISTORY_IF',
                            'INSERT1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      BEGIN
        UPDATE XGINF_PAY_GHRS_HISTORY_IF
        SET    ATTRIBUTE2 = DECODE(ATTRIBUTE2, '211815', '211018', '210928', '210742')
        WHERE  YYYYMM = DECODE(V_START_DATE, '01',
             DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM),
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
         )
        AND    SUBSIDIARY = 'LGECH'
        AND    BRANCH = V_PAY_AREA_CD
        AND    ATTRIBUTE2 IN ('210928', '211815' )
        AND    ACCOUNT_CODE IN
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
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                            'XGINF_PAY_GHRS_HISTORY_IF',
                            'UPDATE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

    ELSE


      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
          SELECT /*+NO_MERGE(EMP) */
           DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH') SUBSIDIARY,
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(

                   DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM)

                   || '15', 'YYYYMMDD'),
                  TO_DATE(
                  DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM)

                  || '25', 'YYYYMMDD')) PAYMENT_DATE,
           PAY.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           PAY.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           V_PAY_AREA_CD ACCOUNT_UNIT,
           ORG.ACC_ORG_CODE ACCOUNT_CODE,
           MAP.ACCT_PAY_CD SALARY_TYPE,
           '' GL_ACCOUNT,
           '' REMARK,

           SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                             'ZB01',
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'A',
                      DECODE(MAP.HR_PAY_CD, 'ZA01', S.AMT, PAY.PAYMNT_AMT),
                      0)) DEBIT,
           /*SUM(DECODE(DECODE(MAP.ACCT_PAY_CD, 'ZB01', 'D', MAP.ALOWN_DEDUT_TP),'A',pay.PAYMNT_AMT,0)) DEBIT,*/
           SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                             'ZB01',
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'D',
                      PAY.PAYMNT_AMT,
                      0)) CREDIT,
           'CNY' CURRENCY,
           '' EXCHANGE_RATE,
           '' RATE_DATE,
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD') -
                       TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                               'YYYYMMDD')),
                  1,
                  'N',
                  0,
                  'N',
                  'Y') RETIRE_PAY_FLAG,
           PAY.JOB_TP,
           MAP.JOB_TP_GR,
           '',
           '*',
           'LGECH' || V_PAY_AREA_CD ||   DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( V_YYYYMM, 'yyyymm'), -1), 'yyyymm'), V_YYYYMM)  || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N', --2011.6.2  5月份LGECH改过pay_pay_cd_map对应关系，先将生成的数据状态变为'X',待确认借贷平衡后再手工修改成'N'
           SYSDATE,
           SYSDATE,
           PAY.ITEM_NO,
           PAY.PAY_AREA_NO

          /*'201002',DECODE( 'BJO', 'SBJ','LBTSC', 'LGECH' ) , '1' , NVL(ORG.ACC_ORG_CODE,'*'),PAY.EMPNO,MAP.ACCT_PAY_CD,\*PAY.JOB_TP*\ 'T',MAP.ALOWN_DEDUT_TP,
          'BJO','Y',SYSDATE,SYSDATE,'111','CNY',1,       SUM(pay.PAYMNT_AMT),
          'N',      NULL,     '2',        'M',        NULL,    NULL,    SUM(pay.PAYMNT_AMT),
          'N',             SYSDATE,       'I'*/
          FROM   pay_pay_hist    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 HR_EMPLOYEE EMP1,
                 PA_MASTER C,

                 (SELECT G.SUBSD_CD,
                         G.PAYMNT_MON,
                         G.JOB_TP,
                         G.PAY_AREA_CD,
                         G.PAY_AREA_NO,
                         G.EMPNO,
                         SUM(DECODE(G.PAY_CD,
                                    'ZA01',
                                    G.PAYMNT_AMT,
                                    G.PAYMNT_AMT * -1)) AMT
                  FROM   pay_pay_hist    G
                  WHERE  G.SUBSD_CD = 'LGECH'
                  AND    G.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    G.PAY_AREA_NO = V_PAY_AREA_NO
                  AND    G.JOB_TP IN (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
                  AND    G.PAYMNT_MON = S_YYYYMM
                  AND    G.PAY_CD IN ('ZA01',
                                      'AB04',
                                      'AB01',
                                      'AD29',
                                      'AC01',
                                      'AC02',
                                      'AC03',
                                      'AC04',
                                      'AD10',
                                      'AD11')
                  GROUP  BY G.SUBSD_CD,
                            G.PAYMNT_MON,
                            G.JOB_TP,
                            G.PAY_AREA_CD,
                            G.PAY_AREA_NO,
                            G.EMPNO) S
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = V_YYYYMM
          AND    PAY.JOB_TP IN  (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.PAYMNT_AMT<>'0'
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    PAY.SUBSD_CD = S.SUBSD_CD
          AND    PAY.EMPNO = S.EMPNO
          AND    PAY.PAY_AREA_CD = S.PAY_AREA_CD
          AND    PAY.PAYMNT_MON = S.PAYMNT_MON
          AND    PAY.JOB_TP = S.JOB_TP
          AND    PAY.PAY_CD NOT IN ('AA01')
          AND    MAP.JOB_TP_GR = DECODE('211809', '211818', '211809', '*')                --('T', '9', 'T', '*')
          AND    MAP.PAY_FLAG = 'Y'

          AND    PAY.SUBSD_CD = C.SUBSD_CD
          AND    PAY.PAY_CD = C.PAY_CD
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
          AND    EMP1.CPNY_ID = ORG.CPNY_ID
          AND    EMP1.DEPTNO = ORG.DEPTNO
          GROUP  BY PAY.EMPNO,
                    EMP1.LOCAL_NAME,
                    PAY.PAY_AREA_CD,
                    PAY.PAY_AREA_NO,
                    V_PAY_AREA_CD,
                    ORG.ACC_ORG_CODE,
                    MAP.ACCT_PAY_CD,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    PAY.ITEM_NO

          /*GROUP BY ORG.ACC_ORG_CODE,PAY.EMPNO,MAP.ACCT_PAY_CD,PAY.JOB_TP,MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP ',
                            'INSERT2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

    END IF;
    BEGIN
      DELETE FROM pay_pay_hist    O
      WHERE  O.SUBSD_CD = 'LGECH'
      AND    O.PAYMNT_MON = S_YYYYMM
      AND    O.PAY_AREA_CD = V_PAY_AREA_CD
      AND    O.PAY_AREA_NO = V_PAY_AREA_NO
      AND    O.PAY_CD = 'ZA01'
      AND    NVL(O.PAYMNT_AMT, 0) = 0
      AND    O.JOB_TP IN  (select up.jobtype_no
              from HR_JOB_TYPE_SETUP up
             where up.jobtype_group_no =V_JOB_TP_GR
               and up.cpny_id ='LGECH');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGE',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                          'pay_pay_hist',
                          'DELETE',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;
    MQ_SND_CAIWU_TRANS(S_YYYYMM,  V_PAY_AREA_CD,
                                               V_JOB_TP_GR,
                                               V_PAY_AREA_NO,
                                               V_START_DATE,
                                               P_YYYYMM,V_OUTPUT_STR
                                               );
    RETURN;
    SYS_BATCH_JOB_MONITOR('LGECH',
                          'END',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LBTSC',
                          'any time');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                           '-- PKG_MQ_INFO.MQ_SND_PAY_LBTSC ERROR -- ' ||
                           SQLERRM);
  END;

  /*ADD GUWQ 2010.4.27  增加将工资数据传给GHRS的功能       END*/
/

