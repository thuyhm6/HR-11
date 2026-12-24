CREATE OR REPLACE PROCEDURE "MQ_SND_PAY_GHRS_PRODUCE" (
                                  V_SUBSD_CD    IN VARCHAR2, --大区
                                  V_YYYYMM         IN VARCHAR2, --工资月
                                  V_JOB_TP_GR      IN VARCHAR2,  --人员类型组
                                   V_OUTPUT_STR     OUT VARCHAR2
                                    ) IS


    V_CNT        VARCHAR2(100);
    V_JOB_ER     VARCHAR2(50);
     V_IF_NUM          NUMBER;
     V_IF_COUNT        NUMBER;
    -------------------------------------CSR:C20120329_78759 begin------------------


    --财务传送除CH以外的其他生产法人
    -------------------------------------CSR:C20120329_78759 end------------------
  BEGIN


       BEGIN

    DELETE XGINF_PAY_GHRS_HISTORY_IF_TEMP
     WHERE SUBSIDIARY = V_SUBSD_CD
       AND YYYYMM = V_YYYYMM
       AND ATTRIBUTE1 IN (select up.jobtype_no
                            from HR_JOB_TYPE_SETUP up
                           where up.jobtype_group_no = V_JOB_TP_GR
                             and up.cpny_id = V_SUBSD_CD);

    /*根据GERP的要求，增加Sequence区分   guwq add 2010.7.6*/
    SELECT PAY_PAY_SND_ERP_SEQ.NEXTVAL INTO V_CNT FROM DUAL;
       END;
       V_JOB_ER := GET_DESCRIPTION(V_JOB_TP_GR,'211807') ; --获取人员类型组的code;
       IF  V_SUBSD_CD = 'LGEHN'  THEN

           INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                  SELECT V_SUBSD_CD SUBSIDIARY,
                         V_YYYYMM YYYYMM,
                         TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                         V_SUBSD_CD BRANCH,
                         'Monthly' PERIOD,
                         P.EMPNO EMPLOYEE_NUMBER,
                         M.LOCAL_NAME EMPLOYEE_NAME,
                         O.ACC_DIV_CODE ACCOUNT_UNIT,
                         O.ACC_ORG_CODE ACCOUNT_CODE,
                         P.PAY_CD SALARY_TYPE,
                         '' GL_ACCOUNT,
                         '' REMARK,
                         DECODE(C.PAYMNT_AMT_TP,'A',P.PAYMNT_AMT,0) DEBIT,
                         DECODE(DECODE(C.PAY_CD, 'ZB01', 'D', C.PAYMNT_AMT_TP),'D',P.PAYMNT_AMT,0) CREDIT,
                         'CNY' CURRENCY,
                         '' EXCHANGE_RATE,
                         '' RATE_DATE,
                         DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD')  - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                         P.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,SYSDATE,
                                      P.ITEM_NO,''
                    FROM PAY_PAY_HIST   P,
                         PA_MASTER C,
                         HR_DEPARTMENT O,
                         HR_EMPLOYEE M
                   WHERE P.SUBSD_CD = V_SUBSD_CD
                     AND P.PAYMNT_MON = V_YYYYMM
                     AND P.PAY_AREA_CD = V_SUBSD_CD
                     AND M.CPNY_ID=P.SUBSD_CD
                     AND P.EMPNO = M.EMPID
                     AND P.JOB_TP IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                     AND C.SUBSD_CD = P.SUBSD_CD
                     AND C.PAY_CD NOT LIKE 'DC%'
                     AND C.PAY_CD NOT IN ('AD10', 'AD11', 'DD10', 'DD11', 'DF25', 'ZA01')
                     AND C.PAY_CD = P.PAY_CD
                     AND C.ACCT_TRANS_YN = 'Y'
                     AND O.DEPTNO = M.DEPTNO
                     AND O.CPNY_ID = V_SUBSD_CD
                     AND O.ACC_ORG_USE_YN = 'Y'
                  UNION ALL
                  SELECT V_SUBSD_CD SUBSIDIARY,
                         V_YYYYMM YYYYMM,
                         TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                         V_SUBSD_CD BRANCH,
                         'Monthly' PERIOD,
                         M.EMPID EMPLOYEE_NUMBER,
                         M.LOCAL_NAME EMPLOYEE_NAME,
                         O.ACC_DIV_CODE ACCOUNT_UNIT,
                         O.ACC_ORG_CODE ACCOUNT_CODE,
                         DECODE(X.PAY_CD, 'AD10', X.PAY_CD, 'AC99') SALARY_TYPE,
                         '' GL_ACCOUNT,
                         '' REMARK,
                         DECODE(X.PAY_CD, 'AD10', Z.AD10_AMOUNT, Z.DC_AMOUNT) DEBIT,
                         0 CREDIT,
                         'CNY' CURRENCY,
                         '' EXCHANGE_RATE,
                         '' RATE_DATE,
                         DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD')  - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                         Z.JOB_TP JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,SYSDATE,
                                      Z.ITEM_NO,''
                    FROM PA_MASTER X,
                         (SELECT H.EMPNO EMPNO,H.JOB_TP, SUM(H.PAYMNT_AMT) PAYMNT_AMT,
                                 SUM(DECODE(SUBSTR(H.PAY_CD, 1, 2), 'DC', H.PAYMNT_AMT)) * -1 DC_AMOUNT,
                                 SUM(NVL(DECODE(H.PAY_CD, 'AD10', H.PAYMNT_AMT), 0) -
                                     NVL(DECODE(H.PAY_CD, 'DD10', H.PAYMNT_AMT), 0)) AD10_AMOUNT,
                                     H.ITEM_NO,''
                            FROM PAY_PAY_HIST   H,PA_MASTER C
                           WHERE H.SUBSD_CD = V_SUBSD_CD
                             AND H.PAYMNT_MON = V_YYYYMM
                             AND H.PAY_AREA_CD = V_SUBSD_CD
                             AND H.JOB_TP IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)  --原来用的 LIKE
                             AND C.SUBSD_CD = H.SUBSD_CD
                             AND C.PAY_CD = H.PAY_CD
                             AND H.PAY_CD <> 'DD01'
                            -- AND C.GR_CD = 'PC005'
                             AND C.ACCT_TRANS_YN = 'Y'
                           GROUP BY H.EMPNO,H.ITEM_NO,H.JOB_TP) Z,

                         HR_DEPARTMENT O,
                         HR_EMPLOYEE M
                   WHERE X.SUBSD_CD = V_SUBSD_CD
                     AND M.DEPTNO = O.DEPTNO
                     AND O.ACC_ORG_USE_YN = 'Y'
                     AND X.PAY_CD IN ('AD10', 'AC99')
                      AND X.SUBSD_CD=M.CPNY_ID
                     AND Z.EMPNO = M.EMPID
                     AND DECODE(X.PAY_CD, 'AD10', Z.AD10_AMOUNT, Z.DC_AMOUNT) <> 0
                  UNION ALL
                  SELECT
                         V_SUBSD_CD SUBSIDIARY,
                         V_YYYYMM YYYYMM,
                         TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                         V_SUBSD_CD BRANCH,
                         'Monthly' PERIOD,
                         M.EMPID EMPLOYEE_NUMBER,
                         M.LOCAL_NAME EMPLOYEE_NAME,
                         O.ACC_DIV_CODE ACCOUNT_UNIT,
                         O.ACC_ORG_CODE ACCOUNT_CODE,
                         DECODE(X.PAY_CD, 'DD99', X.PAY_CD, 'DF25') SALARY_TYPE,
                         '' GL_ACCOUNT,
                         '' REMARK,
                         0 DEBIT,
                         DECODE(X.PAY_CD, 'DF25',Z.DF25_AMOUNT,0) CREDIT,
                         'CNY' CURRENCY,
                         '' EXCHANGE_RATE,
                         '' RATE_DATE,
                         DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD')  - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                         Z.JOB_TP JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,SYSDATE,
                                      Z.ITEM_NO,''
                    FROM PA_MASTER X,
                         (SELECT H.EMPNO EMPNO,H.JOB_TP,SUM(H.PAYMNT_AMT) PAYMNT_AMT,
                                 SUM(NVL(DECODE(H.PAY_CD, 'DF25', H.PAYMNT_AMT), 0) -
                                     NVL(DECODE(H.PAY_CD, 'AD25', H.PAYMNT_AMT), 0)) DF25_AMOUNT,
                                     H.ITEM_NO
                            FROM PAY_PAY_HIST   H, PA_MASTER C
                           WHERE H.SUBSD_CD = V_SUBSD_CD
                             AND H.PAYMNT_MON = V_YYYYMM
                             AND H.PAY_AREA_CD = V_SUBSD_CD
                             AND H.JOB_TP IN    (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                              AND C.SUBSD_CD = H.SUBSD_CD
                             AND C.PAY_CD = H.PAY_CD
                             AND H.PAY_CD <> 'DD01'
                           --   AND C.GR_CD = 'PC005'
                              AND C.ACCT_TRANS_YN = 'Y'
                           GROUP BY H.EMPNO,H.ITEM_NO,H.JOB_TP) Z,
                         HR_DEPARTMENT O,
                         HR_EMPLOYEE M
                   WHERE X.SUBSD_CD = V_SUBSD_CD
                     AND M.DEPTNO = O.DEPTNO
                     AND O.ACC_ORG_USE_YN = 'Y'
                     AND X.PAY_CD IN ('DF25')
                     AND Z.JOB_TP IN    (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                     AND X.SUBSD_CD=M.CPNY_ID
                     AND Z.EMPNO=M.EMPID
                     AND DECODE(X.PAY_CD, 'DF25', Z.DF25_AMOUNT) <> 0;

         ELSIF V_SUBSD_CD = 'LGEKS'  THEN
                    ---ks法人


                            INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                              (SELECT V_SUBSD_CD SUBSIDIARY,
                                      V_YYYYMM YYYYMM,
                                      TO_DATE(V_YYYYMM || '25', 'YYYYMMDD') PAYMENT_DATE,
                                      V_SUBSD_CD BRANCH,
                                      'Monthly' PERIOD,
                                      M.EMPID EMPLOYEE_NUMBER,
                                      M.LOCAL_NAME EMPLOYEE_NAME,
                                      DECODE(PAY.SUBSD_CD,

                                             'LGEKS',
                                             DECODE(ORG.ACC_DIV_CODE,
                                                    'AAA',
                                                    'AAZ',
                                                    ORG.ACC_DIV_CODE),


                                             ORG.ACC_DIV_CODE) ACCOUNT_UNIT,
                                      NVL(ORG.ACC_ORG_CODE, 'GHRS') ACCOUNT_CODE,
                                      PAY.PAY_CD SALARY_TYPE,
                                      '' GL_ACCOUNT,
                                      '' REMARK,
                                       DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                            'DC02',PAY.PAYMNT_AMT * -1,
                            'DC03',PAY.PAYMNT_AMT * -1,
                            'DC04',PAY.PAYMNT_AMT * -1,
                            'DC05',PAY.PAYMNT_AMT * -1,
                            'DC06',PAY.PAYMNT_AMT * -1,
                            'DC07',PAY.PAYMNT_AMT * -1,
                            'DC08',PAY.PAYMNT_AMT * -1,
                            'DC09',PAY.PAYMNT_AMT * -1,
                            'DC10',PAY.PAYMNT_AMT * -1,
                            'DC11',PAY.PAYMNT_AMT * -1,
                            'DC12',PAY.PAYMNT_AMT * -1,
                            'DC15',PAY.PAYMNT_AMT * -1,
                            'DC18',PAY.PAYMNT_AMT * -1,
                            'DC19',PAY.PAYMNT_AMT * -1,
                            'DC20',PAY.PAYMNT_AMT * -1,
                            'DC21',PAY.PAYMNT_AMT * -1,
                            'DC22',PAY.PAYMNT_AMT * -1,
                            'DC30',PAY.PAYMNT_AMT * -1,
                            'DD05',PAY.PAYMNT_AMT * -1,
                            'DD13',PAY.PAYMNT_AMT * -1,
                            'DD10',PAY.PAYMNT_AMT * -1,
                            'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
          DECODE(PAY.PAY_CD,'DC01',0,
                            'DC02',0,
                            'DC03',0,
                            'DC04',0,
                            'DC05',0,
                            'DC06',0,
                            'DC07',0,
                            'DC08',0,
                            'DC09',0,
                            'DC10',0,
                            'DC11',0,
                            'DC12',0,
                            'DC15',0,
                            'DC18',0,
                            'DC19',0,
                            'DC20',0,
                            'DC21',0,
                            'DC22',0,
                            'DC30',0,
                            'DD05',0,
                            'DD13',0,
                            'DD10',0,
                            'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                                      'CNY' CURRENCY,
                                      '' EXCHANGE_RATE,
                                      '' RATE_DATE,
                                      DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD')  -
                                                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')),
                                             1,
                                             'N',
                                             0,
                                             'N',
                                             'Y') RETIRE_PAY_FLAG,
                                      PAY.JOB_TP,
                                      '*',
                                      '',
                                      '*',
                                      V_SUBSD_CD || V_SUBSD_CD || V_YYYYMM || V_CNT,
                                      '',
                                      '',
                                      '',
                                      '',
                                      '',
                                      sysdate,
                                      'N',
                                      SYSDATE,
                                      SYSDATE,
                                      PAY.ITEM_NO,''
                                 FROM
                                      HR_DEPARTMENT ORG,
                                      PAY_PAY_HIST   PAY,
                                      PA_MASTER CD,
                                      HR_EMPLOYEE M
                                WHERE PAY.PAYMNT_MON = V_YYYYMM
                                  AND PAY.SUBSD_CD = V_SUBSD_CD
                                  AND PAY.PAY_AREA_CD = V_SUBSD_CD
                                  AND PAY.USE_YN = 'Y'
                                   AND PAY.JOB_TP IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                                  AND CD.ACCT_TRANS_YN = 'Y'
                                  AND PAY.SUBSD_CD = ORG.CPNY_ID
                                   AND M.DEPTNO=ORG.DEPTNO
                             /*       AND PAY.ITEM_NO   IN
                         (    SELECT ITEM_NO FROM PA_ITEM_MAP_V VV WHERE
                         VV.TO_FINANCE_FLAG='1' AND VV.CPNY_ID= V_SUBSD_CD)  --财务标识为 1的传送*/
                                  AND PAY.SUBSD_CD = CD.SUBSD_CD
                                  AND PAY.SUBSD_CD = M.CPNY_ID
                                  AND PAY.EMPNO = M.EMPID
                                  AND PAY.PAY_CD = CD.PAY_CD
                                  AND PAY.PAYMNT_AMT <> 0);


        ELSIF  V_SUBSD_CD = 'LGEND'  THEN



                      INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                           SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),

                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               PAY.PAY_CD SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0) DEBIT,
                               DECODE(DECODE(CD.PAYMNT_AMT_TP,'N','D',CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0) CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                      FROM
                           HR_DEPARTMENT     ORG,
                           PAY_PAY_HIST   PAY,
                           PA_MASTER CD,
                           HR_EMPLOYEE M
                      WHERE PAY.PAYMNT_MON = V_YYYYMM
                        AND PAY.SUBSD_CD   = V_SUBSD_CD
                        AND PAY.PAY_AREA_CD =V_SUBSD_CD
                        AND PAY.USE_YN     = 'Y'
                        AND PAY.JOB_TP IN
                          (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND PAY.SUBSD_CD   = ORG.CPNY_ID

                        AND PAY.SUBSD_CD   = CD.SUBSD_CD
                        AND PAY.PAY_CD     = CD.PAY_CD
                        AND PAY.SUBSD_CD=M.CPNY_ID
                        AND PAY.EMPNO=M.EMPID
                        AND M.DEPTNO=ORG.DEPTNO
                        AND M.CPNY_ID=ORG.CPNY_ID
                        AND CD.ACCT_TRANS_YN = 'Y'
                        AND CD.PAY_CD NOT LIKE 'DC%'
                        AND CD.PAY_CD NOT IN ( 'AD10',         'AD99',      'DD10' ,
                        'DD11',      'DD99',      'ZA01' )
                        AND PAY.PAYMNT_AMT <>0
                      UNION ALL
                      SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),

                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               'A'||SUBSTR(PAY.PAY_CD,2) SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               PAY.PAYMNT_AMT DEBIT,
                               0 CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                      FROM
                           HR_DEPARTMENT     ORG,
                           PAY_PAY_HIST   PAY,
                           PA_MASTER CD,
                           HR_EMPLOYEE M
                      WHERE PAY.PAYMNT_MON = V_YYYYMM
                        AND PAY.SUBSD_CD   = V_SUBSD_CD
                        AND PAY.PAY_AREA_CD =V_SUBSD_CD
                        AND PAY.USE_YN     = 'Y'
                                   AND PAY.JOB_TP  IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND PAY.SUBSD_CD   = ORG.CPNY_ID
                         AND M.DEPTNO=ORG.DEPTNO
                        AND PAY.SUBSD_CD   = CD.SUBSD_CD
                        AND PAY.PAY_CD     = CD.PAY_CD
                        AND PAY.SUBSD_CD=M.CPNY_ID
                        AND PAY.EMPNO=M.EMPID
                        AND M.CPNY_ID = ORG.CPNY_ID
                        AND CD.ACCT_TRANS_YN = 'Y'
                        AND (CD.PAY_CD BETWEEN 'DF01' AND 'DF17' OR CD.PAY_CD ='DG01' )
                        AND PAY.SUBSD_CD <>'LGESY'
                        AND PAY.PAYMNT_AMT <>0
                      UNION ALL
                      SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(M.CPNY_ID,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                              DECODE( X.PAY_CD, 'AD10', X.PAY_CD, 'AD99', X.PAY_CD, 'AC99' ) SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               SUM(DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT, 'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT )) DEBIT,
                               0 CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               Z.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      Z.ITEM_NO,''
                      FROM PA_MASTER X,
                        (

                          SELECT H.SUBSD_CD,H.EMPNO EMPNO,H.JOB_TP,H.PAY_CD,SUM(H.PAYMNT_AMT) PAYMNT_AMT,
                            SUM( DECODE( SUBSTR( H.PAY_CD, 1, 2 ), 'DC', H.PAYMNT_AMT ) ) * -1 DC_AMOUNT,
                            SUM( NVL( DECODE( H.PAY_CD, 'AD10', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD10', H.PAYMNT_AMT ), 0 ) ) AD10_AMOUNT,
                            SUM( NVL( DECODE( H.PAY_CD, 'AD99', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD99', H.PAYMNT_AMT ), 0 ) ) AD99_AMOUNT,
                            H.ITEM_NO
                          FROM PAY_PAY_HIST   H,
                            PA_MASTER C
                          WHERE H.SUBSD_CD =  V_SUBSD_CD
                            AND H.PAYMNT_MON = V_YYYYMM
                            AND H.PAY_AREA_CD = V_SUBSD_CD
                            AND C.SUBSD_CD = H.SUBSD_CD
                            AND C.PAY_CD = H.PAY_CD
                            AND C.ACCT_TRANS_YN  = 'Y'
                          GROUP BY H.SUBSD_CD,H.EMPNO,H.PAY_CD,H.ITEM_NO,H.JOB_TP) Z,

                            HR_DEPARTMENT ORG,
                           HR_EMPLOYEE M
                      WHERE X.SUBSD_CD = V_SUBSD_CD
                        AND M.CPNY_ID = ORG.CPNY_ID
                        AND X.SUBSD_CD=ORG.CPNY_ID
                        AND M.DEPTNO = ORG.DEPTNO
                        AND M.EMPID = Z.EMPNO
                        AND M.CPNY_ID = Z.SUBSD_CD
                        AND X.USE_YN='Y'
                        AND X.PAY_CD IN (
                            'AD10',
                            'AD99',
                            'AA01' )
                        AND Z.EMPNO = M.EMPID
                                   AND Z.JOB_TP  IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT,  'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT ) <> 0
                 GROUP BY X.SUBSD_CD,M.CPNY_ID,M.EMPID,M.LOCAL_NAME, Z.JOB_TP,ORG.ACC_DIV_CODE,ORG.ACC_ORG_CODE,X.PAY_CD,Z.ITEM_NO,TO_CHAR(M.DATE_LEFT,'YYYYMMDD');




         ELSIF  V_SUBSD_CD = 'LGEPN'  THEN



                  INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                      (
                       SELECT
                              V_SUBSD_CD SUBSIDIARY,
                           V_YYYYMM YYYYMM,
                           TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                           V_SUBSD_CD BRANCH,
                           'Monthly' PERIOD,
                           M.EMPID EMPLOYEE_NUMBER,
                           M.LOCAL_NAME EMPLOYEE_NAME,
                           DECODE(PAY.SUBSD_CD,

                        'LGEPN',DECODE(ORG.ACC_DIV_CODE,'EPN','DFZ',ORG.ACC_DIV_CODE),
                                       'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                        ORG.ACC_DIV_CODE
                        ) ACCOUNT_UNIT,
                           NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                           DECODE(PAY.PAY_CD,'DD10','AD10',PAY.PAY_CD) SALARY_TYPE,
                           '' GL_ACCOUNT,
                           '' REMARK,
                            DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                                              'DC02',PAY.PAYMNT_AMT * -1,
                                              'DC03',PAY.PAYMNT_AMT * -1,
                                              'DC04',PAY.PAYMNT_AMT * -1,
                                              'DC05',PAY.PAYMNT_AMT * -1,
                                              'DC06',PAY.PAYMNT_AMT * -1,
                                              'DC07',PAY.PAYMNT_AMT * -1,
                                              'DC08',PAY.PAYMNT_AMT * -1,
                                              'DC09',PAY.PAYMNT_AMT * -1,
                                              'DC10',PAY.PAYMNT_AMT * -1,
                                              'DC11',PAY.PAYMNT_AMT * -1,
                                              'DC12',PAY.PAYMNT_AMT * -1,
                                              'DC15',PAY.PAYMNT_AMT * -1,
                                              'DC18',PAY.PAYMNT_AMT * -1,
                                              'DC19',PAY.PAYMNT_AMT * -1,
                                              'DC20',PAY.PAYMNT_AMT * -1,
                                              'DC21',PAY.PAYMNT_AMT * -1,
                                              'DC22',PAY.PAYMNT_AMT * -1,
                                              'DC30',PAY.PAYMNT_AMT * -1,
                                              'DD18',PAY.PAYMNT_AMT * -1,
                  							'DF01',PAY.PAYMNT_AMT,
                                'DD10',PAY.PAYMNT_AMT * -1,
                                              'DF02',PAY.PAYMNT_AMT,
                                              'DF03',PAY.PAYMNT_AMT,
                                              'DF04',PAY.PAYMNT_AMT,
                                              'DF05',PAY.PAYMNT_AMT,
                                              'DF06',PAY.PAYMNT_AMT,
                                              'DF10',PAY.PAYMNT_AMT,
                                              'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
                            DECODE(PAY.PAY_CD,'DC01',0,
                                              'DC02',0,
                                              'DC03',0,
                                              'DC04',0,
                                              'DC05',0,
                                              'DC06',0,
                                              'DC07',0,
                                              'DC08',0,
                                              'DC09',0,
                                              'DC10',0,
                                              'DC11',0,
                                              'DC12',0,
                                              'DC15',0,
                                              'DC18',0,
                                              'DC19',0,
                                              'DC20',0,
                                              'DC21',0,
                                              'DC22',0,
                                              'DC30',0,
                                              'DD18',0,
                                   'DD10',0,
                  							'DF01',PAY.PAYMNT_AMT,
                                              'DF02',PAY.PAYMNT_AMT,
                                              'DF03',PAY.PAYMNT_AMT,
                                              'DF04',PAY.PAYMNT_AMT,
                                              'DF05',PAY.PAYMNT_AMT,
                                              'DF06',PAY.PAYMNT_AMT,
                                              'DF10',PAY.PAYMNT_AMT,
                                              'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                           'CNY' CURRENCY,
                           '' EXCHANGE_RATE,
                           '' RATE_DATE,
                           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                           PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                  FROM
                       HR_DEPARTMENT     ORG,
                    PAY_PAY_HIST   PAY,
                       PA_MASTER CD,
                       HR_EMPLOYEE M
                  WHERE PAY.PAYMNT_MON =  V_YYYYMM
                    AND PAY.SUBSD_CD   =  V_SUBSD_CD
                    AND PAY.PAY_AREA_CD = V_SUBSD_CD
                    AND PAY.USE_YN     = 'Y'
                    AND CD.ACCT_TRANS_YN ='Y'

                    AND PAY.SUBSD_CD   = ORG.CPNY_ID
                                   AND PAY.JOB_TP  IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND M.DEPTNO=ORG.DEPTNO(+)
                    AND PAY.SUBSD_CD   = CD.SUBSD_CD
                    AND PAY.SUBSD_CD=M.CPNY_ID
                    AND PAY.EMPNO=M.EMPID
                    AND PAY.PAY_CD     = CD.PAY_CD
                    AND PAY.PAYMNT_AMT <>0);


            ELSIF  V_SUBSD_CD = 'LGEQA'  THEN


                    INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                        (
                         SELECT
                                V_SUBSD_CD SUBSIDIARY,
                             V_YYYYMM YYYYMM,
                             TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                             V_SUBSD_CD BRANCH,
                             'Monthly' PERIOD,
                             M.EMPID EMPLOYEE_NUMBER,
                             M.LOCAL_NAME EMPLOYEE_NAME,
                             DECODE(PAY.SUBSD_CD,

                                         'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                          ORG.ACC_DIV_CODE
                          ) ACCOUNT_UNIT,
                             NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                             PAY.PAY_CD SALARY_TYPE,
                             '' GL_ACCOUNT,
                             '' REMARK,
                            DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                            'DC02',PAY.PAYMNT_AMT * -1,
                            'DC03',PAY.PAYMNT_AMT * -1,
                            'DC04',PAY.PAYMNT_AMT * -1,
                            'DC05',PAY.PAYMNT_AMT * -1,
                            'DC06',PAY.PAYMNT_AMT * -1,
                            'DC07',PAY.PAYMNT_AMT * -1,
                            'DC08',PAY.PAYMNT_AMT * -1,
                            'DC09',PAY.PAYMNT_AMT * -1,
                            'DC10',PAY.PAYMNT_AMT * -1,
                            'DC11',PAY.PAYMNT_AMT * -1,
                            'DC12',PAY.PAYMNT_AMT * -1,
                            'DC15',PAY.PAYMNT_AMT * -1,
                            'DC18',PAY.PAYMNT_AMT * -1,
                            'DC19',PAY.PAYMNT_AMT * -1,
                            'DC20',PAY.PAYMNT_AMT * -1,
                            'DC21',PAY.PAYMNT_AMT * -1,
                            'DC22',PAY.PAYMNT_AMT * -1,
                            'DC30',PAY.PAYMNT_AMT * -1,
                            'DD10',PAY.PAYMNT_AMT * -1,
                            'DD11',PAY.PAYMNT_AMT * -1,
                            'DF01',PAY.PAYMNT_AMT,
                            'DF02',PAY.PAYMNT_AMT,
                            'DF03',PAY.PAYMNT_AMT,
                            'DF04',PAY.PAYMNT_AMT,
                            'DF05',PAY.PAYMNT_AMT,
                            'DF06',PAY.PAYMNT_AMT,
                            'DF10',PAY.PAYMNT_AMT,
                            'DF12',PAY.PAYMNT_AMT,
                            'DF13',PAY.PAYMNT_AMT,
                            'DF15',PAY.PAYMNT_AMT,
                            'DF16',PAY.PAYMNT_AMT,
                            'DF17',PAY.PAYMNT_AMT,
                            'DF28',PAY.PAYMNT_AMT,
                            'DF31',PAY.PAYMNT_AMT,
                            'DF33',PAY.PAYMNT_AMT,
                            'DG01',PAY.PAYMNT_AMT,
                            'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
          DECODE(PAY.PAY_CD,'DC01',0,
                            'DC02',0,
                            'DC03',0,
                            'DC04',0,
                            'DC05',0,
                            'DC06',0,
                            'DC07',0,
                            'DC08',0,
                            'DC09',0,
                            'DC10',0,
                            'DC11',0,
                            'DC12',0,
                            'DC15',0,
                            'DC18',0,
                            'DC19',0,
                            'DC20',0,
                            'DC21',0,
                            'DC22',0,
                            'DC30',0,
                            'DD10',0,
                            'DD11',0,
                            'DF01',PAY.PAYMNT_AMT,
                            'DF02',PAY.PAYMNT_AMT,
                            'DF03',PAY.PAYMNT_AMT,
                            'DF04',PAY.PAYMNT_AMT,
                            'DF05',PAY.PAYMNT_AMT,
                            'DF06',PAY.PAYMNT_AMT,
                            'DF10',PAY.PAYMNT_AMT,
                            'DF12',PAY.PAYMNT_AMT,
                            'DF13',PAY.PAYMNT_AMT,
                            'DF15',PAY.PAYMNT_AMT,
                            'DF16',PAY.PAYMNT_AMT,
                            'DF17',PAY.PAYMNT_AMT,
                            'DF28',PAY.PAYMNT_AMT,
                            'DF31',PAY.PAYMNT_AMT,
                            'DF33',PAY.PAYMNT_AMT,
                            'DG01',PAY.PAYMNT_AMT,
                            'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                             'CNY' CURRENCY,
                             '' EXCHANGE_RATE,
                             '' RATE_DATE,
                             DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                             PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                    FROM
                         HR_DEPARTMENT     ORG,
                      PAY_PAY_HIST   PAY,
                         PA_MASTER CD,
                         HR_EMPLOYEE M
                    WHERE PAY.PAYMNT_MON =  V_YYYYMM
                      AND PAY.SUBSD_CD   =  V_SUBSD_CD
                      AND PAY.PAY_AREA_CD = V_SUBSD_CD
                      AND PAY.USE_YN     = 'Y'
                      AND CD.ACCT_TRANS_YN ='Y'
                                   AND PAY.JOB_TP   IN
                                 (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                      AND PAY.SUBSD_CD   = ORG.CPNY_ID
                      AND M.CPNY_ID    = ORG.CPNY_ID
                      AND PAY.SUBSD_CD   = CD.SUBSD_CD
                      AND M.DEPTNO=ORG.DEPTNO
                      AND PAY.SUBSD_CD=M.CPNY_ID
                      AND PAY.EMPNO=M.EMPID
                      AND PAY.PAY_CD     = CD.PAY_CD
                      AND PAY.PAYMNT_AMT <>0);


     ELSIF  V_SUBSD_CD = 'LGEQD'  THEN




                  INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                      (
                       SELECT
                              V_SUBSD_CD SUBSIDIARY,
                           V_YYYYMM YYYYMM,
                           TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                           V_SUBSD_CD BRANCH,
                           'Monthly' PERIOD,
                           M.EMPID EMPLOYEE_NUMBER,
                           M.LOCAL_NAME EMPLOYEE_NAME,
                           DECODE(PAY.SUBSD_CD,

                                       'LGEQD',DECODE(ORG.ACC_DIV_CODE,'ADM','WWZ',ORG.ACC_DIV_CODE),

                                       'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                        ORG.ACC_DIV_CODE
                        ) ACCOUNT_UNIT,
                           NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                           PAY.PAY_CD SALARY_TYPE,
                           '' GL_ACCOUNT,
                           '' REMARK,
                            DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                                              'DC02',PAY.PAYMNT_AMT * -1,
                                              'DC03',PAY.PAYMNT_AMT * -1,
                                              'DC04',PAY.PAYMNT_AMT * -1,
                                              'DC05',PAY.PAYMNT_AMT * -1,
                                              'DC06',PAY.PAYMNT_AMT * -1,
                                              'DC07',PAY.PAYMNT_AMT * -1,
                                              'DC08',PAY.PAYMNT_AMT * -1,
                                              'DC09',PAY.PAYMNT_AMT * -1,
                                              'DC10',PAY.PAYMNT_AMT * -1,
                                              'DC11',PAY.PAYMNT_AMT * -1,
                                              'DC12',PAY.PAYMNT_AMT * -1,
                                              'DC15',PAY.PAYMNT_AMT * -1,
                                              'DC18',PAY.PAYMNT_AMT * -1,
                                              'DC19',PAY.PAYMNT_AMT * -1,
                                              'DC20',PAY.PAYMNT_AMT * -1,
                                              'DC21',PAY.PAYMNT_AMT * -1,
                                              'DC22',PAY.PAYMNT_AMT * -1,
                                              'DC30',PAY.PAYMNT_AMT * -1,
                                              'DD10',PAY.PAYMNT_AMT * -1,
                                              'DD11',PAY.PAYMNT_AMT * -1,
                                              'DF01',PAY.PAYMNT_AMT,
                                              'DF02',PAY.PAYMNT_AMT,
                                              'DF03',PAY.PAYMNT_AMT,
                                              'DF04',PAY.PAYMNT_AMT,
                                              'DF05',PAY.PAYMNT_AMT,
                                              'DF06',PAY.PAYMNT_AMT,
                                              'DF10',PAY.PAYMNT_AMT,
                                              'DG01',PAY.PAYMNT_AMT,
                                              'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
                            DECODE(PAY.PAY_CD,'DC01',0,
                                              'DC02',0,
                                              'DC03',0,
                                              'DC04',0,
                                              'DC05',0,
                                              'DC06',0,
                                              'DC07',0,
                                              'DC08',0,
                                              'DC09',0,
                                              'DC10',0,
                                              'DC11',0,
                                              'DC12',0,
                                              'DC15',0,
                                              'DC18',0,
                                              'DC19',0,
                                              'DC20',0,
                                              'DC21',0,
                                              'DC22',0,
                                              'DC30',0,
                                              'DD10',0,
                                              'DD11',0,
                                              'DF01',PAY.PAYMNT_AMT,
                                              'DF02',PAY.PAYMNT_AMT,
                                              'DF03',PAY.PAYMNT_AMT,
                                              'DF04',PAY.PAYMNT_AMT,
                                              'DF05',PAY.PAYMNT_AMT,
                                              'DF06',PAY.PAYMNT_AMT,
                                              'DF10',PAY.PAYMNT_AMT,
                                              'DG01',PAY.PAYMNT_AMT,
                                              'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                           'CNY' CURRENCY,
                           '' EXCHANGE_RATE,
                           '' RATE_DATE,
                           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                           PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                  FROM
                       HR_DEPARTMENT     ORG,
                    PAY_PAY_HIST   PAY,
                       PA_MASTER CD,
                       HR_EMPLOYEE M
                  WHERE PAY.PAYMNT_MON =  V_YYYYMM
                    AND PAY.SUBSD_CD   =  V_SUBSD_CD
                    AND PAY.PAY_AREA_CD = V_SUBSD_CD
                    AND PAY.USE_YN     = 'Y'
                    AND CD.ACCT_TRANS_YN ='Y'
                                   AND PAY.JOB_TP  IN
                                  (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND PAY.SUBSD_CD   = ORG.CPNY_ID
                    AND M.CPNY_ID     = ORG.CPNY_ID
                    AND PAY.SUBSD_CD   = CD.SUBSD_CD
                    AND PAY.SUBSD_CD=M.CPNY_ID
                    AND M.DEPTNO=ORG.DEPTNO
                    AND PAY.EMPNO=M.EMPID
                    AND PAY.PAY_CD     = CD.PAY_CD
                    AND PAY.PAYMNT_AMT <>0);



       ELSIF  V_SUBSD_CD = 'LGEQH'  THEN


                      INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                          (
                           SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                               DECODE(PAY.SUBSD_CD,

                                           'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                            ORG.ACC_DIV_CODE
                            ) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               PAY.PAY_CD SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                                DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                                                  'DC02',PAY.PAYMNT_AMT * -1,
                                                  'DC03',PAY.PAYMNT_AMT * -1,
                                                  'DC04',PAY.PAYMNT_AMT * -1,
                                                  'DC05',PAY.PAYMNT_AMT * -1,
                                                  'DC06',PAY.PAYMNT_AMT * -1,
                                                  'DC07',PAY.PAYMNT_AMT * -1,
                                                  'DC08',PAY.PAYMNT_AMT * -1,
                                                  'DC09',PAY.PAYMNT_AMT * -1,
                                                  'DC10',PAY.PAYMNT_AMT * -1,
                                                  'DC11',PAY.PAYMNT_AMT * -1,
                                                  'DC12',PAY.PAYMNT_AMT * -1,
                                                  'DC15',PAY.PAYMNT_AMT * -1,
                                                  'DC18',PAY.PAYMNT_AMT * -1,
                                                  'DC19',PAY.PAYMNT_AMT * -1,
                                                  'DC20',PAY.PAYMNT_AMT * -1,
                                                  'DC21',PAY.PAYMNT_AMT * -1,
                                                  'DC22',PAY.PAYMNT_AMT * -1,
                                                  'DC30',PAY.PAYMNT_AMT * -1,
                      							'DD10',PAY.PAYMNT_AMT * -1,
                      							'DD99',PAY.PAYMNT_AMT * -1,
                                                  'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
                                DECODE(PAY.PAY_CD,'DC01',0,
                                                  'DC02',0,
                                                  'DC03',0,
                                                  'DC04',0,
                                                  'DC05',0,
                                                  'DC06',0,
                                                  'DC07',0,
                                                  'DC08',0,
                                                  'DC09',0,
                                                  'DC10',0,
                                                  'DC11',0,
                                                  'DC12',0,
                                                  'DC15',0,
                                                  'DC18',0,
                                                  'DC19',0,
                                                  'DC20',0,
                                                  'DC21',0,
                                                  'DC22',0,
                                                  'DC30',0,
                      							'DD10',0,
                      							'DD99',0,
                                                  'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                      FROM
                           HR_DEPARTMENT     ORG,
                        PAY_PAY_HIST   PAY,
                           PA_MASTER CD,
                           HR_EMPLOYEE M
                      WHERE PAY.PAYMNT_MON =  V_YYYYMM
                        AND PAY.SUBSD_CD   =  V_SUBSD_CD
                        AND PAY.PAY_AREA_CD = V_SUBSD_CD
                        AND PAY.USE_YN     = 'Y'
                        AND CD.ACCT_TRANS_YN ='Y'
                                   AND PAY.JOB_TP   IN
                                  (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND PAY.SUBSD_CD   = ORG.CPNY_ID
                       AND M.CPNY_ID     = ORG.CPNY_ID
                        AND PAY.SUBSD_CD   = CD.SUBSD_CD
                       AND M.DEPTNO=ORG.DEPTNO
                        AND PAY.SUBSD_CD=M.CPNY_ID
                        AND PAY.EMPNO=M.EMPID
                        AND PAY.PAY_CD     = CD.PAY_CD
                        AND PAY.PAYMNT_AMT <>0);


   ELSIF  V_SUBSD_CD = 'LGESY'  THEN



                      INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                           SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               PAY.PAY_CD SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0) DEBIT,
                               DECODE(V_SUBSD_CD,'LGETR',DECODE(DECODE(CD.PAYMNT_AMT_TP,'N','D',CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0),
                                                 'LGESY',DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,


                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                      FROM
                           HR_DEPARTMENT     ORG,
                        PAY_PAY_HIST   PAY,
                           PA_MASTER CD,
                           HR_EMPLOYEE M
                      WHERE PAY.PAYMNT_MON = V_YYYYMM
                        AND PAY.SUBSD_CD   = V_SUBSD_CD
                        AND PAY.PAY_AREA_CD =V_SUBSD_CD
                        AND PAY.USE_YN     = 'Y'
                          AND M.DEPTNO=ORG.DEPTNO
                        AND PAY.SUBSD_CD   = ORG.CPNY_ID
                       AND M.CPNY_ID     = ORG.CPNY_ID
                        AND PAY.SUBSD_CD   = CD.SUBSD_CD
                        AND PAY.PAY_CD     = CD.PAY_CD
                        AND M.CPNY_ID=PAY.SUBSD_CD
                        AND M.EMPID=PAY.EMPNO

                                                           AND PAY.JOB_TP   IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND CD.ACCT_TRANS_YN = 'Y'
                        AND CD.PAY_CD NOT LIKE 'DC%'
                        AND CD.PAY_CD NOT IN ('DF01','DF02','DF03','DF04','DF05','DF06')
                        AND CD.PAY_CD NOT IN ( 'AD10',       'AD99',      'DD10', 'DD01' ,
                        'DD11',      'DD99',      'ZA01' )
                        AND PAY.PAYMNT_AMT <>0
                      UNION ALL
                      SELECT  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               PAY.PAY_CD SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               DECODE(PAY.PAY_CD,'DF01',PAY.PAYMNT_AMT,
                                                 'DF02',PAY.PAYMNT_AMT,
                                                 'DF03',PAY.PAYMNT_AMT,
                                                 'DF04',PAY.PAYMNT_AMT,
                                                 'DF05',PAY.PAYMNT_AMT,
                                                 'DF06',PAY.PAYMNT_AMT,
                                                 'DG01',PAY.PAYMNT_AMT,
                      						   0) DEBIT,
                               DECODE(PAY.PAY_CD,'DF01',PAY.PAYMNT_AMT,
                                                 'DF02',PAY.PAYMNT_AMT,
                                                 'DF03',PAY.PAYMNT_AMT,
                                                 'DF04',PAY.PAYMNT_AMT,
                                                 'DF05',PAY.PAYMNT_AMT,
                                                 'DF06',PAY.PAYMNT_AMT,
                                                 'DG01',PAY.PAYMNT_AMT,0) CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                      FROM
                           HR_DEPARTMENT     ORG,
                        PAY_PAY_HIST   PAY,
                           PA_MASTER CD,
                           HR_EMPLOYEE M
                      WHERE PAY.PAYMNT_MON = V_YYYYMM
                        AND PAY.SUBSD_CD   = V_SUBSD_CD
                        AND PAY.PAY_AREA_CD =V_SUBSD_CD
                        AND PAY.USE_YN     = 'Y'
                                   AND PAY.JOB_TP   IN
                                (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND PAY.SUBSD_CD   = ORG.CPNY_ID
                        AND M.CPNY_ID     = ORG.CPNY_ID
                        AND M.DEPTNO=ORG.DEPTNO
                        AND PAY.SUBSD_CD   = CD.SUBSD_CD
                        AND PAY.PAY_CD     = CD.PAY_CD
                        AND CD.ACCT_TRANS_YN = 'Y'
                        AND PAY.SUBSD_CD=M.CPNY_ID
                        AND PAY.EMPNO=M.EMPID
                        AND (CD.PAY_CD BETWEEN 'DF01' AND 'DF17' OR CD.PAY_CD ='DG01' )
                        AND PAY.SUBSD_CD ='LGESY'
                        AND PAY.PAYMNT_AMT <>0
                      UNION ALL
                      SELECT
                              V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               M.EMPID EMPLOYEE_NUMBER,
                               M.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(X.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                 'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                                  NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                               NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                               DECODE( X.PAY_CD, 'AD10', X.PAY_CD, 'AD99', X.PAY_CD, 'AC99' ) SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                                SUM(DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT, 'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT )) DEBIT,
                               0 CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               Z.JOB_TP ,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      Z.ITEM_NO,''
                      FROM PA_MASTER X,
                        (

                          SELECT H.EMPNO EMPNO,H.JOB_TP,H.PAY_CD,SUM(H.PAYMNT_AMT) PAYMNT_AMT,
                            SUM( DECODE( SUBSTR( H.PAY_CD, 1, 2 ), 'DC', H.PAYMNT_AMT ) ) * -1 DC_AMOUNT,
                            SUM( NVL( DECODE( H.PAY_CD, 'AD10', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD10', H.PAYMNT_AMT ), 0 ) ) AD10_AMOUNT,
                            SUM( NVL( DECODE( H.PAY_CD, 'AD99', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD01', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD99', H.PAYMNT_AMT ), 0 ) ) AD99_AMOUNT,
                            '' ITEM_NO,''
                          FROM PAY_PAY_HIST   H,
                            PA_MASTER C
                          WHERE H.SUBSD_CD =  V_SUBSD_CD
                            AND H.PAYMNT_MON = V_YYYYMM
                            AND H.PAY_AREA_CD = V_SUBSD_CD
                            AND C.SUBSD_CD = H.SUBSD_CD
                            AND C.PAY_CD = H.PAY_CD
                            AND C.ACCT_TRANS_YN  = 'Y'
                          GROUP BY H.EMPNO,H.PAY_CD,H.JOB_TP  ) Z,

                            HR_DEPARTMENT ORG ,
                            HR_EMPLOYEE M
                      WHERE X.SUBSD_CD = V_SUBSD_CD
                      AND M.CPNY_ID     = ORG.CPNY_ID
                      AND M.DEPTNO=ORG.DEPTNO
                      AND M.CPNY_ID=X.SUBSD_CD
                        AND X.PAY_CD IN (
                            'AD10',
                            'AD99',
                            'AA01')

                                   AND Z.JOB_TP  IN
                              (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                        AND M.EMPID=Z.EMPNO
                        AND DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT,  'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT ) <> 0
                        GROUP BY X.SUBSD_CD,M.EMPID,M.LOCAL_NAME,ORG.ACC_DIV_CODE,ORG.ACC_ORG_CODE,X.PAY_CD,TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),Z.JOB_TP,z.ITEM_NO;



        ELSIF  V_SUBSD_CD = 'LGETA'  THEN


                  --    人员类型组是LGETA FSE的:


                  IF   V_JOB_TP_GR = '211018' THEN
                      INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                       SELECT
                                  V_SUBSD_CD SUBSIDIARY,
                               V_YYYYMM YYYYMM,
                               TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                               V_SUBSD_CD BRANCH,
                               'Monthly' PERIOD,
                               W.EMPID EMPLOYEE_NUMBER,
                               W.LOCAL_NAME EMPLOYEE_NAME,
                                DECODE(P.EMPNO,'TA100940','CVZ','TA107097','DRZ','TA107112','DRZ','TA107124','DRZ',D.ACC_DIV_CODE) ACCOUNT_UNIT,
                               D.ACC_ORG_CODE ACCOUNT_CODE,
                               P.PAY_CD SALARY_TYPE,
                               '' GL_ACCOUNT,
                               '' REMARK,
                               DECODE(P.PAY_CD,'DC01',P.PAYMNT_AMT * -1,
                                                  'DC02',P.PAYMNT_AMT * -1,
                                                  'DC03',P.PAYMNT_AMT * -1,
                                                  'DC04',P.PAYMNT_AMT * -1,
                                                  'DC05',P.PAYMNT_AMT * -1,
                                                  'DC06',P.PAYMNT_AMT * -1,
                                                  'DC07',P.PAYMNT_AMT * -1,
                                                  'DC08',P.PAYMNT_AMT * -1,
                                                  'DC09',P.PAYMNT_AMT * -1,
                                                  'DC10',P.PAYMNT_AMT * -1,
                                                  'DC11',P.PAYMNT_AMT * -1,
                                                  'DC12',P.PAYMNT_AMT * -1,
                                                  'DC15',P.PAYMNT_AMT * -1,
                                                  'DC18',P.PAYMNT_AMT * -1,
                                                  'DC19',P.PAYMNT_AMT * -1,
                                                  'DC20',P.PAYMNT_AMT * -1,
                                                  'DC21',P.PAYMNT_AMT * -1,
                                                  'DC22',P.PAYMNT_AMT * -1,
                                                  'DC30',P.PAYMNT_AMT * -1,
                                                  'DC31',P.PAYMNT_AMT * -1,
                                                  'DD10',P.PAYMNT_AMT * -1,
                                                  'DD99',P.PAYMNT_AMT * -1,
                      							'FD01',P.PAYMNT_AMT * -1,
                      							'FD02',P.PAYMNT_AMT * -1,DECODE(DECODE(C.PAY_CD, 'DT02', 'A', C.PAYMNT_AMT_TP),'A',P.PAYMNT_AMT,0)) DEBIT,
                               DECODE(P.PAY_CD,'DC01',0,
                                                  'DC02',0,
                                                  'DC03',0,
                                                  'DC04',0,
                                                  'DC05',0,
                                                  'DC06',0,
                                                  'DC07',0,
                                                  'DC08',0,
                                                  'DC09',0,
                                                  'DC10',0,
                                                  'DC11',0,
                                                  'DC12',0,
                                                  'DC15',0,
                                                  'DC18',0,
                                                  'DC19',0,
                                                  'DC20',0,
                                                  'DC21',0,
                                                  'DC22',0,
                                                  'DC30',0,
                                                  'DC31',0,
                                                  'DD10',0,
                                                  'DD99',0,
                      							'FD01',0,
                      							'FD02',0,DECODE(DECODE(C.PAY_CD, 'ZB01', 'D', C.PAYMNT_AMT_TP),'D',P.PAYMNT_AMT,0)) CREDIT,
                               'CNY' CURRENCY,
                               '' EXCHANGE_RATE,
                               '' RATE_DATE,
                               DECODE(SIGN(TO_DATE(NVL(TO_CHAR(W.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                               P.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      P.ITEM_NO,''
                      FROM        PAY_PAY_HIST       P,
                                  PA_MASTER        C,
                                  HR_EMPLOYEE W,
                                  HR_DEPARTMENT  D

                      WHERE   P.SUBSD_CD     = V_SUBSD_CD
                      AND     P.PAYMNT_MON     = V_YYYYMM
                      AND     C.SUBSD_CD     = P.SUBSD_CD
                      AND     C.SUBSD_CD     = D.CPNY_ID
                      AND     C.PAY_CD     = P.PAY_CD

                      AND     P.EMPNO = W.EMPID
                      AND     P.JOB_TP IN
                     (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                      AND     P.EMPNO = W.EMPID(+)
                      AND     P.SUBSD_CD = W.CPNY_ID(+)
                      AND     W.DEPTNO = D.DEPTNO
                      AND     C.ACCT_TRANS_YN     = 'Y'
                      AND     D.ACC_ORG_USE_YN = 'Y'
                     /* AND     P.PAYMNT_AMT >0*/;

                    ELSE


--======================================================
--TA 除了FSE的其他人的:  待确认

                   INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                    SELECT
                                V_SUBSD_CD SUBSIDIARY,
                             V_YYYYMM YYYYMM,
                             TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                             V_SUBSD_CD BRANCH,
                             'Monthly' PERIOD,
                             E.EMPID EMPLOYEE_NUMBER,
                             E.LOCAL_NAME EMPLOYEE_NAME,
                              D.ACC_DIV_CODE ACCOUNT_UNIT,
                             D.ACC_ORG_CODE ACCOUNT_CODE,
                             P.PAY_CD SALARY_TYPE,
                             '' GL_ACCOUNT,
                             '' REMARK,
                             DECODE(P.PAY_CD,'DC01',P.PAYMNT_AMT * -1,
                                                'DC02',P.PAYMNT_AMT * -1,
                                                'DC03',P.PAYMNT_AMT * -1,
                                                'DC04',P.PAYMNT_AMT * -1,
                                                'DC05',P.PAYMNT_AMT * -1,
                                                'DC06',P.PAYMNT_AMT * -1,
                                                'DC07',P.PAYMNT_AMT * -1,
                                                'DC08',P.PAYMNT_AMT * -1,
                                                'DC09',P.PAYMNT_AMT * -1,
                                                'DC10',P.PAYMNT_AMT * -1,
                                                'DC11',P.PAYMNT_AMT * -1,
                                                'DC12',P.PAYMNT_AMT * -1,
                                                'DC15',P.PAYMNT_AMT * -1,
                                                'DC18',P.PAYMNT_AMT * -1,
                                                'DC19',P.PAYMNT_AMT * -1,
                                                'DC20',P.PAYMNT_AMT * -1,
                                                'DC21',P.PAYMNT_AMT * -1,
                                                'DC22',P.PAYMNT_AMT * -1,
                                                'DC30',P.PAYMNT_AMT * -1,
                                                'DC31',P.PAYMNT_AMT * -1,
                                                'DD10',P.PAYMNT_AMT * -1,
                                                'DD99',P.PAYMNT_AMT * -1,
                    							'FD01',P.PAYMNT_AMT * -1,
                    							'FD02',P.PAYMNT_AMT * -1,DECODE(DECODE(C.PAY_CD, 'DT02', 'A', C.PAYMNT_AMT_TP),'A',P.PAYMNT_AMT,0)) DEBIT,
                             DECODE(P.PAY_CD,'DC01',0,
                                                'DC02',0,
                                                'DC03',0,
                                                'DC04',0,
                                                'DC05',0,
                                                'DC06',0,
                                                'DC07',0,
                                                'DC08',0,
                                                'DC09',0,
                                                'DC10',0,
                                                'DC11',0,
                                                'DC12',0,
                                                'DC15',0,
                                                'DC18',0,
                                                'DC19',0,
                                                'DC20',0,
                                                'DC21',0,
                                                'DC22',0,
                                                'DC30',0,
                                                'DC31',0,
                                                'DD10',0,
                                                'DD99',0,
                    							'FD01',0,
                    							'FD02',0,DECODE(DECODE(C.PAY_CD, 'ZB01', 'D', C.PAYMNT_AMT_TP),'D',P.PAYMNT_AMT,0)) CREDIT,
                             'CNY' CURRENCY,
                             '' EXCHANGE_RATE,
                             '' RATE_DATE,
                             DECODE(SIGN(TO_DATE(NVL(TO_CHAR(E.DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD')- TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                             rtrim(DECODE( P.JOB_TP ,'211801', P.JOB_TP||'-'||E.INSRAREA_ID,   -- 211801劳务工
                           '211802',P.JOB_TP||'-'||E.INSRAREA_ID,  --211802特殊职
                           '211803',P.JOB_TP||'-'||E.INSRAREA_ID,   --211803实习生    211292临时职
                              '211292', P.JOB_TP||'-'||E.INSRAREA_ID,P.JOB_TP)),'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      P.ITEM_NO,''

                    FROM        PAY_PAY_HIST       P,
                                PA_MASTER        C,
                                PA_HR_V  E,
                                HR_DEPARTMENT  D

                    WHERE   P.SUBSD_CD     = V_SUBSD_CD
                    AND     P.PAYMNT_MON     =V_YYYYMM
                    AND     P.PAY_AREA_CD =V_SUBSD_CD
                    AND     P.EMPNO      = E.EMPID
                    AND     P.EMPNO = E.EMPID(+)
                    AND     P.SUBSD_CD = E.CPNY_ID(+)
                    AND     E.DEPTNO = D.DEPTNO
                    AND     P.JOB_TP IN
                      (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND     C.SUBSD_CD     = P.SUBSD_CD
                    AND     C.SUBSD_CD     = D.CPNY_ID
                    AND     C.PAY_CD     = P.PAY_CD
                    AND     E.DEPTNO    = D.DEPTNO
                    AND     P.SUBSD_CD =E.CPNY_ID
                    AND     P.EMPNO = E.EMPID
                    AND     C.ACCT_TRANS_YN     = 'Y'
                    AND     D.ACC_ORG_USE_YN = 'Y';


                    INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                    SELECT  'LGETA',
                            F.YYYYMM,
                            TO_DATE(V_YYYYMM || '25','YYYYMMDD'),
                            'LGETA',
                            'Monthly',
                            F.EMPLOYEE_NUMBER,
                            F.EMPLOYEE_NAME,
                            F.ACCOUNT_UNIT,
                            F.ACCOUNT_CODE,
                            'ZZZZ', '','',
                            SUM(F.CREDIT)-SUM(F.DEBIT) DEBIT,
                            0 CREDIT,
                            'CNY','',
                            '',F.RETIRE_PAY_FLAG,F.ATTRIBUTE1,F.ATTRIBUTE2,'','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,
                            '','','','','',SYSDATE,'N',
                            SYSDATE,  SYSDATE,
                                      F.ITEM_NO,''
                    FROM    XGINF_PAY_GHRS_HISTORY_IF_TEMP  F
                    WHERE    SUBSTR(GET_DESCRIPTION(F.ATTRIBUTE1,'1368'), 1, 2 ) IN

                    (SELECT GET_DESCRIPTION(HJ.JOBTYPE_NO,'1368')
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE GET_DESCRIPTION(HJ.JOBTYPE_GROUP_NO,'211807')  LIKE   V_JOB_ER
                     AND HJ.CPNY_ID = V_SUBSD_CD)
                 /*   (SELECT JOB_TP FROM SYS_JOB_TP
                                                  WHERE JOB_TP_GR  LIKE V_JOB_TP_GR
                                                  AND SUBSD_CD = V_SUBSD_CD)*/
                    AND F.YYYYMM = V_YYYYMM
                    AND F.SUBSIDIARY = V_SUBSD_CD
                    GROUP BY F.YYYYMM,F.EMPLOYEE_NUMBER,F.EMPLOYEE_NAME,F.RETIRE_PAY_FLAG,F.ATTRIBUTE1,F.ATTRIBUTE2,F.ACCOUNT_UNIT,F.ACCOUNT_CODE,F.ITEM_NO
                    HAVING   SUM(F.DEBIT) <> SUM(F.CREDIT);

           END IF;

        ELSIF  V_SUBSD_CD = 'LGETR'  THEN



                  INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                       SELECT
                              V_SUBSD_CD SUBSIDIARY,
                           V_YYYYMM YYYYMM,
                           TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                           V_SUBSD_CD BRANCH,
                           'Monthly' PERIOD,
                           M.EMPID EMPLOYEE_NUMBER,
                           M.LOCAL_NAME EMPLOYEE_NAME,
                            DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),

                                             'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                              NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                           NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                           PAY.PAY_CD SALARY_TYPE,
                           '' GL_ACCOUNT,
                           '' REMARK,



                            DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0) DEBIT,
                           DECODE(V_SUBSD_CD,'LGETR',DECODE(DECODE(CD.PAYMNT_AMT_TP,'N','D',CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0),
                                             'LGESY',DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,


                           'CNY' CURRENCY,
                           '' EXCHANGE_RATE,
                           '' RATE_DATE,
                           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                           PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''

                  FROM
                       HR_DEPARTMENT     ORG,
                    PAY_PAY_HIST   PAY,
                       PA_MASTER CD,
                       HR_EMPLOYEE  M
                  WHERE PAY.PAYMNT_MON = V_YYYYMM
                    AND PAY.SUBSD_CD   = V_SUBSD_CD
                    AND PAY.PAY_AREA_CD =V_SUBSD_CD
                    AND PAY.USE_YN     = 'Y'
                    AND PAY.JOB_TP IN
                      (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND PAY.SUBSD_CD   = ORG.CPNY_ID
                    AND M.DEPTNO     = ORG.DEPTNO
                    AND PAY.SUBSD_CD   = CD.SUBSD_CD
                    AND PAY.PAY_CD     = CD.PAY_CD
                    AND M.CPNY_ID=PAY.SUBSD_CD
                    AND M.EMPID=PAY.EMPNO
                    AND CD.ACCT_TRANS_YN = 'Y'
                    AND CD.PAY_CD NOT LIKE 'DC%'
                    AND CD.PAY_CD NOT IN ( 'AD10',       'AD99',      'DD10', 'DD01' ,
                    'DD11',      'ZA01' )
                    AND PAY.PAYMNT_AMT <>0
                  UNION ALL
                  SELECT  V_SUBSD_CD SUBSIDIARY,
                           V_YYYYMM YYYYMM,
                           TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                           V_SUBSD_CD BRANCH,
                           'Monthly' PERIOD,
                           M.EMPID EMPLOYEE_NUMBER,
                           M.LOCAL_NAME EMPLOYEE_NAME,
                            DECODE(PAY.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                              NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                           NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                           PAY.PAY_CD SALARY_TYPE,
                           '' GL_ACCOUNT,
                           '' REMARK,
                           PAY.PAYMNT_AMT DEBIT,
                           0 CREDIT,
                           'CNY' CURRENCY,
                           '' EXCHANGE_RATE,
                           '' RATE_DATE,
                           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                           PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                  FROM
                       HR_DEPARTMENT     ORG,
                    PAY_PAY_HIST   PAY,
                       PA_MASTER CD,
                       HR_EMPLOYEE  M
                  WHERE PAY.PAYMNT_MON = V_YYYYMM
                    AND PAY.SUBSD_CD   = V_SUBSD_CD
                    AND PAY.PAY_AREA_CD =V_SUBSD_CD
                    AND PAY.USE_YN     = 'Y'
                    AND PAY.JOB_TP IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND PAY.SUBSD_CD   = ORG.CPNY_ID
                    AND M.DEPTNO     = ORG.DEPTNO
                    AND PAY.SUBSD_CD   = CD.SUBSD_CD
                    AND PAY.PAY_CD     = CD.PAY_CD
                    AND CD.ACCT_TRANS_YN = 'Y'
                    AND PAY.SUBSD_CD=M.CPNY_ID
                    AND PAY.EMPNO=M.EMPID
                    AND (CD.PAY_CD BETWEEN 'DF01' AND 'DF17' OR CD.PAY_CD ='DG01' )
                    AND PAY.SUBSD_CD <>'LGESY'
                    AND PAY.PAYMNT_AMT <>0
                  UNION ALL
                  SELECT
                          V_SUBSD_CD SUBSIDIARY,
                           V_YYYYMM YYYYMM,
                           TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                           V_SUBSD_CD BRANCH,
                           'Monthly' PERIOD,
                           M.EMPID EMPLOYEE_NUMBER,
                           M.LOCAL_NAME EMPLOYEE_NAME,
                            DECODE(x.SUBSD_CD,'LGENP',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ','GVZ','GSZ','GQZ','GQZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGEND',DECODE(ORG.ACC_DIV_CODE,'GTZ','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGESY',DECODE(ORG.ACC_DIV_CODE,'ESY','GSZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                             'LGETR',DECODE(ORG.ACC_DIV_CODE,'ADM','AAZ',NVL(ORG.ACC_DIV_CODE,'NVL')),
                                              NVL(ORG.ACC_DIV_CODE,'NVL')) ACCOUNT_UNIT,
                           NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                           DECODE( X.PAY_CD, 'AD10', X.PAY_CD, 'AD99', X.PAY_CD, 'AC99' ) SALARY_TYPE,
                           '' GL_ACCOUNT,
                           '' REMARK,
                            SUM(DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT, 'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT )) DEBIT,
                           0 CREDIT,
                           'CNY' CURRENCY,
                           '' EXCHANGE_RATE,
                           '' RATE_DATE,
                           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                           Z.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      Z.ITEM_NO,''
                  FROM PA_MASTER X,
                    (

                      SELECT H.EMPNO EMPNO,H.JOB_TP,H.PAY_CD,SUM(H.PAYMNT_AMT) PAYMNT_AMT,
                        SUM( DECODE( SUBSTR( H.PAY_CD, 1, 2 ), 'DC', H.PAYMNT_AMT ) ) * -1 DC_AMOUNT,
                        SUM( NVL( DECODE( H.PAY_CD, 'AD10', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD10', H.PAYMNT_AMT ), 0 ) ) AD10_AMOUNT,
                        SUM( NVL( DECODE( H.PAY_CD, 'AD99', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD01', H.PAYMNT_AMT ), 0 ) - NVL( DECODE( H.PAY_CD, 'DD99', H.PAYMNT_AMT ), 0 ) ) AD99_AMOUNT,
                        H.ITEM_NO,''
                      FROM PAY_PAY_HIST   H,
                        PA_MASTER C
                      WHERE H.SUBSD_CD =  V_SUBSD_CD
                        AND H.PAYMNT_MON = V_YYYYMM
                        AND H.PAY_AREA_CD = V_SUBSD_CD
                        AND C.SUBSD_CD = H.SUBSD_CD
                        AND C.PAY_CD = H.PAY_CD
                        AND C.ACCT_TRANS_YN  = 'Y'
                      GROUP BY H.EMPNO,H.PAY_CD,H.ITEM_NO,H.JOB_TP ) Z,

                        HR_DEPARTMENT ORG ,
                        HR_EMPLOYEE  M
                  WHERE X.SUBSD_CD = V_SUBSD_CD
                    AND M.CPNY_ID = ORG.CPNY_ID
                    AND Z.JOB_TP IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                    AND M.DEPTNO = ORG.DEPTNO
                    AND X.PAY_CD IN (
                        'AD10',
                        'AA01')
                    AND Z.EMPNO = M.EMPID
                    AND M.CPNY_ID=X.SUBSD_CD

                    AND DECODE( X.PAY_CD, 'AD10', Z.AD10_AMOUNT,  'AD99', Z.AD99_AMOUNT, Z.DC_AMOUNT ) <> 0
                    GROUP BY X.SUBSD_CD,M.EMPID,M.LOCAL_NAME,ORG.ACC_DIV_CODE,ORG.ACC_ORG_CODE,X.PAY_CD,TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),Z.JOB_TP,Z.ITEM_NO ;

          ELSIF  V_SUBSD_CD = 'LGEYT'  THEN


                        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                            (
                             SELECT
                                    V_SUBSD_CD SUBSIDIARY,
                                 V_YYYYMM YYYYMM,
                                 TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                                 V_SUBSD_CD BRANCH,
                                 'Monthly' PERIOD,
                                 M.EMPID EMPLOYEE_NUMBER,
                                 M.LOCAL_NAME EMPLOYEE_NAME,
                                 DECODE(PAY.SUBSD_CD,

                                             'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                              ORG.ACC_DIV_CODE
                              ) ACCOUNT_UNIT,
                                 NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                                 PAY.PAY_CD SALARY_TYPE,
                                 '' GL_ACCOUNT,
                                 '' REMARK,
                                            DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                                                    'DC02',PAY.PAYMNT_AMT * -1,
                                                    'DC03',PAY.PAYMNT_AMT * -1,
                                                    'DC04',PAY.PAYMNT_AMT * -1,
                                                    'DC05',PAY.PAYMNT_AMT * -1,
                                                    'DC06',PAY.PAYMNT_AMT * -1,
                                                    'DC07',PAY.PAYMNT_AMT * -1,
                                                    'DC08',PAY.PAYMNT_AMT * -1,
                                                    'DC09',PAY.PAYMNT_AMT * -1,
                                                    'DC10',PAY.PAYMNT_AMT * -1,
                                                    'DC11',PAY.PAYMNT_AMT * -1,
                                                    'DC12',PAY.PAYMNT_AMT * -1,
                                                    'DC15',PAY.PAYMNT_AMT * -1,
                                                    'DC18',PAY.PAYMNT_AMT * -1,
                                                    'DC19',PAY.PAYMNT_AMT * -1,
                                                    'DC20',PAY.PAYMNT_AMT * -1,
                                                    'DC21',PAY.PAYMNT_AMT * -1,
                                                    'DC22',PAY.PAYMNT_AMT * -1,
                                                    'DC30',PAY.PAYMNT_AMT * -1,
                                                    'DC31',PAY.PAYMNT_AMT * -1,
                        							'DD11',PAY.PAYMNT_AMT * -1,
                                      'DD10',PAY.PAYMNT_AMT * -1,
                                      'DG01',PAY.PAYMNT_AMT,
                        							'DF01',PAY.PAYMNT_AMT,
                                                    'DF02',PAY.PAYMNT_AMT,
                                                    'DF03',PAY.PAYMNT_AMT,
                                                    'DF04',PAY.PAYMNT_AMT,
                                                    'DF05',PAY.PAYMNT_AMT,
                                                    'DF06',PAY.PAYMNT_AMT,
                        							'DF10',PAY.PAYMNT_AMT,
                        							'DF15',PAY.PAYMNT_AMT,
                                                    'DG01',PAY.PAYMNT_AMT,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
                                  DECODE(PAY.PAY_CD,'DC01',0,
                                                    'DC02',0,
                                                    'DC03',0,
                                                    'DC04',0,
                                                    'DC05',0,
                                                    'DC06',0,
                                                    'DC07',0,
                                                    'DC08',0,
                                                    'DC09',0,
                                                    'DC10',0,
                                                    'DC11',0,
                                                    'DC12',0,
                                                    'DC15',0,
                                                    'DC18',0,
                                                    'DC19',0,
                                                    'DC20',0,
                                                    'DC21',0,
                                                    'DC22',0,
                                                    'DC30',0,
                                                    'DC31',0,
                        							               'DD11',0,
                                                     'DD10',0,
                                                     'DG01',PAY.PAYMNT_AMT,
                        						              	'DF01',PAY.PAYMNT_AMT,
                                                    'DF02',PAY.PAYMNT_AMT,
                                                    'DF03',PAY.PAYMNT_AMT,
                                                    'DF04',PAY.PAYMNT_AMT,
                                                    'DF05',PAY.PAYMNT_AMT,
                                                    'DF06',PAY.PAYMNT_AMT,
                        							'DF10',PAY.PAYMNT_AMT,
                        							'DF15',PAY.PAYMNT_AMT,
                                                    'DG01',PAY.PAYMNT_AMT,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                                 'CNY' CURRENCY,
                                 '' EXCHANGE_RATE,
                                 '' RATE_DATE,
                                 DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                                 PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                        FROM
                             HR_DEPARTMENT     ORG,
                          PAY_PAY_HIST   PAY,
                             PA_MASTER CD,
                             HR_EMPLOYEE  M
                        WHERE PAY.PAYMNT_MON =  V_YYYYMM
                          AND PAY.SUBSD_CD   =  V_SUBSD_CD
                          AND PAY.PAY_AREA_CD = V_SUBSD_CD
                          AND PAY.USE_YN     = 'Y'
                          AND CD.ACCT_TRANS_YN ='Y'
                          AND PAY.JOB_TP IN   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)
                          AND PAY.SUBSD_CD   = ORG.CPNY_ID
                          AND M.DEPTNO     = ORG.DEPTNO
                          AND PAY.SUBSD_CD   = CD.SUBSD_CD
                          AND PAY.SUBSD_CD=M.CPNY_ID
                          AND PAY.EMPNO=M.EMPID
                          AND PAY.PAY_CD     = CD.PAY_CD
                          AND PAY.PAYMNT_AMT <>0);










        ELSIF  V_SUBSD_CD = 'LGEHZ'  THEN



                    INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
                        (
                         SELECT
                                V_SUBSD_CD SUBSIDIARY,
                             V_YYYYMM YYYYMM,
                             TO_DATE(V_YYYYMM || '25','YYYYMMDD') PAYMENT_DATE,
                             V_SUBSD_CD BRANCH,
                             'Monthly' PERIOD,
                             M.EMPID EMPLOYEE_NUMBER,
                             M.LOCAL_NAME EMPLOYEE_NAME,
                             DECODE(PAY.SUBSD_CD,
                                   'LGEHZ',DECODE(ORG.ACC_DIV_CODE,'AUD','PNZ','CDR','PSZ','COM','AAZ',ORG.ACC_DIV_CODE),

                                         'LGEYT',DECODE(ORG.ACC_DIV_CODE,'FAC','AAZ','LAB','AAZ','QDS','WWZ','IDZ','IDZ',ORG.ACC_DIV_CODE),
                          ORG.ACC_DIV_CODE
                          ) ACCOUNT_UNIT,
                             NVL(ORG.ACC_ORG_CODE,'GHRS') ACCOUNT_CODE,
                             PAY.PAY_CD SALARY_TYPE,
                             '' GL_ACCOUNT,
                             '' REMARK,
                              DECODE(PAY.PAY_CD,'DC01',PAY.PAYMNT_AMT * -1,
                                                'DC02',PAY.PAYMNT_AMT * -1,
                                                'DC03',PAY.PAYMNT_AMT * -1,
                                                'DC04',PAY.PAYMNT_AMT * -1,
                                                'DC05',PAY.PAYMNT_AMT * -1,
                                                'DC06',PAY.PAYMNT_AMT * -1,
                                                'DC07',PAY.PAYMNT_AMT * -1,
                                                'DC08',PAY.PAYMNT_AMT * -1,
                                                'DC09',PAY.PAYMNT_AMT * -1,
                                                'DC10',PAY.PAYMNT_AMT * -1,
                                                'DC11',PAY.PAYMNT_AMT * -1,
                                                'DC12',PAY.PAYMNT_AMT * -1,
                                                'DC15',PAY.PAYMNT_AMT * -1,
                                                'DC18',PAY.PAYMNT_AMT * -1,
                                                'DC19',PAY.PAYMNT_AMT * -1,
                                                'DC20',PAY.PAYMNT_AMT * -1,
                                                'DC21',PAY.PAYMNT_AMT * -1,
                                                'DC22',PAY.PAYMNT_AMT * -1,
                                                'DC30',PAY.PAYMNT_AMT * -1,
                                                'DC31',PAY.PAYMNT_AMT * -1,DECODE(CD.PAYMNT_AMT_TP,'A',PAY.PAYMNT_AMT,0)) DEBIT,
                              DECODE(PAY.PAY_CD,'DC01',0,
                                                'DC02',0,
                                                'DC03',0,
                                                'DC04',0,
                                                'DC05',0,
                                                'DC06',0,
                                                'DC07',0,
                                                'DC08',0,
                                                'DC09',0,
                                                'DC10',0,
                                                'DC11',0,
                                                'DC12',0,
                                                'DC15',0,
                                                'DC18',0,
                                                'DC19',0,
                                                'DC20',0,
                                                'DC21',0,
                                                'DC22',0,
                                                'DC30',0,
                                                'DC31',0,DECODE(DECODE(CD.PAY_CD, 'ZB01', 'D', CD.PAYMNT_AMT_TP),'D',PAY.PAYMNT_AMT,0)) CREDIT,
                             'CNY' CURRENCY,
                             '' EXCHANGE_RATE,
                             '' RATE_DATE,
                             DECODE(SIGN(TO_DATE(NVL(TO_CHAR(M.DATE_LEFT,'YYYYMMDD'),'99991231'),'YYYYMMDD') - TO_DATE(V_YYYYMM || '25','YYYYMMDD')),1,'N',0,'N','Y') RETIRE_PAY_FLAG,
                             PAY.JOB_TP,'*','','*',V_SUBSD_CD||V_SUBSD_CD||V_YYYYMM||V_CNT,'','','','','',sysdate,'N',SYSDATE,  SYSDATE,
                                      PAY.ITEM_NO,''
                    FROM
                         HR_DEPARTMENT     ORG,
                      PAY_PAY_HIST   PAY,
                         PA_MASTER CD,
                         HR_EMPLOYEE  M
                    WHERE PAY.PAYMNT_MON =  V_YYYYMM
                      AND PAY.SUBSD_CD   =  V_SUBSD_CD

                      AND PAY.USE_YN     = 'Y'
                      AND CD.ACCT_TRANS_YN ='Y'
                       AND PAY.JOB_TP  IN
                                   (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up
                                    where  GET_DESCRIPTION(up.jobtype_group_no,'211807')   LIKE
                                            V_JOB_ER   and up.cpny_id=V_SUBSD_CD)

                      AND M.DEPTNO     = ORG.DEPTNO
                      AND M.CPNY_ID = ORG.CPNY_ID
                      AND PAY.SUBSD_CD   = CD.SUBSD_CD
                 /*     AND PAY.ITEM_NO   IN
                         (    SELECT ITEM_NO FROM PA_ITEM_MAP_V VV WHERE
                         VV.TO_FINANCE_FLAG='1' AND VV.CPNY_ID= V_SUBSD_CD)  --财务标识为 1的传送
                */      AND PAY.SUBSD_CD=M.CPNY_ID
                      AND PAY.EMPNO=M.EMPID
                      AND PAY.PAY_CD     = CD.PAY_CD
                      AND PAY.PAYMNT_AMT <>0);


     END IF;



     UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP  X SET X.TRANSFER_FLAG = 'X' WHERE X.TRANSFER_FLAG<>'X' AND X.SUBSIDIARY=V_SUBSD_CD
     AND X.YYYYMM=V_YYYYMM
       AND ATTRIBUTE1 IN (select up.jobtype_no
                            from HR_JOB_TYPE_SETUP up
                           where up.jobtype_group_no = V_JOB_TP_GR
                             and up.cpny_id = V_SUBSD_CD);

  ---要判断是否借贷平衡。
        ----查出不相等的数据---
  ---用pa_ceshi  存储测试时需注释掉一下
   select count(NVL(ddd.ce - ddd.credit,0))
                           INTO V_IF_NUM
  from (SELECt aaa.employee_number, yyyymm, debit ce, credit
          FROM (select EMPLOYEE_NUMBER,
                       sum(debit) debit,
                       sum(credit) credit,
                       attribute1,
                       attribute2,
                       yyyymm
                  from XGINF_PAY_GHRS_HISTORY_IF_TEMP  DD
                 where 1 = 1
                   AND  DD.YYYYMM = V_YYYYMM
                    AND DD.SUBSIDIARY = V_SUBSD_CD
                   AND DD.ATTRIBUTE1 IN
                       (SELECT HJ.JOBTYPE_NO
                          FROM HR_JOB_TYPE_SETUP HJ
                         WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                           AND HJ.CPNY_ID = V_SUBSD_CD)

                 GROUP BY DD.EMPLOYEE_NUMBER, attribute1, attribute2, yyyymm) aaa
         WHERE debit <> credit) ddd
 where ddd.ce <> ddd.credit;


 BEGIN

     select
             count(*) into V_IF_COUNT
                  from XGINF_PAY_GHRS_HISTORY_IF_TEMP  DD
                 where 1 = 1
                   AND DD.SUBSIDIARY=V_SUBSD_CD
                   AND DD.YYYYMM = V_YYYYMM
               AND DD.ATTRIBUTE1 NOT IN    (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME =V_SUBSD_CD
             AND E.TRANSFER_FLAG='N'
             )
                   AND DD.ATTRIBUTE1 IN
                               (SELECT HJ.JOBTYPE_NO
                          FROM HR_JOB_TYPE_SETUP HJ
                         WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                           AND HJ.CPNY_ID = V_SUBSD_CD);
 EXCEPTION
            WHEN
      NO_DATA_FOUND THEN
      V_IF_COUNT :=0;
  END;

        BEGIN
        --删除不传财务的临时职
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP F
         WHERE F.SUBSIDIARY = V_SUBSD_CD
            AND F.YYYYMM =    V_YYYYMM
             AND F.ATTRIBUTE1    IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME =V_SUBSD_CD
             AND E.TRANSFER_FLAG='N'
             )
           AND F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                  FROM HR_JOB_TYPE_SETUP HJ
                 WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                   AND HJ.CPNY_ID = V_SUBSD_CD);
        EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);

        END;


 DBMS_OUTPUT.PUT_LINE('V_IF_NUM==>' || V_IF_NUM || ' V_IF_COUNT==>' ||
                               V_IF_COUNT  );
      ---------------------如果借贷平衡 则进行插入---

        IF  V_IF_NUM = 0 AND V_IF_COUNT >0 THEN




      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF F
         WHERE F.SUBSIDIARY = V_SUBSD_CD
            AND F.YYYYMM =    V_YYYYMM
           AND F.ATTRIBUTE1 IN
               (SELECT get_description_code(HJ.JOBTYPE_NO)
                  FROM HR_JOB_TYPE_SETUP HJ
                 WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                   AND HJ.CPNY_ID = V_SUBSD_CD);
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;


          --测试 先更新为 X

          UPDATE  XGINF_PAY_GHRS_HISTORY_IF_TEMP  F SET TRANSFER_FLAG='X'
                         WHERE F.SUBSIDIARY = V_SUBSD_CD
                   AND F.YYYYMM =    V_YYYYMM
                 AND F.TRANSFER_FLAG <>'X'
                 AND F.ATTRIBUTE1 IN
                     (SELECT HJ.JOBTYPE_NO
                        FROM HR_JOB_TYPE_SETUP HJ
                       WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                         AND HJ.CPNY_ID = V_SUBSD_CD);




           --插入到财务接口表
           INSERT INTO XGINF_PAY_GHRS_HISTORY_IF
             (SUBSIDIARY,
              YYYYMM,
              PAYMENT_DATE,
              BRANCH,
              PERIOD,
              EMPLOYEE_NUMBER,
              EMPLOYEE_NAME,
              ACCOUNT_UNIT,
              ACCOUNT_CODE,
              SALARY_TYPE,
              GL_ACCOUNT,
              REMARK,
              DEBIT,
              CREDIT,
              CURRENCY,
              EXCHANGE_RATE,
              RATE_DATE,
              RETIRE_PAY_FLAG,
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
              TRANSFER_DATE,
              TRANSFER_FLAG,
              SYS_DATE,
              LAST_UPDATE_DATE,
              PAY_AREA_NO)

             select SUBSIDIARY,
                    YYYYMM,
                    PAYMENT_DATE,
                    BRANCH,
                    PERIOD,
                    EMPLOYEE_NUMBER,
                    EMPLOYEE_NAME,
                    ACCOUNT_UNIT,
                    ACCOUNT_CODE,
                    SALARY_TYPE,
                    GL_ACCOUNT,
                    REMARK,
                    SUM(DEBIT),
                    SUM(CREDIT),
                    CURRENCY,
                    EXCHANGE_RATE,
                    RATE_DATE,
                    RETIRE_PAY_FLAG,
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
                    SYSDATE,
                    TRANSFER_FLAG,
                    SYSDATE,
                    SYSDATE,
                    PAY_AREA_NO
               from XGINF_PAY_GHRS_HISTORY_IF_TEMP F
              WHERE 1 = 1
                AND F.SUBSIDIARY = V_SUBSD_CD
                 AND F.YYYYMM = V_YYYYMM
                AND F.ATTRIBUTE1 IN
                    (SELECT HJ.JOBTYPE_NO
                       FROM HR_JOB_TYPE_SETUP HJ
                      WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                        AND HJ.CPNY_ID = V_SUBSD_CD)
              /* 临时*/
             AND F.ATTRIBUTE1   NOT IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME =V_SUBSD_CD
             AND E.TRANSFER_FLAG='N'
             )

              GROUP BY SUBSIDIARY,
                       YYYYMM,
                       PAYMENT_DATE,
                       BRANCH,
                       PERIOD,
                       EMPLOYEE_NUMBER,
                       EMPLOYEE_NAME,
                       ACCOUNT_UNIT,
                       ACCOUNT_CODE,
                       SALARY_TYPE,
                       GL_ACCOUNT,
                       REMARK,
                       CURRENCY,
                       EXCHANGE_RATE,
                       RATE_DATE,
                       RETIRE_PAY_FLAG,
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
                       TRANSFER_FLAG,
                       PAY_AREA_NO;



         /* INSERT INTO XGINF_PAY_GHRS_HISTORY_IF
             (SUBSIDIARY,
              YYYYMM,
              PAYMENT_DATE,
              BRANCH,
              PERIOD,
              EMPLOYEE_NUMBER,
              EMPLOYEE_NAME,
              ACCOUNT_UNIT,
              ACCOUNT_CODE,
              SALARY_TYPE,
              GL_ACCOUNT,
              REMARK,
              DEBIT,
              CREDIT,
              CURRENCY,
              EXCHANGE_RATE,
              RATE_DATE,
              RETIRE_PAY_FLAG,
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
              TRANSFER_DATE,
              TRANSFER_FLAG,
              SYS_DATE,
              LAST_UPDATE_DATE,
              PAY_AREA_NO)

             select SUBSIDIARY,
                    YYYYMM,
                    PAYMENT_DATE,
                    BRANCH,
                    PERIOD,
                    'DEPT',
                    'DEPT',
                    ACCOUNT_UNIT,
                    ACCOUNT_CODE,
                    SALARY_TYPE,
                    GL_ACCOUNT,
                    REMARK,
                    SUM(DEBIT),
                    SUM(CREDIT),
                    CURRENCY,
                    EXCHANGE_RATE,
                    RATE_DATE,
                    RETIRE_PAY_FLAG,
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
                    SYSDATE,
                    TRANSFER_FLAG,
                    SYSDATE,
                    SYSDATE,
                    PAY_AREA_NO
               from XGINF_PAY_GHRS_HISTORY_IF_TEMP F
              WHERE 1 = 1
                AND F.SUBSIDIARY = V_SUBSD_CD
                AND F.YYYYMM = V_YYYYMM
                AND F.ATTRIBUTE1 IN
                    (SELECT HJ.JOBTYPE_NO
                       FROM HR_JOB_TYPE_SETUP HJ
                      WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                        AND HJ.CPNY_ID = V_SUBSD_CD)
              \* 这里不插入临时职，临时职另外插入，按acc别产品别插入*\
             AND F.ATTRIBUTE1  IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME =V_SUBSD_CD)

              GROUP BY SUBSIDIARY,
                       YYYYMM,
                       PAYMENT_DATE,
                       BRANCH,
                       PERIOD,
                       'DEPT',
                       'DEPT',
                       ACCOUNT_UNIT,
                       ACCOUNT_CODE,
                       SALARY_TYPE,
                       GL_ACCOUNT,
                       REMARK,
                       CURRENCY,
                       EXCHANGE_RATE,
                       RATE_DATE,
                       RETIRE_PAY_FLAG,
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
                       TRANSFER_FLAG,
                       PAY_AREA_NO;*/







               --人员类型和人员类型组由数字更新为code
UPDATE XGINF_PAY_GHRS_HISTORY_IF F
   SET F.ATTRIBUTE1 = (  select nvl(c.description,c.code_no)
                         from sy_code c
                        where c.code_no = F.ATTRIBUTE1 and rownum=1)
 WHERE    F.SUBSIDIARY = V_SUBSD_CD

        AND    F.YYYYMM = V_YYYYMM
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = V_SUBSD_CD);

UPDATE XGINF_PAY_GHRS_HISTORY_IF F
   SET F.ATTRIBUTE2 =  (  select nvl(c.description,c.code_no)
                         from sy_code c
                        where c.code_no = F.ATTRIBUTE2  and rownum=1)
 WHERE    F.SUBSIDIARY = V_SUBSD_CD
          AND    F.YYYYMM = V_YYYYMM
          AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = V_SUBSD_CD);


             V_OUTPUT_STR := 'TRUE';  --财务传送成功

           ELSE

           V_OUTPUT_STR := 'FALSE';  --财务传送失败


           END IF;






   COMMIT;

  END;
/

