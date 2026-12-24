CREATE OR REPLACE PROCEDURE "MQ_SND_PAY_GHRS_LGECH" (
                                 V_JOB_TP_GR      IN VARCHAR2, --人员类型组ser
                                   V_YYYYMM         IN VARCHAR2,
                                V_PAY_AREA_NO    IN VARCHAR2, --大区
                                  V_PROVISION_FLAG IN VARCHAR2,V_OUTPUT_STR     OUT VARCHAR2) IS
    --TMPVAR       NUMBER;
    S_YYYYMM     VARCHAR2(6);
    V_CNT        VARCHAR2(100);
    V_START_DATE VARCHAR2(6);
    P_YYYYMM     VARCHAR2(6);
    -------------------------------------CSR:C20120329_78759 begin------------------
    V_BILL_TO         VARCHAR2(40);
    V_AMT_AI05        NUMBER;
    V_SUM_SALES_RATIO NUMBER;
    V_AMT_DEBIT       NUMBER;
    V_AMT_CREDIT      NUMBER;
    V_AMT_CURSOR      NUMBER;
    V_IF_NUM          NUMBER;

    V_PAY_AREA_CD          VARCHAR2(10);
    V_EMPNO           VARCHAR2(10);
    V_BRANCH          VARCHAR2(5);
    VAR_JOB_ER        VARCHAR2(10);
    V_PAY_AREA_CD_SAME    NUMBER;
    V_TRANSFER_FLAG_SAME  VARCHAR2(100);
    V_IF_COUNT        NUMBER;


    --工资关闭时会执行行转列插入
    -- pa_insert_pay_p(REC.SUBSD_CD,REC.MON);      --行转列把工资插入的PAY_PAY_HIST 临时工资表
     CURSOR C_EMP_INFO IS
       SELECT /*+ordered */
       PAY.PAY_AREA_CD BRANCH,
       PAY.EMPNO EMPLOYEE_NUMBER,
       EMP1.LOCAL_NAME EMPLOYEE_NAME,
       ORG.ACC_DIV_CODE ACCOUNT_UNIT,
       ORG.ACC_ORG_CODE ACCOUNT_CODE,
       SUM(DECODE(DECODE(MAP.ACCT_PAY_CD, 'ZB01', 'D', MAP.ALOWN_DEDUT_TP),
                  'A',
                  PAY.PAYMNT_AMT,
                  0)) SUM_DEBIT,
       DECODE(SIGN(TO_DATE(NVL(TO_CHAR(DATE_LEFT,'YYYYMMDD'),'99981231'),'YYYYMMDD') -
                   TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25', 'YYYYMMDD')),
              1,
              'N',
              0,
              'N',
              'Y') RETIRE_PAY_FLAG,
	nvl(GET_ACC_ORG_CODE_BRANCH(ORG.DEPTID),'*')  MKT_ORG_CD,
       PAY.JOB_TP ATTRIBUTE1,
       MAP.JOB_TP_GR ATTRIBUTE2,
       'P' TRANSFER_FLAG,
       PAY.PAY_AREA_NO
      FROM   PAY_PAY_HIST     PAY,
             PAY_PAY_CD_MAP MAP,
             HR_DEPARTMENT ORG,
             PA_MASTER C,
             HR_EMPLOYEE EMP1
   WHERE PAY.SUBSD_CD = EMP1.CPNY_ID
   AND PAY.SUBSD_CD = C.SUBSD_CD
   AND PAY.EMPNO = EMP1.EMPID
   AND EMP1.CPNY_ID = ORG.CPNY_ID
     AND EMP1.DEPTNO = ORG.DEPTNO
   AND PAY.SUBSD_CD = 'LGECH'
   AND PAY.PAY_AREA_NO = V_PAY_AREA_NO
      --   AND    PAY.PAY_AREA_CD = (select T.PAY_AREA_CD from hr_department t where t.cpny_id='LGECH' AND T.DEPTID=V_DEPTID  AND ROWNUM=1)
   AND PAY.PAYMNT_MON = V_YYYYMM
   AND NOT EXISTS (SELECT 1
                            FROM HR_TEMP_EMPTYPE E
                           WHERE
                            E.TEMP_EMPTYPE=PAY.JOB_TP
                            AND E.CPNY_NAME = 'LGECH'
                             AND E.TRANSFER_FLAG = 'N')
   AND PAY.PAY_CD = MAP.HR_PAY_CD
   AND PAY.SUBSD_CD = MAP.SUBSD_CD
   AND PAY.JOB_TP NOT IN  (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH'
             AND E.TRANSFER_FLAG='N'
             )
   AND MAP.JOB_TP_GR = '211809' --T 代表一种类型，此类型的人事代码传到财务对应的财务代码
   AND MAP.PAY_FLAG = 'Y' --ChangHaiTao , 2011.06.08
   AND PAY.PAY_CD = C.PAY_CD
 -- AND    EMP1.EMPID = 'YCH495533'
   AND PAY.SUBSD_CD = 'LGECH'
   AND MAP.ALOWN_DEDUT_TP = 'A'
--AND    PAY.EMPNO = 'YCH501815'
 GROUP BY PAY.EMPNO,
          EMP1.LOCAL_NAME,
          PAY.PAY_AREA_CD,
          PAY.PAY_AREA_NO,
          ORG.ACC_DIV_CODE,
          ORG.ACC_ORG_CODE,
          EMP1.DATE_LEFT,
          MAP.JOB_TP_GR,
          PAY.JOB_TP,
          ORG.DEPTID;






    -------------------------------------CSR:C20120329_78759 end------------------


  BEGIN
    BEGIN
    ---传过来的大区number 转换成 大区code
                 SELECT PAY_AREA_CD
               INTO V_PAY_AREA_CD
                 FROM HR_DEPARTMENT D
                WHERE cpny_id='LGECH' and DEPTNO = V_PAY_AREA_NO and rownum=1;

             EXCEPTION
               WHEN NO_DATA_FOUND THEN
                 V_PAY_AREA_CD := NULL;
             END;

    SYS_BATCH_JOB_MONITOR('LGECH',
                          'START',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                          'any time');


    VAR_JOB_ER :=  GET_DESCRIPTION( V_JOB_TP_GR ,'211807' );

    --TMPVAR := 0;
     IF V_PAY_AREA_CD = 'CCO'
        THEN
          --根据韩国刘科长的要求，CCO单独按法人计算，名称是LGERD,SBJ放到LGECH法人下  IF v_pay_area_cd = 'SBJ' THEN
          MQ_SND_PAY_GHRS_LBTSC(V_PAY_AREA_CD,
                                V_PAY_AREA_NO,
                                V_YYYYMM,
                                V_JOB_TP_GR,
                                V_PROVISION_FLAG,V_OUTPUT_STR);
          COMMIT;
          RETURN;
        END IF;
  /*
    IF V_PROVISION_FLAG = 'Y'
    THEN
      SELECT TO_CHAR(ADD_MONTHS(TO_DATE(V_YYYYMM, 'yyyymm'), -1), 'yyyymm')
      INTO   S_YYYYMM
      FROM   DUAL;
    ELSE
      S_YYYYMM := V_YYYYMM;
    END IF;*/
    S_YYYYMM := V_YYYYMM;
     -- pa_insert_pay_p( 'LGECH',S_YYYYMM);  --行转列把工资插入的PAY_PAY_HIST 临时工资表
    /*根据GERP的要求，增加Sequence区分   guwq add 2010.7.6*/
     SELECT PAY_PAY_SND_ERP_SEQ.NEXTVAL INTO V_CNT FROM DUAL;

   /* SELECT SUBSTR(P.PRIOD_STRT_DATE, 7, 2)
    INTO   V_START_DATE
    FROM   ATT_ATT_PRIOD P
    WHERE  P.SUBSD_CD = 'LGECH'
    AND    P.ATT_MON = S_YYYYMM
    AND    P.JOB_TP_GR = V_JOB_TP_GR;*/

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
              where up.jobtype_group_no IN (V_JOB_TP_GR)
                and up.cpny_id =
                    DECODE(SUBSTR('LGECH', 1, 3), 'LGE', 'LGECH', 'LGECH'));

   EXCEPTION
     WHEN NO_DATA_FOUND THEN
       V_START_DATE := NULL;
   END;


    IF V_START_DATE = '01'
    THEN
     /* SELECT TO_CHAR(ADD_MONTHS(TO_DATE(V_YYYYMM, 'yyyymm'), -1), 'yyyymm')
      INTO   P_YYYYMM
      FROM   DUAL;*/

    P_YYYYMM := V_YYYYMM;
    ELSE
      S_YYYYMM := V_YYYYMM;
    END IF;

    /*begin    modify guwq 2011.5.27 部分人员当月可能没有工资，因此工资计算的结果中没有应发工资ZA01的项目，为了传送GHRS的需要，手工为这些人增加ZA01为0的数据，传送结果后再删除*/
    BEGIN
      INSERT INTO PAY_PAY_HIST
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
         USE_YN,ITEM_NO,PAY_AREA_NO)
        SELECT  /*+ORDERED */ T.SUBSD_CD,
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
                        'Y',T.ITEM_NO,T.PAY_AREA_NO
        FROM   PAY_PAY_HIST    T
        WHERE  T.SUBSD_CD = 'LGECH'
        AND    T.PAY_AREA_NO = V_PAY_AREA_NO
        AND    T.PAYMNT_MON = S_YYYYMM
        AND T.PAYMNT_AMT<>'0'
        AND    T.EMPNO IN
               (SELECT DISTINCT EMPNO
                 FROM   PAY_PAY_HIST    A
                 WHERE  PAYMNT_MON = S_YYYYMM
                 AND    SUBSD_CD = 'LGECH'
                 AND A.PAYMNT_AMT<>'0'
                 AND    PAY_AREA_CD = V_PAY_AREA_CD
                 AND    PAY_AREA_NO = V_PAY_AREA_NO
                 AND    JOB_TP IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
                 AND    PAY_CD <> 'FREETAX'
                 AND    NOT EXISTS
                  (SELECT 'X'
                         FROM    PAY_PAY_HIST
                         WHERE  PAYMNT_MON = S_YYYYMM
                         AND    SUBSD_CD = 'LGECH'
                         AND    PAYMNT_AMT<>'0'
                         AND    PAY_AREA_CD = V_PAY_AREA_CD
                         AND    PAY_AREA_NO = V_PAY_AREA_NO
                         AND    JOB_TP IN
                                (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
                         AND    EMPNO = A.EMPNO
                         AND    PAY_CD = 'ZA01'));
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
    END;

    /*end */
    /* 总部管理职工资传送财务系统 */
    IF V_PAY_AREA_CD = 'HHC' AND
       V_JOB_TP_GR = '211811' --'1'
    THEN
      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP   F
        WHERE  F.SUBSIDIARY = 'LGECH'
        AND    F.BRANCH = V_PAY_AREA_CD
        AND    F.PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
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

      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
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
              ITEM_NO,PAY_AREA_NO)
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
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
                             'ZB01',  --实发工资
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'A',
                      DECODE(MAP.HR_PAY_CD, 'ZA01', S.AMT, PAY.PAYMNT_AMT), --应发工资(已经扣除考勤扣减)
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
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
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
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N', --2011.6.2  5月份LGECH改过pay_pay_cd_map对应关系，先将生成的数据状态变为'X',待确认借贷平衡后再手工修改成'N'
           SYSDATE,
           SYSDATE,PAY.ITEM_NO,PAY.PAY_AREA_NO
          FROM   PAY_PAY_HIST    PAY,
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
                                    G.PAYMNT_AMT * -1)) AMT
                  FROM   PAY_PAY_HIST    G
                  WHERE  G.SUBSD_CD = 'LGECH'
                  AND    G.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    G.PAY_AREA_NO = V_PAY_AREA_NO
                  AND    G.JOB_TP IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
                  AND    G.PAYMNT_MON = S_YYYYMM
                            AND G.PAYMNT_AMT<>0
    --    AND G.ITEM_NO IN   (SELECT ITEM_NO FROM PA_ITEM_MAP_V V WHERE V.CPNY_ID='LGECH' AND V.TO_FINANCE_FLAG='1')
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

                                   /*
                                        ZA01	应发工资(已经扣除考勤扣减)  ---减去下面的其他项目
                                        AD29	交通/午餐补贴
                                        AB04	资格证津贴
                                        AB01	职责津贴
                                        AC01	平时加班---(36以内)
                                        AC02	周末加班
                                        AC03	法定日加班
                                        AC04	延时工资--36以上
                                        AD10	工资调整(+)
                                        AD11	加班调整(+)

                                      */

                  GROUP  BY G.SUBSD_CD,
                            G.PAYMNT_MON,
                            G.JOB_TP,
                            G.PAY_AREA_CD,
                            G.EMPNO) S
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = S_YYYYMM
          AND    PAY.JOB_TP IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.PAYMNT_AMT<>'0'
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.PAY_FLAG = 'Y'
          AND    PAY.SUBSD_CD = S.SUBSD_CD
          AND    PAY.EMPNO = S.EMPNO
          AND    PAY.PAY_AREA_CD = S.PAY_AREA_CD
          AND    PAY.PAYMNT_MON = S.PAYMNT_MON
          AND    PAY.JOB_TP = S.JOB_TP
         AND    PAY.PAY_CD NOT IN ('AA01') --基本工资
         AND PAY.PAYMNT_AMT<>0
      --  AND PAY.ITEM_NO IN   (SELECT ITEM_NO FROM PA_ITEM_MAP_V V WHERE V.CPNY_ID='LGECH' AND V.TO_FINANCE_FLAG='1')
          AND    MAP.JOB_TP_GR = '*'
           AND PAY.ITEM_NO NOT IN ('218590')  --保险补扣(FSE个人)  个人大额大病保险(SYO大区才)

          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    EMP1.CPNY_ID=ORG.CPNY_ID
          AND    EMP1.CPNY_ID= PAY.SUBSD_CD
          AND    PAY.EMPNO = EMP1.EMPID

         --  AND  EMP1.EMPID IN ('CH263708','CH263945','CH262510')  --测试
          AND    EMP1.DEPTNO = ORG.DEPTNO
          GROUP  BY PAY.EMPNO,
                    PAY.PAY_AREA_CD,
                    PAY.PAY_AREA_NO,
                    EMP1.LOCAL_NAME,
                    V_PAY_AREA_CD,
                    ORG.ACC_ORG_CODE ,
                    MAP.ACCT_PAY_CD,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,PAY.ITEM_NO
          /*    GROUP BY ORG.ACC_ORG_CODE,PAY.EMPNO,MAP.ACCT_PAY_CD,MAP.JOB_TP_GR ,MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      BEGIN
        UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP
        SET    ATTRIBUTE2 = DECODE(ATTRIBUTE2, '210927', '210744', '210925', '211542')
        WHERE  YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    SUBSIDIARY = 'LGECH'
        AND    BRANCH = V_PAY_AREA_CD
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    ATTRIBUTE2 IN ('210927', '210925')
      /*  AND    ACCOUNT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGHR_DEPARTMENTANIZATION_IF
                 WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 );*/

          AND    ACCOUNT_CODE IN
               (SELECT F.ACC_ORG_CODE
                 FROM   HR_DEPARTMENT F
                 WHERE  CPNY_ID = 'LGECH'
             --    AND    ATTRIBUTE1 = 'Account'
                 AND    (F.DATE_ENDED IS NULL OR SYSDATE< F.DATE_ENDED )

                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 )



                 ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'UPDATE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
             MQ_SND_CAIWU_TRANS(S_YYYYMM,  V_PAY_AREA_CD,
                                               V_JOB_TP_GR,
                                               V_PAY_AREA_NO,
                                               V_START_DATE,
                                               P_YYYYMM,  V_OUTPUT_STR   );
      RETURN;
    END IF;

    /* 总部 讲师 工资传送财务系统 */
    IF V_PAY_AREA_CD = 'HHC' AND
       V_JOB_TP_GR = '211813'
    THEN
      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP   F
        WHERE  F.SUBSIDIARY = 'LGECH'
        AND    F.BRANCH = V_PAY_AREA_CD
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
          SELECT
          /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
           PAY.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           PAY.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME  EMPLOYEE_NAME,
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
                      PAY.PAYMNT_AMT,
                      0)) DEBIT,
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
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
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
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N',
           SYSDATE,
           SYSDATE,
           PAY.ITEM_NO,
           PAY.PAY_AREA_NO
          FROM PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 HR_EMPLOYEE EMP1
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = S_YYYYMM
          AND    PAY.JOB_TP IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR = '*'
          AND PAY.PAYMNT_AMT<>'0'
           AND PAY.ITEM_NO NOT IN ('218590')  --保险补扣(FSE个人)
           AND    MAP.PAY_FLAG = 'Y'
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
          AND    EMP1.DEPTNO = ORG.DEPTNO
          AND    EMP1.CPNY_ID=ORG.CPNY_ID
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
          /*    GROUP BY ORG.ACC_ORG_CODE,PAY.EMPNO, MAP.ACCT_PAY_CD, MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      BEGIN
        UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP
        SET    ATTRIBUTE2 = '211573'  -- E
        WHERE  YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    SUBSIDIARY = 'LGECH'
        AND    BRANCH = V_PAY_AREA_CD
        AND    ATTRIBUTE2 IN ('211813')   --3
      /*  AND    ACCOUNT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGHR_DEPARTMENTANIZATION_IF
                 WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 )*/
        AND    ACCOUNT_CODE IN
               (SELECT F.ACC_ORG_CODE
                 FROM   HR_DEPARTMENT F
                 WHERE  CPNY_ID = 'LGECH'
             --    AND    ATTRIBUTE1 = 'Account'
                 AND    (F.DATE_ENDED IS NULL OR SYSDATE< F.DATE_ENDED )

                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 )



                 ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'UPDATE2',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
       MQ_SND_CAIWU_TRANS(S_YYYYMM,  V_PAY_AREA_CD,
                                               V_JOB_TP_GR,
                                               V_PAY_AREA_NO,
                                               V_START_DATE,
                                               P_YYYYMM,  V_OUTPUT_STR   );
      RETURN;
    END IF;

    /* SVC 工资传送财务系统 */
    IF V_PAY_AREA_CD = 'SBJ' AND
       V_JOB_TP_GR = '211816' ---7
    THEN

      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP   F
        WHERE  F.SUBSIDIARY = 'LGECH'
        AND    F.BRANCH = V_PAY_AREA_CD
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    F.ATTRIBUTE1 IN
              (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE3',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
           PAY.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           PAY.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           V_PAY_AREA_CD ACCOUNT_UNIT,
           DECODE(PAY.PAY_CD, 'DG03', 'BJD08', NVL(ORG.ACC_ORG_CODE, 'S')) ACCOUNT_CODE,
           DECODE(PAY.PAY_CD, 'DD06', 'DD04', PAY.PAY_CD) SALARY_TYPE, --modify guwq 2010.10.26在GERP财务中,SBJ爱心基金是用DD04表示,因此进行转换
           '' GL_ACCOUNT,
           '' REMARK,
           SUM(DECODE(DECODE(C.PAY_CD, 'ZB01', 'D', C.PAYMNT_AMT_TP),
                      'A',
                      PAY.PAYMNT_AMT,
                      0)) DEBIT,
           SUM(DECODE(DECODE(C.PAYMNT_AMT_TP, 'A', 'A', 'D'),
                      'D',
                      PAY.PAYMNT_AMT,
                      0)) CREDIT,
           'CNY' CURRENCY,
           '' EXCHANGE_RATE,
           '' RATE_DATE,
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
                       TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                               'YYYYMMDD')),
                  1,
                  'N',
                  0,
                  'N',
                  'Y') RETIRE_PAY_FLAG,
           PAY.JOB_TP,
           '&',
           '',
           '*',
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N',
           SYSDATE,
           SYSDATE,PAY.ITEM_NO,
           PAY.PAY_AREA_NO
          FROM   PAY_PAY_HIST    PAY,
                 PA_MASTER C,
                 HR_EMPLOYEE EMP1,
                 HR_DEPARTMENT  ORG
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAYMNT_MON = V_YYYYMM
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO  = V_PAY_AREA_NO
          AND    PAY.SUBSD_CD = C.SUBSD_CD
          AND    PAY.PAY_CD NOT LIKE 'DC%'
          AND    PAY.PAYMNT_AMT<>'0'
                --AND P.PAY_CD NOT LIKE 'DF0%'
                --AND P.PAY_CD NOT LIKE 'DF1%'
          AND    PAY.PAY_CD NOT IN
                 /*('AD10', 'AD11', 'AD99', 'DD10', 'DD11', 'DD99', 'ZA01')*/
                 ('AD10', 'AD11', 'AD99', 'DD10', 'DD11', 'DD99', 'ZA01','AA02')
          AND    PAY.PAY_CD = C.PAY_CD
          AND    C.ACCT_TRANS_YN = 'Y'
          AND     PAY.JOB_TP IN    (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE GET_DESCRIPTION(HJ.JOBTYPE_GROUP_NO,'211807')  LIKE  VAR_JOB_ER
                     AND HJ.CPNY_ID = 'LGECH')
          AND    ORG.CPNY_ID = 'LGECH'
          AND    EMP1.DEPTNO = ORG.DEPTNO
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID
          AND    PAY.EMPNO = EMP1.EMPID
          AND    PAY.SUBSD_CD=ORG.CPNY_ID
          GROUP  BY PAY.EMPNO,
                    EMP1.LOCAL_NAME,
                    PAY.PAY_AREA_CD,
                    PAY.PAY_AREA_NO,
                    'SBJ',
                    PAY.PAY_CD,
                    ORG.ACC_ORG_CODE,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,PAY.ITEM_NO
          --  AND O.ACCT_ORG_USE_YN ='Y'
          UNION ALL
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
           Z.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           Z.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           V_PAY_AREA_CD ACCOUNT_UNIT,
           NVL(ORG.ACC_ORG_CODE, 'S') ACCOUNT_CODE,
           DECODE(X.PAY_CD,
                  'AD10',
                  X.PAY_CD,
                  'AD11',
                  X.PAY_CD,
                  'AD99',
                  X.PAY_CD,
                  'AC99') SALARY_TYPE,
           '' GL_ACCOUNT,
           '' REMARK,
           DECODE(X.PAY_CD,
                  'AD10',
                  Z.AD10_AMOUNT,
                  'AD11',
                  Z.AD11_AMOUNT,
                  'AD99',
                  Z.AD99_AMOUNT,
                  Z.DC_AMOUNT) DEBIT,
           0 CREDIT,
           'CNY' CURRENCY,
           '' EXCHANGE_RATE,
           '' RATE_DATE,
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
                       TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                               'YYYYMMDD')),
                  1,
                  'N',
                  0,
                  'N',
                  'Y') RETIRE_PAY_FLAG,
           Z.JOB_TP,
           '&',----异常处
           '',
           '*',
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N',
           SYSDATE,
           SYSDATE,
           Z.ITEM_NO,
           Z.PAY_AREA_NO
          FROM   PA_MASTER X,
                 HR_EMPLOYEE EMP1,
                 (SELECT H.EMPNO EMPNO,
                         H.PAY_AREA_CD,
                         H.JOB_TP,
                         H.PAY_AREA_NO,
                         SUM(DECODE(SUBSTR(H.PAY_CD, 1, 2),
                                    'DC',
                                    H.PAYMNT_AMT)) * -1 DC_AMOUNT,
                         SUM(NVL(DECODE(H.PAY_CD, 'AD10', H.PAYMNT_AMT), 0) -
                             NVL(DECODE(H.PAY_CD, 'DD10', H.PAYMNT_AMT), 0)) AD10_AMOUNT,
                         SUM(NVL(DECODE(H.PAY_CD, 'AD11', H.PAYMNT_AMT), 0) -
                             NVL(DECODE(H.PAY_CD, 'DD11', H.PAYMNT_AMT), 0)) AD11_AMOUNT,
                         SUM(NVL(DECODE(H.PAY_CD, 'AD99', H.PAYMNT_AMT), 0) -
                             NVL(DECODE(H.PAY_CD, 'DD01', H.PAYMNT_AMT), 0) -
                             NVL(DECODE(H.PAY_CD, 'DD99', H.PAYMNT_AMT), 0)) AD99_AMOUNT,
                             H.ITEM_NO
                  FROM   PAY_PAY_HIST    H, PA_MASTER C
                  WHERE  H.SUBSD_CD = 'LGECH'
                  AND    H.PAYMNT_MON = V_YYYYMM
                  AND    H.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    H.PAY_AREA_NO = V_PAY_AREA_NO
                  AND    C.SUBSD_CD = H.SUBSD_CD
                  AND    C.PAY_CD = H.PAY_CD
                  AND    H.PAYMNT_AMT<>'0'
                  AND    C.SUBSD_CD = 'LGECH'
                  AND    H.PAY_CD NOT IN ('DD01')
                  AND    C.GR_CD = 'PC005'
                  AND    C.ACCT_TRANS_YN = 'Y'
                  GROUP  BY H.EMPNO, H.PAY_AREA_CD,H.PAY_AREA_NO,H.ITEM_NO,H.JOB_TP) Z,
                 HR_DEPARTMENT ORG
          WHERE  X.SUBSD_CD = 'LGECH'
          AND    X.GR_CD = 'PC005'
          AND    ORG.DEPTNO = EMP1.DEPTNO
          AND    ORG.CPNY_ID = 'LGECH'
          AND    EMP1.CPNY_ID = 'LGECH'
          AND     Z.JOB_TP IN    (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE GET_DESCRIPTION(HJ.JOBTYPE_GROUP_NO,'211807')  LIKE  VAR_JOB_ER
                     AND HJ.CPNY_ID = 'LGECH')
          AND    EMP1.EMPID = Z.EMPNO
                --  AND O.ACCT_ORG_USE_YN ='Y'
          AND    X.PAY_CD IN ('AD10', 'AD11', 'AD99', 'AA01')
          AND    DECODE(X.PAY_CD,
                        'AD10',
                        Z.AD10_AMOUNT,
                        'AD11',
                        Z.AD11_AMOUNT,
                        'AD99',
                        Z.AD99_AMOUNT,
                        Z.DC_AMOUNT) <> 0
           AND EMP1.CPNY_ID=ORG.CPNY_ID
          UNION ALL
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
           H.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           H.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           V_PAY_AREA_CD ACCOUNT_UNIT,
           DECODE(X.PAY_CD, 'DG03', 'BJD08', NVL(O.ACC_ORG_CODE, 'S')) ACCOUNT_CODE,
           'A' || SUBSTR(X.PAY_CD, 2, 3) SALARY_TYPE,
           '' GL_ACCOUNT,
           '' REMARK,
           H.PAYMNT_AMT DEBIT,
           0 CREDIT,
           'CNY' CURRENCY,
           '' EXCHANGE_RATE,
           '' RATE_DATE,
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
                       TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                               'YYYYMMDD')),
                  1,
                  'N',
                  0,
                  'N',
                  'Y') RETIRE_PAY_FLAG,
           H.JOB_TP,
           '&',
           '',
           '*',
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N',
           SYSDATE,
           SYSDATE,
           H.ITEM_NO,
           H.PAY_AREA_NO
          FROM   PA_MASTER X,
                 PAY_PAY_HIST    H,
                 HR_EMPLOYEE EMP1,
                 HR_DEPARTMENT O
          WHERE  X.SUBSD_CD = 'LGECH'
          AND    X.GR_CD = 'PC005'
          AND    H.PAY_AREA_CD = V_PAY_AREA_CD
          AND    H.PAY_AREA_NO = V_PAY_AREA_NO
          AND    H.PAYMNT_MON = V_YYYYMM
          AND    ((H.PAY_CD BETWEEN 'DF01' AND 'DF18') OR
                H.PAY_CD = 'DG03')
          AND    O.Cpny_Id = 'LGECH'
           AND    EMP1.EMPID = H.EMPNO
           AND    H.PAYMNT_AMT<>'0'
          AND     H.JOB_TP IN    (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE GET_DESCRIPTION(HJ.JOBTYPE_GROUP_NO,'211807')  LIKE  VAR_JOB_ER
                     AND HJ.CPNY_ID = 'LGECH')
           AND EMP1.DEPTNO=O.DEPTNO
           AND EMP1.CPNY_ID=O.CPNY_ID
           AND    X.PAY_CD = H.PAY_CD
          AND    H.SUBSD_CD = X.SUBSD_CD
          AND    EMP1.CPNY_ID = H.SUBSD_CD;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT3',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
       MQ_SND_CAIWU_TRANS(S_YYYYMM,  V_PAY_AREA_CD,
                                               V_JOB_TP_GR,
                                               V_PAY_AREA_NO,
                                               V_START_DATE,
                                               P_YYYYMM,  V_OUTPUT_STR   );
      RETURN;
    END IF;
    /* 总部 FSE 工资传送财务系统  v_pay_area_cd ='HHC' AND */
    IF V_JOB_TP_GR = '211815'
    THEN
      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP   F
        WHERE  F.SUBSIDIARY = 'LGECH'
        AND    F.BRANCH = V_PAY_AREA_CD
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE4',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(V_YYYYMM || '15', 'YYYYMMDD'),
                  TO_DATE(V_YYYYMM || '25', 'YYYYMMDD')) PAYMENT_DATE,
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
           DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'), 'YYYYMMDD') -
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
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT,
           '',
           '',
           '',
           '',
           '',
           SYSDATE,
           'N', --2011.6.2  5月份LGECH改过pay_pay_cd_map对应关系，先将生成的数据状态变为'X',待确认借贷平衡后再手工修改成'N'
           SYSDATE,
           SYSDATE,PAY.ITEM_NO,PAY.PAY_AREA_NO
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 PA_HR_V EMP1,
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
                  FROM   PAY_PAY_HIST    G
                  WHERE  G.SUBSD_CD = 'LGECH'
                  AND    G.PAYMNT_AMT<>'0'
                  AND    G.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    G.PAY_AREA_NO = V_PAY_AREA_NO
                  AND    G.JOB_TP IN (SELECT HJ.JOBTYPE_NO
                                FROM HR_JOB_TYPE_SETUP HJ
                               WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                 AND HJ.CPNY_ID = 'LGECH')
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
                                      'AD11',
                                      'DF25'   --add guwq 2013.12.24   增加DF25的项目处理   朴燕要求 保险补扣(个人)
                                      )
                  GROUP  BY G.SUBSD_CD,
                            G.PAYMNT_MON,
                            G.JOB_TP,
                            G.PAY_AREA_CD,
                            G.EMPNO) S
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = S_YYYYMM
          AND    PAY.PAYMNT_AMT<>'0'
          AND    PAY.JOB_TP IN  (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR IN ('211815','210928')  -----6  D
          AND    MAP.USE_YN = 'Y'
          AND    MAP.PAY_FLAG = 'Y' --modify guwq 2010.6.9
          AND    PAY.SUBSD_CD = S.SUBSD_CD
          AND    PAY.EMPNO = S.EMPNO
          AND    PAY.PAY_AREA_CD = S.PAY_AREA_CD
          AND    PAY.PAYMNT_MON = S.PAYMNT_MON
          AND    PAY.JOB_TP = S.JOB_TP
          AND    PAY.SUBSD_CD = EMP1.CPNY_ID

          AND    PAY.EMPNO = EMP1.EMPID
      --    AND PAY.ITEM_NO NOT IN ('219711')  --  个人大额大病保险(SYO大区才)
          AND    EMP1.CPNY_ID = ORG.CPNY_ID
          AND    EMP1.DEPTNO = ORG.Deptno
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
                    'SHO',
                    ORG.ACC_ORG_CODE,
                    MAP.ACCT_PAY_CD,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,PAY.ITEM_NO
          /* GROUP BY ORG.ACC_ORG_CODE,PAY.EMPNO,MAP.ACCT_PAY_CD,MAP.JOB_TP_GR ,MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT4',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      BEGIN
        UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP
        SET    ATTRIBUTE2 = DECODE(ATTRIBUTE2, '211815','211018','210928','210742')
        WHERE  YYYYMM = DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
        AND    SUBSIDIARY = 'LGECH'
        AND    BRANCH = V_PAY_AREA_CD
        AND    PAY_AREA_NO = V_PAY_AREA_NO
        AND    ATTRIBUTE2 IN ('211815','210928')
      /*  AND    ACCOUNT_CODE IN
               (SELECT ORGANIZATION_ID
                 FROM   XGHR_DEPARTMENTANIZATION_IF
                 WHERE  SUBSIDIARY_CODE = 'LGECH'
                 AND    ATTRIBUTE1 = 'Account'
                 AND    SYSDATE BETWEEN ORG_START_DATE AND ORG_END_DATE
                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 )*/

AND    ACCOUNT_CODE IN
               (SELECT F.ACC_ORG_CODE
                 FROM   HR_DEPARTMENT F
                 WHERE  CPNY_ID = 'LGECH'
             --    AND    ATTRIBUTE1 = 'Account'
                 AND    (F.DATE_ENDED IS NULL OR SYSDATE< F.DATE_ENDED )

                 AND    ACC_ORG_EXP_TYPE = '2' --销售费用
                 )



                 ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'UPDATE4',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
       MQ_SND_CAIWU_TRANS(S_YYYYMM,  V_PAY_AREA_CD,
                                               V_JOB_TP_GR,
                                               V_PAY_AREA_NO,
                                               V_START_DATE,
                                               P_YYYYMM,  V_OUTPUT_STR   );
      RETURN;
    END IF;


    BEGIN
      DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP   F
      WHERE  F.SUBSIDIARY = 'LGECH'
      AND    F.BRANCH = V_PAY_AREA_CD
      AND    PAY_AREA_NO = V_PAY_AREA_NO
      AND    F.YYYYMM = DECODE(V_START_DATE, '01',
     DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM),
       DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM) )
      AND    F.ATTRIBUTE1 IN
              (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGE',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                          'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                          'DELETE5',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;

    IF V_JOB_TP_GR = '211814'  -- '4'
    THEN
      -------------------------------------CSR:C20120329_78759 begin------------------
      --------------------先插入CREDIT部分------
      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP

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
           LAST_UPDATE_DATE,ITEM_NO,PAY_AREA_NO)
          SELECT /*+NO_MERGE(EMP) */
           'LGECH' SUBSIDIARY,
           DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '15', 'YYYYMMDD'),
                  TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '25', 'YYYYMMDD')) PAYMENT_DATE,
           PAY.PAY_AREA_CD BRANCH,
           'Monthly' PERIOD,
           PAY.EMPNO EMPLOYEE_NUMBER,
           EMP1.LOCAL_NAME EMPLOYEE_NAME,
           ORG.ACC_DIV_CODE ACCOUNT_UNIT,
           ORG.ACC_ORG_CODE ACCOUNT_CODE,
           'G' || MAP.ACCT_PAY_CD SALARY_TYPE, --根据GERP的要求，T4人员工资代码在原基础上加一个字母G即可  modify guwq 2010.7.13
           '' GL_ACCOUNT,
           '' REMARK,
           SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                             'ZB01',
                             'D',
                             MAP.ALOWN_DEDUT_TP),
                      'A',
                      PAY.PAYMNT_AMT,
                      0)) DEBIT,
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
           PAY.JOB_TP ATTRIBUTE1,
           MAP.JOB_TP_GR ATTRIBUTE2,
           '' ATTRIBUTE3,
          NVL(DECODE(EMP1.PROD_TP, 'WMWF', 'WM', EMP1.PROD_TP),'*')  ATTRIBUTE4,
           'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT ATTRIBUTE5,
           '' ATTRIBUTE6,
           '' ATTRIBUTE7,
           '' ATTRIBUTE8,
           '' ATTRIBUTE9,
           '' ATTRIBUTE10,
           SYSDATE TRANSFER_DATE,
           'P' TRANSFER_FLAG,
           SYSDATE SYS_DATE,
           SYSDATE LAST_UPDATE_DATE,
           PAY.Item_No,PAY.PAY_AREA_NO
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 PA_MASTER C,
                 HR_EMPLOYEE EMP1
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = S_YYYYMM
          AND    PAY.PAYMNT_AMT<>'0'
          AND    PAY.JOB_TP IN  (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    MAP.JOB_TP_GR = '211809' --T
          AND    MAP.PAY_FLAG = 'Y' --ChangHaiTao , 2011.06.08
          AND    PAY.SUBSD_CD = EMP1.CPNY_iD
          AND    PAY.EMPNO = EMP1.EMPID
          AND    PAY.SUBSD_CD = C.SUBSD_CD
          AND    PAY.PAY_CD = C.PAY_CD
          AND    EMP1.CPNY_ID = ORG.CPNY_ID
          AND    EMP1.DEPTNO = ORG.DEPTNO
       --   AND    EMP1.CPNY_ID = PG.SUBSD_CD
       --   AND    EMP1.EMPID = PG.EMPNO
         -- AND    PG.CUST_ID = CUST.CUST_CD(+)
          AND    MAP.ALOWN_DEDUT_TP = 'D'
          GROUP  BY PAY.EMPNO,
                    EMP1.LOCAL_NAME,
                    PAY.PAY_AREA_CD,
                    PAY.PAY_AREA_NO,
                    ORG.ACC_DIV_CODE,
                    ORG.ACC_ORG_CODE,
                    MAP.ACCT_PAY_CD,
                    EMP1.DATE_LEFT,
                    PAY.JOB_TP,
                    MAP.JOB_TP_GR,
                    EMP1.PROD_TP,PAY.Item_No;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT5',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;

      --------------------再插入DEBIT部分------
      BEGIN
        FOR V_EMP_INFO IN C_EMP_INFO
        LOOP
          V_EMPNO           := V_EMP_INFO.EMPLOYEE_NUMBER;
          V_BRANCH          := V_EMP_INFO.BRANCH;
          V_AMT_CURSOR      := V_EMP_INFO.SUM_DEBIT;
          V_SUM_SALES_RATIO := 0;
          V_AMT_AI05        := 0;

          -- DBMS_OUTPUT.PUT_LINE('EMPNO========'||V_EMP_INFO.EMPLOYEE_NUMBER);
          --------取出该促销员BILL_TO
          SELECT MAX(BILL_TO)
          INTO   V_BILL_TO
          FROM   AS_SHOP_DTL
          WHERE  SUBSD_CD = 'LGECH'
          AND    EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER
          AND    YYYYMM = V_YYYYMM;
          IF V_BILL_TO IS NULL
          THEN
            SELECT MAX(BILL_TO)
            INTO   V_BILL_TO
            FROM   AS_SHOP_DTL
            WHERE  SUBSD_CD = 'LGECH'
            AND    EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER
            AND    YYYYMM =
                   (SELECT MAX(YYYYMM)
                     FROM   AS_SHOP_DTL
                     WHERE  SUBSD_CD = 'LGECH'
                     AND    EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER);
          END IF;

          ----------------1.插入促销员产品别提成部分  GAA01
          BEGIN
            INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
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
               LAST_UPDATE_DATE,PAY_AREA_NO)
              SELECT /*+NO_MERGE(INCDTL) */
              DISTINCT 'LGECH' SUBSIDIARY,
                       DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
                       DECODE(V_START_DATE,
                              '01',
                              TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '15', 'YYYYMMDD'),
                              TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM')|| '25', 'YYYYMMDD')) PAYMENT_DATE,
                       PAY.PAY_AREA_CD BRANCH,
                       'Monthly' PERIOD,
                       PAY.EMPNO EMPLOYEE_NUMBER,
                       EMP1.LOCAL_NAME EMPLOYEE_NAME,
                       ORG.ACC_DIV_CODE ACCOUNT_UNIT,
                       ORG.ACC_ORG_CODE ACCOUNT_CODE,
                       'GAA01' SALARY_TYPE, --根据GERP的要求，T4人员工资代码在原基础上加一个字母G即可  modify guwq 2010.7.13
                       '' GL_ACCOUNT,
                       '' REMARK,
                       INCDTL.VARB_INCTV_AMT DEBIT,
                       0 CREDIT,
                       'CNY' CURRENCY,
                       '' EXCHANGE_RATE,
                       '' RATE_DATE,
                       DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'),
                                           'YYYYMMDD') -
                                   TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                                           'YYYYMMDD')),
                              1,
                              'N',
                              0,
                              'N',
                              'Y') RETIRE_PAY_FLAG,
                       PAY.JOB_TP ATTRIBUTE1,
                       MAP.JOB_TP_GR ATTRIBUTE2,
                       '' ATTRIBUTE3,
                       NVL(INCDTL.PROD_TP,'*') ATTRIBUTE4,
                       'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT ATTRIBUTE5,
                       /*Start CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                       '' ATTRIBUTE6,
                       '' ATTRIBUTE7,
                       '' ATTRIBUTE8,
                       V_BILL_TO ATTRIBUTE9,
                       /*End CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                       '' ATTRIBUTE10,
                       SYSDATE TRANSFER_DATE,
                       'P' TRANSFER_FLAG,
                       SYSDATE SYS_DATE,
                       SYSDATE LAST_UPDATE_DATE,

                       PAY.PAY_AREA_NO
              FROM   PAY_PAY_HIST    PAY,
                     PAY_PAY_CD_MAP MAP,
                     HR_DEPARTMENT ORG,
                     HR_EMPLOYEE EMP1,
                     --Modified by C20140113_68047 on 20140128 begin 1
                     --INC_PROMTR_INCTV_HIST_DTL INCDTL
                     ( SELECT M.SUBSD_CD, M.EMPNO, M.INCTV_MON, M.PROD_TP, SUM(M.VARB_INCTV_AMT) VARB_INCTV_AMT
                       FROM INC_PROMTR_INCTV_HIST_DTL M
                       WHERE M.SUBSD_CD  = 'LGECH'
                       AND   M.EMPNO     = V_EMP_INFO.EMPLOYEE_NUMBER
                       AND   M.INCTV_MON = S_YYYYMM
                       AND   M.ACCRUAL_YN = 'N'
                       GROUP BY M.SUBSD_CD, M.EMPNO, M.INCTV_MON, M.PROD_TP
                      ) INCDTL
                      --Modified by C20140113_68047 on 20140128 end 1
              WHERE    PAY.JOB_TP IN
                    (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
              AND    PAY.PAY_CD = MAP.HR_PAY_CD
              AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          --    AND    MAP.JOB_TP_GR = 'T'
                AND    MAP.JOB_TP_GR = '211809' --代表一种类型，此类型的人事代码传到财务对应的财务代码，无关人员类型组
              AND    MAP.PAY_FLAG = 'Y' --ChangHaiTao , 2011.06.08
              AND    MAP.ALOWN_DEDUT_TP = 'A'
              AND    EMP1.CPNY_ID = ORG.CPNY_ID
              AND    EMP1.DEPTNO = ORG.DEPTNO
              AND    PAY.PAYMNT_AMT<>'0'
              AND    PAY.SUBSD_CD = EMP1.CPNY_ID
              AND    PAY.EMPNO = EMP1.EMPID
              AND    PAY.SUBSD_CD = INCDTL.SUBSD_CD
              AND    PAY.EMPNO = INCDTL.EMPNO
              AND    PAY.PAYMNT_MON = INCDTL.INCTV_MON

              AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
              AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
              AND    PAY.PAYMNT_MON = S_YYYYMM
               AND   PAY.SUBSD_CD = 'LGECH'
              AND    PAY.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER;
          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              SYS_PROCESS_ERROR('LGE',
                                'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                'INSERT6',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
          END;

          ----------------2.插入除提成外部分  GAA01 GAA08等
          --------取出该促销员提成
          SELECT NVL(SUM(A.PAYMNT_AMT), 0)
          INTO   V_AMT_AI05
          FROM   PAY_PAY_HIST    A
          WHERE  A.SUBSD_CD = 'LGECH'
          AND    A.PAYMNT_MON = V_YYYYMM
          AND    A.PAY_CD IN ('AI05', 'AI06')
          AND    A.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER;

          --------取出该促销员产品别销售总比例
          SELECT NVL(SUM(F.SALE_AMT_RATIO), 0)
          INTO   V_SUM_SALES_RATIO
          FROM   INC_PROMTR_INCTV_HIST_DTL F
          WHERE  F.SUBSD_CD = 'LGECH'
            AND   F.ACCRUAL_YN = 'N'
          AND    F.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER
          AND    F.INCTV_MON = V_YYYYMM;

          ----------2.1.促销员产品别实贩卖比例小于或等于0的人员的 预提 以支社别实贩卖比重的逻辑进行传送
          IF V_SUM_SALES_RATIO <= 0  AND V_EMP_INFO.MKT_ORG_CD != '*'
          THEN
            BEGIN
              INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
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
                 LAST_UPDATE_DATE, PAY_AREA_NO)
                SELECT
                 'LGECH' SUBSIDIARY,
                 DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
                 DECODE(V_START_DATE,
                        '01',
                        TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '15', 'YYYYMMDD'),
                        TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '25', 'YYYYMMDD')) PAYMENT_DATE,
                 PAY.PAY_AREA_CD BRANCH,
                 'Monthly' PERIOD,
                 PAY.EMPNO EMPLOYEE_NUMBER,
                 EMP1.LOCAL_NAME EMPLOYEE_NAME,
                 ORG.ACC_DIV_CODE ACCOUNT_UNIT,
                 ORG.ACC_ORG_CODE ACCOUNT_CODE,
                 'G' || MAP.ACCT_PAY_CD SALARY_TYPE, --根据GERP的要求，T4人员工资代码在原基础上加一个字母G即可  modify guwq 2010.7.13
                 '' GL_ACCOUNT,
                 '' REMARK,
                 DECODE(MAP.ACCT_PAY_CD,
                          'AA01',
                          SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                            'ZB01',
                                            'D',
                                            MAP.ALOWN_DEDUT_TP),
                                     'A',
                                     PAY.PAYMNT_AMT * SAL.SALS_AMT_RATIO,
                                     0)) - V_AMT_AI05,
                          SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                            'ZB01',
                                            'D',
                                            MAP.ALOWN_DEDUT_TP),
                                     'A',
                                     PAY.PAYMNT_AMT * SAL.SALS_AMT_RATIO ,
                                     0))) DEBIT,
                 0 CREDIT,
                 'CNY' CURRENCY,
                 '' EXCHANGE_RATE,
                 '' RATE_DATE,
                 DECODE(SIGN(TO_DATE(NVL(TO_CHAR(EMP1.DATE_LEFT,'YYYYMMDD'), '99991231'),
                                     'YYYYMMDD') -
                             TO_DATE(TO_CHAR(SYSDATE, 'YYYYMM') || '25',
                                     'YYYYMMDD')),
                        1,
                        'N',
                        0,
                        'N',
                        'Y') RETIRE_PAY_FLAG,
                 PAY.JOB_TP ATTRIBUTE1,
                 MAP.JOB_TP_GR ATTRIBUTE2,
                 '' ATTRIBUTE3,
                 NVL(SAL.PROD_TP,'*') ATTRIBUTE4,
                 'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT ATTRIBUTE5,
                 /*Start CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                 '' ATTRIBUTE6,
                 '' ATTRIBUTE7,
                 '' ATTRIBUTE8,
                 V_BILL_TO ATTRIBUTE9,
                 /*End CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                 '' ATTRIBUTE10,
                 SYSDATE TRANSFER_DATE,
                 'P' TRANSFER_FLAG,
                 SYSDATE SYS_DATE,
                 SYSDATE LAST_UPDATE_DATE,

                 PAY.PAY_AREA_NO
                FROM   PAY_PAY_HIST    PAY,
                       PAY_PAY_CD_MAP MAP,
                       HR_DEPARTMENT ORG,
                       HR_EMPLOYEE EMP1,
                       INC_PROMTR_SALS_FRUT_RATIO SAL
                WHERE  PAY.SUBSD_CD = 'LGECH'
                AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
                AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
                AND    PAY.PAYMNT_MON = S_YYYYMM
                AND    PAY.PAYMNT_AMT<>'0'
                AND    PAY.JOB_TP IN
                      (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
                AND    PAY.PAY_CD = MAP.HR_PAY_CD
                AND    PAY.SUBSD_CD = MAP.SUBSD_CD
                --AND    MAP.JOB_TP_GR = 'T'
                      AND    MAP.JOB_TP_GR = '211809' --代表一种类型，此类型的人事代码传到财务对应的财务代码，无关人员类型组
                AND    MAP.PAY_FLAG = 'Y' --ChangHaiTao , 2011.06.08
                AND    EMP1.CPNY_ID = ORG.CPNY_ID
                AND    EMP1.DEPTNO  = ORG.DEPTID
                AND    PAY.SUBSD_CD = SAL.SUBSD_CD
								AND    SAL.PAY_AREA_CD = V_PAY_AREA_NO
                AND    SAL.BRANCH = V_EMP_INFO.MKT_ORG_CD
              --  AND    SAL.SALS_MON = TO_CHAR(ADD_MONTHS(TO_DATE(V_YYYYMM,'YYYYMM'),-1),'YYYYMM')
              AND    SAL.SALS_MON =V_YYYYMM
                AND    SAL.ACCRUAL_YN = 'N'
                AND    PAY.SUBSD_CD = EMP1.CPNY_ID
                AND    PAY.EMPNO = EMP1.EMPID
                AND    MAP.ALOWN_DEDUT_TP = 'A'
                AND    PAY.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER
                GROUP  BY PAY.EMPNO,
                          EMP1.LOCAL_NAME,
                          PAY.PAY_AREA_CD,
                          PAY.PAY_AREA_NO,
                          ORG.ACC_DIV_CODE,
                          ORG.ACC_ORG_CODE,
                          MAP.ACCT_PAY_CD,
                          EMP1.DATE_LEFT,
                          PAY.JOB_TP,
                          MAP.JOB_TP_GR,
                          SAL.PROD_TP;
            EXCEPTION
              WHEN OTHERS THEN
                ROLLBACK;
                SYS_PROCESS_ERROR('LGE',
                                  'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                  'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                  'INSERT7',
                                  SQLCODE,
                                  SUBSTR(SQLERRM, 1, 2000),
                                  NULL);
            END;

            FOR EMP_PAYCD_INFO2 IN (SELECT PAY.EMPNO,
                                          'G' || MAP.ACCT_PAY_CD SALARY_TYPE,
                                          SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                                            'ZB01',
                                                            'D',
                                                            MAP.ALOWN_DEDUT_TP),
                                                     'A',
                                                     PAY.PAYMNT_AMT,
                                                     0)) PAYCD_DEBIT
                                   FROM   PAY_PAY_HIST      PAY,
                                          PAY_PAY_CD_MAP MAP
                                   WHERE  PAY.SUBSD_CD = 'LGECH'
                                   AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
                                   AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
                                   AND    PAY.PAYMNT_MON = S_YYYYMM
                                   AND    PAY.PAYMNT_AMT<>'0'
                                   AND    PAY.JOB_TP IN
                                        (SELECT HJ.JOBTYPE_NO
                                            FROM HR_JOB_TYPE_SETUP HJ
                                           WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                             AND HJ.CPNY_ID = 'LGECH')
                                   AND    PAY.PAY_CD = MAP.HR_PAY_CD
                                   AND    PAY.SUBSD_CD = MAP.SUBSD_CD
                                --   AND    MAP.JOB_TP_GR = 'T'
                                      AND    MAP.JOB_TP_GR = '211809' --代表一种类型，此类型的人事代码传到财务对应的财务代码，无关人员类型组
                                   AND    MAP.PAY_FLAG = 'Y'
                                   AND    MAP.ALOWN_DEDUT_TP = 'A'
                                   AND    PAY.EMPNO =
                                          V_EMP_INFO.EMPLOYEE_NUMBER
                                   GROUP  BY PAY.EMPNO,
                                             PAY.PAY_AREA_CD,
                                             PAY.PAY_AREA_NO,
                                             MAP.ACCT_PAY_CD,
                                             PAY.JOB_TP,
                                             MAP.JOB_TP_GR)

            LOOP
            BEGIN
            UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP   A
                SET    A.DEBIT =
                       (SELECT  NVL(A.DEBIT, 0)+ (EMP_PAYCD_INFO2.PAYCD_DEBIT -
                                                  NVL(SUM(B.DEBIT), 0))
                        FROM   XGINF_PAY_GHRS_HISTORY_IF_TEMP   B
                        WHERE  B.SUBSIDIARY = A.SUBSIDIARY
                        AND    B.BRANCH = A.BRANCH
                        AND    B.ATTRIBUTE1 = A.ATTRIBUTE1
                        AND    B.ATTRIBUTE2 = A.ATTRIBUTE2
                        AND    B.SALARY_TYPE =  EMP_PAYCD_INFO2.SALARY_TYPE
                        AND    B.YYYYMM = A.YYYYMM
                        AND    B.EMPLOYEE_NUMBER = A.EMPLOYEE_NUMBER)
                WHERE  A.SUBSIDIARY = 'LGECH'
                AND    A.BRANCH = V_EMP_INFO.BRANCH
                AND    A.ATTRIBUTE1 = V_EMP_INFO.ATTRIBUTE1
                AND    A.ATTRIBUTE2 = V_EMP_INFO.ATTRIBUTE2
                AND    A.SALARY_TYPE = EMP_PAYCD_INFO2.SALARY_TYPE
                AND    A.YYYYMM =
                       DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
                AND    A.EMPLOYEE_NUMBER = V_EMP_INFO.EMPLOYEE_NUMBER
                AND    ROWNUM = 1;

          EXCEPTION
                WHEN OTHERS THEN
                  ROLLBACK;
                  SYS_PROCESS_ERROR('LGE',
                                    'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                    'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                    'UPDATE8',
                                    SQLCODE,
                                    SUBSTR(SQLERRM, 1, 2000),
                                    NULL);
              END;

          END LOOP;

          -----促销员产品别实贩卖比例小于或等于0的,并且没有支社信息的人员的传送按主责产品传送
          ELSIF V_SUM_SALES_RATIO <= 0 AND V_EMP_INFO.MKT_ORG_CD = '*'
            THEN
            BEGIN
              INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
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
                 LAST_UPDATE_DATE,PAY_AREA_NO)
                SELECT /*+NO_MERGE(EMP) */
                 'LGECH' SUBSIDIARY,
                 DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
                 DECODE(V_START_DATE,
                        '01',
                        TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '15', 'YYYYMMDD'),
                        TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '25', 'YYYYMMDD')) PAYMENT_DATE,
                 PAY.PAY_AREA_CD BRANCH,
                 'Monthly' PERIOD,
                 PAY.EMPNO EMPLOYEE_NUMBER,
                 EMP1.LOCAL_NAME EMPLOYEE_NAME,
                 ORG.ACC_DIV_CODE ACCOUNT_UNIT,
                 ORG.ACC_ORG_CODE ACCOUNT_CODE,
                 'G' || MAP.ACCT_PAY_CD SALARY_TYPE, --根据GERP的要求，T4人员工资代码在原基础上加一个字母G即可  modify guwq 2010.7.13
                 '' GL_ACCOUNT,
                 '' REMARK,
                 DECODE(MAP.ACCT_PAY_CD,
                        'AA01',
                        SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                          'ZB01',
                                          'D',
                                          MAP.ALOWN_DEDUT_TP),
                                   'A',
                                   PAY.PAYMNT_AMT,
                                   0)) - V_AMT_AI05,
                        SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                          'ZB01',
                                          'D',
                                          MAP.ALOWN_DEDUT_TP),
                                   'A',
                                   PAY.PAYMNT_AMT,
                                   0))) DEBIT,
                 0 CREDIT,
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
                 PAY.JOB_TP ATTRIBUTE1,
                 MAP.JOB_TP_GR ATTRIBUTE2,
                 '' ATTRIBUTE3,
                 NVL(DECODE(EMP1.PROD_TP, 'WMWF', 'WM', EMP1.PROD_TP),'*') ATTRIBUTE4,
                 'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT ATTRIBUTE5,
                 /*Start CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                 '' ATTRIBUTE6,
                 '' ATTRIBUTE7,
                 '' ATTRIBUTE8,
                 V_BILL_TO ATTRIBUTE9,
                 /*End CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                 '' ATTRIBUTE10,
                 SYSDATE TRANSFER_DATE,
                 'P' TRANSFER_FLAG,
                 SYSDATE SYS_DATE,
                 SYSDATE LAST_UPDATE_DATE,
                 PAY.PAY_AREA_NO
                FROM   PAY_PAY_HIST    PAY,
                       PAY_PAY_CD_MAP MAP,
                       HR_DEPARTMENT ORG,
                       PA_MASTER C,
                       HR_EMPLOYEE EMP1
                WHERE  PAY.SUBSD_CD = 'LGECH'
                AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
                AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
                AND    PAY.PAYMNT_MON = S_YYYYMM
                AND    PAY.JOB_TP IN
                      (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
                AND    PAY.PAY_CD = MAP.HR_PAY_CD
                AND    PAY.SUBSD_CD = MAP.SUBSD_CD
                AND    PAY.PAYMNT_AMT<>'0'
                AND    MAP.JOB_TP_GR = '211809'
                AND    MAP.PAY_FLAG = 'Y' --ChangHaiTao , 2011.06.08
                AND    PAY.SUBSD_CD = C.SUBSD_CD
                AND    PAY.PAY_CD = C.PAY_CD
                AND    EMP1.CPNY_ID = ORG.CPNY_ID
                AND    EMP1.DEPTNO = ORG.DEPTNO
                AND    PAY.SUBSD_CD = EMP1.CPNY_ID
                AND    PAY.EMPNO = EMP1.EMPID
                AND    MAP.ALOWN_DEDUT_TP = 'A'
                AND    PAY.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER
                GROUP  BY PAY.EMPNO,
                          EMP1.LOCAL_NAME,
                          PAY.PAY_AREA_CD,
                          PAY.PAY_AREA_NO,
                          ORG.ACC_DIV_CODE,
                          ORG.ACC_ORG_CODE,
                          MAP.ACCT_PAY_CD,
                          EMP1.DATE_LEFT,
                          PAY.JOB_TP,
                          MAP.JOB_TP_GR,
                          EMP1.PROD_TP;
            EXCEPTION
              WHEN OTHERS THEN
                ROLLBACK;
                SYS_PROCESS_ERROR('LGE',
                                  'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                  'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                  'INSERT8',
                                  SQLCODE,
                                  SUBSTR(SQLERRM, 1, 2000),
                                  NULL);
            END;

            ----------2.2.促销员产品别提成总比例大于0以产品别，BILL_TO别传送
          ELSIF V_SUM_SALES_RATIO > 0
          THEN
            FOR EMP_PAYCD_INFO IN (SELECT PAY.EMPNO,
                                          'G' || MAP.ACCT_PAY_CD SALARY_TYPE,
                                          SUM(DECODE(DECODE(MAP.ACCT_PAY_CD,
                                                            'ZB01',
                                                            'D',
                                                            MAP.ALOWN_DEDUT_TP),
                                                     'A',
                                                     PAY.PAYMNT_AMT,
                                                     0)) PAYCD_DEBIT
                                   FROM   PAY_PAY_HIST      PAY,
                                          PAY_PAY_CD_MAP MAP
                                   WHERE  PAY.SUBSD_CD = 'LGECH'
                                   AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
                                   AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
                                   AND    PAY.PAYMNT_MON = S_YYYYMM
                                   AND    PAY.JOB_TP IN
                                         (SELECT HJ.JOBTYPE_NO
                                              FROM HR_JOB_TYPE_SETUP HJ
                                             WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                               AND HJ.CPNY_ID = 'LGECH')
                                   AND    PAY.PAY_CD = MAP.HR_PAY_CD
                                   AND    PAY.SUBSD_CD = MAP.SUBSD_CD
                              --     AND    MAP.JOB_TP_GR = 'T'
                                    AND    MAP.JOB_TP_GR = '211809' --代表一种类型，此类型的人事代码传到财务对应的财务代码，无关人员类型组
                                   AND    MAP.PAY_FLAG = 'Y'
                                   AND    MAP.ALOWN_DEDUT_TP = 'A'
                                   AND    PAY.EMPNO =
                                          V_EMP_INFO.EMPLOYEE_NUMBER
                                   GROUP  BY PAY.EMPNO,
                                             PAY.PAY_AREA_CD,
                                             MAP.ACCT_PAY_CD,
                                             PAY.JOB_TP,
                                             MAP.JOB_TP_GR)
            LOOP

              ------2.2.1.促销员产品别，SALARY_TYPE别 金额 按照 产品别，BILL_TO别传送(GAA01去掉AI05)
              BEGIN
                INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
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
                   LAST_UPDATE_DATE,PAY_AREA_NO)
                  SELECT
                   'LGECH' SUBSIDIARY,
                   DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM) YYYYMM,
                   DECODE(V_START_DATE,
                          '01',
                          TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '15', 'YYYYMMDD'),
                          TO_DATE(TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 1),'YYYYMM') || '25', 'YYYYMMDD')) PAYMENT_DATE,
                   V_EMP_INFO.BRANCH,
                   'Monthly' PERIOD,
                   M.EMPNO,
                   V_EMP_INFO.EMPLOYEE_NAME,
                   V_EMP_INFO.ACCOUNT_UNIT,
                   V_EMP_INFO.ACCOUNT_CODE,
                   EMP_PAYCD_INFO.SALARY_TYPE,
                   '' GL_ACCOUNT,
                   '' REMARK,
                   ROUND(DECODE(EMP_PAYCD_INFO.SALARY_TYPE,
                                'GAA01',
                                EMP_PAYCD_INFO.PAYCD_DEBIT - V_AMT_AI05,
                                EMP_PAYCD_INFO.PAYCD_DEBIT) *
                         M.SALE_AMT_RATIO,
                         2) DEBIT,
                   0 CREDIT,
                   'CNY' CURRENCY,
                   '' EXCHANGE_RATE,
                   '' RATE_DATE,
                   V_EMP_INFO.RETIRE_PAY_FLAG,
                   V_EMP_INFO.ATTRIBUTE1,
                   V_EMP_INFO.ATTRIBUTE2,
                   '' ATTRIBUTE3,
                   NVL(M.PROD_TP,'*') ATTRIBUTE4,
                   'LGECH' || V_PAY_AREA_CD || V_YYYYMM || V_CNT ATTRIBUTE5,
                   /*Start CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                   '' ATTRIBUTE6,
                   '' ATTRIBUTE7,
                   '' ATTRIBUTE8,
                   V_BILL_TO ATTRIBUTE9,
                   /*End CSR:C20120613_26063,ChangHaiTao,2012.06.14 */
                   '' ATTRIBUTE10,
                   SYSDATE TRANSFER_DATE,
                   'P' TRANSFER_FLAG,
                   SYSDATE SYS_DATE,
                   SYSDATE LAST_UPDATE_DATE,
                   V_PAY_AREA_NO
                  FROM   INC_PROMTR_INCTV_HIST_DTL M
                  WHERE  M.SUBSD_CD = 'LGECH'
                  --AND    M.VARB_INCTV_RATIO > 0
                    AND   M.ACCRUAL_YN = 'N'
                  --AND    M.RATIO_USE_YN = 'Y'  Commented by C20140113_68047 on 20140128
                  AND    (M.RATIO_USE_YN = 'Y' AND M.MODEL_RATIO_USE_YN='Y') --Added by C20140113_68047 on 20140128
                  AND    M.INCTV_MON = V_YYYYMM
                  AND    M.EMPNO = V_EMP_INFO.EMPLOYEE_NUMBER;
              EXCEPTION
                WHEN OTHERS THEN
                  ROLLBACK;
                  SYS_PROCESS_ERROR('LGE',
                                    'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                    'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                    'INSERT9',
                                    SQLCODE,
                                    SUBSTR(SQLERRM, 1, 2000),
                                    NULL);
              END;

              ------2.2.2.更新促销员产品别，SALARY_TYPE别金额，使产品别，SALARY_TYPE别金额相等
              BEGIN
                UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP   A
                SET    A.DEBIT =
                       (SELECT NVL(A.DEBIT, 0) +
                               (EMP_PAYCD_INFO.PAYCD_DEBIT -
                                NVL(SUM(B.DEBIT), 0))
                        FROM   XGINF_PAY_GHRS_HISTORY_IF_TEMP   B
                        WHERE  B.SUBSIDIARY = A.SUBSIDIARY
                        AND    B.BRANCH = A.BRANCH
                        AND    B.ATTRIBUTE1 = A.ATTRIBUTE1
                        AND    B.ATTRIBUTE2 = A.ATTRIBUTE2
                        AND    B.SALARY_TYPE = A.SALARY_TYPE
                        AND    B.YYYYMM = A.YYYYMM
                        AND    B.EMPLOYEE_NUMBER = A.EMPLOYEE_NUMBER)
                WHERE  A.SUBSIDIARY = 'LGECH'
                AND    A.BRANCH = V_EMP_INFO.BRANCH
                AND    A.ATTRIBUTE1 = V_EMP_INFO.ATTRIBUTE1
                AND    A.ATTRIBUTE2 = V_EMP_INFO.ATTRIBUTE2
                AND    A.SALARY_TYPE = EMP_PAYCD_INFO.SALARY_TYPE
                AND    A.YYYYMM =
                       DECODE(V_START_DATE, '01', P_YYYYMM, S_YYYYMM)
                AND    A.EMPLOYEE_NUMBER = EMP_PAYCD_INFO.EMPNO
                AND    ROWNUM = 1;
              EXCEPTION
                WHEN OTHERS THEN
                  ROLLBACK;
                  SYS_PROCESS_ERROR('LGE',
                                    'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                                    'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                                    'UPDATE9',
                                    SQLCODE,
                                    SUBSTR(SQLERRM, 1, 2000),
                                    NULL);
              END;
            END LOOP;
          END IF;
        END LOOP;

        ----------2.3.取出促销员DR和CR的金额
        SELECT NVL(SUM(A.DEBIT), 0), NVL(SUM(A.CREDIT), 0)
        INTO   V_AMT_DEBIT, V_AMT_CREDIT
        FROM   XGINF_PAY_GHRS_HISTORY_IF_TEMP   A
        WHERE  A.SUBSIDIARY = 'LGECH'
        AND    A.PAY_AREA_NO = V_PAY_AREA_NO
        AND    A.ATTRIBUTE1  IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
        AND    A.YYYYMM =   S_YYYYMM
        AND    A.EMPLOYEE_NUMBER = V_EMPNO;

        ----------2.4.判断促销员DR，CR和游标中的DR的金额是否相等，不等则回滚，并打印信息
        IF V_AMT_DEBIT <> V_AMT_CURSOR OR
           V_AMT_CURSOR <> V_AMT_CREDIT
        THEN
          DBMS_OUTPUT.PUT_LINE('EMPNO==>' || V_EMPNO || ' V_AMT_DEBIT==>' ||
                               V_AMT_DEBIT || ' V_AMT_CURSOR==>' ||
                               V_AMT_CURSOR || ' V_AMT_CREDIT==>' ||
                               V_AMT_CREDIT);

          ROLLBACK;
        END IF;
      END;
      -------------------------------------CSR:C20120329_78759 end------------------
    ELSE
      /* 一般人员的数据传递 */
      /*INSERT INTO MQ_SND_PAY_M
      (YYYYMM, COM_CD, WEEK_CNT, DEPT_CD, EMP_NO, SALARY_TYPE, EMP_TYPE, ALLOW_DEDUCT,
       DIV_CD, ACCRUAL_YN, CRT_DT, CHG_DT, USER_ID, CURR_SIGN, EXCH_RATE, WAGE_SAL_AMT,
       POST_FLAG, VOUCH_NO, PAY_METHOD, PAY_PERIOD, CUST_CD, PROD_CD, WAGE_SAL_AMT_FOR,
       INTERFACE_FLAG, INTERFACE_DATE, INST_UPDT_FLAG)
       SELECT \*+ INDEX(PAY PAY_PAY_HIST _N01) *\ s_yyyymm,DECODE( v_pay_area_cd, 'SBJ','LBTSC', 'LGECH' ) , '1' , NVL(ORG.ACC_ORG_CODE,'*'),PAY.EMPNO,MAP.ACCT_PAY_CD,\*PAY.JOB_TP*\ v_job_tp_gr,MAP.ALOWN_DEDUT_TP,
       v_pay_area_cd,v_provision_flag,SYSDATE,SYSDATE,v_user,'CNY',1,       SUM(pay.PAYMNT_AMT),
       'N',      NULL,     '2',        'M',        NULL,    NULL,    SUM(pay.PAYMNT_AMT),
       'N',             SYSDATE,       'I'
         FROM PAY_PAY_HIST       PAY,
              PAY_PAY_CD_MAP  MAP,
          HR_DEPARTMENT         ORG,
          \* INF_EMP         EMP, *\
          (
                SELECT SUBSD_CD, EMPNO, SUBSTR( MAX( ATT_NO||ORG_ID),LENGTH( MAX(ATT_NO) ) + 1 ) ORG_ID
              FROM ATT_MON_ATT
             WHERE ATT_MON  = v_yyyymm
               AND SUBSD_CD = 'LGECH'
               AND PAY_AREA_CD = v_pay_area_cd
               AND job_tp IN (SELECT job_tp FROM SYS_JOB_TP
                                      WHERE job_tp_gr = v_job_tp_gr)
               GROUP BY SUBSD_CD, EMPNO
              )             EMP
        WHERE PAY.SUBSD_CD    = 'LGECH'
          AND PAY.PAY_AREA_CD = v_pay_area_cd
        AND PAY.PAYMNT_MON  = v_yyyymm
        AND PAY.JOB_TP      IN (
                               SELECT job_tp
                                 FROM SYS_JOB_TP
                                  WHERE job_tp_gr = v_job_tp_gr
                        AND SUBSD_CD  = 'LGECH'
                      )
        AND PAY.PAY_CD      = MAP.HR_PAY_CD
        AND PAY.SUBSD_CD    = MAP.SUBSD_CD
        AND MAP.JOB_TP_GR   = DECODE( v_job_tp_gr,'9','T','*')
        AND PAY.SUBSD_CD    = EMP.SUBSD_CD
        AND PAY.EMPNO       = EMP.EMPNO
        AND EMP.SUBSD_CD    = ORG.CPNY_ID
        AND EMP.ORG_ID      = ORG.ORG_ID
        GROUP BY ORG.ACC_ORG_CODE,PAY.EMPNO,MAP.ACCT_PAY_CD,PAY.JOB_TP,MAP.ALOWN_DEDUT_TP
       ;  */
      BEGIN
        INSERT INTO XGINF_PAY_GHRS_HISTORY_IF_TEMP
          SELECT /*+NO_MERGE(EMP) */
           DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH') SUBSIDIARY,
           DECODE(V_START_DATE, '01',
                DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM),
       DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)

            )

            YYYYMM,
           DECODE(V_START_DATE,
                  '01',
                  TO_DATE(DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 0),'YYYYMM'),V_YYYYMM) || '15', 'YYYYMMDD'),
                  TO_DATE(DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), 0),'YYYYMM'),V_YYYYMM) || '25', 'YYYYMMDD')) PAYMENT_DATE,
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
           'LGECH' || V_PAY_AREA_CD || DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(V_YYYYMM,'YYYYMM'), -1),'YYYYMM'),V_YYYYMM) || V_CNT,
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
          FROM   PAY_PAY_HIST    PAY,
                 PAY_PAY_CD_MAP MAP,
                 HR_DEPARTMENT ORG,
                 HR_EMPLOYEE EMP1,
                 PA_MASTER C,

                 (SELECT G.SUBSD_CD,
                         G.PAYMNT_MON,
                         G.JOB_TP,
                         G.PAY_AREA_CD,
                         G.EMPNO,
                         SUM(DECODE(G.PAY_CD,
                                    'ZA01',
                                    G.PAYMNT_AMT,
                                    G.PAYMNT_AMT * -1)) AMT
                  FROM   PAY_PAY_HIST    G
                  WHERE  G.SUBSD_CD = 'LGECH'
                  AND    G.PAY_AREA_CD = V_PAY_AREA_CD
                  AND    G.PAY_AREA_NO = V_PAY_AREA_NO
		  AND    G.JOB_TP IN(SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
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
                            G.EMPNO) S
          WHERE  PAY.SUBSD_CD = 'LGECH'
          AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
          AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
          AND    PAY.PAYMNT_MON = V_YYYYMM
          AND    PAY.JOB_TP IN(SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH')
          AND    PAY.PAY_CD = MAP.HR_PAY_CD
          AND    PAY.SUBSD_CD = MAP.SUBSD_CD
          AND    PAY.PAYMNT_AMT<>'0'
          AND    PAY.SUBSD_CD = S.SUBSD_CD
          AND    PAY.EMPNO = S.EMPNO
          AND    PAY.PAY_AREA_CD = S.PAY_AREA_CD
          AND    PAY.PAYMNT_MON = S.PAYMNT_MON
          AND    PAY.JOB_TP = S.JOB_TP
          AND    PAY.PAY_CD NOT IN ('AA01')
          AND    MAP.JOB_TP_GR = DECODE('211809', '211818', '211809', '*')    --211809  ('T', '9', 'T', '*')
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
                    MAP.JOB_TP_GR,PAY.ITEM_NO
          /*GROUP BY ORG.ACCT_ORG_CD,PAY.EMPNO,MAP.ACCT_PAY_CD,PAY.JOB_TP,MAP.ALOWN_DEDUT_TP*/
          ;
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'INSERT10',
                             SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;
    END IF;

    /*begin modify 2011.5.27   删除第2297行增加的ZA01为0的数据*/
    BEGIN
      DELETE FROM PAY_PAY_HIST    O
      WHERE  O.SUBSD_CD = 'LGECH'
      AND    O.PAYMNT_MON = S_YYYYMM
      AND    O.PAY_AREA_CD = V_PAY_AREA_CD
      AND    O.PAY_AREA_NO = V_PAY_AREA_NO
      AND    O.PAY_CD = 'ZA01'
      AND    NVL(O.PAYMNT_AMT, 0) = 0
      AND    O.JOB_TP IN (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGE',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                          'PAY_PAY_HIST ',
                          'DELETE',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;


     BEGIN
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
                   AND

                     DD.PAY_AREA_NO = V_PAY_AREA_NO
                   AND DD.YYYYMM =  DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                   AND DD.ATTRIBUTE1 IN
                       (SELECT HJ.JOBTYPE_NO
                          FROM HR_JOB_TYPE_SETUP HJ
                         WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                           AND HJ.CPNY_ID = 'LGECH')

                 GROUP BY DD.EMPLOYEE_NUMBER, attribute1, attribute2, yyyymm) aaa
         WHERE debit <> credit) ddd
 where ddd.ce <> ddd.credit;


 BEGIN

     select
             count(*) into V_IF_COUNT
                  from XGINF_PAY_GHRS_HISTORY_IF_TEMP  DD
                 where 1 = 1
                   AND

                     DD.PAY_AREA_NO = V_PAY_AREA_NO
                   AND DD.YYYYMM = DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                   AND DD.ATTRIBUTE1 IN
                       (SELECT HJ.JOBTYPE_NO
                          FROM HR_JOB_TYPE_SETUP HJ
                         WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                           AND HJ.CPNY_ID = 'LGECH');
 EXCEPTION
            WHEN
      NO_DATA_FOUND THEN
      V_IF_COUNT :=0;
  END;


        BEGIN
        --删除不传财务的临时职
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF_TEMP F
         WHERE F.SUBSIDIARY = 'LGECH'
           AND F.PAY_AREA_NO =    V_PAY_AREA_NO
            AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
            AND F.ATTRIBUTE1   IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH'
             AND E.TRANSFER_FLAG='N'
             )
           AND F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                  FROM HR_JOB_TYPE_SETUP HJ
                 WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                   AND HJ.CPNY_ID = 'LGECH');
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
  /*   2.0系统一个工资代码对应许多工资项目，需要group by */

    IF  V_IF_NUM = 0  AND V_IF_COUNT >0 THEN

      BEGIN
        DELETE FROM XGINF_PAY_GHRS_HISTORY_IF F
         WHERE F.SUBSIDIARY = 'LGECH'
           AND F.BRANCH = V_PAY_AREA_CD
           AND F.PAY_AREA_NO = V_PAY_AREA_NO
           AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
           AND F.ATTRIBUTE1 IN
               (SELECT  get_description_code(HJ.JOBTYPE_NO)
                  FROM HR_JOB_TYPE_SETUP HJ
                 WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                   AND HJ.CPNY_ID = 'LGECH');
      EXCEPTION
        WHEN OTHERS THEN
          ROLLBACK;

           V_OUTPUT_STR := 'FALSE';  --财务传送失败
          SYS_PROCESS_ERROR('LGE',
                            'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                            'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                            'DELETE1',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
      END;


          --测试 先更新为 X

  /*  UPDATE  XGINF_PAY_GHRS_HISTORY_IF_TEMP  F SET TRANSFER_FLAG='X'
                   WHERE F.SUBSIDIARY = 'LGECH'
           AND F.BRANCH = V_PAY_AREA_CD
           AND F.PAY_AREA_NO = V_PAY_AREA_NO
           AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
           AND F.TRANSFER_FLAG <>'X'
           AND F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                  FROM HR_JOB_TYPE_SETUP HJ
                 WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                   AND HJ.CPNY_ID = 'LGECH');

        */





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
                AND F.SUBSIDIARY = 'LGECH'
                AND F.BRANCH = V_PAY_AREA_CD
                AND F.PAY_AREA_NO = V_PAY_AREA_NO
                AND F.YYYYMM = DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                AND F.ATTRIBUTE1 IN
                    (SELECT HJ.JOBTYPE_NO
                       FROM HR_JOB_TYPE_SETUP HJ
                      WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                        AND HJ.CPNY_ID = 'LGECH')
              /* 这里不插入临时职，临时职另外插入，按acc别产品别插入*/
             AND F.ATTRIBUTE1   NOT IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH')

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
                AND F.SUBSIDIARY = 'LGECH'
                AND F.BRANCH = V_PAY_AREA_CD
                AND F.PAY_AREA_NO = V_PAY_AREA_NO
                AND F.YYYYMM = DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                AND F.ATTRIBUTE1 IN
                    (SELECT HJ.JOBTYPE_NO
                       FROM HR_JOB_TYPE_SETUP HJ
                      WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                        AND HJ.CPNY_ID = 'LGECH')
              /* 这里不插入临时职，临时职另外插入，按acc别产品别插入*/
             AND F.ATTRIBUTE1    IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH' AND E.TRANSFER_FLAG<>'N')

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
                       PAY_AREA_NO;





    UPDATE XGINF_PAY_GHRS_HISTORY_IF F
   SET F.ATTRIBUTE2 =  get_description_code(F.ATTRIBUTE2)
 WHERE    F.SUBSIDIARY = 'LGECH'
        AND    F.BRANCH = V_PAY_AREA_CD
        AND    F.PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01',
         DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(P_YYYYMM,'YYYYMM'), -1),'YYYYMM'),P_YYYYMM),
         DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
        )
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');

               --人员类型和人员类型组由数字更新为code
UPDATE XGINF_PAY_GHRS_HISTORY_IF F
   SET F.ATTRIBUTE1 = get_description_code(F.ATTRIBUTE1)
 WHERE    F.SUBSIDIARY = 'LGECH'

        AND    F.PAY_AREA_NO = V_PAY_AREA_NO
        AND    F.YYYYMM = DECODE(V_START_DATE, '01',
       DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(P_YYYYMM,'YYYYMM'), -1),'YYYYMM'),P_YYYYMM),
         DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
        )
        AND    F.ATTRIBUTE1 IN
               (SELECT HJ.JOBTYPE_NO
                    FROM HR_JOB_TYPE_SETUP HJ
                   WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                     AND HJ.CPNY_ID = 'LGECH');
   IF V_PAY_AREA_CD = 'CDO' OR V_PAY_AREA_CD = 'GZO'  THEN

                  BEGIN

                   SELECT    COUNT(DISTINCT ATTRIBUTE5 ),MAX(ATTRIBUTE5) INTO  V_PAY_AREA_CD_SAME,V_TRANSFER_FLAG_SAME FROM      XGINF_PAY_GHRS_HISTORY_IF  F
                      WHERE F.YYYYMM =   DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                     AND F.SUBSIDIARY= 'LGECH'
                     AND F.BRANCH = V_PAY_AREA_CD
                     AND F.ATTRIBUTE1 IN
                                (SELECT get_description_code(HJ.JOBTYPE_NO)
                                   FROM HR_JOB_TYPE_SETUP HJ
                                  WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                    AND HJ.CPNY_ID = 'LGECH');

                EXCEPTION
                         WHEN NO_DATA_FOUND  THEN
                         V_PAY_AREA_CD_SAME :=1;
                         V_TRANSFER_FLAG_SAME :='FOUNDEXCEPTION';
                 END;


                  --当传CDO   GZO(CDO和GZO大区有同名)时候，必须一起传
                  IF  V_PAY_AREA_CD_SAME = 1 THEN

                           UPDATE  XGINF_PAY_GHRS_HISTORY_IF  F SET TRANSFER_FLAG='X'
                             WHERE F.SUBSIDIARY = 'LGECH'
                     AND F.BRANCH = V_PAY_AREA_CD
                     AND F.YYYYMM =      DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                     AND F.TRANSFER_FLAG <>'Y'
                     AND F.ATTRIBUTE1 IN
                         (SELECT get_description_code(HJ.JOBTYPE_NO)
                            FROM HR_JOB_TYPE_SETUP HJ
                           WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                             AND HJ.CPNY_ID = 'LGECH');
                  ELSIF  V_PAY_AREA_CD_SAME = 2 THEN

                           UPDATE  XGINF_PAY_GHRS_HISTORY_IF  F SET F.TRANSFER_FLAG='N',F.ATTRIBUTE5 = V_TRANSFER_FLAG_SAME
                             WHERE F.SUBSIDIARY = 'LGECH'
                     AND F.BRANCH = V_PAY_AREA_CD
                     AND F.YYYYMM =      DECODE(V_JOB_TP_GR,'211812',TO_CHAR(add_months(TO_DATE(S_YYYYMM,'YYYYMM'), -1),'YYYYMM'),S_YYYYMM)
                     AND F.TRANSFER_FLAG <>'Y'
                     AND F.ATTRIBUTE1 IN
                         (SELECT get_description_code(HJ.JOBTYPE_NO)
                            FROM HR_JOB_TYPE_SETUP HJ
                           WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                             AND HJ.CPNY_ID = 'LGECH');



                  END IF;


           END IF;

     V_OUTPUT_STR := 'TRUE';  --财务传送成功

           ELSE

           V_OUTPUT_STR := 'FALSE';  --财务传送失败



           END IF;





    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;

           V_OUTPUT_STR := 'FALSE';  --财务传送失败
          DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                           '-- PKG_MQ_INFO.MQ_SND_PAY_LGECH ERROR -- ' ||
                           SQLERRM);
        SYS_PROCESS_ERROR('LGE',
                          'MQ_SND_PAY_GHRS_LGECH',
                          'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                          'Transfer failed',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;







   -- UPDATE  XGINF_PAY_GHRS_HISTORY_IF_TEMP   SET TRANSFER_FLAG='X';
    /*end  modify 2011.5.27*/
    SYS_BATCH_JOB_MONITOR('LGECH',
                          'END',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                          'any time');

   --   INSERT INTO CHECK_PATRANSFER VALUES(S_YYYYMM,'LGECH',V_JOB_TP_GR,V_PAY_AREA_CD,'caiwu');

  EXCEPTION
    WHEN OTHERS THEN

           V_OUTPUT_STR := 'FALSE';  --财务传送失败
      DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                           '-- PKG_MQ_INFO.MQ_SND_PAY_LGECH ERROR -- ' ||
                           SQLERRM);
  END;
/

