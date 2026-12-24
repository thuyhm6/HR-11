CREATE OR REPLACE FUNCTION "GETTENPOINT" (IN_CPNY_ID      VARCHAR2,
                                       IN_PERSON_ID    VARCHAR2,
                                       IN_START_TIME   VARCHAR2,
                                       IN_END_TIME     VARCHAR2,
                                       IN_BEGIN_OFFSET VARCHAR2,
                                       IN_END_OFFSET   VARCHAR2)

 RETURN VARCHAR2 IS


  V_MINUS NUMBER;
  V_DATE  DATE;
  V_RETURN     VARCHAR2(30);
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
  VAR_STAT_NO   VARCHAR2(30);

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
    V_DATE  := TO_DATE(TO_CHAR(SYSDATE,
                               'YYYY/MM/DD'),
                       'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) - 1;
    YESTOD  := V_DATE;
    V_MINUS := 0;


     VAR_STAT_NO  := GET_AR_STATNO(IN_PERSON_ID,IN_CPNY_ID);

    V_AR_ENDDATE := GET_AR_END_DATE(GET_AR_MONTH_LGE(IN_DDATE,
                                   IN_CPNY_ID,
                                   VAR_STAT_NO),
                  IN_CPNY_ID,
                  VAR_STAT_NO);


  V_AR_STARTDATE := get_ar_start_date(GET_AR_MONTH_LGE(IN_DDATE,
                                   IN_CPNY_ID,
                                   VAR_STAT_NO),
                  IN_CPNY_ID,
                  VAR_STAT_NO);





    LOOP
      SELECT CASE
               WHEN nvl(GET_AR_DATETYPE_LGEND(IN_PERSON_ID,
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
      ELSE

      V_MINUS := V_MINUS + 1;
      V_DATE  := V_DATE - V_MINUS;

      END IF;


      EXIT WHEN V_ADD = 1;

    END LOOP;
  END;

  IF LASTOTDATE IS NOT NULL THEN

    IF (TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) <= YESTOD AND
       TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) >= LASTOTDATE

               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) >= V_AR_STARTDATE

               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) <= V_AR_ENDDATE




               ) OR

     (TO_DATE(TO_CHAR(TO_DATE(IN_END_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD')  + NVL(IN_END_OFFSET, 0) <= YESTOD

      AND  TO_DATE(TO_CHAR(TO_DATE(IN_END_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD')  + NVL(IN_END_OFFSET, 0) >= LASTOTDATE

                   AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) >= V_AR_STARTDATE

               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) <= V_AR_ENDDATE


               ) THEN

                    SELECT CASE
                             WHEN SYSDATE >
                                  TO_DATE(TO_CHAR(SYSDATE, 'YYYY/MM/DD') || ' 10:30:00',
                                          'YYYY/MM/DD HH24:MI:SS') THEN
                              'A'
                             ELSE
                              'J'
                           END  INTO  V_RETURN
                      FROM DUAL;



    ELSIF
       TO_DATE(TO_CHAR(TO_DATE(IN_END_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) < LASTOTDATE



               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) >= V_AR_STARTDATE



                THEN


    V_RETURN :='B';  --不可申请上个工作日期之前的加班。
/* ELSIF  TO_DATE(TO_CHAR(TO_DATE(IN_END_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) < LASTOTDATE



               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) >= V_AR_STARTDATE

               AND TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) <= V_AR_ENDDATE


                THEN


    V_RETURN :='A';  --追溯加班*/

    ELSE

    V_RETURN :='J';
    END IF;

    END IF;




    RETURN V_RETURN;
  END;
/

