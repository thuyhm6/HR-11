CREATE OR REPLACE FUNCTION "GET_MIDDLE_VALUE" (V_MAX   IN NUMBER,
                                            V_MIN   IN NUMBER,
                                            V_VALUE IN NUMBER)
  RETURN NUMBER IS
  V_RETURN NUMBER;
BEGIN
  --按照上下限取中间值,标准为不超过上下限
  IF V_VALUE >= V_MAX THEN
    V_RETURN := V_MAX;
  ELSIF V_VALUE <= V_MIN THEN
    V_RETURN := V_MIN;
  ELSE
    V_RETURN := V_VALUE;
  END IF;

  RETURN V_RETURN;
END;
/

