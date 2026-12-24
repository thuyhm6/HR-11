CREATE OR REPLACE FUNCTION "GET_SICK_REDUCE_LGEND" (IN_PERSON_ID    VARCHAR2,
                                                   IN_CPNY_ID      VARCHAR2,
                                                   IN_AR_MONTHSTR  VARCHAR2,
                                                   IN_STAT_NO      VARCHAR2,
                                                   IN_DATE_STARTED DATE,
                                                   IN_HOUR_SALARY  NUMBER)
  RETURN NUMBER IS
  VAR_RESULT    NUMBER; --病假扣减
  VAR_START_STR VARCHAR2(10); --考勤周期开始日期
  VAR_END_STR   VARCHAR2(10); --考勤周期结束日期
BEGIN
  --获取当月考勤的开始和结束日期
  SELECT TO_CHAR(get_Ar_Start_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                 'YYYY/MM/DD'),
         TO_CHAR(get_Ar_End_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                 'YYYY/MM/DD')
    INTO VAR_START_STR, VAR_END_STR
    FROM DUAL;

  SELECT NVL(SUM(IN_HOUR_SALARY * AR_DETAIL.QUANTITY * CASE
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) < 2 THEN
                0.7
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 2 AND 5 THEN
                0.5
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) > 5 THEN
                0.3
             END),
             0)
    INTO VAR_RESULT
    FROM AR_DETAIL_LGEND AR_DETAIL
   WHERE AR_DETAIL.PERSON_ID = IN_PERSON_ID
     AND AR_DETAIL.AR_DATE_STR BETWEEN VAR_START_STR AND VAR_END_STR
     AND AR_DETAIL.ITEM_NO = 141464;

   RETURN VAR_RESULT;
END GET_SICK_REDUCE_LGEND;
/

