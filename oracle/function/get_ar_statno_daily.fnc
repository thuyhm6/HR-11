CREATE OR REPLACE FUNCTION "GET_AR_STATNO_DAILY"(IN_PERSON_ID IN VARCHAR2,
                                                 IN_CPNY_ID   VARCHAR2,
                                                 IN_DATE_STR  VARCHAR2)
  RETURN VARCHAR2 IS
  V_EMP_TYPE_CODE VARCHAR2(20);
  V_STAT_NO       VARCHAR2(100);

  /******************************************************************************
     NAME    :    -- GET_AR_STATNO
     PURPOSE :    -- 依据传入PERSON_ID,CPNY_ID,IN_DATE_STR查找当天的人员的考勤区间
     IMPUT   :    -- IN_PERSON_ID IN_CPNY_ID
     OUTPUT  :    -- IN_CPNY_ID
  
  ******************************************************************************/

BEGIN

  /*V_EMP_TYPE_CODE := GET_JOB_TYPE_CODE_DAILY(IN_DATE_STR,IN_PERSON_ID);
  
  
  
  IF V_EMP_TYPE_CODE IS NOT NULL
  THEN
    BEGIN
          SELECT STAT_NO
            INTO V_STAT_NO
            FROM AR_STATISTIC_EMPTYPE
           WHERE CPNY_ID = IN_CPNY_ID
             AND EMP_TYPE_CODE = V_EMP_TYPE_CODE ;
    EXCEPTION
          WHEN NO_DATA_FOUND
          THEN
             V_STAT_NO := '';
    END;
  ELSE V_STAT_NO := '';
  END IF;*/

  SELECT STAT_NO
    INTO V_STAT_NO
    FROM AR_STATISTIC_DATE_PARAM
   WHERE CPNY_ID = IN_CPNY_ID;

  RETURN V_STAT_NO;
END GET_AR_STATNO_DAILY;
/

