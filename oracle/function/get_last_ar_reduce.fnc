CREATE OR REPLACE FUNCTION "GET_LAST_AR_REDUCE" (IN_CPNY_ID  IN VARCHAR2,
                                              IN_PAMONTH  IN VARCHAR2,
                                              IN_PERSONID IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN      NUMBER := 0;
  V1            NUMBER := 0; --迟到早退次数
  V1_T          NUMBER := 0; --迟到早退次数
  V2            NUMBER := 0; --转旷工天数
  V2_T          NUMBER := 0; --转旷工天数
  V3            NUMBER := 0; --旷工
  V3_T          NUMBER := 0; --旷工
  V4            NUMBER := 0; --事假
  V4_T          NUMBER := 0; --事假
  V5            NUMBER := 0; --病假
  V5_T          NUMBER := 0; --病假
  V6            NUMBER := 0; --产假
  V6_T          NUMBER := 0; --产假
  V_REDUCE      NUMBER := 0; --扣款合计（追溯后）
  V_REDUCE_LAST NUMBER := 0; --扣款合计（上月）
  --V_COUNT       INT := 0; --计数器
  PRIOR_PAMONTH      VARCHAR2(20) := get_prior_pamonth(IN_PAMONTH); --参数月上月
  LAST_HOUR_SALARY   NUMBER; --上月小时工资
  LAST_HOUR_SALARY_T NUMBER; --上月试用小时工资
  LAST_DAY_SALARY    NUMBER; --上月日工资
  LAST_DAY_SALARY_T  NUMBER; --上月试用日工资
  V_PSTR             VARCHAR2(1000);
  V_TABLE_NAME       VARCHAR2(30) := 'PA_SUMMARY_' || UPPER(IN_CPNY_ID);

BEGIN

  LAST_HOUR_SALARY := GET_LAST_HOUR_SALARY(IN_CPNY_ID,
                                           IN_PAMONTH,
                                           IN_PERSONID,
                                           1);

  LAST_HOUR_SALARY_T := GET_LAST_HOUR_SALARY(IN_CPNY_ID,
                                             IN_PAMONTH,
                                             IN_PERSONID,
                                             2);

  LAST_DAY_SALARY := GET_LAST_HOUR_SALARY(IN_CPNY_ID,
                                          IN_PAMONTH,
                                          IN_PERSONID,
                                          3);

  LAST_DAY_SALARY_T := GET_LAST_HOUR_SALARY(IN_CPNY_ID,
                                            IN_PAMONTH,
                                            IN_PERSONID,
                                            4);

  BEGIN
    IF IN_CPNY_ID = 'LGECH' THEN
      --迟到早退次数
      SELECT COUNT(1)
        INTO V1
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO IN (141441, 141442) --迟到、早退
         AND T.QUANTITY > 0
         AND T.QUANTITY < 60
         AND T.STATUS_NAME = '正式';

      --迟到早退次数
      SELECT COUNT(1)
        INTO V1_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO IN (141441, 141442) --迟到、早退
         AND T.QUANTITY > 0
         AND T.QUANTITY < 60
         AND T.STATUS_NAME = '试用';

      --迟到早退转旷工天数 > 60就转
      SELECT COUNT(1)
        INTO V2
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO IN (141441, 141442) --迟到、早退
         AND T.QUANTITY >= 60
         AND T.STATUS_NAME = '正式';

      --迟到早退转旷工天数 > 60就转
      SELECT COUNT(1)
        INTO V2_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO IN (141441, 141442) --迟到、早退
         AND T.QUANTITY >= 60
         AND T.STATUS_NAME = '试用';

      --旷工天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V3
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141443 --旷工
         AND T.STATUS_NAME = '正式';

      --旷工天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V3_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141443 --旷工
         AND T.STATUS_NAME = '试用';

      --事假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V4
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141454 --事假
         AND T.STATUS_NAME = '正式';

      --事假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V4_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141454 --事假
         AND T.STATUS_NAME = '试用';

      --病假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V5
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141464 --病假
         AND T.STATUS_NAME = '正式';

      --病假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V5_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141464 --病假
         AND T.STATUS_NAME = '试用';

      --产假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V6
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141461 --产假
         AND T.DATE_TYPE IN (1440, 1442) --平日、法定
         AND T.STATUS_NAME = '正式';

      --产假天数
      SELECT NVL(SUM(T.QUANTITY), 0) / 8
        INTO V6_T
        FROM (SELECT A.PERSON_ID,
                     A.AR_MONTH_STR,
                     A.AR_DATE_STR,
                     A.QUANTITY,
                     A.UNIT,
                     A.DATE_TYPE,
                     A.ITEM_NO,
                     A.SHIFT_NO,
                     A.STATUS_CODE,
                     A.STATUS_NAME,
                     A.LOCK_YN
                FROM AR_DETAIL_LASTMONTH_LGECH A
               WHERE A.AR_MONTH_STR = PRIOR_PAMONTH
                 AND A.PERSON_ID = IN_PERSONID
              UNION ALL
              SELECT B.PERSON_ID,
                     B.AR_MONTH_STR,
                     B.AR_DATE_STR,
                     B.QUANTITY,
                     B.UNIT,
                     B.DATE_TYPE,
                     B.ITEM_NO,
                     B.SHIFT_NO,
                     B.STATUS_CODE,
                     B.STATUS_NAME,
                     B.LOCK_YN
                FROM AR_DETAIL_LGECH B
               WHERE B.AR_MONTH_STR = PRIOR_PAMONTH
                 AND B.PERSON_ID = IN_PERSONID
                 AND NOT EXISTS
               (SELECT 'X'
                        FROM AR_DETAIL_LASTMONTH_LGECH L
                       WHERE L.AR_MONTH_STR = PRIOR_PAMONTH
                         AND L.AR_DATE_STR = B.AR_DATE_STR
                         AND L.PERSON_ID = IN_PERSONID)) T
       WHERE T.ITEM_NO = 141461 --产假
         AND T.DATE_TYPE IN (1440, 1442) --平日、法定
         AND T.STATUS_NAME = '试用';

      IF V1 + V1_T >= 3 THEN
        --迟到早退旷工事假病假产假扣款合计-病假补贴
        V_REDUCE := ROUND(V1 * LAST_HOUR_SALARY + V1_T * LAST_HOUR_SALARY_T,
                          2) +
                    ROUND(V2 * LAST_DAY_SALARY + V2_T * LAST_DAY_SALARY_T +
                          V3 * LAST_DAY_SALARY + V3_T * LAST_DAY_SALARY_T,
                          2) +
                    ROUND(V4 * LAST_DAY_SALARY + V4_T * LAST_DAY_SALARY_T,
                          2) +
                    ROUND(V5 * LAST_DAY_SALARY + V5_T * LAST_DAY_SALARY_T,
                          2) - (V5 + V5_T) * 70;
      ELSE
        V_REDUCE := ROUND(V2 * LAST_DAY_SALARY + V2_T * LAST_DAY_SALARY_T +
                          V3 * LAST_DAY_SALARY + V3_T * LAST_DAY_SALARY_T,
                          2) +
                    ROUND(V4 * LAST_DAY_SALARY + V4_T * LAST_DAY_SALARY_T,
                          2) +
                    ROUND(V5 * LAST_DAY_SALARY + V5_T * LAST_DAY_SALARY_T,
                          2) - (V5 + V5_T) * 70;
      END IF;

    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      V_REDUCE := 0;
  END;

  BEGIN
    --上月工资考勤扣款合计
    V_PSTR := ' SELECT NVL(T.AR_DEDUCT_TOTAL,0) ' || ' FROM ' ||
              V_TABLE_NAME || ' T ' ||
              ' WHERE T.PA_MONTH = :1 AND T.PERSON_ID = :2';

    EXECUTE IMMEDIATE V_PSTR
      INTO V_REDUCE_LAST
      USING PRIOR_PAMONTH, IN_PERSONID;
  EXCEPTION
    WHEN OTHERS THEN
      V_REDUCE_LAST := 0;
  END;
  --DBMS_OUTPUT.PUT_LINE('V3:__' || V3);
  --DBMS_OUTPUT.PUT_LINE(V_REDUCE_LAST);
  --DBMS_OUTPUT.PUT_LINE(V_REDUCE);
  --调整金额为 上月扣款合计-追溯后上月扣款合计
  V_RETURN := V_REDUCE_LAST - V_REDUCE;
  --DBMS_OUTPUT.PUT_LINE(V_RETURN);

  RETURN V_RETURN;
END;
/

