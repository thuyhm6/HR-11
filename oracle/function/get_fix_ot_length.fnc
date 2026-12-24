create or replace function GET_FIX_OT_LENGTH(
                            IN_PERSON_ID VARCHAR2,
                            IN_MONTH  VARCHAR2
                           ) return VARCHAR2 is
  VAR_FIX_OT_LENGTH NUMBER := 0 ;
  --获取固定加班小时数
begin
           SELECT  NVL(MAX(FIX_OT_LENGTH),0)   INTO VAR_FIX_OT_LENGTH
            FROM AR_FIX_OT
           WHERE PERSON_ID = IN_PERSON_ID
              and IN_MONTH >= START_DATE
              AND IN_MONTH <= END_DATE
              AND ACTIVITY = '1';
  return(VAR_FIX_OT_LENGTH);
end GET_FIX_OT_LENGTH;
/

