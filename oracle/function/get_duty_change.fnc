CREATE OR REPLACE FUNCTION "GET_DUTY_CHANGE" (V_AR_MONTH  VARCHAR2,
                                           V_CPNY_ID   VARCHAR2,
                                           V_PERSON_ID VARCHAR2)
  RETURN NUMBER IS
  V_DUTY NUMBER(10);

BEGIN

     BEGIN
     select COUNT(DISTINCT NVL(DUTY_NO, 'A'))
       INTO V_DUTY
    from hr_emp_history_status
   where AR_MONTH = V_AR_MONTH
     AND CPNY_ID = V_CPNY_ID
     AND PERSON_ID = V_PERSON_ID;

      EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         V_DUTY:= 1;
      WHEN OTHERS
      THEN
         RAISE;

     V_DUTY :=1;

     END;



     RETURN V_DUTY;

END;
/

