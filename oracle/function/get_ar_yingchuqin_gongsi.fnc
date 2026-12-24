CREATE OR REPLACE FUNCTION "GET_AR_YINGCHUQIN_GONGSI" (IN_CPNY_ID VARCHAR2,IN_AR_START_DATE VARCHAR2,IN_AR_END_DATE VARCHAR2)
   RETURN VARCHAR2
IS
  v_days       VARCHAR2 (100);

/******************************************************************************
   公司应出勤  日历天数-当月的公休天数
 ******************************************************************************/

BEGIN

 SELECT COUNT(T.DDATE)INTO v_days
  FROM AR_CALENDER T
 WHERE T.CPNY_ID = IN_CPNY_ID
   AND  T.DDATE_STR BETWEEN  IN_AR_START_DATE AND IN_AR_END_DATE
  AND  T.TYPEID = '1440';

  RETURN v_days;
END GET_AR_YINGCHUQIN_GONGSI;
/

