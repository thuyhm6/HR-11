CREATE OR REPLACE FUNCTION "GET_DUTY_MONEY" (IN_CPNY_ID    IN VARCHAR2,
                                          IN_PERSONID   IN VARCHAR2,
                                          IN_DUTY_NO    IN VARCHAR2,
                                          IN_DEPTNO     IN VARCHAR2,
                                          IN_START_DATE IN VARCHAR2,
                                          IN_END_DATE   IN VARCHAR2,
                                          IN_FIRST_DATE IN DATE, --考勤周期开始日期
                                          IN_LAST_DATE  IN DATE) --考勤周期结束日期
 RETURN NUMBER IS
  V_RETURN     NUMBER := 0;
  V_RATE       NUMBER := 1;
  V_STD        NUMBER;
  V_PSTR       VARCHAR2(2000);
  V_TABLE_NAME VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID);
  V_ON_DAYS    NUMBER; --出勤天数
BEGIN
  /*
    BEGIN
      --取职责津贴标准（按照部门、职责别）
      SELECT T.POSITION_ALLOWANCE
        INTO V_STD
        FROM HR_ALLOWANCE_GROUP T
       WHERE T.CPNY_NAME = IN_CPNY_ID
         AND T.DEPT_ID = IN_DEPTNO
         AND T.DUTY_ALLOWANCE = IN_DUTY_NO
         AND T.ACTIVITY = 1
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_STD := 0;
    END;
    IF V_STD = 0 THEN
      BEGIN
        --取职责津贴标准（职责别）
        SELECT T.POSITION_ALLOWANCE
          INTO V_STD
          FROM HR_ALLOWANCE_GROUP T
         WHERE T.CPNY_NAME = IN_CPNY_ID
           AND T.DUTY_ALLOWANCE = IN_DUTY_NO
           AND T.ACTIVITY = 1
           AND ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_STD := 0;
      END;
    END IF;
  */
  --职责津贴标准
  V_STD := GET_DUTY_STD(IN_CPNY_ID, IN_DEPTNO, IN_DUTY_NO);

  BEGIN
    --EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
    V_PSTR := ' SELECT COUNT(DISTINCT T.AR_DATE_STR) FROM ' || V_TABLE_NAME ||
              ' T WHERE T.PERSON_ID = :1 ' ||
              ' AND T.AR_DATE_STR BETWEEN :2 AND :3 ' ||
              ' AND T.ITEM_NO IN (1440,1442)';
    --应出勤天数
    --' AND T.ITEM_NO NOT IN (141440,141443,141464,141454)';
    --实际出勤标准：当天无休息，旷工，病假，事假
    --DBMS_OUTPUT.PUT_LINE(V_PSTR);
    EXECUTE IMMEDIATE V_PSTR
      INTO V_ON_DAYS
      USING IN_PERSONID, IN_START_DATE, IN_END_DATE;
    --EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  EXCEPTION
    WHEN OTHERS THEN
      V_ON_DAYS := 0;
  END;

  --获取个人别职责津贴支付比例
  BEGIN
    SELECT NVL(T.PERCENT_ALLOWANCE, 100) / 100
      INTO V_RATE
      FROM HR_ALLOWANCE T
     WHERE TO_DATE(IN_END_DATE, 'YYYY-MM-DD') BETWEEN
          --TO_DATE(T.CHANGE_DATE, 'YYYY-MM-DD') AND
          --ADD_MONTHS(TO_DATE(T.CHANGE_DATE, 'YYYY-MM-DD') - 1,
           T.CHANGE_DATE AND
           ADD_MONTHS(T.CHANGE_DATE - 1, NVL(VALID_MONTH, 0))
       AND T.ACTIVITY = 1
       AND T.PERSON_ID = IN_PERSONID
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RATE := 1;
  END;

  --当月周期内无变化，取当前标准*比例
  IF TO_DATE(IN_START_DATE, 'YYYY-MM-DD') = IN_FIRST_DATE AND
     TO_DATE(IN_END_DATE, 'YYYY-MM-DD') = IN_LAST_DATE THEN
    V_RETURN := ROUND(V_STD * V_RATE, 2);
  ELSE
    --职责津贴 = 标准*出勤天数/21.75（如果大于标准，取标准）
    IF ROUND(V_STD * V_ON_DAYS * V_RATE / 21.75, 2) > V_STD THEN
      V_RETURN := V_STD;
    ELSE
      V_RETURN := ROUND(V_STD * V_ON_DAYS * V_RATE / 21.75, 2);
    END IF;
  END IF;

  RETURN V_RETURN;
EXCEPTION
  WHEN OTHERS THEN
    RETURN 0;
END GET_DUTY_MONEY;
/

