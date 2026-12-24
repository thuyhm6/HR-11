CREATE OR REPLACE FUNCTION pa_bonus_attend_flag_nj (
                                             in_ar_end_date VARCHAR2,
                                             in_person_id  varchar2,
                                             in_cpny_id   varchar2 )
   RETURN NUMBER
IS
   var_attend_flag NUMBER:=0;
   var_total_sick_h   number:=0;
   var_total_shijia_h number:=0;
   var_unpaid_days    number:=0;
   var_punish_counts  number:=0;


/******************************************************************************
   NAME:       pa_bonus_attend_flag_nj
   PURPOSE:   南京法人的年终奖： 6月算一次，12月算一次；
6月的那次，判断条件为：
   (1)到6月底满1年 且 7月25日前在职
  (2) 前一年7月到该年6月底 ，病假天数+停薪留职天数小于30日，事假天数小于15日，惩戒法令小于2次;
12月的那次，判断条件为：
   (1)到12月底满1年 且 次年1月25日前在职
  (2) 该年1月到该年12月底 ，病假天数+停薪留职天数小于30日，事假天数小于15日，惩戒法令小于2次;

   该函数是判断 第二个 条件 的：
   即  考勤结束日期之前一年内
     病假天数+停薪留职天数小于30日，
     事假天数小于15日，
     惩戒法令小于2次

   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        20/08/2016  chenchao       1. Created this function.

   NOTES:
******************************************************************************/
BEGIN



   BEGIN

              SELECT sum(ac.TOTAL_SICK_HOURS),sum(ac.TOTAL_PERSONAL_LEAVE )
              INTO  var_total_sick_h, var_total_shijia_h
              FROM ar_summary_spc_nj AC
              WHERE
              ac.cpny_id=in_cpny_id
              and AC.Person_Id = in_person_id
              AND AC.AR_END_DATE
              between add_months(to_date(in_ar_end_date,'yyyy/mm/dd'),-11) --考勤结束日期之前的12个月内
                and  to_date(in_ar_end_date,'yyyy/mm/dd')
               ;
      EXCEPTION
      WHEN no_data_found
      THEN
         var_total_sick_h:=0;
          var_total_shijia_h:=0;
   END;

 if var_total_shijia_h is not null and var_total_shijia_h<15*8 then --事假小于15天
      begin  --惩罚次数
         select count(1) into var_punish_counts
         from hr_punishment p
         where p.person_id=in_person_id
         and p.punish_date> add_months(to_date(ar_end_date,'yyyy/mm/dd'),-12)--考勤结束日期之前的12个月内
         and p.punish_date<=to_date(ar_end_date,'yyyy/mm/dd');
        EXCEPTION
        WHEN no_data_found
        THEN
           var_punish_counts:=0;
      end;

      if var_punish_counts is not null and var_punish_counts<2 then  --惩罚次数小于2次

          --停薪留职统计，统计 休职日内 公司日历的工作天数  123526  123350
              begin
                select
                from hr_experience_inside t 
                where t.person_id=in_person_id
                and t.trans_code=123526 --休职
                and to_date(t.start_date,'yyyy.mm.dd')<to_date(in_ar_end_date
               
              
              end;
              
              
              ------如何统计考勤结束日期之前1年内休职内 公司日历的工作天数?????????????????????
              
              --病假天数+停薪留职天数小于30日
              if (var_total_sick_h+var_unpaid_days*8)<30*8 then
              
                 var_attend_flag:=1;
              end if;
               

      end;

 end if;
 return var_attend_flag;
END pa_bonus_attend_flag_nj ;
/

