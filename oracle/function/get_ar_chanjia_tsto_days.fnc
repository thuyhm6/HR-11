CREATE OR REPLACE FUNCTION "GET_AR_CHANJIA_TSTO_DAYS" ( IN_PAY_DATE     IN VARCHAR2,
                                                       IN_PERSONID   VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --当月产假天数
  V_STR            VARCHAR2(2000);

  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
  -- 公司日历游标
BEGIN
  BEGIN
    SELECT COUNT(ADTA.PK_NO)*8 INTO v_days
    FROM AR_DETAIL_TSTO_APPLY ADTA
    WHERE ADTA.PERSON_ID = IN_PERSONID
    AND ADTA.AR_MONTH_STR = TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAY_DATE,'YYYY/MM/DD'),1),'YYYYMM')
    AND ADTA.ACTIVITY = 1
    AND ADTA.ITEM_NO = 141461;
  EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            v_days := 0;
      END;

  RETURN v_days;
END GET_AR_CHANJIA_TSTO_DAYS;
/

