CREATE OR REPLACE FUNCTION Ar_Get_No_Attend_Days_Perm (
                                             -- in_ar_month_str VARCHAR2,
                                              in_ar_start_date VARCHAR2,
                                             in_ar_end_date VARCHAR2,
                                              in_cpny_id   varchar2,
                                              in_person_id varchar2,
                                              in_date_start date,in_date_left date )
   RETURN NUMBER
IS
   var_scheduled_days_start NUMBER:=0;
   var_scheduled_days_end NUMBER:=0;
   var_scheduled_days NUMBER:=0;
   var_startday   DATE;
   var_endday   DATE;
/******************************************************************************
   NAME:       Ar_Get_No_Attend_Days_Perm
   PURPOSE:    取得正式未出勤天数,统计一个月没有出勤的天数用于入离职


   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        25/07/2016  chenchao       1. Created this function.

   NOTES:
******************************************************************************/
BEGIN

 -- var_startday := GET_AR_START_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  --    var_endday   := GET_AR_END_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  
  --spc没有考勤月了，改为 考勤开始日期和考勤结束日期了，20160804
  var_startday := to_date(in_ar_start_date,'yyyy/mm/dd') ;
   var_endday   := to_date(in_ar_end_date,'yyyy/mm/dd') ;

if ( in_date_start>var_startday and
  ar_get_daily_status( in_person_id ,to_char(in_date_start,'yyyy/mm/dd'),in_cpny_id)  IN ('在职','实习') ) then--入职日期在月开始日期之后，并且入职当天的状态是在职 或实习，20160728

   BEGIN

              SELECT COUNT(AC.TYPEID)
              INTO var_scheduled_days_start
              FROM AR_CALENDER AC
              WHERE
              ac.cpny_id=in_cpny_id
              and AC.DDATE >= var_startday
              AND AC.DDATE <= var_endday
              and ( AC.DDATE < in_date_start
                    )
              AND AC.TYPEID  in ('1440') ;
      EXCEPTION
      WHEN OTHERS
      THEN
         var_scheduled_days_start := 0;
   END;
 end if;

 if (  in_date_left<var_endday and
 ar_get_daily_status( in_person_id ,to_char(in_date_left,'yyyy/mm/dd'),in_cpny_id)  IN ('在职','实习')) then--离职当天有工资,20160725

   BEGIN

              SELECT COUNT(AC.TYPEID)
              INTO var_scheduled_days_end
              FROM AR_CALENDER AC
              WHERE
              ac.cpny_id=in_cpny_id
              and AC.DDATE >= var_startday
              AND AC.DDATE <= var_endday
              and (
               AC.DDATE > NVL(in_date_left,TO_DATE('99991231','YYYYMMDD')))--离职当天有工资,20160725
              AND AC.TYPEID  in ('1440') ;
      EXCEPTION
      WHEN OTHERS
      THEN
         var_scheduled_days_end := 0;
   END;
 end if;
 var_scheduled_days:=var_scheduled_days_start+var_scheduled_days_end;
   RETURN var_scheduled_days ;
END Ar_Get_No_Attend_Days_Perm ;
/

