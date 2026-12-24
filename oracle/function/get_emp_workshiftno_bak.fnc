CREATE OR REPLACE FUNCTION "GET_EMP_WORKSHIFTNO_bak" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
 var_shiftno    VARCHAR2(30);
 VAR_WORK_SHIFTNO VARCHAR2(30);
 VAR_XIUXI_FLAG             INT := 0;
  VAR_YE_FLAG             INT := 0;

   VAR_DANGTIAN_YE_FALG NUMBER ; --D当天的班次名称 是否是夜  大于1；夜  0：不是夜班
  VAR_DANGTIAN_SHIFTNO VARCHAR2(30);--当天班次
 /* 取的员工非休息日的上班的班次 roby */
 BEGIN

 VAR_DANGTIAN_SHIFTNO :=  GET_AR_SHIFTNO(in_person_id, TO_CHAR(TO_DATE(in_ar_date_str,'YYYY-MM-DD') ,'YYYY/MM/DD'),
                                         in_cpny_id);

   if in_cpny_id ='LGEHZ' and VAR_DANGTIAN_SHIFTNO in ('14013553' ,'14013554' ,'14013555') then

      if VAR_DANGTIAN_SHIFTNO ='14013553' then
        RETURN 218279;

      elsif VAR_DANGTIAN_SHIFTNO ='14013554'then
          RETURN  218290;
      else
         RETURN  218291;
       end if;
   end if;


    if in_cpny_id ='LGEQH' and VAR_DANGTIAN_SHIFTNO in ('14013564' ,'14013563' ,'14013562') then

      if VAR_DANGTIAN_SHIFTNO ='14013564' then
        RETURN 218345;

      elsif VAR_DANGTIAN_SHIFTNO ='14013563'then
          RETURN  218348;
      else
         RETURN  218347;
       end if;
   end if;


VAR_DANGTIAN_YE_FALG:=   INSTR( GET_GLOBAL_NAME(  VAR_DANGTIAN_SHIFTNO , 'zh') ,'夜');
     DECLARE

             i int:=1;
              begin
              while i<= 30 loop
                  VAR_WORK_SHIFTNO := GET_AR_SHIFTNO(in_person_id,
                                         TO_CHAR(TO_DATE(in_ar_date_str,'YYYY-MM-DD') - i ,'YYYY/MM/DD'),
                                         in_cpny_id);
     SELECT   INSTR( GET_GLOBAL_NAME(VAR_WORK_SHIFTNO, 'zh'),'休息')
              INTO VAR_XIUXI_FLAG
              FROM DUAL;
     SELECT   INSTR( GET_GLOBAL_NAME(VAR_WORK_SHIFTNO, 'zh'),'夜')
              INTO VAR_YE_FLAG
              FROM DUAL;

             IF  VAR_XIUXI_FLAG = 0    --不等于休息班次的
                and ( ( VAR_YE_FLAG > 0 and VAR_DANGTIAN_YE_FALG >0  ) or  ---当天是夜班 查找的也是夜班的班次
                    ( VAR_YE_FLAG = 0 and VAR_DANGTIAN_YE_FALG = 0  )      ---当天是白班 查找的也是白班的班次
                     )
                          THEN
                             var_shiftno:=VAR_WORK_SHIFTNO;
                             EXIT;
                          END IF ;
                   i:=i+1;
               end loop;
            end;

 if  var_shiftno is null or var_shiftno ='' then

  BEGIN
    if VAR_DANGTIAN_YE_FALG >0  then
    ---夜班班次
      SELECT     GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) into var_shiftno
        FROM AR_CALENDER
          WHERE ddate  < to_date(in_ar_date_str, 'yyyy/mm/dd')
            AND cpny_id = in_cpny_id and
            instr( GET_GLOBAL_NAME( GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) ,'zh'),'夜') > 0
       and  instr( GET_GLOBAL_NAME( GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) ,'zh'),'休息') = 0
       and rownum  = 1  order by ddate desc;


   else
     SELECT     GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) into var_shiftno
        FROM AR_CALENDER
          WHERE ddate  < to_date(in_ar_date_str, 'yyyy/mm/dd')
            AND cpny_id = in_cpny_id and
            instr( GET_GLOBAL_NAME( GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) ,'zh'),'夜') = 0
       and  instr( GET_GLOBAL_NAME( GET_AR_SHIFTNO(in_person_id,  ddate_str, in_cpny_id) ,'zh'),'休息') = 0
       and rownum  = 1  order by ddate desc;

  end if;
  EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         var_shiftno := NULL;
   END;
  BEGIN
     if  var_shiftno is null or var_shiftno =''then

      if VAR_DANGTIAN_YE_FALG >0  then
          ---夜班班次
            SELECT    shift_no   into var_shiftno
              FROM AR_CALENDER
                WHERE ddate   between to_date(in_ar_date_str, 'yyyy/mm/dd') - 40 and  to_date(in_ar_date_str, 'yyyy/mm/dd')
                  AND cpny_id = in_cpny_id and
                  instr( GET_GLOBAL_NAME( shift_no ,'zh'),'夜') > 0
             and  instr( GET_GLOBAL_NAME( shift_no ,'zh'),'休息') = 0
             and rownum  = 1  order by ddate desc;


         else
           SELECT  shift_no into var_shiftno
              FROM AR_CALENDER
                WHERE ddate between to_date(in_ar_date_str, 'yyyy/mm/dd') - 40 and to_date(in_ar_date_str, 'yyyy/mm/dd')
                  AND cpny_id = in_cpny_id and
                  instr( GET_GLOBAL_NAME( shift_no ,'zh'),'夜') = 0
             and  instr( GET_GLOBAL_NAME( shift_no  ,'zh'),'休息') = 0
             and rownum  = 1  order by ddate desc;

        end if;

   end if;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         BEGIN
          SELECT  shift_no into var_shiftno
              FROM AR_CALENDER
                WHERE   cpny_id = in_cpny_id and
                  instr( GET_GLOBAL_NAME( shift_no  ,'zh'),'休息') = 0
                    and instr( GET_GLOBAL_NAME( shift_no  ,'zh'),'夜') > 0
             and rownum  = 1  order by ddate desc;
         EXCEPTION
      WHEN NO_DATA_FOUND
      THEN

          SELECT  shift_no into var_shiftno
              FROM AR_CALENDER
                WHERE   cpny_id = in_cpny_id and
                  instr( GET_GLOBAL_NAME( shift_no  ,'zh'),'休息') = 0
                  and rownum  = 1  order by ddate desc;
            END;
   END;


 end if;



    RETURN var_shiftno;
END ;
/

