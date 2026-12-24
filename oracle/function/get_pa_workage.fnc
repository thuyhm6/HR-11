CREATE OR REPLACE FUNCTION "GET_PA_WORKAGE" (IN_CPNY_ID  IN VARCHAR2,
                                          IN_PAY_DATE  IN VARCHAR2,
                                          IN_PERSONID IN VARCHAR2)
  RETURN number IS
  V_WORKAGE number;

BEGIN
  -- 取工作年限（按照入社日期）
  BEGIN
    select NVL(TRUNC(MONTHS_BETWEEN(DECODE(E.DATE_LEFT,
                                          NULL,
                                          TO_DATE(IN_PAY_DATE,'yyyy/mm/dd'),
                                          E.DATE_LEFT),
                                   E.DATE_STARTED) / 12),
               0)
      INTO V_WORKAGE
      FROM HR_EMPLOYEE E
     WHERE E.PERSON_ID = IN_PERSONID
       AND E.CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_WORKAGE := 0;
  END;

  /*IF V_WORKAGE > 12 THEN
    V_WORKAGE := 12;
  END IF;*/

  RETURN V_WORKAGE; --返回年

END GET_PA_WORKAGE;
/

