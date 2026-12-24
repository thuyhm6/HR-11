CREATE OR REPLACE PROCEDURE "AR_CHIDAOZAOTUIZHUAN_LASTMONTH" (IN_CPNY_ID     VARCHAR2,
                                                        IN_PERSON_ID   VARCHAR2,
                                                        IN_AR_DATE_STR VARCHAR2)

AUTHID CURRENT_USER IS
  VAR_COUNT INT; --记数
  VAR_BUTONG_CNT INT; --记数
  VAR_QUANTITY  varchar2(10);
   NO_PERMIT EXCEPTION;
  -----------迟到 早退转旷工 日考勤 迟到 > 60 或者 早退 >60 转为 旷工4 小时
  ---    如果是同不同区间的 迟到早退 分别算
begin

  /*
    VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
    VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
    VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384


  */
   BEGIN
 select  COUNT(A.PERSON_ID) into VAR_COUNT  from AR_DETAIL_LASTMONTH_TEMP A  WHERE A.PERSON_ID = IN_PERSON_ID
     AND A.AR_DATE_STR = IN_AR_DATE_STR
     AND A.ITEM_NO in  ('141441','141442')
     and A.Quantity >= 60;

  if VAR_COUNT > 0 then
  --delete from  AR_DETAIL_LASTMONTH_TEMP  where  AR_DATE_STR = IN_AR_DATE_STR
  --- and  PERSON_ID = IN_PERSON_ID AND  ITEM_NO ='141443';-- 删除当日旷工

  UPDATE AR_DETAIL_LASTMONTH_TEMP A     --------更新 迟到为旷工
     set   A.ITEM_NO = '141443',
                         A.TO_TIME =
                         (select to_date(IN_AR_DATE_STR || ' ' || to_char(t.to_TIME,'HH24:MI:SS'),
                                         'YYYY/MM/DD HH24:MI:SS')
                            from AR_SHIFT020 t
                           where t.shift_no = A.Shift_No
                             and to_char(t.from_time, 'HH24:MI:SS') =
                                 to_char(A.FROM_TIME, 'HH24:MI:SS')),

          A.Quantity='4',A.unit='HOUR'
   WHERE A.PERSON_ID = IN_PERSON_ID
     AND A.AR_DATE_STR = IN_AR_DATE_STR
     AND A.ITEM_NO = '141441'
     and A.Quantity >= 60;

   UPDATE AR_DETAIL_LASTMONTH_TEMP A   --------更新 早退为旷工
     set   A.ITEM_NO = '141443',
                         A.From_TIME =
                         (select to_date(IN_AR_DATE_STR || ' ' || to_char(t.FROM_TIME,'HH24:MI:SS'),
                                         'YYYY/MM/DD HH24:MI:SS')
                            from AR_SHIFT020 t
                           where t.shift_no = A.Shift_No
                             and to_char(t.to_time, 'HH24:MI:SS') =
                                 to_char(A.to_time, 'HH24:MI:SS')),
          A.Quantity='4',A.unit='HOUR'
   WHERE A.PERSON_ID = IN_PERSON_ID
     AND A.AR_DATE_STR = IN_AR_DATE_STR
     AND A.ITEM_NO = '141442'
     and A.Quantity >= 60;


    DELETE  from AR_DETAIL_LASTMONTH_TEMP  ar
            where  ar.rowid = ( select MAX(ar.rowid)
          from AR_DETAIL_LASTMONTH_TEMP ar
         where ar.from_time is not null
           and ar.to_time is not null
           and ar.PERSON_ID = IN_PERSON_ID
            and ar.AR_DATE_STR = IN_AR_DATE_STR
             and ar.item_no = '141443'
         group by ar.person_id,
            ar.ar_date_str,
            ar.item_no,
            ar.from_time,
            ar.to_time
        having count(*) > 1 );   ----删除同一时间段 的旷工

         select  count(ar.PERSON_ID) , sum( ar.QUANTITY ) into VAR_BUTONG_CNT,VAR_QUANTITY from AR_DETAIL_LASTMONTH_TEMP ar
         where ar.from_time is not null
           and ar.to_time is not null
           and ar.PERSON_ID = IN_PERSON_ID
            and ar.AR_DATE_STR =IN_AR_DATE_STR
             and ar.item_no = '141443'  ;      ----不同时间段的旷工

    if VAR_BUTONG_CNT >=2 then
         ----不在同一区间
         update AR_DETAIL_LASTMONTH_TEMP ar set ar.QUANTITY=VAR_QUANTITY
               where ar.PERSON_ID = IN_PERSON_ID
                 and ar.AR_DATE_STR =IN_AR_DATE_STR
                 and ar.item_no = '141443'  ;   ----合并同类项 QUANTITY 相加

          DELETE  from AR_DETAIL_LASTMONTH_TEMP  ar
            where  ar.rowid = ( select MAX(ar.rowid)
          from AR_DETAIL_LASTMONTH_TEMP ar
         where ar.from_time is not null
           and ar.to_time is not null
           and ar.PERSON_ID = IN_PERSON_ID
            and ar.AR_DATE_STR = IN_AR_DATE_STR
             and ar.item_no = '141443'
         group by ar.person_id,
            ar.ar_date_str,
            ar.item_no

        having count(*) > 1 );   ----删除同一时间段 的旷工

         update AR_DETAIL_LASTMONTH_TEMP ar set ar.QUANTITY=ar.QUANTITY- ( select QUANTITY from AR_DETAIL_LASTMONTH_TEMP
                                                       where  PERSON_ID = IN_PERSON_ID
                                                         and  AR_DATE_STR =IN_AR_DATE_STR
                                                         and   item_no = '141443')
                  where ar.PERSON_ID = IN_PERSON_ID
                 and ar.AR_DATE_STR =IN_AR_DATE_STR
                 and ar.item_no = '141439'  ;    -------更新  正常出勤 - 旷工时间
    else
      --- 在同一区间
       update AR_DETAIL_LASTMONTH_TEMP ar set ar.QUANTITY=ar.QUANTITY- ( select QUANTITY from AR_DETAIL_LASTMONTH_TEMP
                                                       where  PERSON_ID = IN_PERSON_ID
                                                         and  AR_DATE_STR =IN_AR_DATE_STR
                                                         and   item_no = '141443')
               where ar.PERSON_ID = IN_PERSON_ID
                 and ar.AR_DATE_STR =IN_AR_DATE_STR
                 and ar.item_no = '141439'  ;   -------更新  正常出勤 - 旷工时间

    end if ;
  end if ;
    EXCEPTION
          WHEN OTHERS
           THEN
            dbms_output.put_line('CH迟到早退转旷工计算发生异常工号:'||IN_PERSON_ID||'日期'||IN_AR_DATE_STR);
        END;
end AR_CHIDAOZAOTUIZHUAN_LASTMONTH;
/

