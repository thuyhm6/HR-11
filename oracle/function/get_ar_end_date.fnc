CREATE OR REPLACE FUNCTION "GET_AR_END_DATE" (in_ar_month_str VARCHAR2, IN_CPNY_ID VARCHAR2, in_stat_no VARCHAR2)
   RETURN DATE
IS
   var_end_DATE                 DATE;
   var_START_DAY                  DATE ;
   var_END_DAY                    DATE ;
   var_month_year                 number;
   var_month_month                number;
   v_mod1                         number(4) ;
   v_mod2                         number(4) ;
   v_mod3                         number(4);
/******************************************************************************

   NAME    :    -- GET_AR_START_DATE
   PURPOSE :    -- 依据法人参数,得到考勤月的开始日期
   IMPUT   :    -- in_ar_month_str 考勤月,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- lufeng
   CreateDate : -- 2013-07-03 10:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
   Description:--此函数传入的考勤月份都是以考勤区间的结束月为基准
******************************************************************************/
BEGIN

   BEGIN
     SELECT TO_DATE(TO_CHAR(ADD_MONTHS(TO_DATE(in_ar_month_str ||
                                               A.START_DAY,
                                               'YYYYMMDD'),
                                       TO_NUMBER(A.END_MONTH_OFFSET) * -1),
                            'YYYYMMDD'),
                    'YYYYMMDD') START_DAY,
            TO_DATE(in_ar_month_str || A.END_DAY, 'YYYYMMDD') END_DAY
       INTO var_START_DAY, var_END_DAY
       FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
      WHERE A.STAT_NO = B.STAT_NO
        --AND A.STAT_NO = DECODE(IN_CPNY_ID,'TSTO','141436','217869')
        AND B.CPNY_ID = IN_CPNY_ID
        AND TO_DATE(in_ar_month_str, 'YYYYMM') BETWEEN B.START_DATE AND
            B.END_DATE
        AND ROWNUM = 1;
   EXCEPTION
      WHEN OTHERS
      THEN
      if in_ar_month_str is null then
          var_end_DATE := TO_DATE (to_char(sysdate,'yyyymm')|| '01', 'YYYYMMDD');
      else
        var_month_month:=substr(in_ar_month_str ,5,2 );
        if (var_month_month =  '02') then
           var_month_year:= to_number(substr(in_ar_month_str ,0,4 ));
           v_mod1 :=mod(var_month_year,4);
           v_mod2 :=mod(var_month_year,100);
           v_mod3 :=mod(var_month_year,400);
            if ((v_mod1=0 and v_mod2<>0) or v_mod3=0) then
               var_end_DATE := TO_DATE (in_ar_month_str || '29', 'YYYYMMDD');
            else
               var_end_DATE := TO_DATE (in_ar_month_str || '28', 'YYYYMMDD');
            end if;
        else
          if(var_month_month =  '01' or var_month_month =  '03' or var_month_month =  '05' or var_month_month =  '07' or var_month_month =  '08' or var_month_month =  '10' or var_month_month =  '12') then
             var_end_DATE := TO_DATE (in_ar_month_str || '31', 'YYYYMMDD');
          else
            var_end_DATE := TO_DATE (in_ar_month_str || '30', 'YYYYMMDD');
           end if;
         end if;
      end if;
   END;

   IF var_END_DAY IS NOT NULL AND var_START_DAY > var_END_DAY THEN
     var_end_DATE := TO_DATE (in_ar_month_str || '30', 'YYYYMMDD');
   ELSIF var_END_DAY IS NOT NULL THEN
      var_end_DATE :=  var_END_DAY;
   END IF;
   /*if in_stat_no ='219946' then  --营业职-1月

     return ADD_MONTHS(  var_end_DATE ,-1);

  end if ;*/

   RETURN var_end_DATE;
END ;
/

