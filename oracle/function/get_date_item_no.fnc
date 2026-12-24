create or replace function GET_DATE_ITEM_NO(IN_AR_DATE_STR VARCHAR2,
                                            IN_PERSON_ID   VARCHAR2,
                                            IN_CNPY_ID     VARCHAR2)
  return VARCHAR2 is
  VAR_ITEM_NAME VARCHAR2(255);
begin
  EXECUTE IMMEDIATE 'SELECT ZH_CONCAT(GET_AR_ITEM_SHORT(ITEM_NO)|| DECODE(UNIT,''MINUTE'',QUANTITY||''m'',QUANTITY||''h''))
  FROM AR_DETAIL_' || IN_CNPY_ID || ' 
  WHERE PERSON_ID = ''' || IN_PERSON_ID || '''
  AND AR_DATE_STR = ''' || IN_AR_DATE_STR || '''
  '
    INTO VAR_ITEM_NAME;
  return VAR_ITEM_NAME;
end GET_DATE_ITEM_NO;
/

