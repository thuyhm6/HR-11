CREATE OR REPLACE FUNCTION "GET_PA_PROJECT_VALUE_LGEPN" (IN_CPNY_ID    IN VARCHAR2, --法人
                                                IN_PAMONTH    IN VARCHAR2, --工资月
                                                IN_PERSONID   IN VARCHAR2, --工号
                                                IN_STAT_NO    IN VARCHAR2, --区间号
                                                IN_TYPE_GROUP IN VARCHAR2, --人员类型组
                                                IN_EMP_TYPE   IN VARCHAR2, --人员类型
                                                IN_FLAG       IN VARCHAR2, --区分
                                                IN_LONG_MONTH IN NUMBER, --长期病假月数
                                                IN_YINGCHUQIN_GR IN NUMBER, --个人应出勤
                                                IN_YINGCHUQIN_GS IN NUMBER, --个人应出勤
                                                IN_OT_SY IN NUMBER, --加班试用时数
                                                IN_OT_ZS IN NUMBER) --加班正式时数
 RETURN NUMBER IS
  V_START_DATE      DATE;
  V_END_DATE        DATE;
  V_DATE_STARTED    DATE;
  V_PSTR            VARCHAR2(5000);
  V_PSTR2           VARCHAR2(5000);
  V_PSTR3           VARCHAR2(5000);

  V_TABLE_NAME      VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID);
  V_TABLE_NAME_LAST VARCHAR2(30) := 'AR_DETAIL_LASTMONTH_' ||
                                    UPPER(IN_CPNY_ID);
  V_RETURN          NUMBER; --返回值
  V_RATE            NUMBER;
  V1                NUMBER;
  V2                NUMBER;
  V3                NUMBER;
  V4                NUMBER;
  V5                NUMBER;
  V_TYPE_MD         VARCHAR2(5);
  V_STATUS          VARCHAR2(20);
  V_STATUS_FLAG NUMBER;--当月是否转正
  V_BASEWAGE_FLAG NUMBER;--当月是否号奉发生变化
  V_CHANGEWAGE_FLAG NUMBER;--当月是否号奉发生变化
  /*IN_FLAG：--B为基本工资标准，C为变动工资标准，F1为津贴1，F2为津贴2
  S为月基本工资，V为变动/成果工资
  POT为平日加班费,ZOT为周末加班费,FOT为法定加班费,ZS_OT追溯加班费
  CD迟到扣减,ZT早退扣减,KG旷工扣减
  BJ病假扣减,SJ事假扣减,JJ季节休假扣减
  XZ休职扣减，LBJ长期病假扣减
  员工状态：14891为正式，1373实习，1374试用
  日期类型：1440平日，1441公休，1442节假
  */
BEGIN
  --考勤月开始时间,结束时间
  SELECT GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO),
         GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_START_DATE, V_END_DATE
    FROM DUAL;
  --试用期比例

  BEGIN
    SELECT V.PROB_PAY_RAT,DATE_STARTED
      INTO V_RATE,V_DATE_STARTED
      FROM PA_HR_V V
     WHERE V.PERSON_ID = IN_PERSONID
       AND V.CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RATE := 1;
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
                           AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
                           AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
                           AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
                           AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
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
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    ELSIF IN_FLAG = 'C' THEN
      IF IN_YINGCHUQIN_GR <> IN_YINGCHUQIN_GS THEN--如果是入离职的 除以21.75
        SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS * V_RATE / 21.75), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS / 21.75), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE <> '1374';
      ELSE--如果当月没有转正、当月号奉没有发生变化的
        IF V_STATUS_FLAG = 1 AND V_BASEWAGE_FLAG = 1 AND V_CHANGEWAGE_FLAG = 1 THEN
          BEGIN
                SELECT NVL(B.CHANGE_WAGE * V_RATE, 0)
                INTO V1 --试用月工资
                FROM (SELECT T.CHANGE_WAGE,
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
              SELECT NVL(B.CHANGE_WAGE, 0)
                INTO V2 --非试用月工资
                FROM (SELECT T.CHANGE_WAGE,
                                     T.STATUS_CODE,
                                     T.WAGE_TYPE WAGE_TYPE --工资类型
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  = TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B
               WHERE B.WAGE_TYPE = 'M'
                 AND B.STATUS_CODE <> '1374';
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              V2 := 0;
          END;
        ELSE
             SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS * V_RATE / IN_YINGCHUQIN_GS), 0)
            INTO V1 --试用月工资
            FROM (SELECT A.CHANGE_WAGE,
                         A.STATUS_CODE,
                         A.WAGE_TYPE,
                         (SELECT COUNT(S.DATE_STR)
                            FROM HR_EMP_HISTORY_STATUS S
                           WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                             AND S.PERSON_ID = IN_PERSONID
                             AND S.CPNY_ID = IN_CPNY_ID
                             AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                    FROM (SELECT T.CHANGE_WAGE,
                                 T.STATUS_CODE,
                                 MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                                 MIN(T.DATE_STR) START_DATE, --开始日期
                                 MAX(T.DATE_STR) END_DATE --结束日期
                            FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                           WHERE T.PERSON_ID = IN_PERSONID
                             AND T.CPNY_ID = IN_CPNY_ID
                             AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                             AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                           GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                           ORDER BY START_DATE) A) B
           WHERE B.WAGE_TYPE = 'M'
             AND B.STATUS_CODE = '1374';

          SELECT NVL(SUM(B.CHANGE_WAGE * B.YCQ_DAYS / IN_YINGCHUQIN_GS), 0)
            INTO V2 --非试用月工资
            FROM (SELECT A.CHANGE_WAGE,
                         A.STATUS_CODE,
                         A.WAGE_TYPE,
                         (SELECT COUNT(S.DATE_STR)
                            FROM HR_EMP_HISTORY_STATUS S
                           WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                             AND S.PERSON_ID = IN_PERSONID
                             AND S.CPNY_ID = IN_CPNY_ID
                             AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                    FROM (SELECT T.CHANGE_WAGE,
                                 T.STATUS_CODE,
                                 MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                                 MIN(T.DATE_STR) START_DATE, --开始日期
                                 MAX(T.DATE_STR) END_DATE --结束日期
                            FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                           WHERE T.PERSON_ID = IN_PERSONID
                             AND T.CPNY_ID = IN_CPNY_ID
                             AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                             AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                           GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                           ORDER BY START_DATE) A) B
           WHERE B.WAGE_TYPE = 'M'
             AND B.STATUS_CODE <> '1374';
        END IF;
      END IF ;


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
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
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
                         AND S.DATE_TYPE IN ('1440')) YCQ_DAYS
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    ELSIF IN_FLAG = 'POT' THEN
      --平日加班费(平日加班141444，社外平日加班141449 特殊平日加班218198)
      /*V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.QUANTITY,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                '  S.BASE_WAGE   / 8 ' ||
                ' ELSE  S.BASE_WAGE / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'', ''218198'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;*/
         --当月平时加班试用未超过加班上限 平时加班试用正常计算
             /* SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_SY * 1.5 * V_RATE, 0)
                INTO V1
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE = 1374) B;
          --当月平时加班试用未超过加班上限 平时加班正式正常计算
              SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_ZS * 1.5, 0)
                INTO V2
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE <> 1374) B;
               V_RETURN := V1 + V2 ;*/
        SELECT NVL(B.BASE_WAGE / 21.75 / 8 * ( IN_OT_ZS + IN_OT_SY ) * 1.5, 0)
                INTO V_RETURN
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B;
    ELSIF IN_FLAG = 'ZOT' THEN
      --周末加班费(周末加班141445，周末平日加班141450,特殊周末加班278598)
      /*V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                '  S.BASE_WAGE   / 8 ' ||
                ' ELSE  S.BASE_WAGE / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141445'', ''141450'', ''278598'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;*/
      --当月周末加班试用未超过加班上限 周末加班试用正常计算
              /*SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_SY * 2 * V_RATE, 0)
                INTO V1
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE = 1374) B;
          --当月周末加班试用未超过加班上限 周末加班正式正常计算
              SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_ZS * 2 , 0)
                INTO V2
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE <> 1374) B;
               V_RETURN := V1 + V2 ;*/
          SELECT NVL(B.BASE_WAGE / 21.75 / 8 * ( IN_OT_SY + IN_OT_ZS ) * 2 , 0)
            INTO V_RETURN
            FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                 MAX(T.STATUS_CODE)STATUS_CODE
                            FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                           WHERE T.PERSON_ID = IN_PERSONID
                             AND T.CPNY_ID = IN_CPNY_ID
                             AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                     AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B;
    ELSIF IN_FLAG = 'FOT' THEN
      --法定加班费(法定加班141446，法定平日加班141451,特殊法定加班278599)
      /*V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                '  S.BASE_WAGE  / 8 ' ||
                ' ELSE  S.BASE_WAGE / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141446'', ''141451'', ''278599'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;*/
     --当月法定加班试用未超过加班上限 法定加班试用正常计算
             /* SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_SY * 3 * V_RATE, 0)
                INTO V1
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE = 1374) B;
          --当月法定加班试用未超过加班上限 法定加班正式正常计算
              SELECT NVL(B.BASE_WAGE / 21.75 / 8 * IN_OT_ZS * 3 , 0)
                INTO V2
                FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                                     MAX(T.STATUS_CODE)STATUS_CODE
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE <> 1374) B;
               V_RETURN := V1 + V2 ;*/
        SELECT NVL(B.BASE_WAGE / 21.75 / 8 * ( IN_OT_SY + IN_OT_ZS ) * 3 , 0)
          INTO V_RETURN
          FROM (SELECT MAX(T.BASE_WAGE)BASE_WAGE,
                               MAX(T.STATUS_CODE)STATUS_CODE
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                   AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')) B;
    ELSIF IN_FLAG = 'YSOT' THEN
      --从HR_EMP_HISTORY_STATUS表中获取试用期工资
      /*SELECT NVL(MAX(T.BASE_WAGE)/21.75/8*V_RATE,0) INTO V1
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                         AND T.STATUS_CODE = 1374;*/
      --从HR_EMP_HISTORY_STATUS表中获取工资
      SELECT NVL(MAX(T.BASE_WAGE)/21.75/8,0) INTO V2
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD');
                         --AND T.STATUS_CODE <> 1374;
      --如果存在平时延时加班小时数
      SELECT NVL( ROUND( V2 * ( ASL.PINGRI_OT_YANSHI_ZS + ASL.PINGRI_OT_YANSHI_SY ) * 1.5 , 2) +
                ROUND( V2 * ( ASL.ZHOUMO_OT_YANSHI_ZS + ASL.ZHOUMO_OT_YANSHI_SY ) * 2 , 2) +
                ROUND( V2 * ( ASL.FAFING_OT_YANSHI_ZS + ASL.FAFING_OT_YANSHI_SY ) * 3 , 2) ,0)
                INTO V_RETURN
      FROM AR_SUMMARY_LGEPN ASL
      WHERE ASL.AR_MONTH = IN_PAMONTH
      AND ASL.PERSON_ID = IN_PERSONID;
    ELSIF IN_FLAG = 'ZS_OT' THEN
      --追溯平日
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                '  S.BASE_WAGE   / 8 ' ||
                ' ELSE  S.BASE_WAGE  / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'', ''218198'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V1;

      --追溯周末
      V_PSTR2 := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                 '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                 '          HOUR_SALARY * ' || V_RATE ||
                 '         ELSE HOUR_SALARY END),0) ' ||
                 ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                 ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                 ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                 ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                 '  S.BASE_WAGE  / 8 ' ||
                 ' ELSE  S.BASE_WAGE / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141445'', ''141450'', ''278598'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR2);
      EXECUTE IMMEDIATE V_PSTR2
        INTO V2;

      --追溯法定
      V_PSTR3 := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                 '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                 '          HOUR_SALARY * ' || V_RATE ||
                 '         ELSE HOUR_SALARY END),0) ' ||
                 ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                 ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                 ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                 ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                 '  S.BASE_WAGE  / 8 ' ||
                 ' ELSE S.BASE_WAGE  / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141446'', ''141451'', ''278599'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR3);
      EXECUTE IMMEDIATE V_PSTR3
        INTO V3;

      V_RETURN := V1 + V2 + V3;
    ELSIF IN_FLAG = 'CD' THEN
      /*迟到：141441
          小时工资 * 迟到转事假时数
      */
          IF IN_CPNY_ID='LGEPN' THEN
              V_PSTR := 'SELECT NVL(SUM( QUANTITY/60  * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                 -- ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                --  ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 ' ||
                ' (S.BASE_WAGE )/8  ' ||
                ' ELSE (S.BASE_WAGE) / 21.75/8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141441'') A';

          ELSE
              V_PSTR := 'SELECT NVL(SUM( ROUND( ROUND( QUANTITY/15 ,2)+0.49 ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                  ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141441'') A';
          END IF;


        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
    ELSIF IN_FLAG = 'ZT' THEN
      /*早退：141442


      */
      IF IN_CPNY_ID='LGEPN' THEN

         V_PSTR := 'SELECT NVL(SUM( QUANTITY/15  * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE)/8  ' ||
                  ' ELSE (S.BASE_WAGE) / 21.75/8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141442'') A';
      ELSE
         V_PSTR := 'SELECT NVL(SUM( ROUND( ROUND( QUANTITY/15 ,2)+0.49 ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE + S.CHANGE_WAGE)/8  ' ||
                  ' ELSE (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141442'') A';
      END IF;


        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;

     ELSIF IN_FLAG = 'YBJT' THEN
      /*夜班津贴 LGEPN*/
         V_PSTR := 'select  yeban_cishu from AR_SUMMARY_LGEPN a where a.ar_month = '''
                   || IN_PAMONTH||'''' ||  ' AND a.PERSON_ID = ''' || IN_PERSONID || '''';

                   EXECUTE IMMEDIATE V_PSTR
                       INTO  V5;

         V_PSTR := 'SELECT NVL(MAX(DAY_SALARY) * 0.2 * '|| V5 ||',0) ' ||
                  ' FROM (SELECT ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE) ' ||
                  ' ELSE (S.BASE_WAGE) / 21.75' ||
                  ' END DAY_SALARY FROM HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' ||
                  ' AND S.DATE_STR  BETWEEN '''||TO_CHAR(V_START_DATE,'YYYY/MM/DD')||''''||
                  ' AND '''||TO_CHAR(V_END_DATE,'YYYY/MM/DD')||''''||
                  ' AND S.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' ) A';


        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;

     ELSIF IN_FLAG = 'WDK' THEN
      /* 未打卡扣减
       GET_LOUSHUAKA_CNT(IN_PERSONID , IN_CPNY_ID , IN_PAMONTH ) 漏刷卡次数

      */
    SELECT NVL(MAX(T.BASE_WAGE)/21.75/8*4*IN_OT_SY,0) * IN_OT_ZS INTO V_RETURN
                                FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                               WHERE T.PERSON_ID = IN_PERSONID
                                 AND T.CPNY_ID = IN_CPNY_ID
                                 AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD');


    /*V_PSTR := 'SELECT NVL(SUM( QUANTITY * 2 * HOUR_SALARY ),0) ' ||
                  ' FROM (SELECT T.PERSON_ID, ' ||
                  ' 1 AS QUANTITY,S.BASE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE /8  ' ||
                  ' ELSE S.BASE_WAGE / 21.75/8 ' ||
                  ' END HOUR_SALARY FROM AR_MAC_RECORDS_APPLY '||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND replace(t.apply_date,''-'',''/'') = S.DATE_STR' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND S.DATE_STR  BETWEEN '||TO_CHAR(V_START_DATE,'YYYY/MM/DD')||
                  ' AND '||TO_CHAR(V_END_DATE,'YYYY/MM/DD')||
                  ' AND T.ACTIVITY = 1 ) A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;*/
    ELSIF IN_FLAG = 'KG' THEN
      /*旷工：141443，迟到141441，早退141442

          日工资=(基本工资标准+变动标准）/21.75
      */
      --最新的工资信息（日工资，日月区分，正式/试用状态）
      /*BEGIN
        SELECT (A.BASE_WAGE + A.CHANGE_WAGE), A.WAGE_TYPE, A.STATUS_CODE
          INTO V1, V_TYPE_MD, V_STATUS
          FROM (SELECT T.BASE_WAGE,
                       T.CHANGE_WAGE,
                       T.WAGE_TYPE,
                       T.STATUS_CODE
                  FROM HR_EMP_HISTORY_STATUS T
                 WHERE T.CPNY_ID = IN_CPNY_ID
                   AND T.PERSON_ID = IN_PERSONID
                   AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                   AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                 ORDER BY T.DATE_STR DESC) A
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V1        := 0;
          V_TYPE_MD := '';
          V_STATUS  := '';
      END;*/
      --旷工扣款  (基本工资标准+变动/成果工资标准)/月计薪天数*旷工天数
      V_PSTR := 'SELECT NVL(SUM((A.QUANTITY / 8) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DAY_SALARY * ' || V_RATE ||
                '         ELSE DAY_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 ' ||
                ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141443'') A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;


ELSIF IN_FLAG = 'CJKJ' THEN
  --  141463 流产假  141461 产假
      --产假扣减   (基本工资标准+变动/成果工资标准)/月计薪天数*(产假天数+流产假天数)
      V_PSTR := 'SELECT NVL(SUM((A.QUANTITY / 8) * (CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          DAY_SALARY * ' || V_RATE ||
                '         ELSE DAY_SALARY END)),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE)  ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 ' ||
                ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141463'', ''141461'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
       EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
    ELSIF IN_FLAG = 'SJ' THEN
      /*事假：141454


          小时工资*事假总小时数
      */
             V_PSTR := 'SELECT NVL(SUM((A.QUANTITY) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE)/8  ' ||
                  ' ELSE (S.BASE_WAGE) / 21.75/8 ' ||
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


    病假扣除：（累积开始与每年01月工资的考勤开始日）
全年累计病假<30天，基本扣除20：基本/21.75/8*0.2*病假小时数
30<=全年累计病假<90天 ，基本扣除30：基本/21.75/8*0.3*病假小时数
全年累计病假>90天，（基本+成果）扣除50：（基本+成果）/21.75/8*0.5*病假小时数

      */


      V_PSTR := 'select  ROUND(sum(a.quantity)/8,2) from '|| V_TABLE_NAME ||' a where substr(a.ar_month_str,0,4)=  substr('''
                   || IN_PAMONTH||''',0,4)' ||  ' AND a.PERSON_ID = ''' || IN_PERSONID || '''' ||
                   'AND A.ITEM_NO=''141464''';

                   EXECUTE IMMEDIATE V_PSTR
                       INTO  V5;


     IF       V5 >= 90 THEN
              IF IN_CPNY_ID= 'LGEPN' THEN
                 V_PSTR := 'SELECT NVL(SUM((ROUND(A.QUANTITY/8,2) ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE)  * 0.5   ' ||
                  ' ELSE  (S.BASE_WAGE) / 21.75 *0.5 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141464'') A';
              ELSE
                   V_PSTR := 'SELECT NVL(SUM((A.QUANTITY ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE + S.CHANGE_WAGE)  * 0.5   ' ||
                  ' ELSE  (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 *0.5 ' ||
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
      ELSIF     V5 >= 30 AND V5 < 90 THEN

                IF IN_CPNY_ID= 'LGEPN' THEN
                    V_PSTR := 'SELECT NVL(SUM((ROUND(A.QUANTITY/8,2) ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE )  * 0.3   ' ||
                  ' ELSE  (S.BASE_WAGE) / 21.75 *0.3 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141464'') A';
                ELSE

            V_PSTR := 'SELECT NVL(SUM((ROUND(A.QUANTITY,2) ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE + S.CHANGE_WAGE)  * 0.3   ' ||
                  ' ELSE  (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 *0.3 ' ||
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

       ELSIF     V5 < 30 THEN

                 IF IN_CPNY_ID= 'LGEPN' THEN
                    V_PSTR := 'SELECT NVL(SUM((ROUND(A.QUANTITY/8,2)) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE )  * 0.2   ' ||
                  ' ELSE  (S.BASE_WAGE ) / 21.75 *0.2 ' ||
                  ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141464'') A';
                 ELSE

            V_PSTR := 'SELECT NVL(SUM((A.QUANTITY ) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          HOUR_SALARY * ' || V_RATE ||
                  '         ELSE HOUR_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  '  (S.BASE_WAGE + S.CHANGE_WAGE)  * 0.2   ' ||
                  ' ELSE  (S.BASE_WAGE + S.CHANGE_WAGE) / 21.75/8 *0.2 ' ||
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


      END IF;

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
END GET_PA_PROJECT_VALUE_LGEPN;
/

