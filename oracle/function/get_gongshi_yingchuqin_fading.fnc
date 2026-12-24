CREATE OR REPLACE FUNCTION "GET_GONGSHI_YINGCHUQIN_FADING" (IN_AR_MONTH_STR VARCHAR2,
                                                IN_CPNY_ID      VARCHAR2,
                                                IN_PERSON_ID    VARCHAR2)
  RETURN NUMBER IS
  V_STAT_NO VARCHAR2(20);
  V_RESULT  NUMBER;

  /******************************************************************************

     NAME    :    -- GET_AR_CALENDER_DAYS
     PURPOSE :    -- 取日历天数 日历天数-周末
     IMPUT   :    -- IN_AR_MONTH_STR 考勤月,  IN_CPNY_ID 公司ID, IN_PERSON_ID
     OUTPUT  :    -- none
     Author  :    --
     CreateDate : -- 2011-12-29 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
  SELECT GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID) INTO V_STAT_NO FROM DUAL;
  BEGIN
    SELECT COUNT(*)
      INTO V_RESULT
      FROM AR_CALENDER
     WHERE CPNY_ID = IN_CPNY_ID
       AND TYPEID in ( '1440','1442')
       AND DDATE BETWEEN
           GET_AR_START_DATE(IN_AR_MONTH_STR, IN_CPNY_ID, V_STAT_NO) AND
           GET_AR_END_DATE(IN_AR_MONTH_STR, IN_CPNY_ID, V_STAT_NO);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RESULT := 0;
    WHEN OTHERS THEN
      V_RESULT := 0;
  END;

  RETURN V_RESULT;
END GET_GONGSHI_YINGCHUQIN_FADING;
/

