create or replace function GET_EMP_HISTORY_INFO(IN_PERSON_ID  VARCHAR2,
                                               IN_START_DATE VARCHAR2,
                                               IN_TYPE       VARCHAR2)
  return VARCHAR2 is
  VAR_RETURNTEXT VARCHAR2(30);
  VAR_DIMISSION VARCHAR2(10);
  VAR_CPNY_ID VARCHAR2(10);
  /*******************************************************
                合同查询，合同履历页面 查询
  ******************************************************/
begin
   SELECT CPNY_ID INTO VAR_CPNY_ID FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID ;
  IF IN_TYPE NOT IN ('STARTED_DATE','BASE_SALARY') THEN
      SELECT STATUS_CODE INTO VAR_DIMISSION FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID;
      IF VAR_DIMISSION IN ('1375') THEN 
         EXECUTE IMMEDIATE 'SELECT MAX('||IN_TYPE||') FROM HR_EMPLOYEE 
                          WHERE PERSON_ID = '''||IN_PERSON_ID||'''
                        '
        INTO VAR_RETURNTEXT;
      ELSE
         EXECUTE IMMEDIATE 'SELECT MAX('||IN_TYPE||') FROM HR_EMP_HISTORY_STATUS 
                          WHERE DATE_STR = '''||IN_START_DATE||'''
                          AND PERSON_ID = '''||IN_PERSON_ID||'''
                        '
        INTO VAR_RETURNTEXT;
      END IF;

  ELSIF IN_TYPE = 'STARTED_DATE' THEN
      EXECUTE IMMEDIATE 'select MAX(start_date)
                          from HR_EXPERIENCE_INSIDE e
                         where e.person_id = '''||IN_PERSON_ID||'''
                           and e.trans_code in (''14015867'', ''123350'',''80000265'')
                        '
                        --入职日期小于合同开始日期是显示不出来 ，删除判断
                        -- and to_char(to_date('''||IN_START_DATE||''', ''yyyy/mm/dd''), ''yyyymmdd'') >=
                         --      to_char(to_date(e.start_date, ''yyyy/mm/dd''), ''yyyymmdd'')
        INTO VAR_RETURNTEXT;
   ELSIF IN_TYPE = 'BASE_SALARY' THEN
      EXECUTE IMMEDIATE 
      'SELECT  MIN(RETURN_VALUE) FROM  PA_PARAM_DATA 
                        where person_id = '''||IN_PERSON_ID||'''
                         and PARAM_NO = ''166''
                         AND TO_CHAR(TO_DATE('''||IN_START_DATE||''',''YYYY/MM/DD''),''YYYYMM'') >= nvl(START_MONTH,''0000.01.01'') AND
                         TO_CHAR(TO_DATE('''||IN_START_DATE||''',''YYYY/MM/DD''),''YYYYMM'') < nvl(END_MONTH,''9999.12.31'')'
        INTO VAR_RETURNTEXT;
  END IF;
  /**
  'select BASE_SALARY
          			from PA_SUMMARY_'||VAR_CPNY_ID||'
                WHERE PERSON_ID ='''||IN_PERSON_ID||'''
                AND '''||IN_START_DATE||''' BETWEEN  HR_START_DATE AND HR_END_DATE
                        '
  **/

    return(VAR_RETURNTEXT);
end GET_EMP_HISTORY_INFO;
/

