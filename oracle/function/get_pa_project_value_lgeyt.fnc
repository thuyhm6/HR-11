CREATE OR REPLACE FUNCTION "GET_PA_PROJECT_VALUE_LGEYT" (IN_CPNY_ID    IN VARCHAR2, --法人
                                                      IN_PAMONTH    IN VARCHAR2, --工资月
                                                      IN_PERSONID   IN VARCHAR2, --工号
                                                      IN_STAT_NO    IN VARCHAR2, --区间号
                                                      IN_TYPE_GROUP IN VARCHAR2, --人员类型组
                                                      IN_EMP_TYPE   IN VARCHAR2, --人员类型
                                                      IN_FLAG       IN VARCHAR2, --区分
                                                      IN_LONG_MONTH IN NUMBER,
                                                      IN_YINGCHUQIN_GR IN NUMBER, --个人应出勤
                                                      IN_YINGCHUQIN_GS IN NUMBER, --个人应出勤
                                                      IN_OT_SY IN NUMBER, --加班试用时数
                                                      IN_OT_ZS IN NUMBER) --加班正式时数
 RETURN NUMBER IS
  V_START_DATE      DATE;
  V_END_DATE        DATE;
  V_PSTR            VARCHAR2(5000);
  V_PSTR2           VARCHAR2(5000);
  V_PSTR3           VARCHAR2(5000);
  V_TABLE_NAME      VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID);
  V_TABLE_NAME_LAST VARCHAR2(30) := 'AR_DETAIL_LASTMONTH_' ||
                                    UPPER(IN_CPNY_ID);
  V_RETURN          NUMBER :=0; --返回值
  V_RATE            NUMBER;
  V_LOW_HOUR_SALARY NUMBER;
  V1                NUMBER;
  V2                NUMBER;
  V3                NUMBER;
  V4                NUMBER;
  V_TYPE_MD         VARCHAR2(5);
  V_STATUS          VARCHAR2(20);
  V_EMP_TYPE_NAME          VARCHAR2(100);
  V_PAY_GRADE_CNT          NUMBER :=0;
  V_DATE_STR_CNT               NUMBER :=21.75;
   V_STATUS_FLAG NUMBER;--当月是否转正
  V_BASEWAGE_FLAG NUMBER;--当月是否号奉发生变化
  V_CHANGEWAGE_FLAG NUMBER;--当月是否号奉发生变化
  /*IN_FLAG：--B为基本工资标准，C为变动工资标准，F1为津贴1，F2为津贴2
  S为月基本工资，V为变动/成果工资
  POT为平日加班费,ZOT为周末加班费,FOT为法定加班费,ZS_OT追溯加班费
  CD迟到扣减,ZT早退扣减,KG旷工扣减
  BJ病假扣减,SJ事假扣减
  员工状态：14891为正式，1373实习，1374试用
  日期类型：1440平日，1441公休，1442节假
  */
   --级号变化日期游标
  CURSOR PAY_GRADE_STEP IS

         SELECT T.PAY_GRADE,
           T.PAY_STEP,
           MIN(T.DATE_STR) START_DATE,
           MAX(T.DATE_STR) END_DATE
      FROM HR_EMP_HISTORY_STATUS T
     WHERE T.PERSON_ID =IN_PERSONID
       AND T.CPNY_ID = IN_CPNY_ID
        AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
             GET_AR_START_DATE(IN_PAMONTH,
                               IN_CPNY_ID,
                               IN_STAT_NO) AND
             GET_AR_END_DATE(IN_PAMONTH,
                             IN_CPNY_ID,
                             IN_STAT_NO)
     GROUP BY T.PAY_GRADE, T.PAY_STEP
     ORDER BY START_DATE;
BEGIN

  --考勤月开始时间,结束时间
  SELECT GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO),
         GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_START_DATE, V_END_DATE
    FROM DUAL;



  --试用期比例
  BEGIN
    SELECT V.PROB_PAY_RAT,V.EMP_TYPE_NAME
      INTO V_RATE,V_EMP_TYPE_NAME
      FROM PA_HR_V V
     WHERE V.PERSON_ID = IN_PERSONID
       AND V.CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RATE := 0.8;
  END;
  IF (IN_CPNY_ID='LGETR' OR  IN_CPNY_ID='LGEYT' OR  IN_CPNY_ID='LGEQD')  AND ( V_EMP_TYPE_NAME = '技能职' OR V_EMP_TYPE_NAME = '劳务工' OR V_EMP_TYPE_NAME = '临时职' ) THEN
   V_RATE := 1;
   END IF;

  --最低小时工资
  BEGIN
    SELECT F_GET_UNPROMO_LOWS_SALARY(IN_PAMONTH, IN_CPNY_ID, V.INSRAREA_ID) /
           21.75 / 8
      INTO V_LOW_HOUR_SALARY
      FROM PA_HR_V V
     WHERE V.PERSON_ID = IN_PERSONID
       AND V.CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_LOW_HOUR_SALARY := 0;
  END;
BEGIN
    SELECT COUNT(DISTINCT HEHS.STATUS_CODE)
      INTO V_STATUS_FLAG
      FROM HR_EMP_HISTORY_STATUS HEHS
     WHERE HEHS.CPNY_ID = IN_CPNY_ID
		   AND HEHS.PERSON_ID = IN_PERSONID
       AND HEHS.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
       AND TO_CHAR(V_END_DATE,'YYYY/MM/DD');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_STATUS_FLAG := 0;
  END;
  BEGIN
    SELECT COUNT(DISTINCT HEHS.BASE_WAGE)
      INTO V_BASEWAGE_FLAG
      FROM HR_EMP_HISTORY_STATUS HEHS
     WHERE HEHS.CPNY_ID = IN_CPNY_ID
		   AND HEHS.PERSON_ID = IN_PERSONID
       AND HEHS.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
       AND TO_CHAR(V_END_DATE,'YYYY/MM/DD');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_BASEWAGE_FLAG := 0;
  END;
  BEGIN
    SELECT COUNT(DISTINCT HEHS.CHANGE_WAGE)
      INTO V_CHANGEWAGE_FLAG
      FROM HR_EMP_HISTORY_STATUS HEHS
     WHERE HEHS.CPNY_ID = IN_CPNY_ID
		   AND HEHS.PERSON_ID = IN_PERSONID
       AND HEHS.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
       AND TO_CHAR(V_END_DATE,'YYYY/MM/DD');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_CHANGEWAGE_FLAG := 0;
  END;
  BEGIN
    --月基本工资
    IF IN_FLAG = 'S' THEN
     IF IN_YINGCHUQIN_GR <> IN_YINGCHUQIN_GS THEN--如果是入离职的 除以21.75
      SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS * V_RATE / 21.75), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                          AND s.STATUS_CODE != '1375'
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                          AND T.STATUS_CODE != '1375'
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                          AND T.STATUS_CODE!='1375'
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS / 21.75), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND s.STATUS_CODE != '1375'
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                         AND T.STATUS_CODE!='1375'
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE <> '1374';
  ELSE--如果当月没有转正、当月号奉没有发生变化的
        IF V_STATUS_FLAG = 1 AND V_BASEWAGE_FLAG = 1 AND V_CHANGEWAGE_FLAG = 1 THEN
          BEGIN
             SELECT NVL(B.BASE_WAGE * V_RATE , 0)
            INTO V1 --试用月工资
            FROM (SELECT T.BASE_WAGE,
                                 T.STATUS_CODE,
                                 T.WAGE_TYPE WAGE_TYPE --工资类型
                            FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                           WHERE T.PERSON_ID = IN_PERSONID
                             AND T.CPNY_ID = IN_CPNY_ID
                             AND  T.DATE_STR = TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B
           WHERE B.WAGE_TYPE = 'M'
             AND B.STATUS_CODE = '1374';
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              V1 := 0;
          END;
          BEGIN
            SELECT NVL(B.BASE_WAGE, 0)
              INTO V2 --非试用月工资
              FROM (SELECT T.BASE_WAGE,
                                   T.STATUS_CODE,
                                   T.WAGE_TYPE WAGE_TYPE --工资类型
                              FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                             WHERE T.PERSON_ID = IN_PERSONID
                               AND T.CPNY_ID = IN_CPNY_ID
                               AND  T.DATE_STR = TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B
             WHERE B.WAGE_TYPE = 'M'
               AND B.STATUS_CODE <> '1374';
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              V2 := 0;
          END;
        ELSE
          SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS * V_RATE / IN_YINGCHUQIN_GS), 0)
          INTO V1 --试用月工资
          FROM (SELECT A.BASE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440','1442')) YCQ_DAYS
                  FROM (SELECT T.BASE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                           AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         GROUP BY T.BASE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B
         WHERE B.WAGE_TYPE = 'M'
           AND B.STATUS_CODE = '1374';

        SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS / IN_YINGCHUQIN_GS), 0)
          INTO V2 --非试用月工资
          FROM (SELECT A.BASE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440','1442')) YCQ_DAYS
                  FROM (SELECT T.BASE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                           AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         GROUP BY T.BASE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B
         WHERE B.WAGE_TYPE = 'M'
           AND B.STATUS_CODE <> '1374';
        END IF;
      END IF;
      SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS * V_RATE), 0)
        INTO V3 --试用日工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.BASE_WAGE * B.YCQ_DAYS), 0)
        INTO V4 --非试用日工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    ELSIF IN_FLAG = 'C' THEN

    IF IN_CPNY_ID='LGETR' THEN
       FOR PAY_ROW IN PAY_GRADE_STEP LOOP

      select COUNT(*) INTO V_PAY_GRADE_CNT
              from (SELECT DISTINCT T1.STATUS_CODE
                    FROM HR_EMP_HISTORY_STATUS T1
                   WHERE T1.PERSON_ID = IN_PERSONID
                     AND T1.CPNY_ID = IN_CPNY_ID
                     AND T1.DATE_STR BETWEEN PAY_ROW.START_DATE AND PAY_ROW.END_DATE
          ) A;

       IF V_PAY_GRADE_CNT >= 2 THEN
            SELECT COUNT(S.DATE_STR)
                  INTO V_DATE_STR_CNT
                  FROM HR_EMP_HISTORY_STATUS S
                 WHERE TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                       GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO) AND
                       GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
                   AND S.PERSON_ID = IN_PERSONID
                   AND S.CPNY_ID = IN_CPNY_ID
                   AND S.DATE_TYPE IN ('1440');
         END IF;


               SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS * V_RATE / V_DATE_STR_CNT), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440','1442' )) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR BETWEEN PAY_ROW.START_DATE AND PAY_ROW.END_DATE
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M';

    /*  SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS / V_DATE_STR_CNT), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR BETWEEN PAY_ROW.START_DATE AND PAY_ROW.END_DATE
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M';          */
       V_RETURN:=  V_RETURN +V1;
       V_DATE_STR_CNT:=21.75;
   END LOOP;

    ELSE
               SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS * V_RATE / V_DATE_STR_CNT), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS / V_DATE_STR_CNT), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE <> '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS * V_RATE), 0)
        INTO V3 --试用日工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS), 0)
        INTO V4 --非试用日工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                             GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO) AND
                             GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO)
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    END IF;





    ELSIF IN_FLAG = 'POT' THEN
      --平日加班费(平日加班141444，社外平日加班141449)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 8 ' ||
                ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'',''298689'',''298690'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'ZOT' THEN
      --周末加班费(周末加班141445，周末平日加班141450)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 8 ' ||
                ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141445'', ''141450'',''298692'',''298693'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'FOT' THEN
      --法定加班费(法定加班141446，法定平日加班141451)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 8 ' ||
                ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE +' || IN_YINGCHUQIN_GR || ' +  ' || IN_YINGCHUQIN_GS || ' +  ' || IN_OT_SY  || ') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141446'', ''141451'',''298695'',''298696'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'ZS_OT' THEN
      --追溯平日
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V1;

      --追溯周末
      V_PSTR2 := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                 '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                 '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                 ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                 ', HOUR_SALARY) * ' || V_RATE ||
                 '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                 ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                 ', HOUR_SALARY) END),0) ' ||
                 ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                 ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                 ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                 ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                 ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141445'', ''141450'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR2);
      EXECUTE IMMEDIATE V_PSTR2
        INTO V2;

      --追溯法定
      V_PSTR3 := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                 '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                 '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                 ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                 ', HOUR_SALARY) * ' || V_RATE ||
                 '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                 ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                 ', HOUR_SALARY) END),0) ' ||
                 ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                 ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                 ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                 ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                 ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141446'', ''141451'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR3);
      EXECUTE IMMEDIATE V_PSTR3
        INTO V3;

      V_RETURN := V1 + V2 + V3;
    ELSIF IN_FLAG = 'ZS_OT1' THEN
      --追溯平日
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

      V_RETURN := V1 + V2 + V3;
    ELSIF IN_FLAG = 'ZS_OT2' THEN
      --追溯周末
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141445'', ''141450'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'ZS_OT3' THEN
      --追溯法定
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) * ' || V_RATE ||
                '         ELSE DECODE(SIGN(' || V_LOW_HOUR_SALARY ||
                ' - HOUR_SALARY), 1, ' || V_LOW_HOUR_SALARY ||
                ', HOUR_SALARY) END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
               --' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141446'', ''141451'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'KG' THEN
      /*旷工：141443
       小时工资(试用)*旷工小时数(试用)+小时工资(正式)*旷工小时数(正式)
      */
      V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141443'') A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'SJ' THEN
      /*事假：141454
      小时工资(试用)*事假小时数(试用)+小时工资(正式)*事假小时数(正式)
      */
      V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141454'') A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'BJ' THEN
      /*病假：141464
      变动/成果工资标准/月计薪天数*试用期支付比例/8*病假小时数(试用)+
      变动/成果工资标准/月计薪天数/8*病假小时数(正式)
      */
      IF IN_CPNY_ID ='LGEYT' OR IN_CPNY_ID ='LGEQD' THEN
         V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * 0.3 * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' S.BASE_WAGE / 8   ' || ' ELSE S.BASE_WAGE  / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141464'') A';
      ELSE
         V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' S.CHANGE_WAGE/8   ' || ' ELSE S.CHANGE_WAGE / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141464'') A';
      END IF;


      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'ZSJ' THEN
      /*迟到141441，早退141442
      迟到 <= 120 以内，每次转 CEIL(迟到/60) 个小时
      早退 <= 120 以内，每次转 CEIL(早退/60) 个小时
      小时工资(试用)*(试用迟到转事假小时数+试用早退转事假小时数)+
      小时工资(正式)*(正式迟到转事假小时数+正式早退转事假小时数)
      */
      V_PSTR := 'SELECT NVL(SUM((CEIL(A.QUANTITY/60)) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.QUANTITY <= 120 ' ||
                ' AND T.ITEM_NO IN (''141441'',''141442'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'ZKG' THEN
      /*迟到141441，早退141442
      迟到 > 120 以内，每次转 CEIL(迟到/240)*4 个小时
      早退 > 120 以内，每次转 CEIL(早退/240)*4 个小时
      小时工资(试用)*8*(试用迟到转旷工天数+试用早退转旷工天数)+
      小时工资(正式)*8*(正式迟到转旷工天数+正式早退转旷工天数)
      */
      V_PSTR := 'SELECT NVL(SUM((CEIL(A.QUANTITY/240)*4) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.QUANTITY > 120 ' ||
                ' AND T.ITEM_NO IN (''141441'',''141442'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF  IN_FLAG = 'CD' THEN

        IF IN_CPNY_ID = 'LGEQD' THEN
           V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 60 THEN ' ||
                  ' 1 WHEN A.QUANTITY > 60 AND A.QUANTITY <= 120 THEN' ||
                  ' 2 WHEN  A.QUANTITY > 120 AND A.QUANTITY <= 180 THEN ' ||
                  ' 3 ELSE 4 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE / 21.75  ' || ' ELSE S.BASE_WAGE / 21.75 /8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141441'') A';
        ELSE
           V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 60 THEN ' ||
                  ' 1 WHEN A.QUANTITY > 60 AND A.QUANTITY <= 120 THEN' ||
                  ' 2 ELSE 3 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE / 21.75  ' || ' ELSE S.BASE_WAGE / 21.75 /8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141441'') A';
        END IF;


         EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF  IN_FLAG = 'ZT' THEN

     IF IN_CPNY_ID = 'LGEQD' THEN
           V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 60 THEN ' ||
                  ' 1 WHEN A.QUANTITY > 60 AND A.QUANTITY <= 120 THEN' ||
                  ' 2 WHEN  A.QUANTITY > 120 AND A.QUANTITY <= 180 THEN ' ||
                  ' 3 ELSE 4 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE / 21.75  ' || ' ELSE S.BASE_WAGE / 21.75 /8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141442'') A';
        ELSE
        V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 60 THEN ' ||
                  ' 1 WHEN A.QUANTITY > 60 AND A.QUANTITY <= 120 THEN' ||
                  ' 2 ELSE 3 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE / 21.75  ' || ' ELSE S.BASE_WAGE / 21.75 /8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141442'') A';
          END IF;
         EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'JHSY' THEN
      /*计划生育手术假：9300
      小时工资(试用)*事假小时数(试用)+小时工资(正式)*事假小时数(正式)
      */
      V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75/8 ' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''9300'') A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSE
      V_RETURN := 0;
    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      --V_RETURN := 0;
      RAISE;
  END;
  --DBMS_OUTPUT.PUT_LINE('V_RETURN =>>>' || V_RETURN || ' V_RATE:' || V_RATE);
  RETURN V_RETURN;
EXCEPTION
  WHEN OTHERS THEN
    --RETURN 0;
    RAISE;
END GET_PA_PROJECT_VALUE_LGEYT;
/

