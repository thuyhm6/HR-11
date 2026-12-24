CREATE OR REPLACE FUNCTION "GET_FIX_WH_OT" (IN_PAY_GRADE IN VARCHAR2,
                                         IN_PAY_STEP  IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN NUMBER;

BEGIN
  BEGIN
    SELECT DECODE(IN_PAY_GRADE || IN_PAY_STEP,
                  'AA0123',
                  32,
                  'AA0208',
                  32,
                  24)
      INTO V_RETURN
      FROM DUAL;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
END;
/

