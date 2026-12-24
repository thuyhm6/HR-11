CREATE OR REPLACE FUNCTION "GET_VAC_COUNT" (IN_PERSON_ID    VARCHAR2,
                                         IN_CPNY_ID      VARCHAR2,
                                         IN_START_DATE VARCHAR2,
                                         IN_END_DATE   VARCHAR2)

 RETURN NUMBER IS

  V_LENGHT           NUMBER := 0;
  VAR_YEAR           VARCHAR2(30);
BEGIN


  VAR_YEAR    := SUBSTR(IN_END_DATE, 0, 4);

  BEGIN
            SELECT A.LAST_YEAR_VAC + A.TOT_VAC_CNT + A.ADD_VAC - A.USE_VAC_CNT
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'CONFIRM'))
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'AFFIRM')) AFFIRM_USE_VAC
              INTO V_LENGHT
              FROM AR_VAC_EMP A
             WHERE A.PERSON_ID = IN_PERSON_ID
               AND A.ACTIVITY = 1
               AND A.VAC_ID = VAR_YEAR;
          EXCEPTION
            WHEN OTHERS THEN
              V_LENGHT := 0;
          END;

  RETURN V_LENGHT;
END;
/

