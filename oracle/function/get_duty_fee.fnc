CREATE OR REPLACE FUNCTION "GET_DUTY_FEE" (IN_CPNY_ID  IN VARCHAR2,
                                        IN_PAMONTH  IN VARCHAR2,
                                        IN_PERSONID IN VARCHAR2,
                                        IN_STAT_NO  IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN     NUMBER := 0;
  V_FIRST_DATE DATE := get_ar_start_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
  V_LAST_DATE  DATE := get_ar_end_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
BEGIN
  DECLARE
    CURSOR CUR_DUTY_INFO IS
      SELECT T.DUTY_NO, --职责
             T.DEPTNO, --部门
             MIN(T.DATE_STR) START_DATE, --开始日期
             MAX(T.DATE_STR) END_DATE --结束日期
        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
       WHERE T.PERSON_ID = IN_PERSONID
         AND T.CPNY_ID = IN_CPNY_ID
         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
             GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO) AND
             GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
       GROUP BY T.DUTY_NO, T.DEPTNO
       ORDER BY START_DATE;

    CUR_ROW CUR_DUTY_INFO%ROWTYPE;
  BEGIN
    OPEN CUR_DUTY_INFO;

    LOOP
      FETCH CUR_DUTY_INFO
        INTO CUR_ROW;

      EXIT WHEN CUR_DUTY_INFO%NOTFOUND;
      V_RETURN := V_RETURN + GET_DUTY_MONEY(IN_CPNY_ID,
                                            IN_PERSONID,
                                            CUR_ROW.DUTY_NO,
                                            CUR_ROW.DEPTNO,
                                            CUR_ROW.START_DATE,
                                            CUR_ROW.END_DATE,
                                            V_FIRST_DATE,
                                            V_LAST_DATE);
    END LOOP;

    CLOSE CUR_DUTY_INFO;
  EXCEPTION
    WHEN OTHERS THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
EXCEPTION
  WHEN OTHERS THEN
    RETURN 0;
END GET_DUTY_FEE;
/

