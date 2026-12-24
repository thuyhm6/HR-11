CREATE OR REPLACE FUNCTION "GET_DAILY_STATUS"(in_date_str  VARCHAR2,
                                              in_cpny_id   VARCHAR2,
                                              in_person_id VARCHAR2)
  RETURN NUMBER IS
  v_month_str VARCHAR2(30);
  V_STAT_NO   VARCHAR2(30);
  v_status    NUMBER;
  /******************************************************************************
     NAME    :    -- GET_DAILY_STATUS
     PURPOSE :    -- 依据法人参数,得到考勤月的日考勤锁定状态
     IMPUT   :    -- in_date_str 考勤日,  IN_CPNY_ID 公司ID
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2011-12-29 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  /*BEGIN
    V_STAT_NO := GET_AR_STATNO_DAILY(in_person_id, in_cpny_id, in_date_str); --STAT_NO  GET_AR_STATNO(in_person_id, in_cpny_id)
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_STAT_NO := '';
    WHEN OTHERS THEN
      V_STAT_NO := '';
  END;
  --     DBMS_OUTPUT.PUT_LINE('in_person_id='||  in_person_id);
  --   DBMS_OUTPUT.PUT_LINE('V_STAT_NO='||  V_STAT_NO);
  BEGIN
    v_month_str := GET_AR_MONTH_LGE(TO_DATE(in_date_str, 'YYYY/MM/DD'),
                                    in_cpny_id,
                                    V_STAT_NO);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_month_str := 0;
    WHEN OTHERS THEN
      v_month_str := 0;
  END;

  --- get_ar_month(TO_DATE(in_date_str,'YYYY/MM/DD'), in_cpny_id, V_STAT_NO);
  --   DBMS_OUTPUT.PUT_LINE('v_month_str ='||  v_month_str);

  BEGIN
    SELECT ATT_MO_LOCK_FLAG
      INTO v_status
      FROM PA_PROGRESS
     WHERE PA_MONTH_STR = v_month_str
       AND STAT_NO = V_STAT_NO
       AND cpny_id = in_cpny_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_status := 0;
    WHEN OTHERS THEN
      v_status := 0;
  END;
  RETURN v_status;*/
  
  BEGIN
  SELECT NVL(MAX(PPS.AR_LOCK_FLAG), 0) AR_LOCK_FLAG --0未锁定1已锁定
      INTO v_status
      FROM PA_PAY_SCHEDULE PPS
     WHERE PPS.CPNY_ID = IN_CPNY_ID
       AND PPS.SALARY_DISTIN_NO = 14015882
       AND in_date_str BETWEEN TO_CHAR(PPS.AR_START_DATE, 'YYYY/MM/DD') AND
           TO_CHAR(PPS.AR_END_DATE, 'YYYY/MM/DD')
       AND PPS.ACTIVITY = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_status := 0;
    WHEN OTHERS THEN
      v_status := 0;
  END;
  RETURN v_status;
  
END get_daily_status;
/

