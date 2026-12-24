CREATE OR REPLACE FUNCTION "GET_LAST_HOUR_SALARY" (IN_CPNY_ID  IN VARCHAR2,
                                                IN_PAMONTH  IN VARCHAR2,
                                                IN_PERSONID IN VARCHAR2,
                                                IN_FLAG     NUMBER)
  RETURN NUMBER IS
  V_RETURN     NUMBER;
  V_PSTR       VARCHAR2(2000);
  V_TABLE_NAME VARCHAR2(30) := 'PA_SUMMARY_' || UPPER(IN_CPNY_ID);
BEGIN
  BEGIN
    EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
    IF IN_FLAG = 1 THEN
      --上月小时工资
      V_PSTR := ' SELECT NVL(HOUR_SALARY,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 2 THEN
      --上月试用小时工资
      V_PSTR := ' SELECT NVL(TRIAL_HOUR_SALARY,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 3 THEN
      --上月日工资
      V_PSTR := ' SELECT NVL(DAY_SALARY,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 4 THEN
      --上月试用日工资
      V_PSTR := ' SELECT NVL(TRIAL_DAYS_SALARY,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 5 THEN
      --上月应发工资
      V_PSTR := ' SELECT NVL(GROSS_PAY,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 6 THEN
      --上月病假日工资标准
      V_PSTR := ' SELECT NVL(B_SICK_STD,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 7 THEN
      --上月迟到早退总次数
      V_PSTR := ' SELECT NVL((SY_CHIDAO_YIXIA + SY_ZAOTUI_YIXIA + ZS_CHIDAO_YIXIA + ZS_ZAOTUI_YIXIA ) ,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 8 THEN
      --上月迟到早退扣减
      V_PSTR := ' SELECT NVL(EARLY_REDUCE ,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 9 THEN
      --上月交通/午餐补贴日标准
      V_PSTR := ' SELECT NVL(P_TRAFFIC_LUNCH_STD / GONGSI_YINGCHUQIN_DAYS ,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    ELSIF IN_FLAG = 10 THEN
      --上月最低工资标准
      V_PSTR := ' SELECT NVL(P_LOWER_WAGE ,0) FROM ' || V_TABLE_NAME ||
                ' WHERE PA_MONTH = :1 AND PERSON_ID = :2';
    END IF;
    --DBMS_OUTPUT.PUT_LINE(V_PSTR);
    EXECUTE IMMEDIATE V_PSTR
      INTO V_RETURN
      USING get_prior_pamonth(IN_PAMONTH), IN_PERSONID;

    EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  EXCEPTION
    WHEN OTHERS THEN
      V_RETURN := '0';
  END;
  RETURN V_RETURN;
END;
/

