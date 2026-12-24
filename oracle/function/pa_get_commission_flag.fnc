CREATE OR REPLACE FUNCTION "PA_GET_COMMISSION_FLAG" (PA_MONTH_STR VARCHAR2,
                                                  V_STAT_NO      VARCHAR2,
                                                  INTERCPNYID  VARCHAR2,
                                                  V_DEPT_NO      VARCHAR2)
  RETURN NUMBER IS
  COUNTNUM_HIST NUMBER := 0;
  RETURNNUM     NUMBER := 0;
  STR           VARCHAR2(30000);
  --SELECT *FROM inc_promtr_inctv_hist
  --SELECT *FROM inc_inctv_calc
  /*
     根据 月份，区间 ，大区 和法人
   取 是否已经计算提成



  */

BEGIN
  BEGIN
    IF INTERCPNYID = 'LGECH' THEN

		  IF V_STAT_NO = '219948' THEN --促销员

      SELECT COUNT(C.EMPNO)
        INTO COUNTNUM_HIST
        FROM INC_PROMTR_INCTV_HIST C
       WHERE C.INCTV_MON = PA_MONTH_STR
         AND EXISTS (SELECT 'x'
                FROM AR_STATISTIC_EMPTYPE A, HR_EMPLOYEE B
               WHERE A.EMP_TYPE_CODE = B.EMP_TYPE_CODE
                 AND A.STAT_NO = V_STAT_NO
                 AND C.EMPNO = B.EMPID
                 AND B.CPNY_ID = 'LGECH'
                 AND B.PAY_AREA_CD = V_DEPT_NO);

			ELSIF V_STAT_NO = '219946' THEN --营业员

      SELECT COUNT(C.EMPNO)
        INTO COUNTNUM_HIST
        FROM INC_INCTV_CALC C
       WHERE C.INCTV_MON = TO_CHAR(ADD_MONTHS(TO_DATE(PA_MONTH_STR,'YYYYMM'),-1),'YYYYMM')
         AND EXISTS (SELECT 'x'
                FROM AR_STATISTIC_EMPTYPE A, HR_EMPLOYEE B
               WHERE A.EMP_TYPE_CODE = B.EMP_TYPE_CODE
                 AND A.STAT_NO = V_STAT_NO
                 AND C.EMPNO = B.EMPID
                 AND B.CPNY_ID = 'LGECH'
                 AND B.PAY_AREA_CD = V_DEPT_NO);

			ELSE
				RETURNNUM := 0;
			END IF;


      RETURNNUM := COUNTNUM_HIST;
    ELSE

      RETURNNUM := 0;

    END IF;

    IF RETURNNUM > 0 THEN
      RETURNNUM := 1;
    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURNNUM := 0;

  END;

  RETURN RETURNNUM;
END PA_GET_COMMISSION_FLAG;
/

