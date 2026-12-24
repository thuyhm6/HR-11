CREATE OR REPLACE FUNCTION "HR_EXP_DAYS" (IN_CPNY_ID  VARCHAR2,
                                       IN_PAMONTH  VARCHAR2,
                                       IN_PERSONID VARCHAR2,
                                       IN_STAT_NO  VARCHAR2,
                                       IN_FLAG     VARCHAR2) RETURN NUMBER IS
  PRAGMA AUTONOMOUS_TRANSACTION;
  OUT_RETURN_STR  NUMBER := 0;
  I               NUMBER := 0;
  LIST_COUNT      NUMBER := 0;
  VAR_S_STR       VARCHAR2(2000);
  VAR_PRINT       NUMBER := 0; --打印标识
  V_FIRST_DATE    DATE;
  V_MID_DATE      DATE;
  V_LAST_DATE     DATE;
  VAR_DATE_LEFT   DATE;
  V1              NUMBER := 0;
  V2              NUMBER := 0;
  V_COUNT         NUMBER := 0;
  V_MAX_ALLOWANCE NUMBER := 0;
  V_ALLOWANCE_CNT NUMBER := 0;
  V_NUMBER_CNT NUMBER := 0;
   V_DISTINCT_CNT NUMBER := 0;
  V_START_DATE    DATE:=get_ar_start_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
  V_END_DATE     DATE:=get_ar_end_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
   V_ALLOWANCE_TEMP NUMBER := 0;

  --职责
  CURSOR CUS_EXP_LIST(VAR_START DATE, VAR_END DATE) IS
    SELECT DISTINCT PERSON_ID,
                    CHANGE_DATE,
                    POSITION_ALLOWANCE,
                    POSITION_ALLOWANCE_C,
                    NVL(PERCENT_ALLOWANCE / 100, 1) PERCENT_ALLOWANCE,
                    PERCENT_END_DATE
      FROM (SELECT DISTINCT T.PERSON_ID,
                            T.CHANGE_DATE,
                            T.POSITION_ALLOWANCE,
                            POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE T.CHANGE_DATE BETWEEN VAR_START AND VAR_END
               AND T.PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
            UNION ALL
            SELECT DISTINCT T.PERSON_ID,
                            VAR_START,
                            T.POSITION_ALLOWANCE,
                            POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
               AND CHANGE_DATE =
                   (SELECT MAX(CHANGE_DATE)
                      FROM hr_allowance
                     WHERE CHANGE_DATE BETWEEN
                           (SELECT DATE_STARTED
                              FROM HR_EMPLOYEE
                             WHERE PERSON_ID = IN_PERSONID
                               AND ACTIVITY = 1)
                       AND VAR_START
                       AND PERSON_ID = IN_PERSONID)
               AND PERSON_ID NOT IN (SELECT DISTINCT T.PERSON_ID
                                       FROM hr_allowance T
                                      WHERE T.CHANGE_DATE = VAR_START
                                        AND T.PERSON_ID = IN_PERSONID
                                        AND ACTIVITY = 1))
     ORDER BY CHANGE_DATE DESC;
  CUS_EXP_ROW CUS_EXP_LIST%ROWTYPE;

  --营业职取职责
  CURSOR CUS_EXP_LIST2(VAR_START DATE, VAR_END DATE) IS
    SELECT DISTINCT PERSON_ID,
                    CHANGE_DATE,
                    POSITION_ALLOWANCE,
                    NVL(PERCENT_ALLOWANCE / 100, 1) PERCENT_ALLOWANCE,
                    PERCENT_END_DATE
      FROM (SELECT DISTINCT T.PERSON_ID,
                            T.CHANGE_DATE,
                            --T.POSITION_ALLOWANCE,
                            GET_DUTY_DAY(IN_CPNY_ID,
                                         T.PERSON_ID,
                                         TO_CHAR(T.CHANGE_DATE, 'YYYY/MM/DD')) POSITION_ALLOWANCE,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE T.CHANGE_DATE BETWEEN VAR_START AND VAR_END
               AND T.PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
            UNION ALL
            SELECT DISTINCT T.PERSON_ID,
                            VAR_START,
                            --T.POSITION_ALLOWANCE,
                            GET_DUTY_DAY(IN_CPNY_ID,
                                         T.PERSON_ID,
                                         --TO_CHAR(T.CHANGE_DATE, 'YYYY/MM/DD')) POSITION_ALLOWANCE,
                                         --因无历史数据，取不到之前发令当天的记录，故取开始日期
                                         TO_CHAR(VAR_START, 'YYYY/MM/DD')) POSITION_ALLOWANCE,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
               AND CHANGE_DATE =
                   (SELECT MAX(CHANGE_DATE)
                      FROM hr_allowance
                     WHERE CHANGE_DATE BETWEEN
                           (SELECT DATE_STARTED
                              FROM HR_EMPLOYEE
                             WHERE PERSON_ID = IN_PERSONID
                               AND ACTIVITY = 1)
                       AND VAR_START
                       AND PERSON_ID = IN_PERSONID)
               AND PERSON_ID NOT IN (SELECT DISTINCT T.PERSON_ID
                                       FROM hr_allowance T
                                      WHERE T.CHANGE_DATE = VAR_START
                                        AND T.PERSON_ID = IN_PERSONID
                                        AND ACTIVITY = 1))
     ORDER BY CHANGE_DATE DESC;
  CUS_EXP_ROW2 CUS_EXP_LIST2%ROWTYPE;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  OUT_RETURN_STR := 0;
  --删除员工 考勤月内 的数据
  VAR_S_STR := ' DELETE FROM HR_EMP_EXP_DAYS T WHERE T.CPNY_ID = :1 AND PERSON_ID = :2';
  IF VAR_PRINT = 1 THEN
    DBMS_OUTPUT.PUT_LINE(VAR_S_STR);
  END IF;
  EXECUTE IMMEDIATE VAR_S_STR
    USING IN_CPNY_ID, IN_PERSONID;

  --考勤月开始时间
  SELECT get_ar_start_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_FIRST_DATE
    FROM DUAL;
  --考勤月结束时间
  SELECT get_ar_end_date(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_LAST_DATE
    FROM DUAL;
  --员工离职日期
  SELECT EMP.DATE_LEFT
    INTO VAR_DATE_LEFT
    FROM HR_EMPLOYEE EMP
   WHERE EMP.PERSON_ID = IN_PERSONID;

  --G发令
  IF IN_FLAG = 'G' THEN
    SELECT COUNT(1)
      INTO LIST_COUNT
      FROM (SELECT DISTINCT PERSON_ID,
                            CHANGE_DATE,
                            POSITION_ALLOWANCE,
                            POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE T.CHANGE_DATE BETWEEN V_FIRST_DATE AND V_LAST_DATE
               AND T.PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
            UNION ALL
            SELECT DISTINCT T.PERSON_ID,
                            V_FIRST_DATE,
                            T.POSITION_ALLOWANCE,
                            POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
               AND CHANGE_DATE =
                   (SELECT MAX(CHANGE_DATE)
                      FROM hr_allowance
                     WHERE CHANGE_DATE BETWEEN
                           (SELECT DATE_STARTED
                              FROM HR_EMPLOYEE
                             WHERE PERSON_ID = IN_PERSONID
                               AND ACTIVITY = 1)
                       AND V_FIRST_DATE
                       AND PERSON_ID = IN_PERSONID)
               AND PERSON_ID NOT IN (SELECT DISTINCT T.PERSON_ID
                                       FROM hr_allowance T
                                      WHERE T.CHANGE_DATE = V_FIRST_DATE
                                        AND T.PERSON_ID = IN_PERSONID
                                        AND ACTIVITY = 1));
  ELSE
    SELECT COUNT(1)
      INTO LIST_COUNT
      FROM (SELECT DISTINCT PERSON_ID,
                            CHANGE_DATE,
                            --POSITION_ALLOWANCE,
                            GET_DUTY_DAY(IN_CPNY_ID,
                                         T.PERSON_ID,
                                         TO_CHAR(T.CHANGE_DATE, 'YYYY/MM/DD')) POSITION_ALLOWANCE,
                             POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE T.CHANGE_DATE BETWEEN V_FIRST_DATE AND V_LAST_DATE
               AND T.PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
            UNION ALL
            SELECT DISTINCT T.PERSON_ID,
                            V_FIRST_DATE,
                            --T.POSITION_ALLOWANCE,
                            GET_DUTY_DAY(IN_CPNY_ID,
                                         T.PERSON_ID,
                                         TO_CHAR(T.CHANGE_DATE, 'YYYY/MM/DD')) POSITION_ALLOWANCE,
                            POSITION_ALLOWANCE_C,
                            T.PERCENT_ALLOWANCE,
                            ADD_MONTHS(TO_DATE(TO_CHAR(T.CHANGE_DATE,
                                                       'YYYY-MM-DD'),
                                               'YYYY-MM-DD') - 1,
                                       NVL(T.VALID_MONTH, 0)) PERCENT_END_DATE
              FROM hr_allowance T
             WHERE PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
               AND CHANGE_DATE =
                   (SELECT MAX(CHANGE_DATE)
                      FROM hr_allowance
                     WHERE CHANGE_DATE BETWEEN
                           (SELECT DATE_STARTED
                              FROM HR_EMPLOYEE
                             WHERE PERSON_ID = IN_PERSONID
                               AND ACTIVITY = 1)
                       AND V_FIRST_DATE
                       AND PERSON_ID = IN_PERSONID)
               AND PERSON_ID NOT IN (SELECT DISTINCT T.PERSON_ID
                                       FROM hr_allowance T
                                      WHERE T.CHANGE_DATE = V_FIRST_DATE
                                        AND T.PERSON_ID = IN_PERSONID
                                        AND ACTIVITY = 1));
  END IF;

  IF VAR_PRINT = 1 THEN
    DBMS_OUTPUT.PUT_LINE(LIST_COUNT);
  END IF;

  BEGIN
    --G发令
    IF IN_FLAG = 'G' THEN
      OPEN CUS_EXP_LIST(V_FIRST_DATE, V_LAST_DATE);
      LOOP
        FETCH CUS_EXP_LIST
          INTO CUS_EXP_ROW;
        EXIT WHEN CUS_EXP_LIST%NOTFOUND;
        I         := CUS_EXP_LIST%ROWCOUNT;
        IF IN_CPNY_ID = 'LGETA'   THEN
           VAR_S_STR := 'INSERT INTO HR_EMP_EXP_DAYS T ' ||
                     ' (CPNY_ID,PERSON_ID, ALLOWANCE,PERCENT_ALLOWANCE, START_DATE, END_DATE,PERCENT_END_DATE,EXP_DAYS,EXP_RATE_DAYS,CREATE_DATE, CREATED_BY, ACTIVITY)' ||
                     ' VALUES (:0,:1, :2, :3, :4,:5, :6, GET_SCHEDULED_DAYS_LGETA(:7, :8, TO_CHAR(:9,''YYYY-MM-DD''),TO_CHAR(:10,''YYYY-MM-DD'') ) ,GET_SCHEDULED_DAYS(:11, :12, TO_CHAR(:13,''YYYY-MM-DD''),TO_CHAR(:14,''YYYY-MM-DD'') )' ||
                     ' ,SYSDATE, ''AUTO'', 1)';

              IF CUS_EXP_ROW.POSITION_ALLOWANCE_C >= 0 THEN
                V_ALLOWANCE_TEMP := CUS_EXP_ROW.POSITION_ALLOWANCE_C;
              ELSE
                V_ALLOWANCE_TEMP := CUS_EXP_ROW.POSITION_ALLOWANCE;
              END IF;
          ELSIF   IN_CPNY_ID = 'LGEKS'    THEN
                  VAR_S_STR := 'INSERT INTO HR_EMP_EXP_DAYS T ' ||
                     ' (CPNY_ID,PERSON_ID, ALLOWANCE,PERCENT_ALLOWANCE, START_DATE, END_DATE,PERCENT_END_DATE,EXP_DAYS,EXP_RATE_DAYS,CREATE_DATE, CREATED_BY, ACTIVITY)' ||
                     ' VALUES (:0,:1, :2, :3, :4,:5, :6, GET_SCHEDULED_DAYS(:7, :8, TO_CHAR(:9,''YYYY-MM-DD''),TO_CHAR(:10,''YYYY-MM-DD'') ) ,GET_SCHEDULED_DAYS(:11, :12, TO_CHAR(:13,''YYYY-MM-DD''),TO_CHAR(:14,''YYYY-MM-DD'') )' ||
                     ' ,SYSDATE, ''AUTO'', 1)';

              IF CUS_EXP_ROW.POSITION_ALLOWANCE_C >= 0 THEN
                V_ALLOWANCE_TEMP := CUS_EXP_ROW.POSITION_ALLOWANCE_C;
              ELSE
                V_ALLOWANCE_TEMP := CUS_EXP_ROW.POSITION_ALLOWANCE;
              END IF;

         ELSE
            VAR_S_STR := 'INSERT INTO HR_EMP_EXP_DAYS T ' ||
                     ' (CPNY_ID,PERSON_ID, ALLOWANCE,PERCENT_ALLOWANCE, START_DATE, END_DATE,PERCENT_END_DATE,EXP_DAYS,EXP_RATE_DAYS,CREATE_DATE, CREATED_BY, ACTIVITY)' ||
                     ' VALUES (:0,:1, :2, :3, :4,:5, :6, GET_SCHEDULED_DAYS(:7, :8, TO_CHAR(:9,''YYYY-MM-DD''),TO_CHAR(:10,''YYYY-MM-DD'') ) ,GET_SCHEDULED_DAYS(:11, :12, TO_CHAR(:13,''YYYY-MM-DD''),TO_CHAR(:14,''YYYY-MM-DD'') )' ||
                     ' ,SYSDATE, ''AUTO'', 1)';


                V_ALLOWANCE_TEMP := CUS_EXP_ROW.POSITION_ALLOWANCE;

        END IF;




        --第一条时，开始时间为发令日起 ，结束日期为结束日期
        IF I = 1 AND I <> LIST_COUNT THEN
          IF VAR_DATE_LEFT IS NOT NULL AND V_LAST_DATE > VAR_DATE_LEFT THEN
            V_LAST_DATE := VAR_DATE_LEFT;
          END IF;
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, V_ALLOWANCE_TEMP, CUS_EXP_ROW.PERCENT_ALLOWANCE, CUS_EXP_ROW.CHANGE_DATE, V_LAST_DATE, CUS_EXP_ROW.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, V_LAST_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, CUS_EXP_ROW.PERCENT_END_DATE;
          --只有一条数据时，开始时间为生效日期，结束时间为考勤结束月
        ELSIF I = 1 AND I = LIST_COUNT THEN
          IF VAR_DATE_LEFT IS NOT NULL AND V_LAST_DATE > VAR_DATE_LEFT THEN
            V_LAST_DATE := VAR_DATE_LEFT;
          END IF;
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, V_ALLOWANCE_TEMP, CUS_EXP_ROW.PERCENT_ALLOWANCE, CUS_EXP_ROW.CHANGE_DATE, V_LAST_DATE, CUS_EXP_ROW.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, V_LAST_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, CUS_EXP_ROW.PERCENT_END_DATE;
          --最后一条 开始时间为当前的生效日期，结束日期为上一条数据的前一天
        ELSIF I = LIST_COUNT THEN
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, V_ALLOWANCE_TEMP, CUS_EXP_ROW.PERCENT_ALLOWANCE, CUS_EXP_ROW.CHANGE_DATE, V_MID_DATE, CUS_EXP_ROW.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, V_MID_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, CUS_EXP_ROW.PERCENT_END_DATE;
          --中间变化数据 开始时间为当前数据的生效日期，结束日期为上一条的生效日期的前一天
        ELSE
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, V_ALLOWANCE_TEMP, CUS_EXP_ROW.PERCENT_ALLOWANCE, CUS_EXP_ROW.CHANGE_DATE, V_MID_DATE, CUS_EXP_ROW.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, V_MID_DATE, IN_CPNY_ID, CUS_EXP_ROW.PERSON_ID, CUS_EXP_ROW.CHANGE_DATE, CUS_EXP_ROW.PERCENT_END_DATE;
        END IF;
        V_MID_DATE := CUS_EXP_ROW.CHANGE_DATE - 1;
        IF VAR_DATE_LEFT IS NOT NULL AND V_MID_DATE > VAR_DATE_LEFT THEN
          V_MID_DATE := VAR_DATE_LEFT;
        END IF;
        IF VAR_PRINT = 1 THEN
          DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || V_MID_DATE);
        END IF;
      END LOOP;
      CLOSE CUS_EXP_LIST;
    ELSE
      OPEN CUS_EXP_LIST2(V_FIRST_DATE, V_LAST_DATE);
      LOOP
        FETCH CUS_EXP_LIST2
          INTO CUS_EXP_ROW2;
        EXIT WHEN CUS_EXP_LIST2%NOTFOUND;
        I         := CUS_EXP_LIST2%ROWCOUNT;
        VAR_S_STR := 'INSERT INTO HR_EMP_EXP_DAYS T ' ||
                     ' (CPNY_ID,PERSON_ID, ALLOWANCE,PERCENT_ALLOWANCE, START_DATE, END_DATE,PERCENT_END_DATE,EXP_DAYS,EXP_RATE_DAYS,CREATE_DATE, CREATED_BY, ACTIVITY)' ||
                     ' VALUES (:0,:1, :2, :3, :4,:5, :6, GET_SCHEDULED_DAYS(:7, :8, TO_CHAR(:9,''YYYY-MM-DD''),TO_CHAR(:10,''YYYY-MM-DD'') ) ,GET_SCHEDULED_DAYS(:11, :12, TO_CHAR(:13,''YYYY-MM-DD''),TO_CHAR(:14,''YYYY-MM-DD'') )' ||
                     ' ,SYSDATE, ''AUTO'', 1)';
        --第一条时，开始时间为发令日起 ，结束日期为结束日期
        IF I = 1 AND I <> LIST_COUNT THEN
          IF VAR_DATE_LEFT IS NOT NULL AND V_LAST_DATE > VAR_DATE_LEFT THEN
            V_LAST_DATE := VAR_DATE_LEFT;
          END IF;
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.POSITION_ALLOWANCE, CUS_EXP_ROW2.PERCENT_ALLOWANCE, CUS_EXP_ROW2.CHANGE_DATE, V_LAST_DATE, CUS_EXP_ROW2.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, V_LAST_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, CUS_EXP_ROW2.PERCENT_END_DATE;
          --只有一条数据时，开始时间为生效日期，结束时间为考勤结束月
        ELSIF I = 1 AND I = LIST_COUNT THEN
          IF VAR_DATE_LEFT IS NOT NULL AND V_LAST_DATE > VAR_DATE_LEFT THEN
            V_LAST_DATE := VAR_DATE_LEFT;
          END IF;
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.POSITION_ALLOWANCE, CUS_EXP_ROW2.PERCENT_ALLOWANCE, CUS_EXP_ROW2.CHANGE_DATE, V_LAST_DATE, CUS_EXP_ROW2.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, V_LAST_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, CUS_EXP_ROW2.PERCENT_END_DATE;
          --最后一条 开始时间为当前的生效日期，结束日期为上一条数据的前一天
        ELSIF I = LIST_COUNT THEN
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.POSITION_ALLOWANCE, CUS_EXP_ROW2.PERCENT_ALLOWANCE, CUS_EXP_ROW2.CHANGE_DATE, V_MID_DATE, CUS_EXP_ROW2.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, V_MID_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, CUS_EXP_ROW2.PERCENT_END_DATE;
          --中间变化数据 开始时间为当前数据的生效日期，结束日期为上一条的生效日期的前一天
        ELSE
          IF VAR_PRINT = 1 THEN
            DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || VAR_S_STR);
          END IF;
          EXECUTE IMMEDIATE VAR_S_STR
            USING IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.POSITION_ALLOWANCE, CUS_EXP_ROW2.PERCENT_ALLOWANCE, CUS_EXP_ROW2.CHANGE_DATE, V_MID_DATE, CUS_EXP_ROW2.PERCENT_END_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, V_MID_DATE, IN_CPNY_ID, CUS_EXP_ROW2.PERSON_ID, CUS_EXP_ROW2.CHANGE_DATE, CUS_EXP_ROW2.PERCENT_END_DATE;
        END IF;
        V_MID_DATE := CUS_EXP_ROW2.CHANGE_DATE - 1;
        IF VAR_DATE_LEFT IS NOT NULL AND V_MID_DATE > VAR_DATE_LEFT THEN
          V_MID_DATE := VAR_DATE_LEFT;
        END IF;
        IF VAR_PRINT = 1 THEN
          DBMS_OUTPUT.PUT_LINE('i=' || I || '   ' || V_MID_DATE);
        END IF;
      END LOOP;
      CLOSE CUS_EXP_LIST2;
    END IF;

    SELECT COUNT(1)
      INTO V_COUNT
      FROM HR_EMP_EXP_DAYS T
     WHERE T.CPNY_ID = IN_CPNY_ID
       AND T.PERSON_ID = IN_PERSONID
          --AND T.PERCENT_END_DATE NOT BETWEEN T.START_DATE AND T.END_DATE
       AND (T.PERCENT_END_DATE < T.START_DATE OR
           T.PERCENT_END_DATE > T.END_DATE OR T.PERCENT_ALLOWANCE = 1)
       AND T.START_DATE = V_FIRST_DATE
       AND T.END_DATE = V_LAST_DATE;

    SELECT MAX(T.ALLOWANCE * T.PERCENT_ALLOWANCE),COUNT(*)
      INTO V_MAX_ALLOWANCE,V_NUMBER_CNT
      FROM HR_EMP_EXP_DAYS T
     WHERE T.CPNY_ID = IN_CPNY_ID
       AND T.PERSON_ID = IN_PERSONID
          --AND T.PERCENT_END_DATE NOT BETWEEN T.START_DATE AND T.END_DATE
          -- AND T.PERCENT_ALLOWANCE = 1
       AND T.START_DATE >= V_FIRST_DATE
       AND T.END_DATE <= V_LAST_DATE;
    --如果当月只有一条职责(且职责无变化，中间无比例折算)
    IF V_COUNT = 1 THEN
      SELECT NVL(T.ALLOWANCE * (CASE
                   WHEN T.PERCENT_END_DATE > T.END_DATE THEN
                    T.PERCENT_ALLOWANCE
                   ELSE
                    1
                 END),
                 0)
        INTO V1
        FROM HR_EMP_EXP_DAYS T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PERSON_ID = IN_PERSONID
         AND ROWNUM = 1;

      OUT_RETURN_STR := ROUND(V1, 2);
    ELSE
      IF IN_CPNY_ID = 'LGETR' OR IN_CPNY_ID = 'LGETA' OR IN_CPNY_ID = 'LGEYT' OR IN_CPNY_ID = 'LGEKS' THEN

            IF V_NUMBER_CNT >=2 THEN


             SELECT COUNT(*)  INTO V_ALLOWANCE_CNT
                  FROM (SELECT
                               MIN(T.START_DATE) START_DATE,
                               MAX(T.END_DATE) END_DATE
                          FROM HR_EMP_EXP_DAYS T
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND T.START_DATE >=V_START_DATE
                           AND T.END_DATE <= V_END_DATE

                        ) T1
                 WHERE T1.START_DATE = V_START_DATE
                   AND T1.END_DATE = V_END_DATE;

               IF V_ALLOWANCE_CNT = 1 THEN

                  select COUNT(distinct t.allowance) into V_DISTINCT_CNT from   hr_emp_exp_days t
                   WHERE T.PERSON_ID = IN_PERSONID
                     AND T.CPNY_ID = IN_CPNY_ID
                  AND T.START_DATE >=V_START_DATE
                           AND T.END_DATE <= V_END_DATE;

               IF V_DISTINCT_CNT  =1 THEN
                  select DISTINCT T.ALLOWANCE
                    INTO V1
                    from hr_emp_exp_days t
                   WHERE T.PERSON_ID = IN_PERSONID
                     AND T.CPNY_ID = IN_CPNY_ID;
               ELSE
                     SELECT NVL(SUM(T.ALLOWANCE * T.EXP_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE),
                             0)
                    INTO V1
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS < T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;
                  --在比例期间外折算津贴
                  SELECT NVL(SUM(T.ALLOWANCE * T.EXP_RATE_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE +
                                 T.ALLOWANCE * (T.EXP_DAYS - T.EXP_RATE_DAYS) /
                                 21.75),
                             0)
                    INTO V2
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS >= T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;

               END IF;

              ELSE
                     --全部在比例期间内津贴
                  SELECT NVL(SUM(T.ALLOWANCE * T.EXP_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE),
                             0)
                    INTO V1
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS < T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;
                  --在比例期间外折算津贴
                  SELECT NVL(SUM(T.ALLOWANCE * T.EXP_RATE_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE +
                                 T.ALLOWANCE * (T.EXP_DAYS - T.EXP_RATE_DAYS) /
                                 21.75),
                             0)
                    INTO V2
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS >= T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;
                END IF;

            ELSE
              --全部在比例期间内津贴
                  SELECT NVL(SUM(T.ALLOWANCE * T.EXP_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE),
                             0)
                    INTO V1
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS < T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;
                  --在比例期间外折算津贴
                  SELECT NVL(SUM(T.ALLOWANCE * T.EXP_RATE_DAYS / 21.75 *
                                 T.PERCENT_ALLOWANCE +
                                 T.ALLOWANCE * (T.EXP_DAYS - T.EXP_RATE_DAYS) /
                                 21.75),
                             0)
                    INTO V2
                    FROM HR_EMP_EXP_DAYS T
                   WHERE T.EXP_DAYS >= T.EXP_RATE_DAYS
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID = IN_PERSONID;

            END IF;

      ELSE
        /*--如果多条数据的职责津贴和比例一样的话 就取一个
        SELECT COUNT(PERSON_ID)INTO V_COUNT
        FROM
        (SELECT T.PERSON_ID,T.ALLOWANCE,T.PERCENT_ALLOWANCE
        FROM HR_EMP_EXP_DAYS T
         WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.PERSON_ID = IN_PERSONID
           GROUP BY T.PERSON_ID,T.ALLOWANCE,T.PERCENT_ALLOWANCE);

        IF V_COUNT = 1 THEN
          SELECT T.ALLOWANCE * T.PERCENT_ALLOWANCE INTO V1
          FROM HR_EMP_EXP_DAYS T
          WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.PERSON_ID = IN_PERSONID
           GROUP BY T.PERSON_ID,T.ALLOWANCE,T.PERCENT_ALLOWANCE;
        ELSE*/
          --全部在比例期间内津贴
        SELECT NVL(SUM(T.ALLOWANCE * T.EXP_DAYS / 21.75 *
                       T.PERCENT_ALLOWANCE),
                   0)
          INTO V1
          FROM HR_EMP_EXP_DAYS T
         WHERE T.EXP_DAYS < T.EXP_RATE_DAYS
           AND T.CPNY_ID = IN_CPNY_ID
           AND T.PERSON_ID = IN_PERSONID;
        --在比例期间外折算津贴
        SELECT NVL(SUM(T.ALLOWANCE * T.EXP_RATE_DAYS / 21.75 *
                       T.PERCENT_ALLOWANCE +
                       T.ALLOWANCE * (T.EXP_DAYS - T.EXP_RATE_DAYS) / 21.75),
                   0)
          INTO V2
          FROM HR_EMP_EXP_DAYS T
         WHERE T.EXP_DAYS >= T.EXP_RATE_DAYS
           AND T.CPNY_ID = IN_CPNY_ID
           AND T.PERSON_ID = IN_PERSONID;
        --END IF;



      END IF;

      OUT_RETURN_STR := ROUND(V1 + V2, 2);
    END IF;
    --DBMS_OUTPUT.PUT_LINE('OUT_RETURN_STR---------->>' || OUT_RETURN_STR);
    --DBMS_OUTPUT.PUT_LINE('V_MAX_ALLOWANCE---------->>' || V_MAX_ALLOWANCE);
    IF V_COUNT != 1 THEN
      SELECT least(OUT_RETURN_STR, V_MAX_ALLOWANCE)
        INTO OUT_RETURN_STR
        FROM DUAL;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_RETURN_STR := 0;
  END;
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  COMMIT;
  IF OUT_RETURN_STR IS NULL THEN
    OUT_RETURN_STR := 0;
  END IF;
  RETURN OUT_RETURN_STR;
END HR_EXP_DAYS;
/

