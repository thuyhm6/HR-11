CREATE OR REPLACE FUNCTION "GET_AR_PEOPLEDATETYPE" (IN_PERSON_ID   VARCHAR2,
                                           IN_AR_DATE_STR VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2)
  RETURN NUMBER IS
  VAR_SHIFTNAME          VARCHAR2(20);
  VAR_DATETYPE          NUMBER:=1440;
  VAR_DATETYPE_CALENDAR NUMBER;
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据日期与员工号取出员工该天的日期类型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        02/17/2006   Pennix       1. Created this function.

     NOTES:

     Automatically available Auto Replace Keywords:
        Object Name:     AR_GET_DATETYPE
        Sysdate:         02/17/2006
        Date and Time:   02/17/2006, 02:22:49, and 02/17/2006 02:22:49
        Username:        Pennix (set in TOAD Options, Procedure Editor)
        Table Name:       (set in the "New PL/SQL Object" dialog)

  ******************************************************************************/
BEGIN
  BEGIN
    -- 取排班表中的数据类型

     /*EXECUTE IMMEDIATE
           ' SELECT AR_SCHEDULE.SHIFT_NO ' ||
           '   FROM AR_SCHEDULE_' || IN_CPNY_ID || ' AR_SCHEDULE ' ||
           '  WHERE AR_SCHEDULE.PERSON_ID = :PERSON_ID ' ||
           '    AND TO_DATE(AR_SCHEDULE.AR_DATE_STR,''YYYY-MM-DD'') = TO_DATE(:AR_DATE_STR,''YYYY-MM-DD'') '
         INTO VAR_DATETYPE
         USING IN_PERSON_ID, IN_AR_DATE_STR ;*/
     EXECUTE IMMEDIATE
           ' select sgn.content shift_name from ( ' ||
              ' select ac.ddate_str, '||
              ' case when asl.shift_no is not null then asl.shift_no '||
              ' when acg.shift_no is not null then to_char(acg.shift_no) else ac.shift_no end as shift_no'||
                ' from ar_calender ac,'||
              ' (select acgt.ar_date_str,acgt.shift_no from ar_calender_group acgt '||
                ' where acgt.group_id = (select hre.shift_no from hr_employee hre where hre.person_id='''
                || IN_PERSON_ID || ''')'||
              ' and acgt.ar_date_str =  ''' || REPLACE(IN_AR_DATE_STR,'-','/') || ''''
              || 'and acgt.cpny_id = ''' || IN_CPNY_ID || ''')acg,'||
                ' (select * from ar_schedule_'||IN_CPNY_ID||' aslt where aslt.person_id='''
                || IN_PERSON_ID || ''' and aslt.ar_date_str = '''
                || REPLACE(IN_AR_DATE_STR,'-','/')||''''||
              ')asl where ac.ddate_str = acg.ar_date_str(+)'||
                ' and ac.ddate_str = asl.ar_date_str(+)'||
              ' and ac.cpny_id = ''' || IN_CPNY_ID || '''' ||
                ' and ac.ddate_str = ''' || REPLACE(IN_AR_DATE_STR,'-','/') || ''')ac,sy_global_name sgn'||
              ' where ac.shift_no = sgn.no and sgn.language = ''zh'' and rownum=1'
         INTO VAR_SHIFTNAME;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATETYPE :=1440;
  END;

  BEGIN
    -- 取公司日历表中的数据类型
    SELECT TYPEID
      INTO VAR_DATETYPE_CALENDAR
      FROM AR_CALENDER
     WHERE DDATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD')
       AND CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATETYPE_CALENDAR :=1440;
  END;

  -- 如果为节假日更新数据类型为法定假加班
  IF VAR_DATETYPE_CALENDAR = 1442 OR VAR_SHIFTNAME IS NULL THEN
    VAR_DATETYPE := VAR_DATETYPE_CALENDAR;
  ELSE
    if VAR_SHIFTNAME LIKE '%休息%' then
       VAR_DATETYPE := 1441 ;
    end if;
  END IF;

  RETURN VAR_DATETYPE;
END ;
/

