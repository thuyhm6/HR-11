CREATE OR REPLACE PROCEDURE "PRO_PROMOTER_UPLOAD_CONFIRM" ( P_LAST_MONTH VARCHAR2
                                                       , P_AU_CODE    VARCHAR2 --5位支社号
                                                       , V_RET        IN OUT VARCHAR2
                                                       , V_MESSAGE    IN OUT VARCHAR2
                                                                 ) IS
/**********************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
       1.0        2014-07-22     Fanjiancai    initial
***********************************************************************************/
  LAST_MONTH VARCHAR2(6);
  v_rowcount number;
BEGIN
     v_ret := 1;
     V_MESSAGE := '促销员实绩上报确认成功';

     LAST_MONTH := P_LAST_MONTH;

     DELETE FROM MQ_RCV_PROMTR_ACTL A
     WHERE  A.COM_CD   = 'LGECH'
     AND    A.YYYYMM   = LAST_MONTH
     AND    A.branch   IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
     AND    ACCRUAL_YN='N';

     BEGIN
        INSERT INTO MQ_RCV_PROMTR_ACTL
        	(YYYYMM,
        	 COM_CD,
        	 BRANCH,
        	 EMPNO,
        	 CUST_CD,
        	 PRODUCT,
        	 TECH_GRADE,
        	 PM_NAME,
        	 DEPT_CD,
        	 SALES_QTY,
        	 SALES_AMT,
        	 CREATE_DATE,
        	 USER_EMP,
        	 PREMINUM_FLAG,
        	 INTERFACE_FLAG,
        	 INTERFACE_DATE,
        	 CHANNEL,
        	 WORK_AREA,
           PAY_AREA_CD,
        	 CREDIT_REGION,
           ACCRUAL_YN )
        	SELECT A.SALE_MONTH YYYYMM,
        				 A.COM_CODE COM_CD,
        				 A.BRANCH BRANCH,
        				 A.EMP_NO,
        				 A.SHIP_TO_CODE,
        				 A.Model_Category_Code,
        				 REPLACE(A.MODEL_CODE, '.', ' '),
        				 B.Local_Name,
        						B.Deptno,
        				 NVL(SUM(A.SALE_QTY), 0) SALES_QTY,
        				 NVL(SUM(A.SALE_QTY * A.AVG_PRICE), 0) SALES_AMT,
        				 SYSDATE,
        				 'CHRS',
        				 'N',
        				 'Y',
        				 SYSDATE,
        				 A.Channel_Code,
        				 NULL,
                 B.PAY_AREA_CD,
        				 NULL,
                 'N'
        		FROM (SELECT DISTINCT D.COM_CODE      ,
                                  D.EMP_NO        ,
                                  D.SALE_MONTH    ,
                                  D.SALE_DAY        ,
                                  D.MODEL_CATEGORY_CODE,
                                  D.MODEL_CODE   ,
                                  D.BRANCH      ,
                                  D.SHIP_TO_CODE  ,
                                  D.CHANNEL_CODE ,
                                  SUM(D.SALE_QTY) SALE_QTY,
        													DECODE(SUM(C.SALES_QTY),
        																 0,
        																 0,
        																 ROUND(SUM(C.SALES_AMT) / SUM(C.SALES_QTY), 2)) AVG_PRICE
        						FROM INC_PROMOTER_PSI_R_IF C, INC_SELLOUT_REQ_REPORT D
        					 WHERE C.COM_CODE = 'LGECH'
									   AND C.COM_CODE = D.COM_CODE
        						 AND C.EMP_NO = D.EMP_NO
        						 AND C.MODEL_CATEGORY_CODE = D.MODEL_CATEGORY_CODE
        						 AND REPLACE(C.MODEL_CODE, '.', ' ') = D.MODEL_CODE
        						 AND C.SHIP_TO_CODE = D.SHIP_TO_CODE
        						 AND C.YYYYMM = D.Sale_Month
        						 AND C.YYYYMM = P_LAST_MONTH
        						 and d.branch IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                   	 AND C.ATTRIBUTE2 = TO_CHAR(D.SALE_DAY, 'YYYYMMDD')
        						 AND C.TRANSFER_FLAG = 'Y'
        						 AND C.EMPLOYEE_TYPE = 'P'
        						 AND C.CATEGORY = 'A'
                     AND NVL(D.PROCESS_FLAG, 'N') = 'N'
                     AND NVL(D.REAL_FLAG, 'N') = 'Y'
                      AND C.AU_CODE != 'MCO'
                  GROUP BY D.COM_CODE      ,
                                  D.EMP_NO        ,
                                  D.SALE_MONTH    ,
                                  D.SALE_DAY        ,
                                  D.MODEL_CATEGORY_CODE,
                                  D.MODEL_CODE   ,
                                  D.BRANCH      ,
                                  D.SHIP_TO_CODE  ,
                                  D.CHANNEL_CODE ) A,
        				 hr_employee B
        	 WHERE A.COM_CODE = 'LGECH'
        		 AND A.COM_CODE = B.CPNY_ID
        		 AND A.EMP_NO = B.EMPID
        		 AND A.Sale_Month = P_LAST_MONTH
        		  AND    B.EMP_TYPE_CODE IN ('211804', '210711','300000')--JOB_TP='T4', 'T8' T4=一般家电促销员  T8=情报通讯促销员
        	 GROUP BY A.SALE_MONTH,
        						A.COM_CODE,
        						A.BRANCH,
        						A.EMP_NO,
        						A.SHIP_TO_CODE,
        						A.Model_Category_Code,
        						REPLACE(A.MODEL_CODE, '.', ' '),
        						B.Local_Name,
        						B.Deptno,
        						A.Channel_Code,
                    B.PAY_AREA_CD;

              v_rowcount :=sql%rowcount;

     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;
               DBMS_OUTPUT.PUT_LINE('INSERT MQ_RCV_PROMTR_ACTL ERROR:' || SQLCODE ||
                                    '====' || SQLERRM);
               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'MQ_RCV_PROMTR_ACTL',
                                 'INSERT',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-1';
               RETURN;
     END;

     DELETE FROM INC_PROMTR_SALS_FRUT_DAY a
     WHERE  a.SALS_MON      = LAST_MONTH
      and   a.subsd_cd      ='LGECH'
      and   a.accrual_yn='N'
      AND   exists (SELECT 1 FROM HR_EMPLOYEE HE
                        WHERE exists (SELECT DEPTID FROM HR_DEPARTMENT HD
                                  WHERE HD.DEPT_TYPE='branch'
                                   and hd.acc_org_code  IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                                   start with he.cpny_id=he.cpny_id and he.deptno=hd.deptno
                                   connect by prior hd.parent_dept_no=hd.deptno)
                        and HE.Empid=a.empno
                        and he.cpny_id=a.subsd_cd
                            )  --没有部门和支社时用这种方式确定支社
                               ;
                  v_rowcount :=sql%rowcount;

     BEGIN
					INSERT INTO INC_PROMTR_SALS_FRUT_DAY
						(SALS_MON,
             SALS_DAY,
             SUBSD_CD,
             CHANNEL,
             PAY_AREA_CD,
             EMPNO,
             CUST_ID,
             PROD_TP,
             PROD_ID,
             SALS_QTY,
             SALS_AMT,
             PREMI_TP,
             FXD_INCTV_AMT,
             VARB_INCTV_AMT,
             UPDT_USER,
             RGST_DTIME,
             UPDT_DTIME,
             ACCRUAL_YN)
            SELECT A.SALE_MONTH,
                   A.SALE_DAY,
                   A.COM_CODE,
                   A.CHANNEL_CODE,
                   B.PAY_AREA_CD PAY_AREA_CD,--6位大区代码
                   A.EMP_NO,
                   A.SHIP_TO_CODE,
                   A.MODEL_CATEGORY_CODE,
                   REPLACE(A.MODEL_CODE, '.', ' '),
                   NVL(SUM(A.SALE_QTY), 0) SALES_QTY,
                   NVL(SUM(A.SALE_QTY * A.AVG_PRICE), 0) SALES_AMT,
                   'S',
                   0,
                   0,
                   'system',
                   SYSDATE,
                   SYSDATE,
                   'N'
              FROM (SELECT DISTINCT D.COM_CODE      ,
                                  D.EMP_NO        ,
                                  D.SALE_MONTH    ,
                                  D.SALE_DAY        ,
                                  D.MODEL_CATEGORY_CODE,
                                  D.MODEL_CODE   ,
                                   D.SHIP_TO_CODE  ,
                                  D.CHANNEL_CODE ,
                                  SUM(D.SALE_QTY) SALE_QTY,
                                  DECODE(SUM(C.SALES_QTY),
                                         0,
                                         0,
                                         ROUND(SUM(C.SALES_AMT) / SUM(C.SALES_QTY), 2)) AVG_PRICE
                    FROM INC_PROMOTER_PSI_R_IF C, INC_SELLOUT_REQ_REPORT D
                   WHERE C.COM_CODE = D.COM_CODE
                     AND C.EMP_NO = D.EMP_NO
                     AND C.MODEL_CATEGORY_CODE = D.MODEL_CATEGORY_CODE
                     AND REPLACE(C.MODEL_CODE, '.', ' ') = D.MODEL_CODE
                     AND C.SHIP_TO_CODE = D.SHIP_TO_CODE
                     AND C.YYYYMM = D.Sale_Month
                     AND C.YYYYMM = LAST_MONTH
                    --AND D.AU_CODE = P_AU_CODE不再按au_code管理
                     and D.BRANCH           IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                      AND C.ATTRIBUTE2 = TO_CHAR(D.SALE_DAY, 'YYYYMMDD')
                     AND C.TRANSFER_FLAG = 'Y'
                     AND C.EMPLOYEE_TYPE = 'P'
                     AND C.CATEGORY = 'A'
                     AND NVL(D.PROCESS_FLAG, 'N') = 'N'
                     AND NVL(D.REAL_FLAG, 'N') = 'Y'
                     AND C.AU_CODE != 'MCO'
                  GROUP BY D.COM_CODE      ,
                                  D.EMP_NO        ,
                                  D.SALE_MONTH    ,
                                  D.SALE_DAY        ,
                                  D.MODEL_CATEGORY_CODE,
                                  D.MODEL_CODE   ,
                                  D.BRANCH      ,
                                  D.SHIP_TO_CODE  ,
                                  D.CHANNEL_CODE
                                   ) A,
                   HR_EMPLOYEE B
             WHERE   A.COM_CODE = B.CPNY_ID
               AND A.EMP_NO = B.EMPID
                  AND A.SALE_MONTH = LAST_MONTH
                AND    B.EMP_TYPE_CODE IN ('211804', '210711','300000')--JOB_TP='T4', 'T8' T4=一般家电促销员  T8=情报通讯促销员
              GROUP BY A.SALE_MONTH,
                      A.SALE_DAY,
                      A.COM_CODE,
                      A.CHANNEL_CODE,
                      B.PAY_AREA_CD,
                      A.EMP_NO,
                      A.SHIP_TO_CODE,
                      A.MODEL_CATEGORY_CODE,
                      REPLACE(A.MODEL_CODE, '.', ' ');

                        v_rowcount :=sql%rowcount;
     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;
               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'INC_PROMTR_SALS_FRUT_DAY',
                                 'INSERT',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);

               DBMS_OUTPUT.PUT_LINE('INSERT INC_PROMTR_SALS_FRUT_DAY ERROR:' ||
                                     SQLCODE || '====' || SQLERRM);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-2';
               RETURN;
     END;

     DELETE FROM INC_PROMTR_SALS_FRUT_RATIO A
      WHERE A.SALS_MON = LAST_MONTH
         AND   A.BRANCH    IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
         AND A.ACCRUAL_YN = 'N';

          v_rowcount :=sql%rowcount;
     BEGIN
        INSERT INTO INC_PROMTR_SALS_FRUT_RATIO
            (SUBSD_CD,
             SALS_MON,
             PAY_AREA_CD,
             BRANCH,
             PROD_TP,
             SALS_QTY,
             SALS_AMT,
             SALS_QTY_RATIO,
             SALS_AMT_RATIO,
             ACCRUAL_YN,
             CREATE_DATE)
            SELECT COM_CODE,
                   YYYYMM,
                   PAY_AREA_CD,
                   BRANCH,
                   PROD_TP,
                   SALES_QTY,
                   SALES_AMT,
                   ROUND(SALES_QTY / SUM(SALES_QTY)
                         OVER(PARTITION BY PAY_AREA_CD, BRANCH),
                         2) SALES_QTY_RATIO,
                   ROUND(SALES_AMT / SUM(SALES_AMT)
                         OVER(PARTITION BY PAY_AREA_CD, BRANCH),
                         2) SALES_AMT_RATIO,
                   'N',
                   SYSDATE
              FROM (SELECT S.COM_CODE,
                           S.SALE_MONTH YYYYMM,
                           S.PAY_AREA_CD PAY_AREA_CD,
                           NVL(S.Branch , '*') BRANCH,
                           S.MODEL_CATEGORY_CODE PROD_TP,
                           SUM(NVL(S.SALES_QTY, 0)) SALES_QTY,
                           SUM(S.SALES_QTY * S.AVG_PRICE) SALES_AMT
                      FROM (SELECT DISTINCT D.COM_CODE,
                                            D.EMP_NO,
                                            D.SALE_MONTH,
                                            D.SALE_DAY,
                                            D.MODEL_CATEGORY_CODE,
                                            D.MODEL_CODE,
                                            E.PAY_AREA_CD,
                                            D.SHIP_TO_CODE,
                                            D.Branch   ,
                                            D.CHANNEL_CODE,
                                            SUM(D.SALE_QTY) SALES_QTY,
                                            DECODE(SUM(C.SALES_QTY),
                                                   0,
                                                   0,
                                                   ROUND(SUM(C.SALES_AMT) /
                                                         SUM(C.SALES_QTY),
                                                         2)) AVG_PRICE
                              FROM INC_PROMOTER_PSI_R_IF C, INC_SELLOUT_REQ_REPORT D,hr_employee E
                             WHERE C.COM_CODE = D.COM_CODE
                               AND C.EMP_NO = D.EMP_NO
                               AND C.COM_CODE = e.CPNY_ID
                               AND C.EMP_NO = e.EMPID
                               AND C.COM_CODE='LGECH'
                               AND C.MODEL_CATEGORY_CODE = D.MODEL_CATEGORY_CODE
                               AND REPLACE(C.MODEL_CODE, '.', ' ') = D.MODEL_CODE
                               AND C.SHIP_TO_CODE = D.SHIP_TO_CODE
                               AND C.YYYYMM = D.SALE_MONTH
                               AND C.YYYYMM = LAST_MONTH
                               AND C.ATTRIBUTE2 = TO_CHAR(D.SALE_DAY, 'YYYYMMDD')
                               AND C.TRANSFER_FLAG = 'Y'
                               AND C.EMPLOYEE_TYPE = 'P'
                               AND C.CATEGORY = 'A'
                               AND C.MODEL_CATEGORY_CODE IN ('LTV', 'REF', 'WM')
                               AND NVL(D.PROCESS_FLAG, 'N') = 'N'
                               AND NVL(D.REAL_FLAG, 'N') = 'Y'
                               and D.BRANCH IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                             GROUP BY D.COM_CODE,
                                      D.EMP_NO,
                                      D.SALE_MONTH,
                                      D.SALE_DAY,
                                      D.MODEL_CATEGORY_CODE,
                                      D.MODEL_CODE,
                                      D.SHIP_TO_CODE,
                                      D.Branch,
                                      D.CHANNEL_CODE,
                                      E.PAY_AREA_CD) S

                     GROUP BY S.COM_CODE,
                              S.SALE_MONTH,
                              S.PAY_AREA_CD,
                              NVL(S.BRANCH, '*'),
                              S.MODEL_CATEGORY_CODE) ;

                                v_rowcount :=sql%rowcount;
     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;
               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'INC_PROMTR_SALS_FRUT_RATIO',
                                 'INSERT',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);

               DBMS_OUTPUT.PUT_LINE('INSERT INC_PROMTR_SALS_FRUT_RATIO ERROR:' ||
                                     SQLCODE || '====' || SQLERRM);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-3';
               RETURN;
     END;


     BEGIN
          UPDATE MQ_RCV_PROMTR_ACTL A
          SET    A.SALES_AMT       = NVL(ROUND((SELECT (C.SALES_AMT / C.SALES_QTY)
                                                FROM   INC_PROMOTER_PSI_R_IF C
                                                WHERE  C.COM_CODE            = A.COM_CD
                                                AND    C.EMP_NO              = A.EMPNO
                                                AND    C.MODEL_CATEGORY_CODE = A.PRODUCT
                                                AND    REPLACE(C.MODEL_CODE, '.', ' ') = A.TECH_GRADE
                                                AND    C.SHIP_TO_CODE        = A.CUST_CD
                                                AND    C.YYYYMM              = A.YYYYMM
                                                AND    C.TRANSFER_FLAG       = 'Y'
                                                AND    C.EMPLOYEE_TYPE       = 'P'
                                                AND    C.CATEGORY            = 'A'
                                                AND    C.SALES_AMT           > 0
                                                AND    ROWNUM                = 1) * A.SALES_QTY
                                               , 2)
                                         ,0)
          WHERE  A.COM_CD      = 'LGECH'
          AND    A.YYYYMM      = LAST_MONTH--'201212'
          AND    A.BRANCH IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
          AND    A.SALES_QTY   <> 0
          AND    A.SALES_AMT   = 0
          AND    A.ACCRUAL_YN='N';
            v_rowcount :=sql%rowcount;
     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;
               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'MQ_RCV_PROMTR_ACTL',
                                 'UPDATE',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);

               DBMS_OUTPUT.PUT_LINE('UPDATE MQ_RCV_PROMTR_ACTL ERROR:' ||
                                     SQLCODE || '====' || SQLERRM);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-4';
               RETURN;
     END;

     BEGIN
          UPDATE INC_PROMTR_SALS_FRUT_DAY a
          SET    A.SALS_AMT       = NVL(ROUND((SELECT (C.SALES_AMT / C.SALES_QTY)
                                                FROM   INC_PROMOTER_PSI_R_IF C
                                                WHERE  C.COM_CODE            = A.SUBSD_CD
                                                AND    C.EMP_NO              = A.EMPNO
                                                AND    C.MODEL_CATEGORY_CODE = A.PROD_TP
                                                AND    REPLACE(C.MODEL_CODE, '.', ' ') = A.PROD_ID
                                                AND    C.SHIP_TO_CODE        = A.CUST_ID
                                                AND    C.YYYYMM              = A.SALS_MON
                                                AND    C.TRANSFER_FLAG       = 'Y'
                                                AND    C.EMPLOYEE_TYPE       = 'P'
                                                AND    C.CATEGORY            = 'A'
                                                AND    C.SALES_AMT           > 0
                                                AND    ROWNUM                = 1) * A.SALS_QTY
                                               , 2)
                                         ,0)
          WHERE  A.SUBSD_CD     = 'LGECH'
          AND    A.SALS_MON     = LAST_MONTH--'201212'
          AND   exists (SELECT 1 FROM HR_EMPLOYEE HE
                        WHERE exists (SELECT DEPTID FROM HR_DEPARTMENT HD
                                  WHERE HD.DEPT_TYPE='branch'
                                   and hd.acc_org_code  IN (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                                   start with he.cpny_id=he.cpny_id and he.deptno=hd.deptno
                                   connect by prior hd.parent_dept_no=hd.deptno)
                        and HE.Empid=a.empno
                        and he.cpny_id=a.subsd_cd
                            ) --这一段为了确定人员是所要处理的支社的人员
          AND    A.SALS_QTY     <> 0
          AND    A.SALS_AMT     = 0
          AND    A.ACCRUAL_YN='N';
            v_rowcount :=sql%rowcount;
     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;
               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'INC_PROMTR_SALS_FRUT_DAY',
                                 'UPDATE',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);

               DBMS_OUTPUT.PUT_LINE('UPDATE INC_PROMTR_SALS_FRUT_DAY ERROR:' ||
                                     SQLCODE || '====' || SQLERRM);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-5';
               RETURN;
     END;


     BEGIN
          UPDATE INC_SELLOUT_REQ_REPORT   A  --上传的应该是支社的5位代码
          SET    A.PROCESS_FLAG          = 'Y'
                ,A.PROCESS_DATE          = SYSDATE
          WHERE  nvl(A.PROCESS_FLAG,'N') = 'N'
          AND NVL(A.REAL_FLAG, 'N') = 'Y'
          AND    A.SALE_MONTH            = LAST_MONTH
          AND   A.BRANCH  IN    (select regexp_substr(P_AU_CODE,'[^,]+',1,level) from dual connect by level<=length(P_AU_CODE)-length(replace(P_AU_CODE,','))+1)
                                 ;
          v_rowcount :=sql%rowcount;

     EXCEPTION
          WHEN OTHERS THEN
               ROLLBACK;

               SYS_PROCESS_ERROR('LGECH',
                                 'PRO_PROMOTER_UPLOAD_CONFIRM',
                                 'INC_SELLOUT_REQ_REPORT',
                                 'UPDATE',
                                 SQLCODE,
                                 SUBSTR(SQLERRM, 1, 2000),
                                 NULL);
               v_ret := 0;
               V_MESSAGE := '促销员实绩上报确认失败-6';
               RETURN;
     END;

     COMMIT;
EXCEPTION
     WHEN OTHERS THEN
     ROLLBACK;
     SYS_PROCESS_ERROR('LGECH',
                       'PRO_PROMOTER_UPLOAD_CONFIRM',
                       'PRO_PROMOTER_UPLOAD_CONFIRM',
                       'ERROR',
                       SQLCODE,
                       SUBSTR(SQLERRM, 1, 2000),
                       NULL);
     v_ret := 0;
     V_MESSAGE := '促销员实绩上报确认失败-7';
     RETURN;
END;
/

