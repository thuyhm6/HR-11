CREATE OR REPLACE FUNCTION AR_GET_NIGHT_WORK_HOURS(IN_PERSON_ID VARCHAR2,
                                                                                                       IN_AR_DATE_STR VARCHAR2,
                                                                                                       IN_SHIFT_NO VARCHAR2,
                                                                                                       IN_CPNY_ID VARCHAR2)
  RETURN NUMBER IS

  VAR_NIGHT_HOURS            NUMBER := 0;

  VAR_NORMAL_ITEM_FROM_TIME  DATE;
  VAR_NORMAL_ITEM_TO_TIME    DATE;
  VAR_SHIFT_FROM_TIME        DATE;
  VAR_SHIFT_TO_TIME          DATE;
  VAR_NIGHT_SHIFT_BEGIN_TIME DATE;
  VAR_NIGHT_SHIFT_END_TIME   DATE;
  VAR_SHIFT_LUNCH_FROM_TIME  DATE;
  VAR_SHIFT_LUNCH_TO_TIME    DATE;
  VAR_NORMAL_ITEM            VARCHAR2(20) := '141439';

  VAR_RESULT_FROM_TIME       DATE;    --考勤明细开始结束时间与班次开始结束时间交集   开始时间
  VAR_RESULT_TO_TIME         DATE;    --考勤明细开始结束时间与班次开始结束时间交集   结束时间
  VAR_RESULT_FROM_TIME_2     DATE;    --上面交集时间与计算夜班小时的开始结束时间交集 开始时间
  VAR_RESULT_TO_TIME_2       DATE;    --上面交集时间与计算夜班小时的开始结束时间交集 结束时间
  /******************************************************************************
     NAME:       AR_GET_NIGHT_WORK_HOURS
     PURPOSE:   汇总公式  获取夜班小时数(仅适用于HAE)


     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        06/07/2018  lipeng           1. Created this function.

     NOTES:
  ******************************************************************************/
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  BEGIN
  /*规定计算夜班小时数的时间段22:00 - 06:00*/
  VAR_NIGHT_SHIFT_BEGIN_TIME := TO_DATE(IN_AR_DATE_STR||' 22:00:00','YYYY/MM/DD HH24:MI:SS');
  VAR_NIGHT_SHIFT_END_TIME := TO_DATE(IN_AR_DATE_STR||' 06:00:00','YYYY/MM/DD HH24:MI:SS') + 1;

    /*去当天正常出勤的开始结束时间*/
    SELECT FROM_TIME,
           TO_TIME
      INTO VAR_NORMAL_ITEM_FROM_TIME,
           VAR_NORMAL_ITEM_TO_TIME
      FROM AR_DETAIL_HTSV
     WHERE ITEM_NO = VAR_NORMAL_ITEM
       AND PERSON_ID = IN_PERSON_ID
       AND AR_DATE_STR = IN_AR_DATE_STR;
    /*取班次的开始结束时间*/
    SELECT TO_DATE(GET_AR_SHIFT_TIME(IN_SHIFT_NO,IN_AR_DATE_STR,IN_CPNY_ID,'FIRST'),'YYYY/MM/DD HH24:MI:SS') SHIFT_START_TIME,
           TO_DATE(GET_AR_SHIFT_TIME(IN_SHIFT_NO,IN_AR_DATE_STR,IN_CPNY_ID,'END'),'YYYY/MM/DD HH24:MI:SS') SHIFT_END_TIME
      INTO VAR_SHIFT_FROM_TIME,
           VAR_SHIFT_TO_TIME
      FROM DUAL;
    /*去班次中间的吃饭的开始结束时间*/
    SELECT MIN(END_DAY_OFFSET +
           TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                   'YYYY/MM/DD HH24:mi:ss')) LUNCH_FROM_TIME,
           Max(begin_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' ||
                       TO_CHAR(A.FROM_TIME, 'HH24:mi:ss'),
                       'YYYY/MM/DD HH24:mi:ss')) LUNCH_TO_TIME
      INTO VAR_SHIFT_LUNCH_FROM_TIME,
           VAR_SHIFT_LUNCH_TO_TIME
      FROM AR_SHIFT020 A, AR_SHIFT010 B
     WHERE B.SHIFT_NO = A.SHIFT_NO
       AND A.SHIFT_NO = IN_SHIFT_NO
     GROUP BY A.ITEM_NO;


    IF VAR_NORMAL_ITEM_FROM_TIME < VAR_NORMAL_ITEM_TO_TIME
      AND VAR_SHIFT_FROM_TIME < VAR_SHIFT_TO_TIME
      AND GET_AR_CROSSTIME(VAR_NORMAL_ITEM_FROM_TIME,
                           VAR_NORMAL_ITEM_TO_TIME,
                           VAR_SHIFT_FROM_TIME,
                           VAR_SHIFT_TO_TIME) > 0 THEN

      /*取出勤项目的时间和班次时间的交集*/
      /*取交集的开始日期*/
      IF VAR_NORMAL_ITEM_FROM_TIME > VAR_SHIFT_FROM_TIME THEN

         VAR_RESULT_FROM_TIME := VAR_NORMAL_ITEM_FROM_TIME;

      ELSE

         VAR_RESULT_FROM_TIME := VAR_SHIFT_FROM_TIME;

      END IF;
      /*取交集的结束日期*/
      IF VAR_NORMAL_ITEM_TO_TIME < VAR_SHIFT_TO_TIME THEN

         VAR_RESULT_TO_TIME := VAR_NORMAL_ITEM_TO_TIME;

      ELSE

         VAR_RESULT_TO_TIME := VAR_SHIFT_TO_TIME;

      END IF;

      DBMS_OUTPUT.PUT_LINE('VAR_RESULT_FROM_TIME =' || TO_CHAR(VAR_RESULT_FROM_TIME,'YYYY/MM/DD HH24:MI:SS'));
      DBMS_OUTPUT.PUT_LINE('VAR_RESULT_TO_TIME   =' || TO_CHAR(VAR_RESULT_TO_TIME,'YYYY/MM/DD HH24:MI:SS'));
      DBMS_OUTPUT.PUT_LINE('VAR_SHIFT_FROM_TIME  =' || TO_CHAR(VAR_SHIFT_FROM_TIME,'YYYY/MM/DD HH24:MI:SS'));
      DBMS_OUTPUT.PUT_LINE('VAR_SHIFT_TO_TIME    =' || TO_CHAR(VAR_SHIFT_TO_TIME,'YYYY/MM/DD HH24:MI:SS'));

      /*进一步取与夜班得交集时间*/
      IF GET_AR_CROSSTIME(VAR_RESULT_FROM_TIME,
                          VAR_RESULT_TO_TIME,
                          VAR_NIGHT_SHIFT_BEGIN_TIME,
                          VAR_NIGHT_SHIFT_END_TIME) > 0 THEN

           /*取上面交集的时间和夜班计算时间的交集*/
           /*取交集的开始日期*/
           IF VAR_RESULT_FROM_TIME > VAR_NIGHT_SHIFT_BEGIN_TIME THEN

              VAR_RESULT_FROM_TIME_2 := VAR_RESULT_FROM_TIME;

           ELSE

              VAR_RESULT_FROM_TIME_2 := VAR_NIGHT_SHIFT_BEGIN_TIME;

           END IF;
           /*取交集的结束日期*/
           IF VAR_RESULT_TO_TIME < VAR_NIGHT_SHIFT_END_TIME THEN

              VAR_RESULT_TO_TIME_2 := VAR_RESULT_TO_TIME;

           ELSE

              VAR_RESULT_TO_TIME_2 := VAR_NIGHT_SHIFT_END_TIME;

           END IF;

           DBMS_OUTPUT.PUT_LINE('VAR_RESULT_FROM_TIME  =' || TO_CHAR(VAR_RESULT_FROM_TIME,'YYYY/MM/DD HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE('VAR_RESULT_TO_TIME    =' || TO_CHAR(VAR_RESULT_TO_TIME,'YYYY/MM/DD HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE('VAR_NIGHT_SHIFT_BEGIN_TIME  =' || TO_CHAR(VAR_NIGHT_SHIFT_BEGIN_TIME,'YYYY/MM/DD HH24:MI:SS'));
           DBMS_OUTPUT.PUT_LINE('VAR_NIGHT_SHIFT_END_TIME    =' || TO_CHAR(VAR_NIGHT_SHIFT_END_TIME,'YYYY/MM/DD HH24:MI:SS'));

           /*如果包含吃饭时间,再此减去*/
           IF CEIL(GET_AR_CROSSTIME(VAR_RESULT_FROM_TIME_2,
                                    VAR_RESULT_TO_TIME_2,
                                    VAR_SHIFT_LUNCH_FROM_TIME,
                                    VAR_SHIFT_LUNCH_TO_TIME) * 24) > 0 THEN

                VAR_NIGHT_HOURS := CEIL((GET_AR_CROSSTIME(VAR_RESULT_FROM_TIME,
                                                          VAR_RESULT_TO_TIME,
                                                          VAR_NIGHT_SHIFT_BEGIN_TIME,
                                                          VAR_NIGHT_SHIFT_END_TIME)
                                        - GET_AR_CROSSTIME(VAR_RESULT_FROM_TIME_2,
                                                           VAR_RESULT_TO_TIME_2,
                                                           VAR_SHIFT_LUNCH_FROM_TIME,
                                                           VAR_SHIFT_LUNCH_TO_TIME)) * 24 * 60 );

           ELSE

               VAR_NIGHT_HOURS := CEIL(GET_AR_CROSSTIME(VAR_RESULT_FROM_TIME,
                                                    VAR_RESULT_TO_TIME,
                                                    VAR_NIGHT_SHIFT_BEGIN_TIME,
                                                    VAR_NIGHT_SHIFT_END_TIME) * 24 * 60 );

           END IF;

      END IF;

    END IF;

    IF VAR_NIGHT_HOURS < 0 THEN
      VAR_NIGHT_HOURS := 0;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_NIGHT_HOURS := 0;
  END;
  VAR_NIGHT_HOURS := ROUND(VAR_NIGHT_HOURS, 3);
  IF VAR_NIGHT_HOURS >= 420 AND IN_SHIFT_NO = '90000447' THEN VAR_NIGHT_HOURS := VAR_NIGHT_HOURS - 25; END IF;
  RETURN VAR_NIGHT_HOURS;
END AR_GET_NIGHT_WORK_HOURS;
/

