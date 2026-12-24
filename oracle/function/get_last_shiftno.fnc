CREATE OR REPLACE FUNCTION "GET_LAST_SHIFTNO" (IN_CPNY_ID      VARCHAR2,
                                       IN_PERSON_ID    VARCHAR2,
                                       IN_START_TIME   VARCHAR2,
                                       IN_END_TIME     VARCHAR2,
                                       IN_BEGIN_OFFSET VARCHAR2,
                                       IN_END_OFFSET   VARCHAR2)

 RETURN VARCHAR2 IS


  V_MINUS NUMBER;
  V_DATE  DATE;
  V_RETURN     VARCHAR2(30);
  VAR_SHIFTNO  VARCHAR2(30);
  V_ADD   NUMBER := 0;
  V_MONTH_STR VARCHAR2(6);
  V_IF     VARCHAR2(30);
  V_AR_STARTDATE        DATE; --  考勤开始日期
  V_AR_ENDDATE          DATE;  --考勤结束日期
  V_START_DAY NUMBER; --考勤开始日子
  V_END_DAY   NUMBER; --考勤结束日子

  YESTOD     DATE; --昨天日期
  LASTOTDATE DATE; --上一个工作日日期

  IN_DDATE   DATE; ---当前日期
  IN_DATETYPE      VARCHAR2(30);

  /*
    CREATE_DATE: 2014-12-9
    BY:wangqiang
    LGEND法人用 今天之前的加班必须在今天10:30之前申请

  **/

BEGIN




  BEGIN
    --昨天日期



    IN_DDATE :=TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0);
    V_DATE  := TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) - 1;
    YESTOD  := V_DATE;

    IN_DATETYPE := GET_AR_DATETYPE(IN_PERSON_ID,
                                           TO_CHAR(IN_DDATE,'YYYY/MM/DD'),
                                           IN_CPNY_ID);
    V_MINUS := 1;


    IF  IN_DATETYPE != '1440' THEN



    SELECT A.START_DAY, A.END_DAY
    INTO V_START_DAY, V_END_DAY
    FROM AR_STATISTIC_EMPTYPE T, AR_STATISTIC_DATE A
   WHERE T.STAT_NO = A.STAT_NO(+)
     AND T.STAT_NO = get_ar_statno(IN_PERSON_ID,IN_CPNY_ID)
     AND T.CPNY_ID = IN_CPNY_ID
     AND ROWNUM = 1;


    IF V_START_DAY < V_END_DAY THEN
      BEGIN
        SELECT TO_CHAR(IN_DDATE, 'YYYYMM') INTO V_MONTH_STR FROM DUAL;

        V_AR_STARTDATE := to_date(V_MONTH_STR||V_START_DAY,'YYYY/MM/DD');
        V_AR_ENDDATE   := to_date(V_MONTH_STR||V_END_DAY,'YYYY/MM/DD');

      END ;
    ELSE

       BEGIN  --20-19
            SELECT TO_CHAR(IN_DDATE, 'YYYYMM') INTO V_MONTH_STR FROM DUAL;

             IF  TO_NUMBER(SUBSTR(TO_CHAR(V_DATE,'YYYYMMDD'),5,2)) >=V_START_DAY THEN
            V_AR_ENDDATE   :=  to_date(TO_CHAR(ADD_MONTHS(IN_DDATE, 1), 'YYYYMM')||V_END_DAY,'YYYY/MM/DD');
            ELSE

             V_AR_ENDDATE   :=  to_date(TO_CHAR(IN_DDATE, 'YYYYMM')||V_END_DAY,'YYYY/MM/DD');
            END IF;



            IF  TO_NUMBER(SUBSTR(TO_CHAR(V_DATE,'YYYYMMDD'),5,2)) >=V_END_DAY THEN
            V_AR_ENDDATE   :=  to_date(TO_CHAR(ADD_MONTHS(IN_DDATE, 1), 'YYYYMM')||V_END_DAY,'YYYY/MM/DD');
             V_AR_STARTDATE :=  to_date(V_MONTH_STR||V_START_DAY,'YYYY/MM/DD');
            ELSE
               V_AR_STARTDATE :=  to_date(TO_CHAR(ADD_MONTHS(IN_DDATE, -1), 'YYYYMM')||V_START_DAY,'YYYY/MM/DD');
             V_AR_ENDDATE   :=  to_date(TO_CHAR(IN_DDATE, 'YYYYMM')||V_END_DAY,'YYYY/MM/DD');
            END IF;
        END;


     END IF;




    LOOP
      SELECT CASE
               WHEN nvl(GET_AR_DATETYPE(IN_PERSON_ID,
                                        TO_CHAR(V_DATE, 'YYYY/MM/DD'),
                                        IN_CPNY_ID),
                        0) = '1440' THEN
                1
               ELSE
                2
             END
        INTO V_ADD

        FROM DUAL;

      IF V_ADD = 1 THEN

        ---上一个工作日的日期
        LASTOTDATE := V_DATE;

        VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, TO_CHAR(LASTOTDATE,'YYYY/MM/DD'), IN_CPNY_ID);
      ELSE

      V_MINUS := V_MINUS + 1;
      V_DATE  := V_DATE - V_MINUS;

      END IF;


      EXIT WHEN V_ADD = 1;

    END LOOP;
    ELSE
     VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, TO_CHAR(IN_DDATE,'YYYY/MM/DD'), IN_CPNY_ID);
     END IF;



  END;


    RETURN VAR_SHIFTNO;

  END;
/

