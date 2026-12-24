CREATE OR REPLACE FUNCTION AR_GET_FULL_DAY_HOURS(IN_PERSON_ID VARCHAR2,IN_DATE_STR VARCHAR2, IN_SHIFT_NO VARCHAR2, DATE_TYPE_REAL VARCHAR2)
  RETURN NUMBER IS

  VAR_HOURS       NUMBER := 8;

  /******************************************************************************
     NAME:       AR_GET_FULL_DAY_HOURS
     PURPOSE:   一天时长


     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        10/11/2016  wl               1. Created this function.
     Use place: AR_GET_ATTEND_VALUE, GET_PA_INSURANCEBASE_F
     NOTES:
  ******************************************************************************/
BEGIN
  BEGIN

  IF IN_SHIFT_NO IS NOT NULL THEN

    IF IN_SHIFT_NO IN ('80000080','90000523','90000524') THEN
      VAR_HOURS := 8.53;
    ELSIF IN_SHIFT_NO IN ('90000525') THEN
      VAR_HOURS := 7.53;
   
    ELSIF IN_SHIFT_NO IN ('90000465', '90000463') THEN
      VAR_HOURS := 7;
      
    ELSIF IN_SHIFT_NO IN ('90000534','90000535') THEN
      VAR_HOURS := 8.67;
    ELSIF IN_SHIFT_NO IN ('90000536') THEN
      VAR_HOURS := 7.67;
    END IF;
    IF ((IN_SHIFT_NO = '14015838' AND DATE_TYPE_REAL = '90000425' AND IN_DATE_STR < '2026/08/01') OR (IN_SHIFT_NO = '90000531')) THEN
      VAR_HOURS := 5.35;
    END IF;
    IF ((IN_SHIFT_NO = '14015838' AND DATE_TYPE_REAL = '90000425' AND IN_DATE_STR >= '2026/08/01') OR (IN_SHIFT_NO = '90000538')) THEN
      VAR_HOURS := 4.67;
    END IF;
  END IF;

  EXCEPTION
    WHEN OTHERS THEN
      VAR_HOURS := 8;
  END;
  RETURN VAR_HOURS;
END AR_GET_FULL_DAY_HOURS;
/

