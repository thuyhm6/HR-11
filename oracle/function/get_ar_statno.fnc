CREATE OR REPLACE FUNCTION "GET_AR_STATNO"(IN_PERSON_ID IN VARCHAR2,
                                           IN_CPNY_ID   VARCHAR2)
  RETURN VARCHAR2 IS
  V_STAT_NO       VARCHAR2(100);

  /******************************************************************************
     NAME    :    -- GET_AR_STATNO
     PURPOSE :    -- 依据传入PERSON_ID,CPNY_ID查找考勤区间
     IMPUT   :    -- IN_PERSON_ID IN_CPNY_ID
     OUTPUT  :    -- IN_CPNY_ID
     AUTHOR  :    --
     CREATEDATE : -- 2012-5-23
  ******************************************************************************/

BEGIN

  SELECT ASE.STAT_NO
    INTO V_STAT_NO
    FROM AR_STATISTIC_DATE_PARAM ASE
   WHERE ASE.CPNY_ID = IN_CPNY_ID
     AND ROWNUM = 1;

  RETURN V_STAT_NO;
END GET_AR_STATNO;
/

