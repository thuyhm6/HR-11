CREATE OR REPLACE FUNCTION "GET_LAST_ADJUST_SALARY" (IN_CPNY_ID  IN VARCHAR2,
                                                  IN_PAMONTH  IN VARCHAR2,
                                                  IN_PERSONID IN VARCHAR2,
                                                  IN_FLAG     VARCHAR2)
  RETURN NUMBER Is
  V_RETURN     NUMBER;
  V_PSTR       VARCHAR2(2000);
  V_TABLE_NAME VARCHAR2(30) := 'PA_SUMMARY_' || UPPER(IN_CPNY_ID);
BEGIN
  BEGIN
    EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
    IF IN_FLAG = 'AROTHER' THEN
      --上月考勤扣款合计-追溯后的考勤扣款合计
      V_PSTR := ' SELECT  NVL(PHC.AR_DEDUCT_TOTAL,0) - NVL(T.AR_DEDUCT_TOTAL,0)  ' ||
                'FROM T_PA_RE_LAST_AR T,  ' || V_TABLE_NAME || ' PHC ' ||
                'WHERE T.PA_MONTH = PHC.PA_MONTH AND T.PERSON_ID = PHC.PERSON_ID' ||
                ' AND T.PA_MONTH = :1 AND T.PERSON_ID = :2';
    ELSIF IN_FLAG = 'OT' THEN
      --追溯后的加班费合计-上月加班费合计
      V_PSTR := ' SELECT  NVL(T.OT_FEE_TOTAL,0) - NVL(PHC.OT_FEE_TOTAL,0)  ' ||
                'FROM T_PA_RE_LAST_AR T,  ' || V_TABLE_NAME || ' PHC ' ||
                'WHERE T.PA_MONTH = PHC.PA_MONTH AND T.PERSON_ID = PHC.PERSON_ID' ||
                ' AND T.PA_MONTH = :1 AND T.PERSON_ID = :2';
    END IF;
    DBMS_OUTPUT.PUT_LINE(V_PSTR);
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

