CREATE OR REPLACE FUNCTION "HR_GET_WORKMONTH_NOW" (in_empid IN VARCHAR2,in_month IN VARCHAR2 ,
                  cpnyid IN VARCHAR2)
   RETURN number
IS
     out_workmonth   number ;

BEGIN
-- ？到？前？工的？工？？
   BEGIN
    SELECT round((to_date(in_month||'20','yyyymmdd')-hr_employee.date_started)/365*12,2)
    --3.0是END_PRACTICE_DATE,5.0有一个end_probation_date
           INTO out_workmonth
           FROM hr_employee
          WHERE hr_employee.PERSON_ID = in_empid
          AND hr_employee.cpny_id=cpnyid;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
          out_workmonth := 0;
    END;

      RETURN out_workmonth;

END HR_GET_WORKMONTH_NOW;
/

