CREATE OR REPLACE FUNCTION "GET_FRONT_BACK_LGETR" (IN_CPNY_ID      VARCHAR2,
                                                IN_PERSON_ID    VARCHAR2,
                                                IN_START_TIME   VARCHAR2,
                                                IN_BEGIN_OFFSET VARCHAR2,
                                                IN_END_OFFSET   VARCHAR2)

 RETURN VARCHAR2 IS

  V_RETURN VARCHAR2(30);
  V_MINUS NUMBER;
  V_O_D  NUMBER;
   V_O_D_T  NUMBER;
  YESTOD DATE; --昨天日期
 V_ADD   NUMBER := 0;
  IN_DDATE DATE; ---当前日期
  LASTOTDATE DATE; --上一个工作日日期

 NEXTOTDATE DATE; --上一个工作日日期

  YESTOD_TWO DATE; --昨天日期

  NEXTOTDATE_TWO DATE; --昨天日期
  V_TOMORROW DATE;

  /*
    CREATE_DATE: 2014-12-9
    BY:wangqiang
    LGETR法人用  加班申请只能在前后一个工作日期内

  **/

BEGIN

  BEGIN
    --昨天日期

     V_MINUS := 1;
    V_O_D :=0;
    IN_DDATE := TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME,
                                        'YYYY/MM/DD HH24:MI:SS'),
                                'YYYY/MM/DD'),
                        'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0);
    YESTOD   := TO_DATE(TO_CHAR(SYSDATE, 'YYYY/MM/DD'), 'YYYY/MM/DD') +
                NVL(IN_BEGIN_OFFSET, 0)  ;

    V_TOMORROW := TO_DATE(TO_CHAR(SYSDATE, 'YYYY/MM/DD'), 'YYYY/MM/DD') +
                  NVL(IN_END_OFFSET, 0) ;


   LOOP
      SELECT CASE
               WHEN nvl(GET_AR_DATETYPE(IN_PERSON_ID,
                                        TO_CHAR(YESTOD, 'YYYY/MM/DD'),
                                        IN_CPNY_ID),
                        0) = '1440' THEN
                1
               ELSE
                2
             END
        INTO V_ADD

        FROM DUAL;

      IF V_ADD = 1 THEN
      V_O_D := V_O_D +1;
        ---上一个工作日的日期
        IF V_O_D = 3 THEN
        YESTOD_TWO := YESTOD;

        END IF;

      V_MINUS := V_MINUS + 1;
      YESTOD  := YESTOD - V_MINUS;
      ELSE

      V_MINUS := V_MINUS + 1;
      YESTOD  := YESTOD - V_MINUS;

      END IF;


      EXIT WHEN V_O_D = 3;

    END LOOP;

    V_O_D_T :=0;
    V_MINUS :=0;
   LOOP
      SELECT CASE
               WHEN nvl(GET_AR_DATETYPE(IN_PERSON_ID,
                                        TO_CHAR(V_TOMORROW, 'YYYY/MM/DD'),
                                        IN_CPNY_ID),
                        0) = '1440' THEN
                1
               ELSE
                2
             END
        INTO V_ADD

        FROM DUAL;

      IF V_ADD = 1 THEN
      V_O_D_T := V_O_D_T+1;
        ---上一个工作日的日期
        IF V_O_D_T  = 3 THEN
           NEXTOTDATE_TWO := V_TOMORROW;
        END IF;
      V_MINUS := V_MINUS + 1;
      V_TOMORROW  := V_TOMORROW + V_MINUS;
      ELSE

      V_MINUS := V_MINUS + 1;
      V_TOMORROW  := V_TOMORROW + V_MINUS;

      END IF;


      EXIT WHEN V_O_D_T = 3;

    END LOOP;









    IF IN_DDATE > NEXTOTDATE_TWO OR IN_DDATE < YESTOD_TWO THEN

      V_RETURN := 'F';
    ELSE
      V_RETURN := 'T';
    END IF;

  END;

  RETURN V_RETURN;
END;
/

