CREATE OR REPLACE FUNCTION "GET_AR_VAL_FOR_SPRINGFEE_TSTO" (IN_PERSON_ID   VARCHAR2,
                                           IN_AR_START_DATE VARCHAR2,
                                           IN_AR_END_DATE VARCHAR2,
                                           IN_FLAG   NUMBER)
  /******************************************************************************
     NAME:       GET_AR_VALUE_FOR_SPRINGFEE
     PURPOSE:    获取为计算春节奖所需要的考勤数据

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_RETURN          NUMBER := 0;
  VAR_BINGJIA_NUM            NUMBER;
/*  VAR_SALARY_DISTIN_NO NUMBER;
  VAR_PAY_SCHEDULE_NO NUMBER;*/

BEGIN
  BEGIN
    -- 40日<=去年病假，21日<=事假，15次<=迟到，7次<=（旷工+早退）,哺乳假>=70日
    IF IN_FLAG = 1 THEN
      --取病假
      SELECT SUM(ADTA.QUANTITY)/8 INTO VAR_BINGJIA_NUM
         FROM AR_DETAIL_TSTO_APPLY ADTA
        WHERE ADTA.PERSON_ID = IN_PERSON_ID
           AND ADTA.AR_DATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
           AND ADTA.ACTIVITY = 1
           AND ADTA.ITEM_NO IN ('141464','14013784');
       IF VAR_BINGJIA_NUM >= 40 THEN
         VAR_RETURN := 1 ;
       END IF;
    ELSIF IN_FLAG = 2 THEN
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN := 0;
    WHEN OTHERS THEN
      VAR_RETURN := 0;
  END;

  RETURN VAR_RETURN;
END ;
/

