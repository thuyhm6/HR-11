CREATE OR REPLACE FUNCTION "PA_GET_RESIGN_VAC_PAY_DAYS"(IN_CPNY_ID     VARCHAR2,
                                                        IN_PERSON_ID   VARCHAR2,
                                                        IN_DATE_STARTED   DATE,
                                                        IN_DATE_LEAF      DATE)
  RETURN VARCHAR IS
  VAC_PAY_DAYS      NUMBER(8,4) := 0;
  VAR_TOT_VAC_COUNT NUMBER(8,4) := 0;
  VAR_LAST_YEAR_VAC NUMBER(8,4) := 0;
  VAR_ADD_VAC       NUMBER(8,4) := 0;
  VAR_USE_VAC_CNT   NUMBER(8,4) := 0;

  VAR_YEAR VARCHAR(10) :=  TO_CHAR(IN_DATE_LEAF,'YYYY');
  VAR_MONTH VARCHAR(10) := TO_CHAR(IN_DATE_LEAF,'MM');

BEGIN

  BEGIN

    SELECT A.TOT_VAC_CNT, A.LAST_YEAR_VAC, A.ADD_VAC, A.USE_VAC_CNT
      INTO VAR_TOT_VAC_COUNT, VAR_LAST_YEAR_VAC, VAR_ADD_VAC, VAR_USE_VAC_CNT
      FROM AR_VAC_EMP A
     WHERE A.VAC_ID = VAR_YEAR
       AND A.PERSON_ID = IN_PERSON_ID
       AND A.ACTIVITY = 1;

    IF IN_DATE_LEAF IS NULL THEN
      VAC_PAY_DAYS := 0;
    ELSE
      IF MONTHS_BETWEEN(IN_DATE_LEAF,IN_DATE_STARTED) >= 12 THEN

        VAC_PAY_DAYS := TO_NUMBER(VAR_MONTH) + VAR_LAST_YEAR_VAC + VAR_ADD_VAC - VAR_USE_VAC_CNT 
                        - AR_USE_VACATION(TO_CHAR(TRUNC(IN_DATE_LEAF,'yyyy'),'YYYY/MM/DD'),
                                          TO_CHAR(IN_DATE_LEAF,'YYYY/MM/DD'),
                                          IN_CPNY_ID,
                                          IN_PERSON_ID,
                                          'CONFIRM');
      ELSE

        VAC_PAY_DAYS := VAR_TOT_VAC_COUNT + VAR_LAST_YEAR_VAC + VAR_ADD_VAC - VAR_USE_VAC_CNT 
                       - AR_USE_VACATION(TO_CHAR(TRUNC(IN_DATE_LEAF,'yyyy'),'YYYY/MM/DD'),
                                          TO_CHAR(IN_DATE_LEAF,'YYYY/MM/DD'),
                                          IN_CPNY_ID,
                                          IN_PERSON_ID,
                                          'CONFIRM');
      END IF;

      IF VAC_PAY_DAYS < 0 THEN
        VAC_PAY_DAYS := 0;
      END IF;

    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      VAC_PAY_DAYS := 0;
  END;
  RETURN TO_CHAR(VAC_PAY_DAYS);
END PA_GET_RESIGN_VAC_PAY_DAYS;
/

