CREATE OR REPLACE FUNCTION "GET_AR_MONTH_CHIDAOZAOTUI" (IN_PERSON_ID VARCHAR2,IN_CPNY_ID VARCHAR2,IN_AR_MONTH VARCHAR2,IN_STATUS_NAME VARCHAR2)
   RETURN NUMBER
IS
   V_START_DATE         VARCHAR2(20);
   V_END_DATE           VARCHAR2(20);
   V_SUM_DAY            NUMBER ;
   VAR_XIUJIA_COUNT    NUMBER ;
   VAR_COUNT            NUMBER ;

/******************************************************************************
   NAME    :    -- GET_AR_MONTH_CHIDAOZAOTUI 当天有休假并且迟到早退在同一区间 计算每月汇总时 迟早早退转旷工的天数
                CH法人汇总计算公式用
   PURPOSE :    -- 依据传入person_id,cpny_id,查找考勤区间
   IMPUT   :    -- IN_PERSON_ID IN_CPNY_ID
   OUTPUT  :    -- IN_CPNY_ID
   Author  :    --
   CreateDate : -- 2014-6-23
******************************************************************************/

BEGIN
 EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
 --   VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
 ---    VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384
 ---先取得人员的本月的考勤开始结束日期
  SELECT MIN(T.AR_DATE_STR) , MAX(T.AR_DATE_STR)
   INTO V_START_DATE,V_END_DATE
    FROM AR_DETAIL_LGECH T
   WHERE T.PERSON_ID = IN_PERSON_ID
     AND T.AR_MONTH_STR =IN_AR_MONTH
     AND T.ITEM_NO IN ('141441', '141442')
     AND T.STATUS_NAME=IN_STATUS_NAME;

     V_SUM_DAY:=0;

 DECLARE
  CURSOR CUR_DATE IS  SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR
      FROM AR_CALENDER
     WHERE DDATE BETWEEN TO_DATE(V_START_DATE, 'YYYY-MM-DD') AND
           TO_DATE(V_END_DATE, 'YYYY-MM-DD')
       AND CPNY_ID =IN_CPNY_ID
     ORDER BY DDATE;
  DATE_ROW CUR_DATE%ROWTYPE;

   BEGIN
    OPEN CUR_DATE;
      LOOP
      FETCH CUR_DATE
        INTO DATE_ROW;
           VAR_COUNT:=0;
    ---       DBMS_OUTPUT.PUT_LINE( DATE_ROW.AR_DATE_STR );
      EXIT WHEN CUR_DATE%NOTFOUND;
   ---    DBMS_OUTPUT.PUT_LINE(DATE_ROW.AR_DATE_STR );
    SELECT COUNT(A.PK_NO) INTO VAR_XIUJIA_COUNT
                      FROM AR_DETAIL_LGECH A, AR_ITEM B, AR_ITEM_PARAM C
                     WHERE A.ITEM_NO = B.ITEM_NO
                       AND A.ITEM_NO = C.ITEM_NO
                       AND C.CPNY_ID = IN_CPNY_ID
                       AND B.ITEM_GROUP_CODE IN ('1431', '1435')
                       AND A.PERSON_ID = IN_PERSON_ID
                       AND A.AR_DATE_STR = DATE_ROW.AR_DATE_STR
                       AND A.QUANTITY >= 4
                       AND A.STATUS_NAME = IN_STATUS_NAME;

    IF VAR_XIUJIA_COUNT > 0 THEN
     SELECT DECODE(COUNT(T.PK_NO), 0, 0, 0.5) INTO VAR_COUNT
              FROM AR_DETAIL_LGECH T
              WHERE T.PERSON_ID =IN_PERSON_ID
               AND T.AR_DATE_STR = DATE_ROW.AR_DATE_STR
               AND T.ITEM_NO IN ('141441', '141442')
               AND T.QUANTITY >= 60
               AND T.STATUS_NAME = IN_STATUS_NAME
               ;
    ---    DBMS_OUTPUT.PUT_LINE('当日有休假时：'|| VAR_COUNT );
       V_SUM_DAY:= V_SUM_DAY+ VAR_COUNT ;
     ELSE
      SELECT COUNT(T.PK_NO) / 2 INTO VAR_COUNT
              FROM AR_DETAIL_LGECH T
             WHERE T.PERSON_ID = IN_PERSON_ID
               AND T.AR_DATE_STR = DATE_ROW.AR_DATE_STR
               AND T.ITEM_NO IN ('141441', '141442')
               AND T.QUANTITY >= 60
               AND T.STATUS_NAME = IN_STATUS_NAME
               ;
         --  DBMS_OUTPUT.PUT_LINE('当日无休假时：'|| VAR_COUNT );
                 V_SUM_DAY:= V_SUM_DAY+ VAR_COUNT ;
       END IF;
     END LOOP;

    CLOSE CUR_DATE;
  END;
 --- DBMS_OUTPUT.PUT_LINE( V_SUM_DAY );

   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  RETURN V_SUM_DAY;
END GET_AR_MONTH_CHIDAOZAOTUI;
/

