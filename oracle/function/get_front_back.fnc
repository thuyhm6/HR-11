CREATE OR REPLACE FUNCTION "GET_FRONT_BACK" ( IN_START_TIME   VARCHAR2,
                                          IN_BEGIN_OFFSET VARCHAR2,
                                       IN_END_OFFSET   VARCHAR2)

 RETURN VARCHAR2 IS




  V_RETURN     VARCHAR2(30);


  YESTOD     DATE; --昨天日期


  IN_DDATE   DATE; ---当前日期

  V_TOMORROW DATE;

  /*
    CREATE_DATE: 2014-12-9
    BY:wangqiang
    LGETR法人用  加班申请只能在前后一个工作日期内

  **/

BEGIN




  BEGIN
    --昨天日期
    IN_DDATE :=TO_DATE(TO_CHAR(TO_DATE(IN_START_TIME, 'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD'),
               'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0);
    YESTOD  := TO_DATE(TO_CHAR(SYSDATE,
                               'YYYY/MM/DD'),
                       'YYYY/MM/DD') + NVL(IN_BEGIN_OFFSET, 0) - 4;

    V_TOMORROW :=TO_DATE(TO_CHAR(SYSDATE,
                               'YYYY/MM/DD'),
                       'YYYY/MM/DD') + NVL(IN_END_OFFSET, 0)+4;


    IF IN_DDATE >V_TOMORROW OR IN_DDATE < YESTOD THEN


   V_RETURN := 'F';
   ELSE
    V_RETURN := 'T';
   END IF;


  END;



    RETURN V_RETURN;
  END;
/

