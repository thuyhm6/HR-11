CREATE OR REPLACE FUNCTION "GET_AR_SHIFT_START_TIME"(in_person_id   VARCHAR2,
                                                     in_ar_date_str VARCHAR2,
                                                     in_cpny_id     VARCHAR2)
  RETURN VARCHAR IS
  var_start_time VARCHAR(20);
  /******************************************************************************
     NAME    :    -- GET_AR_SHIFT_START_TIME
     PURPOSE :    -- 得到此员工某一天的班次的开始时间
     IMPUT   :    -- in_person_id 员工号, in_ar_date_str 日期,  IN_CPNY_ID 公司ID
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2013-09-17 17:07:52
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  
  ******************************************************************************/
BEGIN

 /*BEGIN
    -- 取排班表中的班次信息
    --C11 排班表里的日期格式 AR_DATE_STR 是：yyyy-mm-dd 格式
    EXECUTE IMMEDIATE
                      'SELECT to_char(:ar_date_str + begin_day_offset,''yyyy-mm-dd'') '
                   || '       || '' '' '
                   || '       || to_char(from_time, ''hh24:mi'') from_time '
                   || '  FROM AR_SCHEDULE_' || in_cpny_id || ' AC,'
                   || ' (SELECT MIN(PK_NO) PK_NO,'
                   || '         MIN(BEGIN_DAY_OFFSET) BEGIN_DAY_OFFSET,'
                   || '         MIN(FROM_TIME) FROM_TIME, '
                   || '         MAX(END_DAY_OFFSET) END_DAY_OFFSET, '
                   || '         MAX(TO_TIME) TO_TIME, '
                   || '         MAX(SHIFT_NO) SHIFT_NO, '
                   || '         MAX(ITEM_NO) ITEM_NO '
                   || '    FROM AR_SHIFT020 '
                   || '   GROUP BY SHIFT_NO '
                   || ' ) ASH '
                   || ' WHERE AC.SHIFT_NO = ASH.SHIFT_NO '
                   || '   AND ( AR_DATE_STR = :ar_date_str or AR_DATE_STR = :ar_date_str ) '
                   || '   AND PERSON_ID = :person_id '
                   INTO var_start_time
                   USING to_date(in_ar_date_str,'yyyy/mm/dd'),
                         in_ar_date_str,
                         to_char(to_date(in_ar_date_str,'yyyy/mm/dd'),'yyyy-mm-dd'),
                         in_person_id;
  EXCEPTION
     WHEN NO_DATA_FOUND
     THEN
        var_start_time := NULL;
  END;
  
  IF var_start_time IS NULL
  THEN
     BEGIN
      --该员工XX天排班的开始时间
       SELECT to_char(to_date(in_ar_date_str, 'yyyy-mm-dd') + begin_day_offset,
                     'yyyy-mm-dd') || ' ' || to_char(from_time, 'hh24:mi') from_time
        INTO var_start_time
        FROM AR_CALENDER AC,
             (SELECT MIN(PK_NO) PK_NO,
                     MIN(BEGIN_DAY_OFFSET) BEGIN_DAY_OFFSET,
                     MIN(FROM_TIME) FROM_TIME,
                     MAX(END_DAY_OFFSET) END_DAY_OFFSET,
                     MAX(TO_TIME) TO_TIME,
                     MAX(SHIFT_NO) SHIFT_NO,
                     MAX(ITEM_NO) ITEM_NO
                FROM AR_SHIFT020
               GROUP BY SHIFT_NO) ASH
       WHERE AC.SHIFT_NO = ASH.SHIFT_NO
         AND ddate = to_date(in_ar_date_str, 'yyyy-mm-dd')
         AND AC.cpny_id = in_cpny_id;
     EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
           var_start_time := to_char(sysdate,'yyyy-mm-dd HH24:MI:SS');
     END;
  END IF;*/
   SELECT GET_AR_SHIFT_TIME(get_ar_shiftno(in_person_id,
                                          in_ar_date_str,
                                          in_cpny_id),
                           in_ar_date_str,
                           in_cpny_id,
                           'FIRST')
    INTO var_start_time
    FROM DUAL;

  RETURN to_char(to_date(var_start_time,'YYYY/MM/DD HH24:MI:SS'),'YYYY-MM-DD HH24:MI');
END;
/

