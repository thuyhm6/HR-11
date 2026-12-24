create or replace function AR_MEDICAL_CNT(IN_PERSON_ID VARCHAR2,
                                          IN_CPNY_ID   VARCHAR2,
                                          IN_DATE_STR  VARCHAR2)
  return VARCHAR2 is
  VAR_CNT VARCHAR2(20);
  VAR_DATE DATE;
  /********************************
          获取医疗月数（SPC_NJ）
  ********************************/
begin
  IF IS_DATE(SUBSTR(IN_DATE_STR,0,10),'YYYY/MM/DD') =1 THEN
     VAR_DATE := TO_DATE(SUBSTR(REPLACE(REPLACE(IN_DATE_STR,'/','.'),'-','.'),0,10),'YYYY.MM.DD');
  ELSE
     VAR_DATE := SYSDATE;
  END IF;
  SELECT CASE
           WHEN TRUNC((MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                      HR.DATE_STARTED)) / 12) < 10 THEN
            (CASE
              WHEN TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) < 5 THEN
               3
              ELSE
               6
            END)
           ELSE
            (CASE
              WHEN TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) < 5 THEN
               6
              WHEN TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) >= 5 AND
                   TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) < 10 THEN
               9
              WHEN TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) >= 10 AND
                   TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) < 15 THEN
               12
              WHEN TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) >= 15 AND
                   TRUNC(MONTHS_BETWEEN(NVL(HR.DATE_LEFT, VAR_DATE),
                                        HR.DATE_STARTED) / 12) < 20 THEN
               18
              ELSE
               24
            END)
         END
    INTO VAR_CNT
    FROM HR_EMPLOYEE HR
   WHERE HR.PERSON_ID = IN_PERSON_ID
     AND HR.CPNY_ID = IN_CPNY_ID;
  return(VAR_CNT);
end AR_MEDICAL_CNT;
/

