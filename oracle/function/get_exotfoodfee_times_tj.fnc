CREATE OR REPLACE FUNCTION "GET_EXOTFOODFEE_TIMES_TJ" (
                                                       IN_AR_START_DATE  VARCHAR2,--考勤开始日期
                                                       IN_AR_END_DATE  VARCHAR2,--考勤结束日期
                                                       IN_PERSONID   VARCHAR2)
  RETURN NUMBER IS
  V_TIMES        NUMBER := 0; --额外加班餐补次数
  V_TIMES_TEMP        NUMBER := 0; --额外加班餐补次数
  V_TIMES_TEMP2        NUMBER := 0; --额外加班餐补次数

  /******************************************************************************
    添加法人 额外加班餐补次数
    职群是管理职
    平日加班超过19：30就累计一个额外加班餐补
    周末节假日超过中午12点累计一次晚上超过19：30再累计一次
  ******************************************************************************/

BEGIN
DBMS_OUTPUT.ENABLE(5000000);
   --平日加班超过19：30就累计一个额外加班餐补
   SELECT COUNT(AD.PK_NO)INTO V_TIMES
      FROM AR_DETAIL_HAE AD
     WHERE AD.PERSON_ID = IN_PERSONID
        AND AD.AR_DATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
        AND AD.ITEM_NO = '141444'
        AND AD.TO_TIME >= TO_DATE(AD.AR_DATE_STR||' 19:30:00','YYYY/MM/DD HH24:MI:SS')
        AND AD.ACTIVITY = 1 ;
   --周末节假日超过中午12点累计一次
   SELECT COUNT(AD.PK_NO)INTO V_TIMES_TEMP
      FROM AR_DETAIL_HAE AD
     WHERE AD.PERSON_ID = IN_PERSONID
        AND AD.AR_DATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
        AND AD.ITEM_NO IN ( '141445','141446')
        AND AD.ACTIVITY = 1
        AND TO_DATE(AD.AR_DATE_STR||' 12:00:00','YYYY/MM/DD HH24:MI:SS') BETWEEN
              AD.FROM_TIME AND AD.TO_TIME ;
   --周末节假日超过19：30再累计一次
   SELECT COUNT(AD.PK_NO)INTO V_TIMES_TEMP2
      FROM AR_DETAIL_HAE AD
     WHERE AD.PERSON_ID = IN_PERSONID
        AND AD.AR_DATE_STR BETWEEN IN_AR_START_DATE AND IN_AR_END_DATE
        AND AD.ITEM_NO IN ( '141445','141446')
        AND AD.ACTIVITY = 1
        AND TO_DATE(AD.AR_DATE_STR||' 19:30:00','YYYY/MM/DD HH24:MI:SS') BETWEEN
              AD.FROM_TIME AND AD.TO_TIME ;
  
  RETURN V_TIMES + V_TIMES_TEMP + V_TIMES_TEMP2;
END GET_EXOTFOODFEE_TIMES_TJ;
/

