CREATE OR REPLACE FUNCTION "HR_GET_STANDARD" (in_month  IN number,
                                             IN_CPNYID IN VARCHAR2)
  RETURN number IS
  out_workstandard number;

BEGIN
  -- ？到？前？工的？工？？
  BEGIN
    SELECT t.vac_day_cnt
      INTO out_workstandard
      FROM ar_vac_master t
     WHERE in_month >= t.strt_month
       and in_month < t.end_month
       AND T.CPNY_ID = IN_CPNYID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      out_workstandard := 0;
  END;

  RETURN out_workstandard;

END HR_GET_STANDARD;
/

