CREATE OR REPLACE FUNCTION "GET_PA_MAP_VALUE" (IN_CPNY_ID IN VARCHAR2,
                                            IN_PAMONTH IN VARCHAR2,
                                            IN_EMPID   IN VARCHAR2,
                                            IN_PAY_CD  IN VARCHAR2,
                                            IN_FLAG    IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN NUMBER;
BEGIN

  /*************************************************************************************************
  DATA_CHECK_PAY_HIST： 1.0数据检查表
  PAY_PAY_HIST： 2.0数据表
  **************************************************************************************************/

  BEGIN
    IF IN_FLAG = '1' THEN
      SELECT NVL(SUM(T.PAYMNT_AMT), 0)
        INTO V_RETURN
        FROM DATA_CHECK_PAY_HIST T
       WHERE T.SUBSD_CD = IN_CPNY_ID
         AND T.PAYMNT_MON = IN_PAMONTH
         AND T.EMPNO = IN_EMPID
         AND T.PAY_CD = IN_PAY_CD;
    ELSIF IN_FLAG = '2' THEN
      SELECT NVL(SUM(T.PAYMNT_AMT), 0)
        INTO V_RETURN
        FROM PAY_PAY_HIST T
       WHERE T.SUBSD_CD = IN_CPNY_ID
         AND T.PAYMNT_MON = IN_PAMONTH
         AND T.EMPNO = IN_EMPID
         AND T.PAY_CD = IN_PAY_CD;
    ELSE
      V_RETURN := 0;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
END;
/

