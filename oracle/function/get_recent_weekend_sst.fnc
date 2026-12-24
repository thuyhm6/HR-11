CREATE OR REPLACE FUNCTION "GET_RECENT_WEEKEND_SST"(IN_PERSON_ID VARCHAR2,
                                               IN_CPNY_ID   VARCHAR2)
  RETURN VARCHAR IS
  V_AR_DATE_STR VARCHAR(20) := NULL;
  V_AR_DATE DATE := SYSDATE;
  V_DATE_TYPE VARCHAR(10);

  /******************************************************************************
     NAME:       GET_RECENT_WEEKEND_SST
     PURPOSE:    查询最近一次周末

  ******************************************************************************/
BEGIN
  BEGIN

    LOOP
    EXIT WHEN V_AR_DATE_STR IS NOT NULL;
    V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,TO_CHAR(V_AR_DATE,'YYYY-MM-DD'),IN_CPNY_ID);
    IF V_DATE_TYPE = '1441' THEN
      V_AR_DATE_STR := TO_CHAR(V_AR_DATE,'YYYY.MM.DD');
    END IF;
    V_AR_DATE := V_AR_DATE + 1;
    END LOOP;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_AR_DATE_STR := TO_CHAR(SYSDATE,'YYYY.MM.DD');
  END;

  RETURN V_AR_DATE_STR;
END;
/

