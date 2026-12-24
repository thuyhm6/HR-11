CREATE OR REPLACE FUNCTION "AR_GET_ENDDATE" (in_ar_month_str VARCHAR2)
   RETURN DATE
IS
   var_endday   DATE;
/******************************************************************************
   NAME:       AR_GET_ENDDATE
   PURPOSE:    ????????????????????

   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        03/04/2006   Pennix       1. Created this function.

   NOTES:

   Automatically available Auto Replace Keywords:
      Object Name:     AR_GET_ENDDATE
      Sysdate:         03/04/2006
      Date and Time:   03/04/2006, 17:02:50, and 03/04/2006 17:02:50
      Username:        Pennix (set in TOAD Options, Procedure Editor)
      Table Name:       (set in the "New PL/SQL Object" dialog)

******************************************************************************/
BEGIN
   BEGIN
      SELECT TO_DATE (in_ar_month_str || TO_CHAR (end_day, '09'), 'YYYYMMDD')
        INTO var_endday
        FROM ar_statistic_date
       WHERE TO_DATE (in_ar_month_str || TO_CHAR (end_day, '09'), 'YYYYMMDD')
                BETWEEN valid_date_from
                    AND valid_date_to
         AND ROWNUM < 2;
   EXCEPTION
      WHEN OTHERS
      THEN
         var_endday :=
             ADD_MONTHS (TO_DATE (in_ar_month_str || '01', 'YYYYMMDD'), 1)
             - 1;
   END;

   RETURN var_endday;
END ar_get_enddate;
/

