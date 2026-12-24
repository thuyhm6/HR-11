CREATE OR REPLACE FUNCTION "GET_DISTINCT_STD_FLAG" (IN_CPNY_ID  IN VARCHAR2,
                                                 IN_PAMONTH  IN VARCHAR2,
                                                 IN_PERSONID IN VARCHAR2,
                                                 IN_STAT_NO  IN VARCHAR2,
                                                 IN_FLAG     NUMBER)
  RETURN NUMBER IS
  V_RETURN     NUMBER; --返回值为1，表示当月工资标准无变化
  V_TYPE       VARCHAR2(5);
  V_START_DATE DATE;
  V_END_DATE   DATE;
Begin
  --考勤月开始时间,结束时间
  SELECT GET_AR_start_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO),
         GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_START_DATE, V_END_DATE
    FROM DUAL;

  IF IN_FLAG = 1 THEN
    --工资月内基本工资标准数量
    select COUNT(DISTINCT T.BASE_WAGE), MAX(T.WAGE_TYPE)
      INTO V_RETURN, V_TYPE
      from HR_EMP_HISTORY_STATUS T
     WHERE T.PERSON_ID = IN_PERSONID
       AND T.CPNY_ID = IN_CPNY_ID
       --AND T.STATUS_CODE <> '1375'
       AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN V_START_DATE AND
           V_END_DATE;
  ELSIF IN_FLAG = 2 THEN
    --工资月内变动工资标准数量
    select COUNT(DISTINCT T.CHANGE_WAGE), MAX(T.WAGE_TYPE)
      INTO V_RETURN, V_TYPE
      from HR_EMP_HISTORY_STATUS T
     WHERE T.PERSON_ID = IN_PERSONID
       AND T.CPNY_ID = IN_CPNY_ID
      -- AND T.STATUS_CODE <> '1375'
       AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN V_START_DATE AND
           V_END_DATE;
  END IF;

  --月别工资，且 月内无变化
  IF V_TYPE = 'M' AND V_RETURN = 1 THEN
    RETURN 1;
  ELSE
    RETURN 0;
  END IF;
END;
/

