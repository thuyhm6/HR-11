CREATE OR REPLACE FUNCTION Ar_Get_Total_Calender_Days (
                                             -- in_ar_month_str VARCHAR2,--20160804
                                             in_ar_start_date VARCHAR2,
                                             in_ar_end_date VARCHAR2,
                                              in_cpny_id   varchar2)
   RETURN NUMBER
IS
   var_scheduled_days NUMBER:=0;
   var_startday   DATE;
   var_endday   DATE;
/******************************************************************************
   NAME:       Ar_Get_Total_Calender_Days
   PURPOSE:    取得 日历天数，指的是总天数


   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        25/07/2016  Esprince       1. Created this function.

   NOTES:
******************************************************************************/
BEGIN

 -- var_startday := GET_AR_START_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  --    var_endday   := GET_AR_END_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  
  --spc没有考勤月了，改为 考勤开始日期和考勤结束日期了，20160804
  var_startday := to_date(in_ar_start_date,'yyyy/mm/dd') ;
   var_endday   := to_date(in_ar_end_date,'yyyy/mm/dd') ;


   BEGIN

              SELECT count(1)
              INTO var_scheduled_days
              FROM AR_CALENDER AC
              WHERE
              ac.cpny_id=in_cpny_id
              and AC.DDATE >= var_startday
              AND AC.DDATE <= var_endday
               ;
      EXCEPTION
      WHEN OTHERS
      THEN
         var_scheduled_days := 0;
   END;

   RETURN var_scheduled_days ;
END Ar_Get_Total_Calender_Days ;
/

