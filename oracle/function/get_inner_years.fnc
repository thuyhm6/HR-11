CREATE OR REPLACE FUNCTION "GET_INNER_YEARS" (in_empid VARCHAR2)
   RETURN VARCHAR2
IS
   v_years   number;

/******************************************************************************
   NAME    :    -- GET_INNER_YEARS
   PURPOSE :    -- 依据传入的工号获取社内工龄
   Author  :    -- lxj
   CreateDate : -- 2014-11-27
******************************************************************************/
BEGIN
   BEGIN
      SELECT ROUND(MONTHS_BETWEEN(SYSDATE, A.DATE_STARTED) / 12, 2)
        INTO v_years
        FROM HR_EMPLOYEE A
       WHERE A.Empid = in_empid;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_years := 0;
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_years;
END GET_INNER_YEARS;
/

