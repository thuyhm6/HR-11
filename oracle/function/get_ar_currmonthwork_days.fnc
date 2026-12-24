CREATE OR REPLACE FUNCTION "GET_AR_CURRMONTHWORK_DAYS" ( IN_AR_START_DATE     IN VARCHAR2,
                                                       IN_AR_END_DATE   VARCHAR2,
                                                       IN_CPNY_ID    VARCHAR2,
                                                       IN_PERSONID   VARCHAR2,
                                                       IN_STATUS_NAME VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --应出勤天数
  V_STR            VARCHAR2(2000);

  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
  -- 公司日历游标
BEGIN
DBMS_OUTPUT.ENABLE(5000000);
  IF IN_CPNY_ID = 'TSTO'THEN
   /*V_STR := ' select count(ac.ddate_str)from ( ' ||
              ' select ac.ddate_str, '||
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
                || IN_AR_END_DATE || ''')ac,(select ad.person_id,ad.ar_date_str from ar_detail_'||IN_CPNY_ID||'_apply ad '||
                ' where ad.person_id = '''||IN_PERSONID ||''' and ad.ar_date_str between '''
                || IN_AR_START_DATE || ''' and  ''' || IN_AR_END_DATE
                || '''and ad.activity=1  and ad.status_name = ''' || IN_STATUS_NAME ||''' group by ad.person_id,ad.ar_date_str '||
                ' )ar_detail,sy_global_name sgn'||
              ' where ac.ddate_str = ar_detail.ar_date_str '||
              ' and ac.shift_no = sgn.no and sgn.language = ''zh'' and ( sgn.content not like ''%休息%'' or  ac.typeid=''1442'') ';
   -- DBMS_OUTPUT.PUT_LINE('V_RETURN =>>>' || V_STR);
      EXECUTE IMMEDIATE V_STR
        INTO v_days;*/
        
     SELECT COUNT(DISTINCT AC.DDATE) INTO v_days
     FROM AR_CALENDER AC,AR_DETAIL_TSTO_APPLY ADSA,SY_GLOBAL_NAME SGN
     WHERE AC.CPNY_ID = IN_CPNY_ID
     AND AC.DDATE_STR = ADSA.AR_DATE_STR
     AND ADSA.SHIFT_NO = SGN.NO(+)
     AND SGN.LANGUAGE ='zh'
     AND ADSA.PERSON_ID = IN_PERSONID
     AND ADSA.STATUS_NAME LIKE '%'|| IN_STATUS_NAME ||'%'
     AND AC.DDATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
     --AND ( SGN.CONTENT NOT LIKE '%休息%'OR AC.TYPEID = '1442');
     AND AC.TYPEID in ( '1440','1442');
   ELSE
     SELECT COUNT(DISTINCT AC.DDATE) INTO v_days
     FROM AR_CALENDER AC,AR_DETAIL_SST_APPLY ADSA
     WHERE AC.CPNY_ID = IN_CPNY_ID
     AND AC.DDATE_STR = ADSA.AR_DATE_STR
     AND ADSA.PERSON_ID = IN_PERSONID
     AND ADSA.STATUS_NAME = IN_STATUS_NAME
     AND AC.DDATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
     AND AC.TYPEID = '1440';
   END IF;

  RETURN v_days;
END GET_AR_CURRMONTHWORK_DAYS;
/

