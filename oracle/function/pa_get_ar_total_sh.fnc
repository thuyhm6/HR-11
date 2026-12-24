CREATE OR REPLACE FUNCTION PA_GET_AR_TOTAL_SH(in_ar_start_date VARCHAR2,
                                              in_ar_end_date   VARCHAR2,
                                              in_empid         VARCHAR2,
                                              in_cpny_id       varchar2)
  RETURN NUMBER IS
  var_temp   NUMBER := 0;
  var_shij   NUMBER := 0;
  var_sick   NUMBER := 0;
  var_kuangg NUMBER := 0;

  /******************************************************************************
     NAME:       PA_GET_AR_TOTAL_NJ
     PURPOSE:    查员工一年内的事假累计是否超过15天，病假天数超过30天
                 旷工3天以上者

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        11/11/2016  wl              1. Created this function.

     NOTES:
  ******************************************************************************/
BEGIN

  BEGIN

    SELECT SUM( PERMANENT_PERSONAL_LEAVE +  PROBATION_PERSONAL_LEAVE )
      INTO var_shij
      FROM AR_SUMMARY_SPC_SH
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD')

       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD');

    SELECT SUM( PERMANENT_SICK_LEAVE + PROBATION_SICK_LEAVE )
      INTO var_sick
      FROM AR_SUMMARY_SPC_SH
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD')
       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD');

    SELECT SUM(PERMANENT_TOTAL_ABSENT_MIN + PROBATION_TOTAL_ABSENT_MIN)
      INTO var_kuangg
      FROM AR_SUMMARY_SPC_SH
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD')
       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD') - 354 AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD');

  EXCEPTION
    WHEN no_data_found THEN
      var_shij := 0;

      var_sick   := 0;
      var_kuangg := 0;
  END;

  IF var_shij >= 120 then
    var_temp := 1;
  END IF;
  IF var_sick >= 240 then
    var_temp := 1;
  END IF;
  IF var_kuangg >= 3 then
    var_temp := 1;
  END IF;
  RETURN var_temp;
END PA_GET_AR_TOTAL_SH;
/

