CREATE OR REPLACE FUNCTION PA_GET_BONUS_BASE_SH(in_ar_end_date   VARCHAR2,
                                              in_empid         VARCHAR2,
                                              in_cpny_id       varchar2)
  RETURN NUMBER IS
  var_temp NUMBER := 0;

  /******************************************************************************
     NAME:       PA_GET_BONUS_BASE_SH
     PURPOSE:    取员工12月的基本工资+基本津贴


     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        11/11/2016  wl              1. Created this function.

     NOTES:
  ******************************************************************************/
BEGIN

  BEGIN

    SELECT BASE_SALARY + BASE_SUBSIDY
      INTO var_temp
      FROM PA_SUMMARY_SPC_SH
     WHERE EMPID = in_empid
       AND SUBSTR(PAY_DATE,0,7) = SUBSTR(in_ar_end_date,0,4)||'-01';

  EXCEPTION
    WHEN no_data_found THEN
      var_temp := 0;
  END;
  RETURN var_temp;
END PA_GET_BONUS_BASE_SH;
/

