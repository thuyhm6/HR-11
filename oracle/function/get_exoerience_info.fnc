create or replace function GET_EXOERIENCE_INFO(IN_PERSON_ID  VARCHAR2,
                                               IN_START_DATE VARCHAR2,
                                               IN_END_DATE   VARCHAR2,
                                               IN_TYPE       VARCHAR2)
  return VARCHAR2 is
  VAR_RETURNTEXT VARCHAR2(30);
begin
  EXECUTE IMMEDIATE 'SELECT '||IN_TYPE||' FROM HR_EXPERIENCE_INSIDE 
                      WHERE (START_DATE,SEQ) IN (SELECT MAX(START_DATE),MAX(SEQ)
                      FROM HR_EXPERIENCE_INSIDE
                     WHERE START_DATE BETWEEN '''||IN_START_DATE||''' AND '''||IN_END_DATE||''' 
                     AND PERSON_ID = '''||IN_PERSON_ID||''')
                     AND PERSON_ID = '''||IN_PERSON_ID||'''
                    '
  
    INTO VAR_RETURNTEXT;
    return(VAR_RETURNTEXT);
end GET_EXOERIENCE_INFO;
/

