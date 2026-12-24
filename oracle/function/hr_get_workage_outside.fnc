CREATE OR REPLACE FUNCTION "HR_GET_WORKAGE_OUTSIDE" (IN_EMPID IN VARCHAR2)
  RETURN VARCHAR2 IS
  OUT_WORKAGE number;

BEGIN
  -- ？到？前？工的？工？？ 和 ？群
  BEGIN
    select nvl(sum(round((t.end_date - t.start_date) / 365 * 12, 2)), 0)
      INTO OUT_WORKAGE
      from hr_work_experience t
     where t.PERSON_ID = IN_EMPID
       AND T.ACTIVITY = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_WORKAGE := 0;
  END;

  RETURN OUT_WORKAGE; --返回年

END HR_GET_WORKAGE_OUTSIDE;
/

