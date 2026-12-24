CREATE OR REPLACE FUNCTION "GET_AR_YCQ_DAYS" (
                                                       IN_CPNY_ID    VARCHAR2,
                                                       IN_HR_START_DATE  VARCHAR2,--发令开始日期
                                                       IN_HR_END_DATE  VARCHAR2,--发令结束日期
                                                       IN_PERSONID   VARCHAR2)
  RETURN NUMBER IS
  V_DAYS           NUMBER := 0; --应出勤天数
  V_STR            VARCHAR2(2000);

  /******************************************************************************
    应出勤  非休息天数 不包含法定
  ******************************************************************************/

BEGIN
DBMS_OUTPUT.ENABLE(5000000);
   V_STR := ' SELECT COUNT(AC.DDATE_STR)FROM ( ' ||
              ' SELECT AC.DDATE_STR, AC.TYPEID, '||
              ' CASE WHEN ASL.SHIFT_NO IS NOT NULL THEN ASL.SHIFT_NO '||
              ' ELSE AC.SHIFT_NO END AS SHIFT_NO'||
                ' FROM AR_CALENDER AC,'||
                ' (SELECT * FROM AR_SCHEDULE_'||IN_CPNY_ID||' ASLT WHERE ASLT.PERSON_ID='''
                || IN_PERSONID || ''' AND ASLT.AR_DATE_STR BETWEEN '''
                || IN_HR_START_DATE || ''' AND ''' || IN_HR_END_DATE||''''||
              ')ASL WHERE AC.DDATE_STR = ASL.AR_DATE_STR(+)'||
              ' AND AC.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                ' AND AC.DDATE_STR BETWEEN ''' || IN_HR_START_DATE || ''' AND '''
                || IN_HR_END_DATE || ''')AC,SY_GLOBAL_NAME SGN'||
     --         ' WHERE AC.SHIFT_NO = SGN.NO AND SGN.LANGUAGE = ''zh'' AND SGN.CONTENT NOT LIKE ''%休息%''';
              ' WHERE AC.TYPEID = SGN.NO AND SGN.LANGUAGE = ''zh'' AND SGN.CONTENT NOT LIKE ''%公休%''';
     --DBMS_OUTPUT.PUT_LINE('V_RETURN =>>>' || V_STR);
      EXECUTE IMMEDIATE V_STR
        INTO V_DAYS;

  RETURN V_DAYS;
END GET_AR_YCQ_DAYS;
/

