CREATE OR REPLACE FUNCTION "GET_LAST_AR_REDUCE_LEGCH" (IN_PAMONTH  IN VARCHAR2,
                                                    IN_PERSONID IN VARCHAR2,
                                                    IN_FLAG     IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN               NUMBER := 0;
  V_COUNT                NUMBER := 0;
  V_COUNT_ZS             NUMBER := 0;
  V_COUNT_SY             NUMBER := 0;
  PRIOR_PAMONTH          VARCHAR2(20) := get_prior_pamonth(IN_PAMONTH); --参数月上月
  LAST_HOUR_SALARY       NUMBER; --上月小时工资
  LAST_HOUR_SALARY_T     NUMBER; --上月试用小时工资
  LAST_DAY_SALARY        NUMBER; --上月日工资
  LAST_DAY_SALARY_T      NUMBER; --上月试用日工资
  LAST_B_SICK_STD        NUMBER; --上月病假日工资标准
  LAST_TRAFFIC_LUNCH_STD NUMBER; --上月交通/午餐日标准
  LAST_CDZT_CNT          NUMBER; --上月迟到早退总次数(试用)
  LAST_CHIDAOZAOTUI_CNT  NUMBER; --上月迟到早退总次数(正式)

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  --判断是否存在追溯数据
  SELECT COUNT(ADLL.PERSON_ID)
    INTO V_COUNT
    FROM AR_DETAIL_LASTMONTH_LGECH ADLL
   WHERE ADLL.AR_MONTH_STR = PRIOR_PAMONTH
     AND ADLL.PERSON_ID = IN_PERSONID;

  IF V_COUNT > 0 THEN
    --追溯病假工资 当上月某日为旷工 追溯申请成病假时 需要把病假工资补齐
    IF IN_FLAG = 'BJGZ' THEN
      --获取上月病假日工资标准
      LAST_B_SICK_STD := GET_LAST_HOUR_SALARY('LGECH',
                                              IN_PAMONTH,
                                              IN_PERSONID,
                                              6);
      --取得需要补的病假天数
      SELECT NVL(SUM(LAST_AR_DETAIL.QUANTITY) / 8, 0) * LAST_B_SICK_STD
        INTO V_RETURN
        FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
       WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
         AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
         AND LAST_AR_DETAIL.ITEM_NO = '141464'
         AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
             (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                FROM AR_DETAIL_LGECH AR_DETAIL
               WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                 AND AR_DETAIL.PERSON_ID = IN_PERSONID
                 AND AR_DETAIL.ITEM_NO = '141443');
      --追溯迟到早退 当上月某日有迟到早退 追溯申请考勤异常删除掉迟到早退时 需要把多扣除的扣款补回
    ELSIF IN_FLAG = 'CDZT' THEN
      --获取上月迟到早退总次数
      LAST_CHIDAOZAOTUI_CNT := GET_LAST_HOUR_SALARY('LGECH',
                                                    IN_PAMONTH,
                                                    IN_PERSONID,
                                                    7);
      --如果上月迟到早退总次数小于等于2 则无需补
      IF LAST_CHIDAOZAOTUI_CNT <= 2 THEN
        RETURN 0;
      END IF;
      --取得追溯删除的迟到早退次数
      SELECT NVL(COUNT(LAST_AR_DETAIL.QUANTITY), 0)
        INTO V_COUNT
        FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
       WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
         AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
         AND LAST_AR_DETAIL.ITEM_NO = '141439'
         AND LAST_AR_DETAIL.PERSON_ID NOT IN
             (SELECT LAST_AR_DETAIL_TEMP.PERSON_ID
                FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL_TEMP
               WHERE LAST_AR_DETAIL_TEMP.AR_DATE_STR =
                     LAST_AR_DETAIL.AR_DATE_STR
                 AND LAST_AR_DETAIL_TEMP.PERSON_ID = IN_PERSONID
                 AND LAST_AR_DETAIL_TEMP.ITEM_NO IN ('141441', '141442'))
         AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
             (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                FROM AR_DETAIL_LGECH AR_DETAIL
               WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                 AND AR_DETAIL.PERSON_ID = IN_PERSONID
                 AND AR_DETAIL.ITEM_NO IN ('141441', '141442'));
      --如果追溯迟到早退是0 则无需补
      IF V_COUNT = 0 THEN
        RETURN 0;
      END IF;
      --如果上月迟到早退总次数 - 追溯迟到早退 < 3 则上月的迟到早退扣款都应该补回
      IF LAST_CHIDAOZAOTUI_CNT - V_COUNT < 3 THEN
        --获取上月迟到早退扣减
        V_RETURN := GET_LAST_HOUR_SALARY('LGECH',
                                         IN_PAMONTH,
                                         IN_PERSONID,
                                         8);
      ELSE
        --获取追溯删除的迟到早退次数分 试用 正式
        SELECT NVL(COUNT(LAST_AR_DETAIL.QUANTITY), 0)
          INTO V_COUNT_SY
          FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
         WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
           AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
           AND LAST_AR_DETAIL.ITEM_NO = '141439'
           AND LAST_AR_DETAIL.STATUS_NAME = '试用'
           AND LAST_AR_DETAIL.PERSON_ID NOT IN
               (SELECT LAST_AR_DETAIL_TEMP.PERSON_ID
                  FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL_TEMP
                 WHERE LAST_AR_DETAIL_TEMP.AR_DATE_STR =
                       LAST_AR_DETAIL.AR_DATE_STR
                   AND LAST_AR_DETAIL_TEMP.PERSON_ID = IN_PERSONID
                   AND LAST_AR_DETAIL_TEMP.ITEM_NO IN ('141441', '141442'))
           AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
               (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                  FROM AR_DETAIL_LGECH AR_DETAIL
                 WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                   AND AR_DETAIL.PERSON_ID = IN_PERSONID
                   AND AR_DETAIL.ITEM_NO IN ('141441', '141442'));
        SELECT NVL(COUNT(LAST_AR_DETAIL.QUANTITY), 0)
          INTO V_COUNT_ZS
          FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
         WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
           AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
           AND LAST_AR_DETAIL.ITEM_NO = '141439'
           AND LAST_AR_DETAIL.STATUS_NAME = '正式'
           AND LAST_AR_DETAIL.PERSON_ID NOT IN
               (SELECT LAST_AR_DETAIL_TEMP.PERSON_ID
                  FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL_TEMP
                 WHERE LAST_AR_DETAIL_TEMP.AR_DATE_STR =
                       LAST_AR_DETAIL.AR_DATE_STR
                   AND LAST_AR_DETAIL_TEMP.PERSON_ID = IN_PERSONID
                   AND LAST_AR_DETAIL_TEMP.ITEM_NO IN ('141441', '141442'))
           AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
               (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                  FROM AR_DETAIL_LGECH AR_DETAIL
                 WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                   AND AR_DETAIL.PERSON_ID = IN_PERSONID
                   AND AR_DETAIL.ITEM_NO IN ('141441', '141442'));

        LAST_HOUR_SALARY := GET_LAST_HOUR_SALARY('LGECH',
                                                 IN_PAMONTH,
                                                 IN_PERSONID,
                                                 1);

        LAST_HOUR_SALARY_T := GET_LAST_HOUR_SALARY('LGECH',
                                                   IN_PAMONTH,
                                                   IN_PERSONID,
                                                   2);
        V_RETURN           := LAST_HOUR_SALARY_T * V_COUNT_SY +
                              LAST_HOUR_SALARY * V_COUNT_ZS;
      END IF;
      --追溯正常出勤 当上月某日为旷工 追溯申请成正常出勤时 需要扣除的旷工扣减补回
    ELSIF IN_FLAG = 'ZCCQ' THEN
      --取得需要补的正常出勤天数
      SELECT NVL(SUM(CASE
                       WHEN QUANTITY > 0 AND
                            QUANTITY <= 4 THEN
                        4
                       WHEN QUANTITY > 4 THEN
                        8
                     END) / 8, 0)
        INTO V_COUNT_SY
        FROM AR_DETAIL_LGECH AR_DETAIL
         WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
           AND AR_DETAIL.PERSON_ID = IN_PERSONID
           AND AR_DETAIL.ITEM_NO = '141443'
           AND (AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR)IN(
           select LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR
  FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
 WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
   AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
   AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        )
   AND LAST_AR_DETAIL.STATUS_NAME = '试用'
           );
        /*FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
       WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
         AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
         AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        )
         AND LAST_AR_DETAIL.STATUS_NAME = '试用'
         AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
             (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                FROM AR_DETAIL_LGECH AR_DETAIL
               WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                 AND AR_DETAIL.PERSON_ID = IN_PERSONID
                 AND AR_DETAIL.ITEM_NO = '141443'));*/
      SELECT NVL(SUM(CASE
                       WHEN QUANTITY > 0 AND
                            QUANTITY <= 4 THEN
                        4
                       WHEN QUANTITY > 4 THEN
                        8
                     END) / 8, 0)
        INTO V_COUNT_ZS
        FROM AR_DETAIL_LGECH AR_DETAIL
         WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
           AND AR_DETAIL.PERSON_ID = IN_PERSONID
           AND AR_DETAIL.ITEM_NO = '141443'
           AND (AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR)IN(
           select LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR
  FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
 WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
   AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
   AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        )
   AND LAST_AR_DETAIL.STATUS_NAME = '正式');
        /*FROM
        (SELECT DISTINCT LAST_AR_DETAIL.AR_DATE_STR,LAST_AR_DETAIL.QUANTITY
        FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
       WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
         AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
         AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        )
         AND LAST_AR_DETAIL.STATUS_NAME = '正式'
         AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
             (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                FROM AR_DETAIL_LGECH AR_DETAIL
               WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                 AND AR_DETAIL.PERSON_ID = IN_PERSONID
                 AND AR_DETAIL.ITEM_NO = '141443'));*/
      IF V_COUNT_SY + V_COUNT_ZS > 0 THEN

        LAST_DAY_SALARY := GET_LAST_HOUR_SALARY('LGECH',
                                                IN_PAMONTH,
                                                IN_PERSONID,
                                                3);

        LAST_DAY_SALARY_T := GET_LAST_HOUR_SALARY('LGECH',
                                                  IN_PAMONTH,
                                                  IN_PERSONID,
                                                  4);
        V_RETURN          := V_COUNT_SY * LAST_DAY_SALARY_T +
                             V_COUNT_ZS * LAST_DAY_SALARY;
      END IF;
      --追溯交通/午餐补贴 当旷工追溯成正常出勤 或者 追溯成年休假时 需要补回交通/午餐补贴
    ELSIF IN_FLAG = 'JTWC' THEN
      --获取上月交通/午餐补贴日标准
      LAST_TRAFFIC_LUNCH_STD := GET_LAST_HOUR_SALARY('LGECH',
                                                     IN_PAMONTH,
                                                     IN_PERSONID,
                                                     9);
      --取得需要补的病假天数
      SELECT NVL(SUM(CASE
                       WHEN QUANTITY > 0 AND
                            QUANTITY <= 4 THEN
                        4
                       WHEN QUANTITY > 4 THEN
                        8
                     END) / 8,
                 0) * LAST_TRAFFIC_LUNCH_STD
        INTO V_RETURN
        FROM AR_DETAIL_LGECH AR_DETAIL
         WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
           AND AR_DETAIL.PERSON_ID = IN_PERSONID
           AND AR_DETAIL.ITEM_NO = '141443'
           AND (AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR)IN(
           select LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR
  FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
 WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
   AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
   AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        ));
        /*FROM
        (SELECT DISTINCT LAST_AR_DETAIL.AR_DATE_STR,LAST_AR_DETAIL.QUANTITY
        FROM AR_DETAIL_LASTMONTH_LGECH LAST_AR_DETAIL
       WHERE LAST_AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
         AND LAST_AR_DETAIL.PERSON_ID = IN_PERSONID
         AND LAST_AR_DETAIL.ITEM_NO IN ('141439', --正常出勤
                                        '141468', --外出
                                        '141469', --出差
                                        '141456', --法定年假
                                        '141457', --福利年假
                                        '141455' --加班调休
                                        )
         AND (LAST_AR_DETAIL.PERSON_ID, LAST_AR_DETAIL.AR_DATE_STR) IN
             (SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR
                FROM AR_DETAIL_LGECH AR_DETAIL
               WHERE AR_DETAIL.AR_MONTH_STR = PRIOR_PAMONTH
                 AND AR_DETAIL.PERSON_ID = IN_PERSONID
                 AND AR_DETAIL.ITEM_NO = '141443'));*/
    END IF;
  END IF;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
  RETURN V_RETURN;
END;
/

