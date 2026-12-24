CREATE OR REPLACE FUNCTION "GET_AR_NEWCOMER_FULLWORD_FLAG" ( IN_AR_START_DATE     IN VARCHAR2,
                                                       IN_DATE_STARTED   VARCHAR2,
                                                       IN_CPNY_ID    VARCHAR2)
  RETURN NUMBER IS
  V_FLAG           NUMBER := 0; --标记
  V_COUNT         NUMBER := 0;

  /******************************************************************************
    获取新入职员工 如果从考勤开始日期到入职日期期间公司日历都是周末 则也算全勤
  ******************************************************************************/
BEGIN
  --判断考勤开始日期到入职日期前一天 是否存在工作日或者节假
  SELECT COUNT(AC.DDATE)INTO V_COUNT
  FROM AR_CALENDER AC
  WHERE AC.CPNY_ID = IN_CPNY_ID
  AND AC.DDATE_STR BETWEEN IN_AR_START_DATE AND IN_DATE_STARTED
  AND AC.TYPEID IN ('1440','1442');

  IF V_COUNT = 0 THEN
    V_FLAG := 1;
  ELSE
    V_FLAG := 0;
  END IF;
  RETURN V_FLAG;
END GET_AR_NEWCOMER_FULLWORD_FLAG;
/

