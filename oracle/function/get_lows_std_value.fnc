CREATE OR REPLACE FUNCTION "GET_LOWS_STD_VALUE" (P_MONTH       IN VARCHAR2,
                                              P_CPNY_ID     IN VARCHAR2,
                                              P_INSRAREA_ID IN VARCHAR2,
                                              P_FLAG        IN VARCHAR2)
  RETURN NUMBER IS

  -- 取最低工资标准中的保险上下限，P_FLAG：MAX,MIN

  RETURN_SALARY NUMBER;
BEGIN

  SELECT DECODE(P_FLAG,
                'MIN',
                pa_low_salary_unpromo.PQD_ZUIXIAOJISHU,
                'MAX',
                pa_low_salary_unpromo.PQD_ZUIDAJISHU,
                'MINPAY',
                pa_low_salary_unpromo.PQD_ZUIDIGONGZI,
                0)
    INTO RETURN_SALARY
    FROM pa_low_salary_unpromo
   WHERE pa_low_salary_unpromo.PQD_FAREN = P_CPNY_ID
     AND pa_low_salary_unpromo.PQD_FULIDIQU = P_INSRAREA_ID
     AND SUBSTR(P_MONTH, 1, 4) = pa_low_salary_unpromo.PQD_NIANDU
     AND ROWNUM = 1;

  RETURN RETURN_SALARY;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 0;
  WHEN OTHERS THEN
    RETURN 0;

END;
/

