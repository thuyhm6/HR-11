CREATE OR REPLACE PROCEDURE "PRO_PROMOTER_SELLOUT_IMPORT" IS
/******************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
       1.0        2014-07-22     FanJiancai      initial
  ***********************************************************************************/
  LAST_MONTH VARCHAR2(6);
BEGIN
  LAST_MONTH := TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'yyyymm');

  --分别插入实贩卖和计划数据，判断条件是 TRANSFER_FLAG='N'
  DELETE FROM INF_RCV_PROMTR_ACTL A
  WHERE  A.COM_CD = 'LGECH'
  AND    A.YYYYMM = LAST_MONTH;

  BEGIN
    INSERT INTO INF_RCV_PROMTR_ACTL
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
       CHANNEL)
      SELECT A.YYYYMM,
             A.COM_CODE,
             --A.AU_CODE, 这里换成了5位的支社编号
             --A.DEPARTMENT_CODE,
             (select acc_org_code from hr_department d where d.dept_type='branch' connect by prior d.parent_dept_no = d.deptno start with d.deptno=b.deptno) branch,
             A.EMP_NO,
             A.SHIP_TO_CODE,
             A.MODEL_CATEGORY_CODE,
             REPLACE(A.MODEL_CODE, '.', ' '),
             B.LOCAL_NAME,
             B.DEPTNO,
             SUM(NVL(A.SALES_QTY, 0)) SALES_QTY,
             SUM(NVL(A.SALES_AMT, 0)) SALES_AMT,
             SYSDATE,
             'CHRS',
             'N',
             'Y',
             SYSDATE,
             A.HIGH_SALES_CHANNEL
      FROM   INC_PROMOTER_PSI_R_IF A, Hr_Employee B
      WHERE  A.COM_CODE = B.cpny_id
      AND    A.EMP_NO = B.EMPid
			AND    A.COM_CODE = 'LGECH'
      AND    A.YYYYMM = LAST_MONTH
      AND    A.TRANSFER_FLAG = 'N'
      AND    A.EMPLOYEE_TYPE = 'P'
      AND    A.CATEGORY = 'A'
     -- AND    B.EMP_TYPE_CODE IN ('211804', '210711')--JOB_TP='T4', 'T8' T4=一般家电促销员  T8=情报通讯促销员
      AND    A.AU_CODE != 'MCO'
      GROUP  BY A.YYYYMM,
                A.COM_CODE,
                --A.DEPARTMENT_CODE,
                A.EMP_NO,
                A.SHIP_TO_CODE,
                A.MODEL_CATEGORY_CODE,
                A.MODEL_CODE,
                B.LOCAL_NAME,
                B.DEPTNO,
                A.HIGH_SALES_CHANNEL;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('INSERT INF_RCV_PROMTR_ACTL ERROR:' || SQLCODE ||
                           '====' || SQLERRM);
        SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INF_RCV_PROMTR_ACTL',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);

      RETURN;
  END;

  BEGIN

    DELETE FROM MQ_RCV_PROMTR_ACTL
    WHERE  COM_CD = 'LGECH'
    AND    YYYYMM = LAST_MONTH
    AND     ACCRUAL_YN ='Y';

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
       CREDIT_REGION,
       ACCRUAL_YN,
       PAY_AREA_CD)
      SELECT YYYYMM,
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
             CREDIT_REGION,
             'Y',
             (SELECT PAY_AREA_CD FROM HR_EMPLOYEE B WHERE B.CPNY_ID=A.COM_CD AND B.EMPID=A.EMPNO)
      FROM   INF_RCV_PROMTR_ACTL A
      WHERE  A.COM_CD = 'LGECH'
      AND    A.YYYYMM = LAST_MONTH;



  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('INSERT MQ_RCV_PROMTR_ACTL ERROR:' || SQLCODE ||
                           '====' || SQLERRM);
        SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'MQ_RCV_PROMTR_ACTL',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);

      RETURN;
  END;

  DELETE FROM INC_PROMTR_SALS_FRUT_DAY
  WHERE SALS_MON = LAST_MONTH
  AND   ACCRUAL_YN='Y';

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
       ACCRUAL_YN )
      SELECT A.YYYYMM,
             TO_DATE(A.ATTRIBUTE2, 'yyyymmdd'),
             A.COM_CODE,
             A.HIGH_SALES_CHANNEL,
             DECODE(NVL(b.pay_area_cd , '*'), '*', A.AU_CODE, b.pay_area_cd ) PAY_AREA_CD,
             A.EMP_NO,
             A.SHIP_TO_CODE,
             A.MODEL_CATEGORY_CODE,
             REPLACE(A.MODEL_CODE, '.', ' '),
             NVL(A.SALES_QTY, 0) SALES_QTY,
             NVL(A.SALES_AMT, 0) SALES_AMT,
             'S',
             0,
             0,
             'system',
             'Y'
      FROM   INC_PROMOTER_PSI_R_IF A,
             HR_EMPLOYEE B
             --(SELECT CD, EN_CD_NM FROM SYS_COM_CD WHERE GR_CD = 'SP0001') C  --是取大区用的，使用员工表中的pay_area_cd
      WHERE   A.COM_CODE = B.CPNY_ID
      AND    A.EMP_NO = B.EMPID
      AND    A.YYYYMM = LAST_MONTH
			AND    A.COM_CODE = 'LGECH'
      AND    A.EMPLOYEE_TYPE = 'P'
      AND    A.CATEGORY = 'A'
    --  AND    B.EMP_TYPE_CODE IN ('211804', '210711')--JOB_TP='T4', 'T8' T4=一般家电促销员  T8=情报通讯促销员
      AND    A.AU_CODE != 'MCO';

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;

      SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INC_PROMTR_SALS_FRUT_DAY',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);

      DBMS_OUTPUT.PUT_LINE('INSERT INC_PROMTR_SALS_FRUT_DAY ERROR:' ||
                           SQLCODE || '====' || SQLERRM);
      RETURN;
  END;

  DELETE FROM INC_PROMTR_SALS_FRUT_DAY_VAL
  WHERE  SALS_MON = LAST_MONTH;

  BEGIN
      INSERT INTO INC_PROMTR_SALS_FRUT_DAY_VAL
      SELECT SUBSD_CD
            ,EMPNO
            ,SALS_MON
            ,SALS_DAY
            ,PROD_TP
            ,PROD_ID
            ,PAY_AREA_CD
            ,CUST_ID
            ,CHANNEL
            ,SALS_QTY
            ,FXD_INCTV_AMT
            ,VARB_INCTV_AMT
            ,SALS_AMT
            ,PREMI_TP
            ,RGST_DTIME
            ,UPDT_DTIME
            ,UPDT_USER
            ,USE_YN
      FROM   INC_PROMTR_SALS_FRUT_DAY
      WHERE  SUBSD_CD = 'LGECH'
			 AND SALS_MON = LAST_MONTH
       AND ACCRUAL_YN='Y' --INC_PROMTR_SALS_FRUT_DAY_VAL表中只存预提数据，正式计算时不会插入数据，所以没有accrual_yn列
        ;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INC_PROMTR_SALS_FRUT_DAY_VAL',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      DBMS_OUTPUT.PUT_LINE('INSERT INC_PROMTR_SALS_FRUT_DAY_VAL ERROR:' ||
                           SQLCODE || '====' || SQLERRM);
      RETURN;
  END;

	DELETE FROM INC_PROMTR_SALS_FRUT_RATIO
	 WHERE SALS_MON = LAST_MONTH
	   AND ACCRUAL_YN = 'Y';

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
      SELECT COM_CD,
						 YYYYMM,
						 (SELECT GET_PAY_AREA_CD_NO( DEPTNO)
								FROM HR_DEPARTMENT T
							 WHERE CPNY_ID = 'LGECH'
								 AND T.ACC_ORG_CODE = BRANCH) PAY_AREA_CD,
						 BRANCH,
						 PROD_TP,
						 SALES_QTY,
						 SALES_AMT,
						 ROUND(SALES_QTY / SUM(SALES_QTY) OVER(PARTITION BY BRANCH), 2) SALES_QTY_RATIO,
						 ROUND(SALES_AMT / SUM(SALES_AMT) OVER(PARTITION BY BRANCH), 2) SALES_AMT_RATIO,
						 'Y',
						 SYSDATE
				FROM (SELECT A.COM_CD,
										 A.YYYYMM,
										 A.BRANCH,
										 A.PRODUCT PROD_TP,
										 SUM(NVL(A.SALES_QTY, 0)) SALES_QTY,
										 SUM(NVL(A.SALES_AMT, 0)) SALES_AMT
								FROM INF_RCV_PROMTR_ACTL A
							 WHERE A.YYYYMM = LAST_MONTH
								 AND A.COM_CD = 'LGECH'
								 AND A.PRODUCT IN ('LTV', 'REF', 'WM')
								 AND A.BRANCH IS NOT NULL
							 GROUP BY A.COM_CD,
												A.YYYYMM,
												A.BRANCH,
												A.PRODUCT);

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INC_PROMTR_SALS_FRUT_RATIO',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      DBMS_OUTPUT.PUT_LINE('INSERT INC_PROMTR_SALS_FRUT_RATIO ERROR:' ||
                           SQLCODE || '====' || SQLERRM);
      RETURN;
  END;


  DELETE FROM INF_RCV_PROMTR_PLAN A
  WHERE  A.COM_CD = 'LGECH'
  AND    A.YYYYMM = LAST_MONTH;

  BEGIN
    INSERT INTO INF_RCV_PROMTR_PLAN
      (YYYYMM,
       COM_CD,
       BRANCH,
       PAY_AREA_CD,
       PM_CD,
       CUST_CD,
       PRODUCT,
       EMPNO,
       PM_NAME,
       DEPT_CD,
       SALES_PLAN_AMT,
       CREATE_DATE,
       USER_EMP,
       INTERFACE_FLAG,
       INTERFACE_DATE)
      SELECT A.YYYYMM,
             A.COM_CODE,
             --A.AU_CODE,
             a.department_code ,--把au_code换成了5位支社编码
             B.PAY_AREA_CD,
             A.EMP_NO,
             A.SHIP_TO_CODE,
             A.MODEL_CATEGORY_CODE,
             A.EMP_NO,
             B.LOCAL_NAME ,
             B.DEPTNO,
             SUM(NVL(A.SALES_AMT, 0)) SALES_AMT,
             SYSDATE,
             'CHRS',
             'Y',
             SYSDATE
      FROM   INC_PROMOTER_PSI_R_IF A, Hr_Employee B
      WHERE  A.COM_CODE = B.CPNY_ID
      AND    A.EMP_NO = B.EMPID
      AND    A.YYYYMM = LAST_MONTH
			AND    A.COM_CODE = 'LGECH'
      AND    A.EMPLOYEE_TYPE = 'P'
      AND    A.CATEGORY = 'P'
     -- AND    B.EMP_TYPE_CODE IN ('211804', '210711')--JOB_TP='T4', 'T8' T4=一般家电促销员  T8=情报通讯促销员
      AND    A.AU_CODE != 'MCO'
      GROUP  BY A.YYYYMM,
                A.COM_CODE,
                a.department_code ,--把au_code换成了5位支社编码
								B.PAY_AREA_CD,
                A.EMP_NO,
                A.SHIP_TO_CODE,
                A.MODEL_CATEGORY_CODE,
                A.EMP_NO,
                B.LOCAL_NAME ,
                B.DEPTNO;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
       SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INF_RCV_PROMTR_PLAN',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
       DBMS_OUTPUT.PUT_LINE('INSERT INF_RCV_PROMTR_PLAN ERROR:' || SQLCODE ||
                           '====' || SQLERRM);
      RETURN;
  END;

  BEGIN

    DELETE FROM MQ_RCV_PROMTR_PLAN
    WHERE  COM_CD = 'LGECH'
    AND    YYYYMM = LAST_MONTH;

    INSERT INTO MQ_RCV_PROMTR_PLAN
      (YYYYMM,
       COM_CD,
       BRANCH,
       PAY_AREA_CD,
       PM_CD,
       CUST_CD,
       PRODUCT,
       EMPNO,
       PM_NAME,
       DEPT_CD,
       SALES_PLAN_AMT,
       CREATE_DATE,
       USER_EMP,
       INTERFACE_FLAG,
       INTERFACE_DATE,
       WORK_AREA,
       CREDIT_REGION)
      (SELECT YYYYMM,
              COM_CD,
              BRANCH,
              PAY_AREA_CD,
              PM_CD,
              CUST_CD,
              PRODUCT,
              EMPNO,
              PM_NAME,
              DEPT_CD,
              SALES_PLAN_AMT,
              CREATE_DATE,
              USER_EMP,
              INTERFACE_FLAG,
              INTERFACE_DATE,
              WORK_AREA,
              CREDIT_REGION
       FROM   INF_RCV_PROMTR_PLAN A
       WHERE  A.COM_CD = 'LGECH'
       AND    A.YYYYMM = LAST_MONTH);

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
       SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'MQ_RCV_PROMTR_PLAN',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
       DBMS_OUTPUT.PUT_LINE('INSERT MQ_RCV_PROMTR_PLAN ERROR:' || SQLCODE ||
                           '====' || SQLERRM);
      RETURN;
  END;

  -- 将中间表中的TRANSFER_FLAG 由’N'设置为‘N'
  BEGIN
    UPDATE INC_PROMOTER_PSI_R_IF A
    SET    A.TRANSFER_FLAG = 'Y',
           A.TRANSFER_DATE = SYSDATE
    WHERE  A.TRANSFER_FLAG = 'N'
    AND    A.YYYYMM = LAST_MONTH
    AND    A.EMPLOYEE_TYPE = 'P'
    AND    A.AU_CODE != 'MCO';

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
       SYS_PROCESS_ERROR('LGECH',
                        'PRO_PROMOTER_SELLOUT_IMPORT',
                        'INC_PROMOTER_PSI_R_IF',
                        'UPDATE',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);

  END;

END PRO_PROMOTER_SELLOUT_IMPORT;
/

