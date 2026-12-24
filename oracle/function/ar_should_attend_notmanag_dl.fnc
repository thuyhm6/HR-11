CREATE OR REPLACE FUNCTION AR_SHOULD_ATTEND_NOTMANAG_DL (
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
   NAME:       AR_SHOULD_ATTEND_MANAGER_DL
   PURPOSE:    取得大连 职群 不是管理职 的人，应出勤天数：月天数-4


   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        26/09/2016  chenchao       1. Created this function.

   NOTES:
******************************************************************************/
BEGIN

 -- var_startday := GET_AR_START_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  --    var_endday   := GET_AR_END_DATE(in_ar_month_str,in_cpny_id,'' ) ;

  --spc没有考勤月了，改为 考勤开始日期和考勤结束日期了，20160804
  var_startday := to_date(in_ar_start_date,'yyyy/mm/dd') ;
   var_endday   := to_date(in_ar_end_date,'yyyy/mm/dd') ;



   BEGIN

              SELECT COUNT(AC.TYPEID)
              INTO var_scheduled_days
              FROM AR_CALENDER AC
              WHERE
              ac.cpny_id=in_cpny_id
              and AC.DDATE >= var_startday
              AND AC.DDATE <= var_endday
              --and AC.TYPEID <> 1442
               ;
      EXCEPTION
      WHEN OTHERS
      THEN
         var_scheduled_days := 0;
   END;
   if var_scheduled_days>4 then

      var_scheduled_days := var_scheduled_days-4;
   end if;

   RETURN var_scheduled_days ;
END AR_SHOULD_ATTEND_NOTMANAG_DL ;
/

