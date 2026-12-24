CREATE OR REPLACE FUNCTION Ar_Get_NIGHT_WORK_DAYS1(
                                                   -- in_ar_month_str VARCHAR2,--20160804
                                                   in_ar_start_date VARCHAR2,
                                                   in_ar_end_date   VARCHAR2,
                                                   in_empid         varchar2)
  RETURN NUMBER IS
  var_work_days NUMBER := 0;
  var_startday  DATE;
  var_endday    DATE;
  /******************************************************************************
     NAME:       Ar_Get_No_Attend_Days
     PURPOSE:    取得公司日历天数,统计一个月一共有多少天自然日


     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        10/11/2016  wl               1. Created this function.

     NOTES:
  ******************************************************************************/
BEGIN

  -- var_startday := GET_AR_START_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  --    var_endday   := GET_AR_END_DATE(in_ar_month_str,in_cpny_id,'' ) ;

  --spc没有考勤月了，改为 考勤开始日期和考勤结束日期了，20160804
  var_startday := to_date(in_ar_start_date, 'yyyy/mm/dd');
  var_endday   := to_date(in_ar_end_date, 'yyyy/mm/dd');

  BEGIN
    select count(*)
      into var_work_days
      from ar_detail_spc_sh
     where to_time >
           to_date(ar_date_str || ' 22:00:00', 'yyyy-mm-dd hh24:mi:ss')
       and to_time <=
           to_date(ar_date_str || ' 23:59:59', 'yyyy-mm-dd hh24:mi:ss')
       and PERSON_ID = in_empid
       and to_date(ar_date_str, 'yyyy-mm-dd') >= var_startday
       AND to_date(ar_date_str, 'yyyy-mm-dd') <= var_endday;
  EXCEPTION
    WHEN OTHERS THEN
      var_work_days := 0;
  END;
  RETURN var_work_days;
END Ar_Get_NIGHT_WORK_DAYS1;
/

