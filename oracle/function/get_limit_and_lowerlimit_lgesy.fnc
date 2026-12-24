CREATE OR REPLACE FUNCTION "GET_LIMIT_AND_LOWERLIMIT_LGESY" (LIMIT_NUM       IN NUMBER, --上限
                                                          LOWER_LIMIT_NUM IN NUMBER,
                                                          RAW_NUM         IN NUMBER) --下限，比较值
 RETURN NUMBER IS
  V_RETURN NUMBER;

BEGIN
  BEGIN
    IF RAW_NUM > LIMIT_NUM THEN
      V_RETURN := LIMIT_NUM;
    ELSIF RAW_NUM < LOWER_LIMIT_NUM THEN
      V_RETURN := LOWER_LIMIT_NUM;
    ELSE
      V_RETURN := RAW_NUM;
    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  RETURN V_RETURN;
END;
/

