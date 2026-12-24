CREATE OR REPLACE FUNCTION "GET_PA_POSITTIONSUBCAL_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                                                        IN_PERSONID VARCHAR2,
                                                                                        IN_HR_START_DATE VARCHAR2,
                                                                                        IN_HR_END_DATE VARCHAR2)
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --职责津贴
  VAR_COUNT         NUMBER ;

  /******************************************************************************
     NAME:       GET_PA_POSITTIONSUBCAL_F
     PURPOSE:    职责津贴计算项   如果是当月有职责变化的 则 (变化前的职责津贴标准+变化后的职责津贴标准)/2

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017/12/6  Esprince       1. Created this procedure.

  ******************************************************************************/
BEGIN

    --先判断是否没有发令变更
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
          --获取平均数
           SELECT SUM(HEED.ALLOWANCE)/VAR_COUNT INTO VAR_FEE
                 FROM HR_EMP_EXP_DAYS HEED
               WHERE HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                  AND HEED.PERSON_ID = IN_PERSONID;
         ELSE
           SELECT SUM(HEED.ALLOWANCE)/2 INTO VAR_FEE
                 FROM HR_EMP_EXP_DAYS HEED
               WHERE HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                  AND HEED.PERSON_ID = IN_PERSONID;
          END IF;
     END IF;

  RETURN VAR_FEE;
END GET_PA_POSITTIONSUBCAL_F;
/

