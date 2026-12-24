CREATE OR REPLACE PROCEDURE "SP_CHRS_SND_GERP_BAK" (V_SUBSD_CD    IN VARCHAR2,
                                                        V_YYYYMM_A      IN VARCHAR2,
                                                        V_PAY_AREA_CD IN VARCHAR2,
                                                        V_PAY_AREA_NO IN VARCHAR2,
                                                        V_ACCRUAL_YN  IN VARCHAR2,
                                                        V_CNT         IN NUMBER,
                                                        V_JOB_TP      IN VARCHAR2) IS

  V_GROUP_ID   NUMBER;
  V_YYYYMM_SND VARCHAR2(10);
  V_YYYYMM_NEW DATE;
  V_CESHI      VARCHAR2(10);
  V_JOB_TP_NEW VARCHAR2(10);
  /******************************************************************************
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------

     2.0        2013-07-29    Wangqiang      促销员预提传送到接口表
	******************************************************************************/
  -------------------------------------CSR:C20120329_78759 begin------------------
  V_AMT_EXCEPT_AI05 NUMBER;
  V_SUM_CR_AMT      NUMBER;
  V_SUM_DR_AMT      NUMBER;
  --V_SUM_INCTV_RATIO NUMBER;
	V_SUM_SALES_RATIO NUMBER;
  V_EMP_NEW_SUM_AMT NUMBER;
  V_YYYYMM_B        DATE;

  V_YYYYMM_C        VARCHAR2(30);
  V_BILL_TO         VARCHAR2(40);
  CURSOR C_EMP_INFO IS
    SELECT /*+ordered*/
     DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH') LEGAL_ENTITY_NAME,
     SUBSTR(V_YYYYMM_A, 1, 4) || '-' ||
     SUBSTR(TO_CHAR(TO_DATE(TO_CHAR(TO_NUMBER(V_YYYYMM_A)+1), 'YYYYMM') - 26, 'YYYYMM'), 5, 2) PERIOD_NAME,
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
            'ERR') DEPT_TYPE,
     ORG.ACC_DIV_CODE ACCT_DIV_CD,
     ORG.ACC_ORG_CODE ACCT_ORG_CD,
     PAY.EMPNO EMPNO,
     SUM(PAY.PAYMNT_AMT) SUM_AMT,
     PAY.JOB_TP JOB_TP,
     MAP.JOB_TP_GR JOB_TP_GR,
     PAY.PAY_AREA_CD PAY_AREA_CD,
     nvl(GET_ACC_ORG_CODE_BRANCH(ORG.DEPTID),'*')  MKT_ORG_CD,

	   PAY.PAY_AREA_NO,
      DECODE(emp.PROD_TP, 'WMWF', 'WM', emp.PROD_TP)  PROD_TP
    FROM   HR_EMPLOYEE EMP,
    PAY_PAY_HIST_PROMOR   PAY,
           PAY_PAY_CD_MAP MAP,
            HR_DEPARTMENT ORG
    WHERE  PAY.SUBSD_CD = EMP.CPNY_ID
    AND    PAY.SUBSD_CD = MAP.SUBSD_CD
    AND    EMP.CPNY_ID = ORG.CPNY_ID
    AND PAY.SUBSD_CD = V_SUBSD_CD
		AND    ORG.CPNY_ID = V_SUBSD_CD
    AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
    AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
    AND    PAY.PAYMNT_MON = V_YYYYMM_A
    AND    PAY.JOB_TP IN
(select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN ('211814')  and up.cpny_id=V_SUBSD_CD) --一般家电促销员'4'
    AND    PAY.PAY_CD = MAP.HR_PAY_CD
    AND    MAP.JOB_TP_GR = '211809'   -- 临时职 --'T'
    AND    MAP.ALOWN_DEDUT_TP = 'A'
    AND    MAP.ACCURAL_FLAG = 'Y'
   -- AND    PAY.EMPNO='YCH487588'
    AND    PAY.EMPNO = EMP.EMPID
    AND    EMP.DEPTNO = ORG.DEPTID
  --  AND    EMP.EMPID = 'YCH401385'
    GROUP  BY ORG.Acc_Org_Exp_Type,
              PAY.JOB_TP,
              MAP.JOB_TP_GR,
              PAY.PAY_AREA_CD,
              PAY.PAY_AREA_NO,
              emp.PROD_TP,
              ORG.ACC_DIV_CODE,
              org.ACC_ORG_CODE,
             nvl(GET_ACC_ORG_CODE_BRANCH(ORG.DEPTID),'*'),

              PAY.EMPNO;
  -------------------------------------CSR:C20120329_78759 end------------------
BEGIN

  V_YYYYMM_B :=   TO_DATE(TO_CHAR(TO_NUMBER(V_YYYYMM_A)+1),'YYYYMM');
  V_YYYYMM_C := TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM');

  SELECT TO_CHAR(TO_DATE(TO_CHAR(TO_NUMBER(V_YYYYMM_A)+1), 'yyyymm') - 26, 'yyyymm')
  INTO   V_YYYYMM_SND
  FROM   DUAL;

  SELECT TO_DATE(TO_CHAR(TO_NUMBER(V_YYYYMM_A)+1) || '02', 'yyyymmdd') INTO V_YYYYMM_NEW FROM DUAL;

  IF V_JOB_TP = '211814'   --一般家电促销员'4'
  THEN
    V_JOB_TP_NEW := '211804';   --一般家电促销员 'T4'
  ELSIF V_JOB_TP = '211818'   --event '9'
  THEN
    V_JOB_TP_NEW := '211798';  --evenT  'R8'
  ELSE
    V_JOB_TP_NEW := V_JOB_TP;
  END IF;

  IF V_JOB_TP_NEW =  '211804'   --一般家电促销员 'T4'
  THEN

      BEGIN
          DELETE FROM XXACF_CHRS_SALARY_S_IF A
          WHERE  A.LEGAL_ENTITY_NAME = V_SUBSD_CD
          AND    A.PERIOD_NAME = V_YYYYMM_C
          AND  A.ATTRIBUTE3= V_PAY_AREA_CD
          AND A.USER_JE_CATEGORY_NAME='SALARY_TOTAL_SUBSIDIARY'
          AND  A.PAY_AREA_NO = V_PAY_AREA_NO
          AND  A.ATTRIBUTE1 IN (select  get_description_code(up.jobtype_no) from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN ('211814')  and up.cpny_id=V_SUBSD_CD) ;

         -- AND    ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW);

    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
        SYS_PROCESS_ERROR(V_SUBSD_CD,
                          'SP_CHRS_SND_ACC_PAY_TO_GERP',
                          'XXACF_CHRS_SALARY_S_IF',
                          'DELETE',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
        /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    END;



    -------------------------------------CSR:C20120329_78759 begin------------------
    ----------------------------------------------正常预提逻辑，插入CR------------------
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
         LAST_UPDATE_LOGIN,PAY_AREA_NO)
        SELECT
         DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'),
         SUBSTR(V_YYYYMM_SND, 1, 4) || '-' || SUBSTR(V_YYYYMM_SND, 5, 2),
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
                'ERR') DEPT_TYPE,
         ORG.ACC_DIV_CODE,
         '',
         ORG.ACC_ORG_CODE,
         '',
         '',
         PAY.EMPNO,
         SUM(PAY.PAYMNT_AMT),
         '',
         '',
         'X', --MODIFY BY GUWQ 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
         SYSDATE,
         '',
         '',
         '',
         '',
         get_description_code(PAY.JOB_TP),
         get_description_code(MAP.JOB_TP_GR),
         PAY.PAY_AREA_CD,
          DECODE(emp.PROD_TP, 'WMWF', 'WM', emp.PROD_TP),
         'CR',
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
         '-1', --T4促销员的增加产品  PG.PROD_TP  ADD GUWQ 2010.8.10
         PAY.PAY_AREA_NO
        FROM   PAY_PAY_HIST_PROMOR   PAY,
               PAY_PAY_CD_MAP MAP,
               HR_DEPARTMENT ORG,
               HR_EMPLOYEE EMP
        WHERE  PAY.SUBSD_CD = V_SUBSD_CD

        AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
        AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
        AND    PAY.PAYMNT_MON = V_YYYYMM_A
        AND    PAY.JOB_TP IN
(select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN ('211814')  and up.cpny_id=V_SUBSD_CD) --一般家电促销员'4'
        AND    PAY.PAY_CD = MAP.HR_PAY_CD
        AND    PAY.SUBSD_CD = MAP.SUBSD_CD
        AND    MAP.JOB_TP_GR = '211809'  --临时职 'T'
        AND    MAP.ALOWN_DEDUT_TP = 'A'
        AND    MAP.ACCURAL_FLAG = 'Y'
        AND    PAY.SUBSD_CD = EMP.CPNY_ID
        AND    PAY.EMPNO = EMP.EMPID
        AND    EMP.CPNY_ID = ORG.CPNY_ID
        AND    EMP.DEPTNO = ORG.DEPTID

        GROUP  BY ORG.Acc_Org_Exp_Type,
                  PAY.JOB_TP,
                  MAP.JOB_TP_GR,
                  PAY.PAY_AREA_CD,
                  PAY.PAY_AREA_NO,
                  emp.PROD_TP,
                  ORG.ACC_DIV_CODE,
                  ORG.ACC_ORG_CODE,
                  PAY.EMPNO;

    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
        SYS_PROCESS_ERROR(V_SUBSD_CD,
                          'SP_CHRS_SND_ACC_PAY_TO_GERP',
                          'XXACF_CHRS_SALARY_S_IF',
                          'INSERT1',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
        /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    END;

    ----------------------------------------------新预提逻辑，插入DR------------------
    BEGIN
      FOR V_EMP_INFO IN C_EMP_INFO
      LOOP
        V_AMT_EXCEPT_AI05 := 0;
        V_EMP_NEW_SUM_AMT := 0;

        SELECT MAX(BILL_TO)
        INTO   V_BILL_TO
        FROM   AS_SHOP_DTL
        WHERE  SUBSD_CD = V_SUBSD_CD
        AND    EMPNO = V_EMP_INFO.EMPNO
        AND    YYYYMM = V_YYYYMM_A;
        IF V_BILL_TO IS NULL
        THEN
          SELECT MAX(BILL_TO)
          INTO   V_BILL_TO
          FROM   AS_SHOP_DTL
          WHERE  SUBSD_CD = V_SUBSD_CD
          AND    EMPNO = V_EMP_INFO.EMPNO
          AND    YYYYMM = (SELECT MAX(YYYYMM)
                           FROM   AS_SHOP_DTL
                           WHERE  SUBSD_CD = V_SUBSD_CD
                           AND    EMPNO = V_EMP_INFO.EMPNO);
        END IF;
        /*END IF;*/

        --------取出该促销员产品别实贩卖总比例
        SELECT NVL(SUM(F.SALE_AMT_RATIO), 0)
        INTO   V_SUM_SALES_RATIO
        FROM   INC_PROMTR_INCTV_HIST_DTL F
        WHERE  F.SUBSD_CD = V_SUBSD_CD
        AND    F.ACCRUAL_YN = 'Y'
        AND    F.EMPNO = V_EMP_INFO.EMPNO
        AND    F.INCTV_MON = V_YYYYMM_A;
        --------促销员产品别实贩卖比例小于或等于0的人员的 预提 以支社别实贩卖比重的逻辑进行传送
				/*CSR Start:C20140429_32945  , ChenXiaoYan ,20140430 */
				IF V_SUM_SALES_RATIO <= 0 AND V_EMP_INFO.MKT_ORG_CD != '*'        THEN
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
               LAST_UPDATE_LOGIN,PAY_AREA_NO)
              SELECT DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'),
                     V_EMP_INFO.PERIOD_NAME,
                     'CNY',
                     'SALARY_TOTAL_SUBSIDIARY',
                     V_EMP_INFO.DEPT_TYPE,
                     V_EMP_INFO.ACCT_DIV_CD,
                     '',
                     V_EMP_INFO.ACCT_ORG_CD,
                     '',
                     '',
                     V_EMP_INFO.EMPNO,
                     SUM(PAY.PAYMNT_AMT*SAL.SALS_AMT_RATIO) ,
                     '',
                     '',
                     'X', --MODIFY BY GUWQ 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
                     SYSDATE,
                     '',
                     '',
                     '',
                     '',
                     get_description_code(V_EMP_INFO.JOB_TP),
                     get_description_code(V_EMP_INFO.JOB_TP_GR),
                     V_EMP_INFO.PAY_AREA_CD,
                     SAL.PROD_TP,
                     'DR-NORMAL',
                     V_BILL_TO,
                     '',
                     '',
                     '',
                     '',
                     '',
                     '',
                     '',
                     V_EMP_INFO.ACCT_DIV_CD,
                     V_EMP_INFO.ACCT_ORG_CD,
                     '-1',
                     SYSDATE,
                     '-1',
                     SYSDATE,
                     '-1',PAY.PAY_AREA_NO
              FROM   PAY_PAY_HIST_PROMOR   PAY,
               PAY_PAY_CD_MAP MAP,
               INC_PROMTR_SALS_FRUT_RATIO SAL
              WHERE  PAY.SUBSD_CD = V_SUBSD_CD
              AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
              AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
              AND    PAY.EMPNO = V_EMP_INFO.EMPNO
              AND    PAY.PAYMNT_MON = V_YYYYMM_A

              AND    PAY.JOB_TP IN

(select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN ('211814')  and up.cpny_id=V_SUBSD_CD) --一般家电促销员'4'
              AND    PAY.PAY_CD = MAP.HR_PAY_CD
              AND    PAY.SUBSD_CD = MAP.SUBSD_CD
              AND    PAY.SUBSD_CD = SAL.SUBSD_CD
							AND    SAL.BRANCH = V_EMP_INFO.MKT_ORG_CD
							AND    SAL.SALS_MON = V_YYYYMM_A
              AND    SAL.ACCRUAL_YN = 'Y'
							AND    MAP.JOB_TP_GR = '211809'  --临时职'T'
              AND    MAP.ALOWN_DEDUT_TP = 'A'
              AND    MAP.ACCURAL_FLAG = 'Y'
              GROUP  BY PAY.JOB_TP,
                        MAP.JOB_TP_GR,
                        PAY.PAY_AREA_CD,
                        PAY.PAY_AREA_NO,
                        PAY.EMPNO,
												SAL.PROD_TP;

					 EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'INSERT2',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
          END;

				  ------将由于实贩卖比例造成的差数金额更新该人员其中一个产品别金额中
          BEGIN
            UPDATE XXACF_CHRS_SALARY_S_IF XXC
            SET    XXC.SALARY_AMOUNT =
                   (SELECT NVL(XXC.SALARY_AMOUNT, 0) +
                           (V_EMP_INFO.SUM_AMT - NVL(SUM(N.SALARY_AMOUNT), 0))
                    FROM   XXACF_CHRS_SALARY_S_IF N
                    WHERE  XXC.LEGAL_ENTITY_NAME = N.LEGAL_ENTITY_NAME
                    AND    XXC.DEPARTMENT_CODE = N.DEPARTMENT_CODE
                    AND    XXC.ATTRIBUTE1 = N.ATTRIBUTE1
                    AND    XXC.ATTRIBUTE2 = N.ATTRIBUTE2
                    AND    XXC.ATTRIBUTE3 = N.ATTRIBUTE3
                    AND    XXC.ATTRIBUTE5 = N.ATTRIBUTE5
                    AND    XXC.EMPLOYEE_NO = N.EMPLOYEE_NO
                    AND    XXC.PAY_AREA_NO = N.PAY_AREA_NO
                    AND    XXC.PERIOD_NAME = N.PERIOD_NAME)
            WHERE  XXC.LEGAL_ENTITY_NAME = V_SUBSD_CD
            AND    XXC.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
            AND    XXC.DEPARTMENT_CODE = V_EMP_INFO.ACCT_ORG_CD
            AND    XXC.ATTRIBUTE3 = V_PAY_AREA_CD
            AND    XXC.PAY_AREA_NO = V_PAY_AREA_NO
            AND    XXC.ATTRIBUTE5 = 'DR-NORMAL'
            AND    XXC.EMPLOYEE_NO = V_EMP_INFO.EMPNO
            AND    XXC.PERIOD_NAME = V_EMP_INFO.PERIOD_NAME
            AND    ROWNUM = 1;

          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'UPDATE1',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
          END;
				/*CSR End:C20140429_32945  , ChenXiaoYan ,20140430 */
				-----促销员产品别实贩卖比例小于或等于0的,并且没有支社信息的人员的传送按主责产品传送
        ELSIF V_SUM_SALES_RATIO <= 0 AND V_EMP_INFO.MKT_ORG_CD = '*'        THEN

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
             LAST_UPDATE_LOGIN,PAY_AREA_NO)
            SELECT DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'),
                   V_EMP_INFO.PERIOD_NAME,
                   'CNY',
                   'SALARY_TOTAL_SUBSIDIARY',
                   V_EMP_INFO.DEPT_TYPE,
                   V_EMP_INFO.ACCT_DIV_CD,
                   '',
                   V_EMP_INFO.ACCT_ORG_CD,
                   '',
                   '',
                   V_EMP_INFO.EMPNO,
                   SUM(PAY.PAYMNT_AMT),
                   '',
                   '',
                   'X', --MODIFY BY GUWQ 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
                   SYSDATE,
                   '',
                   '',
                   '',
                   '',
                   get_description_code(V_EMP_INFO.JOB_TP),
                   get_description_code(V_EMP_INFO.JOB_TP_GR),
                   V_EMP_INFO.PAY_AREA_CD,
                   V_EMP_INFO.PROD_TP,
                   'DR-OTHER',
                   V_BILL_TO,
                   '',
                   '',
                   '',
                   '',
                   '',
                   '',
                   '',
                   V_EMP_INFO.ACCT_DIV_CD,
                   V_EMP_INFO.ACCT_ORG_CD,
                   '-1',
                   SYSDATE,
                   '-1',
                   SYSDATE,
                   '-1',
                   PAY.PAY_AREA_NO
              FROM PAY_PAY_HIST_PROMOR   PAY, PAY_PAY_CD_MAP MAP
             WHERE PAY.SUBSD_CD = V_SUBSD_CD
               AND PAY.PAY_AREA_CD = V_PAY_AREA_CD
             AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
               AND PAY.EMPNO = V_EMP_INFO.EMPNO
               AND PAY.PAYMNT_MON = V_YYYYMM_A
               AND PAY.JOB_TP IN
                   (select up.jobtype_no
                      from HR_JOB_TYPE_SETUP up
                     where up.jobtype_group_no IN ('211814')
                       and up.cpny_id = V_SUBSD_CD) --一般家电促销员'4'
               AND PAY.PAY_CD = MAP.HR_PAY_CD
               AND PAY.SUBSD_CD = MAP.SUBSD_CD
               AND MAP.JOB_TP_GR = '211809' --临时职 'T'
               AND MAP.ALOWN_DEDUT_TP = 'A'
               AND MAP.ACCURAL_FLAG = 'Y'
             GROUP BY PAY.JOB_TP, MAP.JOB_TP_GR, PAY.PAY_AREA_CD,PAY.PAY_AREA_NO,PAY.EMPNO;

          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'INSERT3',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
              /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
          END;
          --------促销员产品别实贩卖总比例大于0 并且 提成表和工资表中都有 的人员预提以新的逻辑进行传送
        ELSIF V_SUM_SALES_RATIO > 0
        THEN
          BEGIN
            ------1.先插入提成部分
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
               LAST_UPDATE_LOGIN,PAY_AREA_NO)
              SELECT DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'),
                     V_EMP_INFO.PERIOD_NAME,
                     'CNY',
                     'SALARY_TOTAL_SUBSIDIARY',
                     V_EMP_INFO.DEPT_TYPE,
                     V_EMP_INFO.ACCT_DIV_CD,
                     '',
                     V_EMP_INFO.ACCT_ORG_CD,
                     '',
                     '',
                     V_EMP_INFO.EMPNO,
                     --M.VARB_INCTV_AMT,    --Commented by C20140113_68047 on 20140128
                     SUM(M.VARB_INCTV_AMT), --Added by C20140113_68047 on 20140128
                     '',
                     '',
                     'X', --MODIFY BY GUWQ 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
                     SYSDATE,
                     '',
                     '',
                     '',
                     '',
                     get_description_code(V_EMP_INFO.JOB_TP),
                     get_description_code(V_EMP_INFO.JOB_TP_GR),
                     V_EMP_INFO.PAY_AREA_CD,
                     M.PROD_TP,
                     'DR-SALES',
                     V_BILL_TO,
                     '',
                     '',
                     '',
                     '',
                     '',
                     '',
                     '',
                     V_EMP_INFO.ACCT_DIV_CD,
                     V_EMP_INFO.ACCT_ORG_CD,
                     '-1',
                     SYSDATE,
                     '-1',
                     SYSDATE,
                     '-1',
                     V_EMP_INFO.PAY_AREA_NO
              FROM   INC_PROMTR_INCTV_HIST_DTL M
              WHERE  M.SUBSD_CD = V_SUBSD_CD
              AND    M.EMPNO = V_EMP_INFO.EMPNO
              AND    M.ACCRUAL_YN = 'Y'
              AND    M.INCTV_MON = V_YYYYMM_A
              GROUP BY M.SUBSD_CD, M.EMPNO, M.INCTV_MON, M.PROD_TP --Added by C20140113_68047 on 20140128
              ;
            ------2.获取预提金额除提成(AI05)外的总金额
            SELECT K.AMT_TOTAL -  NVL(L.AMT_AI05,0)
            INTO   V_AMT_EXCEPT_AI05
            FROM   (SELECT SUM(NVL(PAY.PAYMNT_AMT, 0)) AMT_TOTAL
                    FROM   PAY_PAY_HIST_PROMOR   PAY, PAY_PAY_CD_MAP MAP
                    WHERE  PAY.PAY_CD = MAP.HR_PAY_CD
                    AND    PAY.SUBSD_CD = MAP.SUBSD_CD
                    AND    MAP.JOB_TP_GR = '211809'  --临时职
                    AND    MAP.ALOWN_DEDUT_TP = 'A'
                    AND    MAP.ACCURAL_FLAG = 'Y'
                    AND    PAY.SUBSD_CD = V_SUBSD_CD
                    AND    PAY.PAYMNT_MON = V_YYYYMM_A
                    AND    PAY.EMPNO = V_EMP_INFO.EMPNO) K,
                   (SELECT SUM(NVL(PAY.VARB_INCTV_AMT, 0)) AMT_AI05
                    FROM   INC_PROMTR_INCTV_HIST_DTL  PAY
                    WHERE  PAY.SUBSD_CD = V_SUBSD_CD
                    --AND    PAY.GR_CD = 'PC005'
                    AND PAY.ACCRUAL_YN = 'Y'   --固定提成,销售提成/奖金
                     AND    PAY.INCTV_MON = V_YYYYMM_A
                    AND    PAY.EMPNO = V_EMP_INFO.EMPNO) L;

          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'INSERT4',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
              /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
          END;
          ------3.再将 预提金额除提成(AI05)外的总金额 按照产品别实贩卖比例插入提成中间表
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
               LAST_UPDATE_LOGIN,PAY_AREA_NO)
              SELECT DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'),
                     V_EMP_INFO.PERIOD_NAME,
                     'CNY',
                     'SALARY_TOTAL_SUBSIDIARY',
                     V_EMP_INFO.DEPT_TYPE,
                     V_EMP_INFO.ACCT_DIV_CD,
                     '',
                     V_EMP_INFO.ACCT_ORG_CD,
                     '',
                     '',
                     V_EMP_INFO.EMPNO,
                     ROUND(V_AMT_EXCEPT_AI05 * M.SALE_AMT_RATIO, 2) RATIO_AMT,
                     '',
                     '',
                     'X', --MODIFY BY GUWQ 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
                     SYSDATE,
                     '',
                     '',
                     '',
                     '',
                     get_description_code(V_EMP_INFO.JOB_TP),
                     get_description_code(V_EMP_INFO.JOB_TP_GR),
                     V_EMP_INFO.PAY_AREA_CD,
                     M.PROD_TP,
                     'DR-SALAY',
                     V_BILL_TO,
                     '',
                     '',
                     '',
                     '',
                     '',
                     M.SALE_AMT_RATIO,
                     V_AMT_EXCEPT_AI05,
                     V_EMP_INFO.ACCT_DIV_CD,
                     V_EMP_INFO.ACCT_ORG_CD,
                     '-1',
                     SYSDATE,
                     '-1',
                     SYSDATE,
                     '-1',
                     V_EMP_INFO.PAY_AREA_NO
              FROM   INC_PROMTR_INCTV_HIST_DTL M
              WHERE  M.SUBSD_CD = V_SUBSD_CD
              AND    M.SALE_AMT_RATIO > 0
              AND    M.RATIO_USE_YN = 'Y'
             AND    M.ACCRUAL_YN = 'Y'   --20141120
              AND    M.Model_Ratio_Use_Yn = 'Y'   --Added by C20140113_68047 on 20140128 Y值限定了只检索一行，不会重复，不用group by
              AND    M.INCTV_MON = V_YYYYMM_A
              AND    M.EMPNO = V_EMP_INFO.EMPNO;

          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'INSERT5',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
              /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
          END;
          ------4.将由于实贩卖比例造成的差数金额更新该人员其中一个产品别金额中
          BEGIN
            UPDATE XXACF_CHRS_SALARY_S_IF XXC
            SET    XXC.SALARY_AMOUNT =
                   (SELECT NVL(XXC.SALARY_AMOUNT, 0) +
                           (V_AMT_EXCEPT_AI05 - NVL(SUM(N.SALARY_AMOUNT), 0))
                    FROM   XXACF_CHRS_SALARY_S_IF N
                    WHERE  XXC.LEGAL_ENTITY_NAME = N.LEGAL_ENTITY_NAME
                    AND    XXC.DEPARTMENT_CODE = N.DEPARTMENT_CODE
                    AND    XXC.ATTRIBUTE1 = N.ATTRIBUTE1
                    AND    XXC.ATTRIBUTE2 = N.ATTRIBUTE2
                    AND    XXC.ATTRIBUTE3 = N.ATTRIBUTE3
                    AND    XXC.ATTRIBUTE5 = N.ATTRIBUTE5
                    AND    XXC.EMPLOYEE_NO = N.EMPLOYEE_NO
                    AND    XXC.PERIOD_NAME = N.PERIOD_NAME)
            WHERE  XXC.LEGAL_ENTITY_NAME = V_SUBSD_CD
            AND    XXC.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
            AND    XXC.DEPARTMENT_CODE = V_EMP_INFO.ACCT_ORG_CD
            AND    XXC.ATTRIBUTE3 = V_PAY_AREA_CD
            AND    XXC.ATTRIBUTE5 = 'DR-SALAY'
            AND    XXC.EMPLOYEE_NO = V_EMP_INFO.EMPNO
            AND    XXC.PERIOD_NAME = V_EMP_INFO.PERIOD_NAME
            AND    ROWNUM = 1;

          EXCEPTION
            WHEN OTHERS THEN
              ROLLBACK;
              /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
              SYS_PROCESS_ERROR(V_SUBSD_CD,
                                'SP_CHRS_SND_ACC_PAY_TO_GERP',
                                'XXACF_CHRS_SALARY_S_IF',
                                'UPDATE2',
                                SQLCODE,
                                SUBSTR(SQLERRM, 1, 2000),
                                NULL);
              /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
          END;
          COMMIT;
        END IF;

				------5.获取新逻辑下的计算的该人员的所有预提金额
          SELECT NVL(SUM(M.SALARY_AMOUNT), 0)
          INTO   V_EMP_NEW_SUM_AMT
          FROM   XXACF_CHRS_SALARY_S_IF M
          WHERE  M.LEGAL_ENTITY_NAME = V_SUBSD_CD
          --因為hearpr問題 注釋下行  update  2015-02-03
        --  AND    M.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
          AND    M.DEPARTMENT_CODE = V_EMP_INFO.ACCT_ORG_CD
          AND    M.ATTRIBUTE3 = V_PAY_AREA_CD
          AND    M.EMPLOYEE_NO = V_EMP_INFO.EMPNO
          AND    M.ATTRIBUTE5 LIKE 'DR%'
          AND    M.PERIOD_NAME = V_EMP_INFO.PERIOD_NAME;
          ------6.比较 新逻辑下计算的该人员的所有预提金额 和 原逻辑下该人员的预提金额，
          --------如果不相等则回滚，并且推出循环
         IF  V_EMP_INFO.SUM_AMT <> V_EMP_NEW_SUM_AMT THEN

             V_CESHI := '1';

           DBMS_OUTPUT.PUT_LINE('EMPNO==>' || V_EMP_INFO.EMPNO ||
            ' PAY_AREA_NO==>' ||
                                 V_EMP_INFO.PAY_AREA_NO ||
                                 ' V_SUM_NORMAL_AMT==>' ||
                                 V_EMP_INFO.SUM_AMT ||
                                 ' V_EMP_NEW_SUM_AMT==>' ||
                                 V_EMP_NEW_SUM_AMT);
         END IF;

          IF V_EMP_INFO.SUM_AMT <> V_EMP_NEW_SUM_AMT
          THEN
            DBMS_OUTPUT.PUT_LINE('EMPNO==>' || V_EMP_INFO.EMPNO ||
                                 ' V_SUM_NORMAL_AMT==>' ||
                                 V_EMP_INFO.SUM_AMT ||
                                 ' V_EMP_NEW_SUM_AMT==>' ||
                                 V_EMP_NEW_SUM_AMT);
            ROLLBACK;
            EXIT;
          END IF;

      END LOOP;
      --------获取CR下的所有预提金额
      SELECT NVL(SUM(M.SALARY_AMOUNT), 0)
      INTO   V_SUM_CR_AMT
      FROM   XXACF_CHRS_SALARY_S_IF M
      WHERE  M.LEGAL_ENTITY_NAME = V_SUBSD_CD
      AND    M.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)         --人员类型
      AND    M.ATTRIBUTE3 = V_PAY_AREA_CD          --大区
      AND    M.PAY_AREA_NO = V_PAY_AREA_NO
      AND    M.ATTRIBUTE5 = 'CR'
      AND    M.PERIOD_NAME =
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM');
      --------获取DR下的所有预提金额
      SELECT NVL(SUM(M.SALARY_AMOUNT), 0)
      INTO   V_SUM_DR_AMT
      FROM   XXACF_CHRS_SALARY_S_IF M
      WHERE  M.LEGAL_ENTITY_NAME = V_SUBSD_CD
      AND    M.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
      AND    M.ATTRIBUTE3 = V_PAY_AREA_CD
      AND    M.PAY_AREA_NO  = V_PAY_AREA_NO
      AND    M.ATTRIBUTE5 LIKE 'DR%'
      AND    M.PERIOD_NAME =
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM');
      --------比较 CR下的所有预提金额 和 DR下的所有预提金额，如果不相等则回滚
      DBMS_OUTPUT.PUT_LINE('V_SUM_CR_AMT==>' || V_SUM_CR_AMT ||
                           ' V_SUM_DR_AMT==>' || V_SUM_DR_AMT);
      IF V_SUM_CR_AMT <> V_SUM_DR_AMT
      THEN
        ROLLBACK;
      END IF;
    END;
    -------------------------------------CSR:C20120329_78759 end------------------

  END IF;

  IF V_JOB_TP_NEW = '211798'  --evenT'R8'
  THEN

    DELETE XXACF_CHRS_SALARY_S_IF A
    WHERE  A.LEGAL_ENTITY_NAME = V_SUBSD_CD
    AND    A.PERIOD_NAME = TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM')
     AND A.USER_JE_CATEGORY_NAME='SALARY_TOTAL_SUBSIDIARY'
    AND    A.ATTRIBUTE3 IN
           (SELECT V_PAY_AREA_CD
             FROM   DUAL
             UNION
             SELECT CD
             FROM   SY_CODE_MAPPING
             WHERE  GR_CD = 'SP0001'
             AND    EN_CD_NM = V_PAY_AREA_CD)
    AND    ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW);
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
         LAST_UPDATE_LOGIN,PAY_AREA_NO)
        SELECT
         DECODE(V_PAY_AREA_CD, 'CCO', 'LGERD', 'LGECH'), --modify guwq  2010.09.03  根据GERP的要求,SBJ不再单独生成LBTSC法人，放在LGECH法人下    DECODE(v_pay_area_cd, 'SBJ','LBTSC','CCO','LGERD', 'LGECH' )
         SUBSTR(V_YYYYMM_SND, 1, 4) || '-' || SUBSTR(V_YYYYMM_SND, 5, 2),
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
         'X', --modify by guwq 2010.8.13 LGECH法人的预提数据需要一起发送，X为中间状态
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
         '-1',
         PAY.PAY_AREA_NO
        FROM   PAY_PAY_HIST_PROMOR     PAY,
               PAY_PAY_CD_MAP MAP,
               HR_DEPARTMENT        ORG,
               /* INF_EMP         EMP, */
               HR_EMPLOYEE EMP
        WHERE  PAY.SUBSD_CD = 'LGECH'
        AND    PAY.PAY_AREA_CD = V_PAY_AREA_CD
        AND    PAY.PAY_AREA_NO = V_PAY_AREA_NO
        AND    PAY.PAYMNT_MON = V_YYYYMM_A
        AND    PAY.JOB_TP IN (select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no = '211818' --event
                              AND    CPNY_ID = 'LGECH')
        AND    PAY.PAY_CD = MAP.HR_PAY_CD
        AND    PAY.SUBSD_CD = MAP.SUBSD_CD
        AND    MAP.JOB_TP_GR = DECODE('211818', '211818', '211809', '*')   --9>event     -t>临时职
        AND    MAP.ALOWN_DEDUT_TP = 'A'
        AND    MAP.ACCURAL_FLAG = 'Y'
        AND    PAY.SUBSD_CD = EMP.CPNY_ID
        AND    PAY.EMPNO = EMP.EMPID
        AND    EMP.CPNY_ID = ORG.CPNY_ID
        AND    EMP.DEPTNO = ORG.DEPTID
        GROUP  BY ORG.Acc_Org_Exp_Type,
                  PAY.JOB_TP,
                  MAP.JOB_TP_GR,
                  PAY.PAY_AREA_CD,
                  PAY.PAY_AREA_NO,
                  ORG.ACC_DIV_CODE,
                  ORG.ACC_ORG_CODE,
                  PAY.EMPNO;

    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
        SYS_PROCESS_ERROR(V_SUBSD_CD,
                          'SP_CHRS_SND_ACC_PAY_TO_GERP',
                          'XXACF_CHRS_SALARY_S_IF',
                          'INSERT6',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
        /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    END;
  END IF;
/*
  IF V_JOB_TP_NEW = 'P' OR
     V_JOB_TP_NEW = 'L' OR
     V_JOB_TP_NEW = 'R'*/


  IF V_JOB_TP_NEW = '210840' OR   --现场职
     V_JOB_TP_NEW = '210315' OR   --劳务工
     V_JOB_TP_NEW = '211808'       --正规职


  THEN

    DELETE XXACF_CHRS_SALARY_S_IF A
    WHERE  A.LEGAL_ENTITY_NAME = V_SUBSD_CD
    AND    A.PERIOD_NAME =V_YYYYMM_A
     AND A.USER_JE_CATEGORY_NAME='SALARY_TOTAL_SUBSIDIARY'
    /*START:20130206,ZhengNan,C20130205_67391*/
    /*AND    A.ACCOUNTING_UNIT_CODE IN
           (SELECT DECODE(SUBSTR(V_PAY_AREA_CD, 1, 3),
                           'MCL',
                           SUBSTR(V_PAY_AREA_CD, 4, 2) || 'O',
                           V_PAY_AREA_CD)
             FROM   DUAL
             UNION
             SELECT CD
             FROM   SYS_COM_CD
             WHERE  GR_CD = 'SP0001'
             AND    EN_CD_NM = DECODE(SUBSTR(V_PAY_AREA_CD, 1, 3),
                                      'MCL',
                                      SUBSTR(V_PAY_AREA_CD, 4, 2) || 'O',
                                      V_PAY_AREA_CD))*/
    AND    A.BRANCH = V_PAY_AREA_CD
    AND    A.PAY_AREA_NO = V_PAY_AREA_NO
    /*END:20130206,ZhengNan,C20130205_67391*/
    AND    ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW);

    DBMS_OUTPUT.PUT_LINE('v_subsd_cd===>' || V_SUBSD_CD);
    DBMS_OUTPUT.PUT_LINE('v_yyyymm===>' || V_YYYYMM_A);
    DBMS_OUTPUT.PUT_LINE('v_subsd_cd===>' || V_SUBSD_CD);
    DBMS_OUTPUT.PUT_LINE('v_pay_area_cd===>' || V_PAY_AREA_CD);
    DBMS_OUTPUT.PUT_LINE('V_ACCRUAL_YN===>' || V_ACCRUAL_YN);
    DBMS_OUTPUT.PUT_LINE('v_JOB_TP===>' || V_JOB_TP);
    DBMS_OUTPUT.PUT_LINE('V_CNT===>' || V_CNT);


  END IF;


  SELECT SYS_ACCRUAL_SALARY_SEQ.NEXTVAL INTO V_GROUP_ID FROM DUAL;



  DELETE FROM XXGLF_JE_S_IF A
  WHERE  A.LEGAL_ENTITY_NAME = 'LGECH'
  AND    A.LAST_UPDATE_LOGIN = -1
 -- AND    A.PAY_AREA_NO = V_PAY_AREA_NO   --update20150203
  AND    A.USER_JE_CATEGORY_NAME   =  'PROMOTER_ACCRUAL_CHINA'
  /*START:20130206,ZhengNan,C20130205_67391*/
  AND    A.SEGMENT1  IN
  /*END:20130206,ZhengNan,C20130205_67391*/
         (SELECT  V_PAY_AREA_CD
           FROM   DUAL
           UNION
           SELECT CD
           FROM   SY_CODE_MAPPING
           WHERE  GR_CD = 'SP0001'
           AND    EN_CD_NM = V_PAY_AREA_CD)
  AND    A.TRANSFER_FLAG = 'X'
  AND    A.ATTRIBUTE15 = get_description_code(V_JOB_TP_NEW);

  BEGIN
    INSERT INTO XXGLF_JE_S_IF
      (LEGAL_ENTITY_NAME,
       STATUS,
       ACCOUNTING_DATE,
       CURRENCY_CODE,
       ACTUAL_FLAG,
       USER_JE_CATEGORY_NAME,
       USER_JE_SOURCE_NAME,
       LEDGER_TYPE_CODE,
       PERIOD_NAME,
       CURRENCY_CONVERSION_DATE,
       USER_CURRENCY_CONVERSION_TYPE,
       CURRENCY_CONVERSION_RATE,
       SEGMENT1,
       SEGMENT2,
       SEGMENT3,
       SEGMENT4,
       SEGMENT5,
       SEGMENT6,
       SEGMENT7,
       DEBIT_CREDIT_DELIMITER_CODE,
       ENTERED_DR,
       ENTERED_CR,
       ACCOUNTED_DR,
       ACCOUNTED_CR,
       REFERENCE1,
       REFERENCE2,
       REFERENCE4,
       REFERENCE5,
       REFERENCE10,
       CODE_COMBINATION_ID,
       GROUP_ID,
       EVENT_NAME,
       TRANSFER_FLAG,
       TRANSFER_DATE,
       GLOBAL_UNIQUE_ID,
       BAM_SEQUENCE_ID,
       OLD_GLOBAL_UNIQUE_ID,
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
       CONTEXT,
       CREATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATED_BY,
       CREATION_DATE,
       LAST_UPDATE_LOGIN,
       /*START:20130206,ZhengNan,C20130205_67391*/
       BRANCH,
       PAY_AREA_NO
       /*END:20130206,ZhengNan,C20130205_67391*/
       )
      SELECT 'LGECH' LEGAL_ENTITY_NAME,
             'NEW' STATUS,
             TO_DATE(TO_CHAR(V_YYYYMM_NEW, 'yyyy-mm') || '-01',
                     'yyyy-mm-dd') - 1 ACCOUNTING_DATE,
             'CNY' CURRENCY_CODE,
             'A' ACTUAL_FLAG,
             'PROMOTER_ACCRUAL_CHINA' USER_JE_CATEGORY_NAME,
             'AUTO_CLOSING' USER_JE_SOURCE_NAME,
             'AU' LEDGER_TYPE_CODE,
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') PERIOD_NAME,
             NULL CURRENCY_CONVERSION_DATE,
             NULL USER_CURRENCY_CONVERSION_TYPE,
             NULL CURRENCY_CONVERSION_RATE,
             A.ACCOUNTING_UNIT_CODE SEGMENT1,
             A.DEPARTMENT_CODE SEGMENT2,
             --'51350901' SEGMENT3, --科目 51350901  dr  21171515  cr   Commented by C20140106_63577 on 20140129
             '51350506' SEGMENT3,   --科目 51350506  dr  21171515  cr   Added by C20140106_63577 on 20140129
             '0000000000000' SEGMENT4,
             '0000' SEGMENT5,
             '00000000' SEGMENT6,
             '00000000' SEGMENT7,
             'DR' DEBIT_CREDIT_DELIMITER_CODE, --DEFORT  'DR'   'CR'
             SUM(A.SALARY_AMOUNT) ENTERED_DR,
             NULL ENTERED_CR,
             SUM(A.SALARY_AMOUNT) ACCOUNTED_DR,
             NULL ACCOUNTED_CR,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE1,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE2,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') REFERENCE4,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') REFERENCE5,
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') || '.' ||
             'Force Confirm', --'PROMOTER_ACCRUAL' REFERENCE10                       ,
             NULL CODE_COMBINATION_ID,
             V_GROUP_ID GROUP_ID, --唯一编号
             'X' EVENT_NAME,
             'X' TRANSFER_FLAG, ---先设置为’x‘法人别一起传送
             NULL TRANSFER_DATE,
             NULL GLOBAL_UNIQUE_ID,
             NULL BAM_SEQUENCE_ID,
             NULL OLD_GLOBAL_UNIQUE_ID,
             NULL ATTRIBUTE1,
             NULL ATTRIBUTE2,
             NULL ATTRIBUTE3,
             NULL ATTRIBUTE4,
             NULL ATTRIBUTE5,
             A.ATTRIBUTE6 ATTRIBUTE6,
             NULL ATTRIBUTE7,
             NULL ATTRIBUTE8,
             NULL ATTRIBUTE9,
             DECODE(A.ATTRIBUTE4,
                    'CTV',
                    'LTV',
                    'RAC',
                    'A/C',
                    'W/M',
                    'WM',
                    'CDMA',
                    'MST',
                    'MPC',
                    'MST',
                    'GSM',
                    'MST',
                    A.ATTRIBUTE4) ATTRIBUTE10,
             NULL ATTRIBUTE11,
             NULL ATTRIBUTE12,
             NULL ATTRIBUTE13,
             NULL ATTRIBUTE14,
             get_description_code(V_JOB_TP_NEW) ATTRIBUTE15,
             --'51350901' CONTEXT, --Commented by C20140106_63577 on 20140129
             '51350506' CONTEXT,   --Added by C20140106_63577 on 20140129
             '-1' CREATED_BY,
             SYSDATE LAST_UPDATE_DATE,
             '-1' LAST_UPDATED_BY,
             SYSDATE CREATION_DATE,
             '-1' LAST_UPDATE_LOGIN,
             /*START:20130206,ZhengNan,C20130205_67391*/
             A.BRANCH BRANCH,
             A.PAY_AREA_NO
             /*END:20130206,ZhengNan,C20130205_67391*/
      FROM   XXACF_CHRS_SALARY_S_IF A
      WHERE  A.LEGAL_ENTITY_NAME = 'LGECH'
      AND    A.TRANSFER_FLAG = 'X'
      AND    A.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
     -- AND    A.PAY_AREA_NO= V_PAY_AREA_NO  --update 20150203
      AND    DECODE(V_JOB_TP_NEW,
                    '211798',  ---EVENT
                    A.ATTRIBUTE3,
                    /*START:20130206,ZhengNan,C20130205_67391*/
                    '210315',   ---SC006人员类型组里查出来的 劳务工
                    A.BRANCH,
                    /*END:20130206,ZhengNan,C20130205_67391*/
                    A.ACCOUNTING_UNIT_CODE) IN
             (SELECT  V_PAY_AREA_CD
               FROM   DUAL
               UNION
               SELECT CD
               FROM   SY_CODE_MAPPING
               WHERE  GR_CD = 'SP0001'
               AND    EN_CD_NM = DECODE(SUBSTR(V_PAY_AREA_CD, 1, 3),
                                        'MCL',
                                        SUBSTR(V_PAY_AREA_CD, 4, 2) || 'O',
                                        V_PAY_AREA_CD))
      AND    A.ATTRIBUTE5 LIKE
             DECODE(V_JOB_TP_NEW, '211804', 'DR%', A.ATTRIBUTE5) --修改T4工资预提逻辑后需判断DR和CR  T4-》211804 一般家电促销员
      AND    A.PERIOD_NAME = TO_CHAR(V_YYYYMM_NEW - 27, 'yyyy-mm') --TO_CHAR(SYSDATE,'YYYY-MM')
      GROUP  BY A.PAY_AREA_NO,A.ACCOUNTING_UNIT_CODE,
                DEPARTMENT_CODE,
                A.ATTRIBUTE1,
                A.ATTRIBUTE6,
                A.ATTRIBUTE4,
                A.BRANCH
      UNION ALL
      SELECT 'LGECH' LEGAL_ENTITY_NAME,
             'NEW' STATUS,
             TO_DATE(TO_CHAR(V_YYYYMM_NEW, 'yyyy-mm') || '-01',
                     'yyyy-mm-dd') - 1 ACCOUNTING_DATE,
             'CNY' CURRENCY_CODE,
             'A' ACTUAL_FLAG,
             'PROMOTER_ACCRUAL_CHINA' USER_JE_CATEGORY_NAME,
             'AUTO_CLOSING' USER_JE_SOURCE_NAME,
             'AU' LEDGER_TYPE_CODE,
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') PERIOD_NAME,
             NULL CURRENCY_CONVERSION_DATE,
             NULL USER_CURRENCY_CONVERSION_TYPE,
             NULL CURRENCY_CONVERSION_RATE,
             A.ACCOUNTING_UNIT_CODE SEGMENT1,
             A.DEPARTMENT_CODE SEGMENT2,
             '21171515' SEGMENT3, --科目 51350506  dr  21171515  cr
             '0000000000000' SEGMENT4,
             '0000' SEGMENT5,
             '00000000' SEGMENT6,
             '00000000' SEGMENT7,
             'CR' DEBIT_CREDIT_DELIMITER_CODE, --DEFORT  'DR'   'CR'
             NULL ENTERED_DR,
             SUM(A.SALARY_AMOUNT) ENTERED_CR,
             NULL ACCOUNTED_DR,
             SUM(A.SALARY_AMOUNT) ACCOUNTED_CR,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE1,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE2,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') REFERENCE4,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') REFERENCE5,
             TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM') || '.' ||
             'Force Confirm', --'PROMOTER_ACCRUAL' REFERENCE10                       ,
             NULL CODE_COMBINATION_ID,
             V_GROUP_ID GROUP_ID, --唯一编号
             'X' EVENT_NAME,
             'X' TRANSFER_FLAG, ---先设置为’x‘法人别一起传送
             NULL TRANSFER_DATE,
             NULL GLOBAL_UNIQUE_ID,
             NULL BAM_SEQUENCE_ID,
             NULL OLD_GLOBAL_UNIQUE_ID,
             NULL ATTRIBUTE1,
             NULL ATTRIBUTE2,
             NULL ATTRIBUTE3,
             NULL ATTRIBUTE4,
             NULL ATTRIBUTE5,
             NULL ATTRIBUTE6,
             NULL ATTRIBUTE7,
             NULL ATTRIBUTE8,
             NULL ATTRIBUTE9,
             DECODE(A.ATTRIBUTE4,
                    'CTV',
                    'LTV',
                    'RAC',
                    'A/C',
                    'W/M',
                    'WM',
                    'CDMA',
                    'MST',
                    'MPC',
                    'MST',
                    'GSM',
                    'MST',
                    A.ATTRIBUTE4) ATTRIBUTE10,
             NULL ATTRIBUTE11,
             NULL ATTRIBUTE12,
             NULL ATTRIBUTE13,
             NULL ATTRIBUTE14,
             get_description_code(V_JOB_TP_NEW) ATTRIBUTE15,
             '21171515' CONTEXT,
             '-1' CREATED_BY,
             SYSDATE LAST_UPDATE_DATE,
             '-1' LAST_UPDATED_BY,
             SYSDATE CREATION_DATE,
             '-1' LAST_UPDATE_LOGIN,
             /*START:20130206,ZhengNan,C20130205_67391*/
             A.BRANCH BRANCH,
             A.PAY_AREA_NO
             /*END:20130206,ZhengNan,C20130205_67391*/
      FROM   XXACF_CHRS_SALARY_S_IF A
      WHERE  A.LEGAL_ENTITY_NAME = 'LGECH'
      AND    A.TRANSFER_FLAG = 'X'
     --- AND    A.PAY_AREA_NO = V_PAY_AREA_NO   --- update 20150203
      AND    DECODE(V_JOB_TP_NEW,
                    '211798',  --evenT
                    A.ATTRIBUTE3,
                    /*START:20130206,ZhengNan,C20130205_67391*/
                    '210315',    --SC006中的劳务工   L
                    A.BRANCH,
                    /*END:20130206,ZhengNan,C20130205_67391*/
                    A.ACCOUNTING_UNIT_CODE) IN
             (SELECT  V_PAY_AREA_CD
               FROM   DUAL
               UNION
               SELECT CD
               FROM   SY_CODE_MAPPING
               WHERE  GR_CD = 'SP0001'
               AND    EN_CD_NM = DECODE(SUBSTR(V_PAY_AREA_CD, 1, 3),
                                        'MCL',
                                        SUBSTR(V_PAY_AREA_CD, 4, 2) || 'O',
                                        V_PAY_AREA_CD))
      AND    A.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
      AND    A.ATTRIBUTE5 = DECODE(V_JOB_TP_NEW, '211804', 'CR', A.ATTRIBUTE5) --211804(一般家电促销员)修改T4工资预提逻辑后需判断DR和CR
      AND    A.PERIOD_NAME = TO_CHAR(V_YYYYMM_NEW - 27, 'yyyy-mm') --TO_CHAR(SYSDATE,'YYYY-MM')
      GROUP  BY A.PAY_AREA_NO, A.ACCOUNTING_UNIT_CODE,
                DEPARTMENT_CODE,
                A.ATTRIBUTE1,
                A.ATTRIBUTE4,
                A.BRANCH;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
      SYS_PROCESS_ERROR(V_SUBSD_CD,
                        'SP_CHRS_SND_ACC_PAY_TO_GERP',
                        'XXGLF_JE_S_IF',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
  END;

  /* Add process for accural data sending to GHRS */
  IF V_JOB_TP_NEW = '211804' THEN    --T4  一般家电促销员
    DELETE XXGIFH_GLC_CN_SALARY_IF A
    WHERE  A.LEGAL_ENTITY_NAME = V_SUBSD_CD
    AND    A.PERIOD_NAME = TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM')
      AND  A.ATTRIBUTE3= V_PAY_AREA_CD
      AND A.USER_JE_CATEGORY_NAME  ='PROMOTER_ACCRUAL_CHINA'
      AND A.ATTRIBUTE1 IN
(select  up.jobtype_no from HR_JOB_TYPE_SETUP  up where up.jobtype_group_no IN ('211814')  and up.cpny_id=V_SUBSD_CD) --一般家电促销员'4'
   /* AND    A.ACCOUNTING_UNIT_CODE IN    --这个条件删除不完全 改成了Attribute3
           (SELECT V_PAY_AREA_CD
             FROM   DUAL
             UNION
             SELECT CD
             FROM   SY_CODE_MAPPING COM
             WHERE  COM.EN_CD_NM = V_PAY_AREA_CD
             AND    GR_CD = 'SP0001')*/
    AND    A.ATTRIBUTE1 = get_description_code(V_JOB_TP_NEW)
    AND    A.TRANSFER_FLAG != 'Y';

    BEGIN
      INSERT INTO XXGIFH_GLC_CN_SALARY_IF
        (HEADER,
         LAST_UPDATE_DATE,
         LEGAL_ENTITY_NAME,
         PERIOD_NAME,
         CURRENCY_CODE,
         USER_JE_CATEGORY_NAME,
         AC_SUB_CATEGORY_NAME,
         ACCOUNTING_UNIT_CODE,
         TARGET_ACCOUNTING_UNIT_CODE,
         DEPARTMENT_CODE,
         TARGET_DEPARTMENT_CODE,
         JOB_GRADE_CODE,
         ACCOUNT_CODE,
         EMPLOYEE_NO,
         SALARY_AMOUNT,
         ACTUAL_OTHER_AMOUNT,
         INCENTIVE_AMOUNT,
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
         LAST_UPDATED_BY,
         CREATED_BY,
         CREATION_DATE,
         GLOBAL_UNIQUE_ID,
         BAM_SEQUENCE_ID,
         OLD_GLOBAL_UNIQUE_ID)
        SELECT 'I' HEADER,
               SYSDATE LAST_UPDATE_DATE,
               LEGAL_ENTITY_NAME,
               PERIOD_NAME,
               CURRENCY_CODE,
               'PROMOTER_ACCRUAL_CHINA' USER_JE_CATEGORY_NAME,
               AC_SUB_CATEGORY_NAME,
               ACCOUNTING_UNIT_CODE,
               TARGET_ACCOUNTING_UNIT_CODE,
               DEPARTMENT_CODE,
               TARGET_DEPARTMENT_CODE,
               JOB_GRADE_CODE,
               ATTRIBUTE15 ACCOUNTING_UNIT_CODE,
               EMPLOYEE_NO,
               SALARY_AMOUNT,
               ACTUAL_OTHER_AMOUNT,
               INCENTIVE_AMOUNT,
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
               1 LAST_UPDATED_BY,
               1 CREATED_BY,
               SYSDATE CREATION_DATE,
               GLOBAL_UNIQUE_ID,
               BAM_SEQUENCE_ID,
               OLD_GLOBAL_UNIQUE_ID
          FROM XXACF_CHRS_SALARY_S_IF T
         WHERE T.LEGAL_ENTITY_NAME = 'LGECH'
           AND T.PERIOD_NAME = TO_CHAR(ADD_MONTHS(V_YYYYMM_B, -1), 'YYYY-MM')
           AND T.ACCOUNTING_UNIT_CODE  IN
                     (SELECT  V_PAY_AREA_CD
                         FROM   DUAL
                         UNION
                         SELECT CD
                         FROM   sy_code_mapping
                         WHERE  GR_CD = 'SP0001'
                         AND    EN_CD_NM = V_PAY_AREA_CD)
           AND T.ATTRIBUTE1 = '211804'  --T4  一般家电促销员
           AND T.ATTRIBUTE5 = 'CR';

      EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR(V_SUBSD_CD,
                          'SP_CHRS_SND_ACC_PAY_TO_GERP',
                          'XXGIFH_GLC_CN_SALARY_IF',
                          'INSERT',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
      END;


   END IF;



  COMMIT;

  DBMS_OUTPUT.PUT_LINE('v_group_id===>' || V_GROUP_ID);
  DBMS_OUTPUT.PUT_LINE('v_yyyymm_snd===>' || V_YYYYMM_SND);

END SP_CHRS_SND_ACC_PAY_TO_GERP;
/

