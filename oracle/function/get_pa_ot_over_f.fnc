CREATE OR REPLACE FUNCTION "GET_PA_OT_OVER_F" ( IN_PAY_SCHEDULE_NO      NUMBER,
                                                IN_PERSON_ID             VARCHAR2,
                                                IN_START_DATE           VARCHAR2,
                                                IN_END_DATE             VARCHAR2,
                                                IN_STATUS_TYPE     VARCHAR2
                                                )
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --保险基数
  V_START_DATE      VARCHAR2(10)  := IN_START_DATE;

  /******************************************************************************
     NAME:       GET_PA_PERFORMANCE_BONUS_F
     PURPOSE:    获取 保险基数

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2021/04/02  HMS       1. Created this procedure.

  ******************************************************************************/

BEGIN
  IF IN_PAY_SCHEDULE_NO = '246' THEN V_START_DATE := '2026/10/25'; END IF;
    BEGIN
      IF IN_STATUS_TYPE = 'PROBBATION' THEN
        BEGIN
         SELECT SUM(NVL(REGULAR_150_EXCESS_PROBATION, 0) * 1.5 + NVL(REGULAR_200_EXCESS_PROBATION, 0) * 2 + NVL(REGULAR_210_EXCESS_PROBATION, 0) * 2.1 
                  + NVL(WEEKEND_200_EXCESS_PROBATION, 0) * 2 + NVL(WEEKEND_270_EXCESS_PROBATION, 0) * 2.7 
                  + NVL(SATURDAY_200_EXCESS_PROBATION, 0) * 2 + NVL(SATURDAY_270_EXCESS_PROBATION, 0) * 2.7 
                  + NVL(HOLIDAY_300_EXCESS_PROBATION, 0) * 3 + NVL(HOLIDAY_390_EXCESS_PROBATION, 0) * 3.9) INTO VAR_FEE
            FROM AR_OT_REPORT
           WHERE 1=1
             --AND AR_MONTH_STR = TO_CHAR(TO_DATE(IN_END_DATE, 'YYYY/MM/DD'), 'YYYYMM')
             AND AR_DATE_STR BETWEEN V_START_DATE AND IN_END_DATE
             AND PERSON_ID = IN_PERSON_ID;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            VAR_FEE := 0;
        END;




      ELSIF IN_STATUS_TYPE = 'REGULAR' THEN
      BEGIN
         SELECT SUM(NVL(REGULAR_150_EXCESS_OFFICIAL, 0) * 1.5 + NVL(REGULAR_200_EXCESS_OFFICIAL, 0) * 2 + NVL(REGULAR_210_EXCESS_OFFICIAL, 0) * 2.1 
                  + NVL(WEEKEND_200_EXCESS_OFFICIAL, 0) * 2 + NVL(WEEKEND_270_EXCESS_OFFICIAL, 0) * 2.7 
                  + NVL(SATURDAY_200_EXCESS_OFFICIAL, 0) * 2 + NVL(SATURDAY_270_EXCESS_OFFICIAL, 0) * 2.7 
                  + NVL(HOLIDAY_300_EXCESS_OFFICIAL, 0) * 3 + NVL(HOLIDAY_390_EXCESS_OFFICIAL, 0) * 3.9) INTO VAR_FEE
          FROM AR_OT_REPORT DETAIL
         WHERE 1=1
             --AND AR_MONTH_STR = TO_CHAR(TO_DATE(IN_END_DATE, 'YYYY/MM/DD'), 'YYYYMM')
             AND AR_DATE_STR BETWEEN V_START_DATE AND IN_END_DATE
           AND PERSON_ID = IN_PERSON_ID;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            VAR_FEE := 0;
        END;

    END IF;
    
    EXCEPTION
          WHEN NO_DATA_FOUND THEN
            VAR_FEE := 0;
        END;

  RETURN VAR_FEE;
END GET_PA_OT_OVER_F;
/

