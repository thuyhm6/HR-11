CREATE OR REPLACE FUNCTION "GET_SAT_TIMES" (IN_CPNY_ID   IN VARCHAR2,
                                         IN_AR_MONTH  IN VARCHAR2,
                                         IN_PERSON_ID IN VARCHAR2,
                                         IN_STATNO      IN VARCHAR2,
                                         IN_FLAG      IN VARCHAR2,
                                         IN_NUM       IN NUMBER)
  RETURN NUMBER IS
  v_days         NUMBER(5) := 0;
  --v_p_start_date DATE;
  --v_p_end_date   DATE;
  v_d_start_date DATE;
  v_d_end_date   DATE;
  v_start_date   DATE;
  v_end_date     DATE;

  /******************************************************************************
   BJO大区促销员，考勤月内在职期间 存在的周六次数

  ******************************************************************************/

BEGIN
  --入离职日期
  /*SELECT t.date_started,
         NVL(t.date_left, TO_DATE('99991231', 'YYYY-MM-DD'))
    INTO v_p_start_date, v_p_end_date
    FROM hr_employee t
   WHERE t.cpny_id = IN_CPNY_ID
     AND t.person_id = IN_PERSON_ID;*/

  --考勤开始结束日期
  SELECT GET_AR_start_DATE(IN_AR_MONTH,
                           IN_CPNY_ID,
                           IN_STATNO),
         GET_AR_END_DATE(IN_AR_MONTH,
                         IN_CPNY_ID,
                         IN_STATNO)
    INTO v_d_start_date, v_d_end_date
    FROM dual;

  /*IF v_p_start_date > v_d_start_date THEN
    v_start_date := v_p_start_date;
  ELSE
    v_start_date := v_d_start_date;
  END IF;
  IF v_p_end_date < v_d_end_date THEN
    v_end_date := v_p_end_date;
  ELSE
    v_end_date := v_d_end_date;
  END IF;*/
 --- dbms_output.put_line('sdddddd');
  IF IN_FLAG = 'ALL' THEN
    --正式/试用
    SELECT COUNT(DISTINCT D.DDATE)
      INTO v_days
      FROM AR_CALENDER D, AR_DETAIL_LGECH T
     WHERE D.CPNY_ID = IN_CPNY_ID
       AND T.AR_DATE_STR = TO_CHAR(D.DDATE, 'YYYY/MM/DD')
       AND T.PERSON_ID = IN_PERSON_ID
       --AND D.DDATE BETWEEN v_start_date AND v_end_date
       AND D.DDATE BETWEEN v_d_start_date AND v_d_end_date
       AND T.ITEM_NO = 141439--正常出勤才算
       AND D.IWEEK = IN_NUM; --6：周六天数,0：周日天数
  ELSE
    SELECT COUNT(DISTINCT D.DDATE)
      INTO v_days
      FROM AR_CALENDER D, AR_DETAIL_LGECH T
     WHERE D.CPNY_ID = IN_CPNY_ID
       AND T.AR_DATE_STR = TO_CHAR(D.DDATE, 'YYYY/MM/DD')
       AND T.PERSON_ID = IN_PERSON_ID
       --AND D.DDATE BETWEEN v_start_date AND v_end_date
       AND D.DDATE BETWEEN v_d_start_date AND v_d_end_date
       AND T.ITEM_NO = 141439--正常出勤才算
       AND D.IWEEK = IN_NUM --6：周六天数,0：周日天数
       AND T.STATUS_NAME = IN_FLAG;
  END IF;

  IF v_days > 4 THEN v_days := 4; END IF;
  RETURN v_days;
END GET_SAT_TIMES;
/

