create or replace function AR_GET_ATTEX_CNT(IN_PERSON_ID VARCHAR2,
                                            IN_MONTH VARCHAR2
                                            ) return VARCHAR2 is
  VAR_CNT NUMBER :=0 ;
  VAR_START_DATE VARCHAR2(20);
  VAR_END_DATE VARCHAR2(20);
begin
  VAR_START_DATE := IN_MONTH||'/01';
  VAR_END_DATE := TO_CHAR(LAST_DAY(TO_DATE(IN_MONTH||'01','YYYY/MM/DD')),'YYYY/MM/DD');
      SELECT MAX(COUNT(1)) INTO VAR_CNT
          FROM ESS_CARD_APPLY_TB
          WHERE PERSON_ID  = IN_PERSON_ID 
          AND AR_DATE_STR BETWEEN VAR_START_DATE AND VAR_END_DATE
          AND AFFIRM_FLAG NOT IN ('14014310');
          
  return(VAR_CNT);
end AR_GET_ATTEX_CNT;
/

