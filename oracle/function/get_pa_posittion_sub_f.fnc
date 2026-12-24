CREATE OR REPLACE FUNCTION "GET_PA_POSITTION_SUB_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                                                        IN_PERSONID VARCHAR2,
                                                                                        IN_HR_START_DATE VARCHAR2,
                                                                                        IN_HR_END_DATE VARCHAR2,
                                                                                        IN_SCHEDULE_DAYS NUMBER)
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --职责津贴
  VAR_COUNT         NUMBER ;
  VAR_AR_SHOULDDAY NUMBER;

  /******************************************************************************
     NAME:       GET_PA_POSITTION_SUB_F
     PURPOSE:    职责津贴计算   IN_PA_SCHEDULE_NO,IN_PERSONID

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/28   Esprince       1. Created this procedure.

  ******************************************************************************/
BEGIN
  --检查当月员工是否有职责
  SELECT COUNT(T.PERSON_ID) INTO VAR_COUNT
  FROM HR_EMP_EXP_DAYS T
  WHERE T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     AND T.PERSON_ID = IN_PERSONID ;

  IF VAR_COUNT > 0 THEN
    --如果存在 先判断是否没有发令变更
    SELECT COUNT(PERSON_ID) INTO VAR_COUNT
    FROM
    (SELECT T.PERSON_ID,T.ALLOWANCE
    FROM HR_EMP_EXP_DAYS T
    WHERE T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     AND T.PERSON_ID = IN_PERSONID
     AND TO_CHAR(T.START_DATE,'YYYY/MM/DD') = IN_HR_START_DATE
     AND TO_CHAR(T.END_DATE,'YYYY/MM/DD') = IN_HR_END_DATE
     GROUP BY T.PERSON_ID,T.ALLOWANCE);

     IF VAR_COUNT = 1 THEN
       --如果当月没有职责发生变化
       SELECT MAX(T.ALLOWANCE)INTO VAR_FEE
       FROM HR_EMP_EXP_DAYS T
       WHERE T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
       AND T.PERSON_ID = IN_PERSONID;
     ELSE
         --判断是否是月中2个职责转换
         SELECT COUNT(T.PERSON_ID) INTO VAR_COUNT
            FROM HR_EMP_EXP_DAYS T,HR_EMP_EXP_DAYS TT
           WHERE T.PAY_SCHEDULE_NO = TT.PAY_SCHEDULE_NO
              AND T.PERSON_ID = TT.PERSON_ID
              AND T.ALLOWANCE <> TT.ALLOWANCE
              AND T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
              AND T.PERSON_ID = IN_PERSONID ;

         IF VAR_COUNT > 0 THEN
           SELECT SUM(T.EXP_DAYS + T.EXP_RATE_DAYS)INTO VAR_AR_SHOULDDAY
              FROM HR_EMP_EXP_DAYS T
             WHERE T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
             AND T.PERSON_ID = IN_PERSONID ;

           SELECT SUM(
                     HEED.ALLOWANCE / 26 * HEED.EXP_DAYS +
                     HEED.ALLOWANCE / 26 * HEED.EXP_RATE_DAYS * HEED.PERCENT_ALLOWANCE
                     )INTO VAR_FEE
                 FROM HR_EMP_EXP_DAYS HEED
               WHERE HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                  AND HEED.PERSON_ID = IN_PERSONID;
         ELSE
           SELECT SUM(
                     HEED.ALLOWANCE / IN_SCHEDULE_DAYS * HEED.EXP_DAYS +
                     HEED.ALLOWANCE / IN_SCHEDULE_DAYS * HEED.EXP_RATE_DAYS * HEED.PERCENT_ALLOWANCE
                     )INTO VAR_FEE
                 FROM HR_EMP_EXP_DAYS HEED
               WHERE HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                  AND HEED.PERSON_ID = IN_PERSONID;
          END IF;
     END IF;

  END IF;

  RETURN VAR_FEE;
END GET_PA_POSITTION_SUB_F;
/

