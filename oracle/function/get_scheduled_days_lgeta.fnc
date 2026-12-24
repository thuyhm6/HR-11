CREATE OR REPLACE FUNCTION "GET_SCHEDULED_DAYS_LGETA" (IN_CPNY_ID    IN VARCHAR2,
                                              IN_PERSONID   IN VARCHAR2,
                                              IN_START_DATE IN VARCHAR2,
                                              IN_END_DATE   IN VARCHAR2)
  RETURN NUMBER IS
  V_PSTR       VARCHAR2(2000);
  V_TABLE_NAME VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID);
  V_ON_DAYS    NUMBER; --出勤天数
BEGIN
  BEGIN


             V_PSTR := ' SELECT SUM(T.QUANTITY)/8 FROM ' || V_TABLE_NAME ||
              ' T WHERE T.PERSON_ID = :1 ' ||
              ' AND TO_DATE(T.AR_DATE_STR,''YYYY-MM-DD'') BETWEEN TO_DATE(:2,''YYYY-MM-DD'') AND TO_DATE(:3,''YYYY-MM-DD'') ' ||
              ' AND T.ITEM_NO IN (''141439'',''141469'',''141456'')' ||--正常出勤、出差、法定年假
              ' AND T.DATE_TYPE IN (1440)';
    --应出勤天数
    --DBMS_OUTPUT.PUT_LINE(V_PSTR);
    EXECUTE IMMEDIATE V_PSTR
      INTO V_ON_DAYS
      USING IN_PERSONID, IN_START_DATE, IN_END_DATE;
  EXCEPTION
    WHEN OTHERS THEN
      V_ON_DAYS := 0;
  END;

  RETURN V_ON_DAYS;
EXCEPTION
  WHEN OTHERS THEN
    RETURN 0;
END GET_SCHEDULED_DAYS_LGETA;
/

