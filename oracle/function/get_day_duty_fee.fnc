CREATE OR REPLACE FUNCTION "GET_DAY_DUTY_FEE" (IN_CPNY_ID  IN VARCHAR2,
                                            IN_PERSONID IN VARCHAR2,
                                            IN_DAY      IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN NUMBER;
  V_FEE    NUMBER;
  V_RATE   NUMBER;
BEGIN
  --取日  职责津贴（含比例）
  BEGIN
    SELECT NVL(T.ALLOWANCE, 0),
           CASE
             WHEN TO_DATE(IN_DAY, 'YYYY-MM-DD') <= T.PERCENT_END_DATE THEN
              NVL(T.PERCENT_ALLOWANCE, 1)
             ELSE
              1
           END
      INTO V_FEE, V_RATE
      FROM HR_EMP_EXP_DAYS T
     WHERE T.PERSON_ID = IN_PERSONID
       AND T.CPNY_ID = IN_CPNY_ID
       AND TO_DATE(IN_DAY, 'YYYY-MM-DD') BETWEEN T.START_DATE AND
           T.END_DATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_FEE  := 0;
      V_RATE := 1;
  END;

  V_RETURN := ROUND(V_FEE * V_RATE, 2);

  RETURN V_RETURN;
END;
/

