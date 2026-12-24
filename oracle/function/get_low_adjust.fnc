CREATE OR REPLACE FUNCTION "GET_LOW_ADJUST" (IN_CPNY_ID  IN VARCHAR2,
                                          IN_PAMONTH  IN VARCHAR2,
                                          IN_PERSONID IN VARCHAR2,
                                          IN_FLAG     IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN NUMBER;
BEGIN

  BEGIN
    IF IN_FLAG = 'SH' THEN
      SELECT NVL(SUM(NVL(T.ADJUST_AFT, 0)), 0)
        INTO V_RETURN
        FROM pa_low_adjust T
       WHERE T.PERSON_ID = IN_PERSONID
         AND T.CPNY_ID = IN_CPNY_ID
         AND T.PA_MONTH = IN_PAMONTH
         AND T.PQD_QUFEN = 'SH';
    ELSIF IN_FLAG = 'SQ' THEN
      SELECT NVL(SUM(NVL(T.ADJUST_AFT, 0)), 0)
        INTO V_RETURN
        FROM pa_low_adjust T
       WHERE T.PERSON_ID = IN_PERSONID
         AND T.CPNY_ID = IN_CPNY_ID
         AND T.PA_MONTH = IN_PAMONTH
         AND T.PQD_QUFEN = 'SQ';
    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
END;
/

