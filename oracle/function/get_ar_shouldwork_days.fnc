CREATE OR REPLACE FUNCTION "GET_AR_SHOULDWORK_DAYS" ( IN_AR_START_DATE     IN VARCHAR2,
                                                       IN_AR_END_DATE   VARCHAR2,
                                                       IN_CPNY_ID    VARCHAR2,
                                                       IN_PERSONID   VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --应出勤天数
  V_STR            VARCHAR2(2000);

  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
  -- 公司日历游标
BEGIN
DBMS_OUTPUT.ENABLE(5000000);

     V_STR := ' select count(ac.ddate_str)from ( ' ||
              ' select ac.ddate_str,ac.IWEEK, '||
              ' case when asl.shift_no is not null then asl.shift_no '||
              ' when acg.shift_no is not null then to_char(acg.shift_no) else ac.shift_no end as shift_no'||
                ' ,ac.typeid from ar_calender ac,'||
              ' (select acgt.ar_date_str,acgt.shift_no from ar_calender_group acgt '||
                ' where acgt.group_id = (select hre.shift_no from hr_employee hre where hre.person_id='''
                || IN_PERSONID || ''')'||
              ' and acgt.ar_date_str between  ''' || IN_AR_START_DATE || ''' and  ''' || IN_AR_END_DATE
              || '''and acgt.cpny_id = ''' || IN_CPNY_ID || ''')acg,'||
                ' (select * from ar_schedule_'||IN_CPNY_ID||' aslt where aslt.person_id='''
                || IN_PERSONID || ''' and aslt.ar_date_str between '''
                || IN_AR_START_DATE || ''' and '''
                || IN_AR_END_DATE ||''''||
              ')asl where ac.ddate_str = acg.ar_date_str(+)'||
                ' and ac.ddate_str = asl.ar_date_str(+)'||
              ' and ac.cpny_id = ''' || IN_CPNY_ID || '''' ||
                ' and ac.ddate_str between ''' || IN_AR_START_DATE || ''' and '''
                || IN_AR_END_DATE || ''')ac,sy_global_name sgn'||
--              ' where ac.shift_no = sgn.no and sgn.language = ''zh'' and ( sgn.content not like ''%休息%'' or  ac.typeid=''1442'') ';
              ' where ac.shift_no = sgn.no and sgn.language = ''zh'' and ( sgn.content not like ''%休息%''or ( AC.IWEEK = 6 AND AC.SHIFT_NO = ''14015838'') ) ';
    -- DBMS_OUTPUT.PUT_LINE('V_RETURN =>>>' || V_STR);
      EXECUTE IMMEDIATE V_STR
        INTO v_days;

  RETURN v_days;
END GET_AR_SHOULDWORK_DAYS;
/

