CREATE OR REPLACE FUNCTION "GET_AR_WORK_SCHEDULE_DAYS" ( IN_AR_START_DATE     IN VARCHAR2,
                                                       IN_AR_END_DATE   VARCHAR2,
                                                       IN_CPNY_ID    VARCHAR2,
                                                       IN_PERSONID   VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --应出勤天数
  V_LEFT           NUMBER := 0; --离职与否
  V_STR            VARCHAR2(20);

  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
  -- 公司日历游标
  CURSOR CUS_DATE(AR_START_DATE_IN VARCHAR2,AR_END_DATE_IN VARCHAR2) IS
    SELECT AC.DDATE_STR
      FROM AR_CALENDER AC
     WHERE AC.CPNY_ID = IN_CPNY_ID
       AND AC.DDATE_STR BETWEEN AR_START_DATE_IN AND AR_END_DATE_IN
       ORDER BY AC.DDATE_STR;
BEGIN
DBMS_OUTPUT.ENABLE(5000000);
  -- 循环求应出勤天数
  FOR DATE_ROW IN CUS_DATE(IN_AR_START_DATE,IN_AR_END_DATE) LOOP
    BEGIN
      --更靠前明细计算取的统一
      V_STR := GET_AR_DATETYPE_DETAIL(IN_PERSONID,DATE_ROW.DDATE_STR,IN_CPNY_ID) ;
      IF V_STR IN ('1440','1442','90000425') THEN
        v_days := v_days + 1 ;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '应出勤天数报错');
        v_days := 0;
    END;

  END LOOP;

  IF v_days = 27 THEN v_days := 24; END IF;

  SELECT COUNT(1) INTO V_LEFT
   FROM HR_EMPLOYEE HR
    WHERE HR.PERSON_ID = IN_PERSONID
     AND TO_CHAR(HR.DATE_LEFT, 'YYYY/MM/DD') BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE;

   IF V_LEFT = 0 THEN v_days := 26; END IF;

  RETURN v_days;
END GET_AR_WORK_SCHEDULE_DAYS;
/

