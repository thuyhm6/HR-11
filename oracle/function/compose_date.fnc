CREATE OR REPLACE FUNCTION "COMPOSE_DATE" (V_DATE IN DATE, V_TIME IN VARCHAR2) RETURN DATE IS
    val date;
  BEGIN
    val := to_date(to_char(V_DATE, 'yyyy-mm-dd') || ' ' || V_TIME,
                   'YYYY-MM-DD HH24:MI');
    RETURN val;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN SYSDATE;
  END COMPOSE_DATE;
/

