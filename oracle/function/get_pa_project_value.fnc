CREATE OR REPLACE FUNCTION "GET_PA_PROJECT_VALUE" (IN_CPNY_ID    IN VARCHAR2, --法人
                                                IN_PAMONTH    IN VARCHAR2, --工资月
                                                IN_PERSONID   IN VARCHAR2, --工号
                                                IN_STAT_NO    IN VARCHAR2, --区间号
                                                IN_TYPE_GROUP IN VARCHAR2, --人员类型组
                                                IN_EMP_TYPE   IN VARCHAR2, --人员类型
                                                IN_FLAG       IN VARCHAR2, --区分
                                                IN_LONG_MONTH IN NUMBER,--长期病假月数
                                                IN_GS_YINGCHUQIN IN NUMBER,--公司应出勤
                                                IN_GR_YINGCHUQIN IN NUMBER,--个人应出勤
                                                IN_PLOW_BASE_PAY IN NUMBER)--最低工资标准)
 RETURN NUMBER IS
  V_START_DATE      DATE;
  V_END_DATE        DATE;
  V_PSTR            VARCHAR2(5000);
  V_PSTR2           VARCHAR2(5000);
  V_PSTR3           VARCHAR2(5000);
  V_TABLE_NAME      VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID);-- || '_FOR_CAL';
  V_TABLE_NAME_LAST VARCHAR2(30) := 'AR_DETAIL_LASTMONTH_' ||
                                    UPPER(IN_CPNY_ID);
  V_RETURN          NUMBER; --返回值
  V_RATE            NUMBER;
  V1                NUMBER;
  V2                NUMBER;
  V3                NUMBER;
  V4                NUMBER;
  V_TYPE_MD         VARCHAR2(5);
  V_STATUS          VARCHAR2(20);
  V5                NUMBER :=0;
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
  --测试工资 先用临时AR_DETAIL_LGETA_FOR_CAL
  --20141124 LGETA

  --考勤月开始时间,结束时间
  SELECT GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO),
         GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO)
    INTO V_START_DATE, V_END_DATE
    FROM DUAL;
  --试用期比例
  BEGIN
    SELECT V.PROB_PAY_RAT
      INTO V_RATE
      FROM PA_HR_V V
     WHERE V.PERSON_ID = IN_PERSONID
       AND V.CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RATE := 1;
  END;
  BEGIN
    --月基本工资
    IF IN_FLAG = 'S' THEN
      SELECT NVL(SUM(B.BASE_WAGE * IN_GR_YINGCHUQIN * V_RATE / IN_GS_YINGCHUQIN), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.BASE_WAGE * IN_GR_YINGCHUQIN / IN_GS_YINGCHUQIN), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                          --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                            /* TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE <> '1374';

      SELECT NVL(SUM(B.BASE_WAGE * IN_GR_YINGCHUQIN * V_RATE), 0)
        INTO V3 --试用日工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.BASE_WAGE * IN_GR_YINGCHUQIN), 0)
        INTO V4 --非试用日工资
        FROM (SELECT A.BASE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.BASE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.BASE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    ELSIF IN_FLAG = 'C' THEN
      SELECT NVL(SUM(B.CHANGE_WAGE * IN_GR_YINGCHUQIN * V_RATE / IN_GS_YINGCHUQIN), 0)
        INTO V1 --试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * IN_GR_YINGCHUQIN / IN_GS_YINGCHUQIN), 0)
        INTO V2 --非试用月工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                          --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'M'
         AND B.STATUS_CODE <> '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * IN_GR_YINGCHUQIN * V_RATE), 0)
        INTO V3 --试用日工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE = '1374';

      SELECT NVL(SUM(B.CHANGE_WAGE * IN_GR_YINGCHUQIN), 0)
        INTO V4 --非试用日工资
        FROM (SELECT A.CHANGE_WAGE,
                     A.STATUS_CODE,
                     A.WAGE_TYPE/*,
                     (SELECT COUNT(S.DATE_STR)
                        FROM HR_EMP_HISTORY_STATUS S
                       WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                         AND S.PERSON_ID = IN_PERSONID
                         AND S.CPNY_ID = IN_CPNY_ID
                         AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS*/
                FROM (SELECT T.CHANGE_WAGE,
                             T.STATUS_CODE,
                             MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                             MIN(T.DATE_STR) START_DATE, --开始日期
                             MAX(T.DATE_STR) END_DATE --结束日期
                        FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                       WHERE T.PERSON_ID = IN_PERSONID
                         AND T.CPNY_ID = IN_CPNY_ID
                         --  AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                         AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                       GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                       ORDER BY START_DATE) A) B
       WHERE B.WAGE_TYPE = 'D'
         AND B.STATUS_CODE <> '1374';

      V_RETURN := V1 + V2 + V3 + V4;
    ELSIF IN_FLAG = 'POT' THEN
      --平日加班费(平日加班141444，社外平日加班141449，特殊平日加班218198)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 1.5 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+' || IN_PLOW_BASE_PAY ||') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'',''218198'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;

    ELSIF IN_FLAG = 'ZOT' THEN
      --周末加班费(周末加班141445，社外周末加班141450，特殊周末加班278598)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 2 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+' || IN_PLOW_BASE_PAY ||') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141445'', ''141450'',''278598'',''217874'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
    ELSIF IN_FLAG = 'FOT' THEN
      --法定加班费(法定加班141446，社外法定加班141451，特殊法定加班278599)
      V_PSTR := 'SELECT NVL(SUM(A.QUANTITY * 3 * CASE ' ||
                '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                '          HOUR_SALARY * ' || V_RATE ||
                '         ELSE HOUR_SALARY END),0) ' ||
                ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                ' GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR) DUTY_FEE ,' ||
                ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+' || IN_PLOW_BASE_PAY ||') / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141446'', ''141451'',''278599'',''217875'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V_RETURN;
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
                ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR)) / 21.75 / 8' ||
                ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                ' T, HR_EMP_HISTORY_STATUS S ' ||
                ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO IN (''141444'', ''141449'',''218198'')) A';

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
                 ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                 ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR)) / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141445'', ''141450'',''278598'')) A';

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
                 ' (S.BASE_WAGE + S.CHANGE_WAGE) / 8 ' ||
                 ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE+GET_DAY_DUTY_FEE(S.CPNY_ID, T.PERSON_ID, T.AR_DATE_STR)) / 21.75 / 8' ||
                 ' END HOUR_SALARY FROM ' || V_TABLE_NAME_LAST ||
                 ' T, HR_EMP_HISTORY_STATUS S ' ||
                 ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                 IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                 ' AND T.AR_MONTH_STR =GET_PRIOR_PAMONTH(''' || IN_PAMONTH ||
                 ''')' || ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                 ' AND T.ITEM_NO IN (''141446'', ''141451'',''278599'')) A';

      --DBMS_OUTPUT.PUT_LINE(V_PSTR3);
      EXECUTE IMMEDIATE V_PSTR3
        INTO V3;

      V_RETURN := V1 + V2 + V3;
    ELSIF IN_FLAG = 'CD' THEN
      /*迟到：141441
          迟到<30分钟次数扣除日工资*0.125
          >30AND <=90分钟次数扣除日工资0.25
          >90分钟次数扣除日工资0.7
          人员类型IN(专门职,技能职,管理职,劳务工) 日工资=(基本工资标准+变动标准）/21.75
          人员类型NOT IN(专门职,技能职,管理职,劳务工) 日工资=基本工资标准/21.75
      */
      IF IN_EMP_TYPE IN ('专门职', '技能职', '管理职', '劳务工') THEN
        V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 30 THEN ' ||
                  ' 0.125 WHEN A.QUANTITY > 30 AND A.QUANTITY <= 90 THEN' ||
                  ' 0.25 WHEN A.QUANTITY > 90 THEN' ||
                  ' 0.7 ELSE 0 END) * (CASE ' ||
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
                  ' AND T.ITEM_NO = ''141441'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      ELSE
        V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY <= 30 THEN ' ||
                  ' 0.125 WHEN A.QUANTITY > 30 AND A.QUANTITY <= 90 THEN' ||
                  ' 0.25 WHEN A.QUANTITY > 90 THEN' ||
                  ' 0.7 ELSE 0 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          DAY_SALARY * ' || V_RATE ||
                  '         ELSE DAY_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE  ' || ' ELSE S.BASE_WAGE / 21.75 ' ||
                  ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141441'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      END IF;
    ELSIF IN_FLAG = 'ZT' THEN
      /*早退：141442
          早退>360分钟次数扣除日工资*0.7
          人员类型IN(管理职、技能职,专门职) 早退>360分钟次数扣除日工资*1
          >120AND <=360分钟次数扣除日工资0.5
          人员类型IN(技能职,劳务工) 日工资=(基本工资标准+变动标准）/21.75
          人员类型NOT IN(技能职,劳务工) 日工资=基本工资标准/21.75
      */
      IF IN_EMP_TYPE IN ('技能职', '劳务工') THEN
        V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY > 120 AND A.QUANTITY <= 360 THEN ' ||
                  ' 0.5 WHEN A.QUANTITY > 360 THEN';
        if IN_EMP_TYPE = '技能职' then
            V_PSTR :=  V_PSTR || ' 1 ' ;
        else
            V_PSTR :=  V_PSTR || ' 0.7 ' ;
        end if;

        V_PSTR :=  V_PSTR ||       ' ELSE 0 END) * (CASE ' ||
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
                  ' AND T.ITEM_NO = ''141442'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      ELSE
        V_PSTR := 'SELECT NVL(SUM((CASE WHEN A.QUANTITY > 120 AND A.QUANTITY <= 360 THEN ' ||
                  ' 0.5 WHEN A.QUANTITY > 360 THEN' ;
        if IN_EMP_TYPE in ('管理职','专门职') then
            V_PSTR :=  V_PSTR || ' 1 ' ;
        else
            V_PSTR :=  V_PSTR || ' 0.7 ' ;
        end if;
        V_PSTR :=  V_PSTR ||  '  ELSE 0 END) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          DAY_SALARY * ' || V_RATE ||
                  '         ELSE DAY_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE  ' || ' ELSE S.BASE_WAGE / 21.75 ' ||
                  ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141442'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      END IF;
    ELSIF IN_FLAG = 'KG' THEN
      /*旷工：141443，迟到141441，早退141442
          迟到三次转一天旷工（试用2次，正式1次怎么算？）
          早退两次转一天旷工
          日工资=(基本工资标准+变动标准）/21.75
      */
      --最新的工资信息（日工资，日月区分，正式/试用状态）
      BEGIN
        SELECT (A.BASE_WAGE + A.CHANGE_WAGE), A.WAGE_TYPE, A.STATUS_CODE
          INTO V1, V_TYPE_MD, V_STATUS
          FROM (SELECT T.BASE_WAGE,
                       T.CHANGE_WAGE,
                       T.WAGE_TYPE,
                       T.STATUS_CODE
                  FROM HR_EMP_HISTORY_STATUS T
                 WHERE T.CPNY_ID = IN_CPNY_ID
                   AND T.PERSON_ID = IN_PERSONID
                  -- AND TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                   AND  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/

                 ORDER BY T.DATE_STR DESC) A
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V1        := 0;
          V_TYPE_MD := '';
          V_STATUS  := '';
      END;
      --旷工扣款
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
        INTO V2;

     /* --迟到次数
      V_PSTR := 'SELECT COUNT(1) FROM ' || V_TABLE_NAME ||
                ' T WHERE T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141441''';
      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V3;*/

      --早退次数
      V_PSTR := 'SELECT COUNT(1) FROM ' || V_TABLE_NAME ||
                ' T WHERE T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                ' AND T.ITEM_NO = ''141442''' ||
                ' AND T.QUANTITY > 0 AND T.QUANTITY <= 120 ';
      --DBMS_OUTPUT.PUT_LINE(V_PSTR);
      EXECUTE IMMEDIATE V_PSTR
        INTO V4;

      /*
      规则：迟到三次转一次旷工，早退两次转一次旷工
      V1：基本工资+变动
      V2：旷工扣款
      V3：迟到次数
      V4：早退次数
      */
      --日工资
      IF V_TYPE_MD = 'D' THEN
        V1 := V1;
      ELSE
        V1 := V1 / 21.75;
      END IF;
      --试用期比例
      IF V_STATUS = '1374' THEN
        V_RATE := V_RATE;
      ELSE
        V_RATE := 1;
      END IF;

     -- V_RETURN := V2 + (TRUNC(V3 / 3) + TRUNC(V4 / 2)) * V_RATE * V1;
      V_RETURN := V2  + TRUNC(V4 / 2) * V_RATE * V1;

    ELSIF IN_FLAG = 'SJ' THEN
      /*事假：141454
      IF管理职、技能职、专门职：
          日工资=(基本工资标准+变动标准）/30
      ELSE
          日工资=(基本工资标准+变动标准）/21.75
      */

      IF IN_EMP_TYPE IN ('管理职', '技能职', '专门职') THEN
        V_PSTR := 'SELECT NVL(SUM((A.QUANTITY / 8) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          DAY_SALARY * ' || V_RATE ||
                  '         ELSE DAY_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE + S.CHANGE_WAGE)  ' ||
                  ' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 30 ' ||
                  ' END DAY_SALARY,ROWNUM ROWNUMCNT FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141454'' ) A ';


        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
         IF IN_CPNY_ID = 'LGETA' AND IN_PLOW_BASE_PAY > 10 THEN
          V_RETURN:= 0;
        END IF;
      ELSE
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
                  ' AND T.ITEM_NO = ''141454'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      END IF;
    ELSIF IN_FLAG = 'BJ' THEN
      /*病假：141464
      IF劳务工：
          日工资=(基本工资标准+变动标准）/21.75
      ELSE
          日工资=基本工资标准/21.75
      */
      IF IN_EMP_TYPE = '劳务工' THEN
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
                  ' AND T.ITEM_NO = ''141464'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      ELSIF IN_EMP_TYPE IN ('技能职','专门职')  THEN

            V_PSTR := 'SELECT NVL(SUM((A.QUANTITY / 8) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          DAY_SALARY * ' || V_RATE ||
                  '         ELSE DAY_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' (S.BASE_WAGE + S.CHANGE_WAGE)  ' ||
                  --' ELSE (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 ' ||
                   ' ELSE CASE  WHEN (S.BASE_WAGE + S.CHANGE_WAGE) / ' || IN_GS_YINGCHUQIN || ' - S.BASE_WAGE / ' || IN_GS_YINGCHUQIN || ' > ' || IN_PLOW_BASE_PAY || ' / 21.75*0.8 ' ||
                   '  THEN S.BASE_WAGE / ' || IN_GS_YINGCHUQIN || '  ELSE (S.BASE_WAGE + S.CHANGE_WAGE) / ' || IN_GS_YINGCHUQIN || ' - ' || IN_PLOW_BASE_PAY || ' / ' || IN_GS_YINGCHUQIN || ' * 0.8  END ' ||
                 -- ' (S.BASE_WAGE+S.CHANGE_WAGE) / 21.75 ' ||
                  ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141464'') A';
      EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;

      ELSE
        V_PSTR := 'SELECT NVL(SUM((A.QUANTITY / 8) * (CASE ' ||
                  '         WHEN A.STATUS_CODE = ''1374'' THEN ' ||
                  '          DAY_SALARY * ' || V_RATE ||
                  '         ELSE DAY_SALARY END)),0) ' ||
                  ' FROM (SELECT T.ITEM_NO,T.PERSON_ID,T.AR_DATE_STR, ' ||
                  ' T.QUANTITY,S.BASE_WAGE,S.CHANGE_WAGE,S.WAGE_TYPE,S.STATUS_CODE, ' ||
                  ' CASE WHEN S.WAGE_TYPE = ''D'' THEN ' ||
                  ' S.BASE_WAGE   ' || ' ELSE S.BASE_WAGE / 21.75 ' ||
                  ' END DAY_SALARY FROM ' || V_TABLE_NAME ||
                  ' T, HR_EMP_HISTORY_STATUS S ' ||
                  ' WHERE T.PERSON_ID = S.PERSON_ID AND S.CPNY_ID = ''' ||
                  IN_CPNY_ID || '''' || ' AND T.AR_DATE_STR = S.DATE_STR' ||
                  ' AND T.AR_MONTH_STR = ''' || IN_PAMONTH || '''' ||
                  ' AND T.PERSON_ID = ''' || IN_PERSONID || '''' ||
                  ' AND T.ITEM_NO = ''141464'') A';

        --DBMS_OUTPUT.PUT_LINE(V_PSTR);
        EXECUTE IMMEDIATE V_PSTR
          INTO V_RETURN;
      END IF;
    ELSIF IN_FLAG = 'LBJ' AND IN_CPNY_ID = 'LGETA' THEN
      /*
      长期病假扣款: 病假141464
      标准1 ：非技能职   基本工资标准/应出勤天数
          技能职 基本工资标准（级号）/应出勤天数
      标准2 ：非技能职   基本工资标准/应出勤天数
          技能职  （基本工资标准（级号）+ 津贴1（工资号奉等级津贴1））/应出勤天数
      扣减公式：（标准1+标准2-标准1*0.8）*长期病假天数
      0.8根据长期病假月数变更
      */
      IF IN_EMP_TYPE IN ( '技能职','专门职') THEN
        SELECT NVL(SUM(((B.BASE_WAGE + B.CHANGE_WAGE) /
                       --DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS)) * B.BJ_DAYS *
                       DECODE(B.WAGE_TYPE, 'D', 1,IN_GS_YINGCHUQIN)-(B.BASE_WAGE *
                       DECODE(IN_LONG_MONTH,
                                     0,
                                     0.8,
                                     1,
                                     0.8,
                                     2,
                                     0.7,
                                     3,
                                     0.6,
                                     0.5)) /
                      -- DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) +
                      DECODE(B.WAGE_TYPE, 'D', 1, IN_GS_YINGCHUQIN)
                       ) * B.BJ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.BASE_WAGE,
                       NVL(A.CHANGE_WAGE, 0) CHANGE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '8096') BJ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE
                         --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                               S.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')*/
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                          /* AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.BASE_WAGE,
                               T.CHANGE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.BASE_WAGE, T.CHANGE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B;
      ELSE
        SELECT NVL(SUM((B.BASE_WAGE /
                      -- DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS)) * B.BJ_DAYS *
                       DECODE(B.WAGE_TYPE, 'D', 1,IN_GS_YINGCHUQIN) - (B.BASE_WAGE *
                       DECODE(IN_LONG_MONTH,
                                     0,
                                     0.8,
                                     1,
                                     0.8,
                                     2,
                                     0.7,
                                     3,
                                     0.6,
                                     0.5)) /
                      -- DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) +
                      DECODE(B.WAGE_TYPE, 'D', 1, IN_GS_YINGCHUQIN)
                       ) * B.BJ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.BASE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '8096') BJ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                               S.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')*/
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                           /*AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.BASE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                  T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                            /* TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.BASE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B;
      END IF;
    ELSIF IN_FLAG = 'XZ' AND IN_CPNY_ID = 'LGETA' THEN
      /*
      休职扣款: 事假141454
      技能职 （基本工资标准（级号）+ 津贴2（工资号奉等级津贴2））/应出勤天数 * 休职天数
      非技能职  基本工资标准/应出勤*休职天数
      */
      IF IN_EMP_TYPE in ( '技能职','专门职') THEN
        SELECT NVL(SUM((B.BASE_WAGE + B.CHANGE_WAGE) /
                       --DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) * B.XZ_DAYS *
                       DECODE(B.WAGE_TYPE, 'D', 1,IN_GS_YINGCHUQIN) * B.XZ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.BASE_WAGE,
                       NVL(A.CHANGE_WAGE, 0) CHANGE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '8058') XZ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                 S.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')*/
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                           /*AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.BASE_WAGE,
                               T.CHANGE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                 T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                            /* TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.BASE_WAGE, T.CHANGE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B;
          --事假超10天 计算到休职
          IF IN_PLOW_BASE_PAY > 10 THEN
          SELECT  NVL(SUM((A.QUANTITY / 8) * (CASE
                       WHEN A.STATUS_CODE = '1374' THEN
                        DAY_SALARY * 0.8
                       ELSE
                        DAY_SALARY
                     END)),
                 0)   INTO V5
              FROM (SELECT T.ITEM_NO,
                           T.PERSON_ID,
                           T.AR_DATE_STR,
                           T.QUANTITY,
                           S.BASE_WAGE,
                           S.CHANGE_WAGE,
                           S.WAGE_TYPE,
                           S.STATUS_CODE,
                           CASE
                             WHEN S.WAGE_TYPE = 'D' THEN
                              (S.BASE_WAGE + S.CHANGE_WAGE)
                             ELSE
                              (S.BASE_WAGE + S.CHANGE_WAGE) / IN_GS_YINGCHUQIN
                           END DAY_SALARY,
                           ROWNUM rownum_
                      FROM AR_DETAIL_LGETA T, HR_EMP_HISTORY_STATUS S
                     WHERE T.PERSON_ID = S.PERSON_ID
                       AND S.CPNY_ID = IN_CPNY_ID
                       AND T.AR_DATE_STR = S.DATE_STR
                       AND T.AR_MONTH_STR = IN_PAMONTH
                       AND T.PERSON_ID =  IN_PERSONID
                       AND T.ITEM_NO = '141454' ) A;
          END IF;

          V_RETURN := V_RETURN + V5;

      ELSE
        SELECT NVL(SUM(B.BASE_WAGE /
                      -- DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) * B.XZ_DAYS *
                       DECODE(B.WAGE_TYPE, 'D', 1, IN_GS_YINGCHUQIN) * B.XZ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.BASE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '8058') XZ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                               S.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')*/
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                           /*AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.BASE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                           T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.BASE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B;
      END IF;
    ELSIF IN_FLAG = 'JJ' AND IN_CPNY_ID = 'LGETA' THEN
      /*
      季节休假扣款: 季节休假217876
      人员类型组=临时职 ：
                基本工资标准+变动成果工资/应出勤*休假天数
      人员类型组=正式职 ：
                 （变动成果工资/应出勤天数*休假天数
      */
      IF IN_TYPE_GROUP = '临时职' THEN
        SELECT NVL(SUM((B.BASE_WAGE+B.CHANGE_WAGE) /
                       --DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) * B.XZ_DAYS *
                       DECODE(B.WAGE_TYPE, 'D', 1,IN_GS_YINGCHUQIN) * B.XZ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.BASE_WAGE,
                       A.CHANGE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '217876') XZ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                              S.DATE_STR  BETWEEN  A.START_DATE AND A.END_DATE*/
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                           /*AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.BASE_WAGE,
                                   T.CHANGE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                                AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                             /*TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.BASE_WAGE, T.CHANGE_WAGE,T.STATUS_CODE
                         ORDER BY START_DATE) A) B;
      ELSIF IN_TYPE_GROUP = '正式职' THEN
        SELECT NVL(SUM(B.CHANGE_WAGE /
                     -- DECODE(B.WAGE_TYPE, 'D', 1, B.ALL_DAYS) * B.XZ_DAYS *
                      DECODE(B.WAGE_TYPE, 'D', 1, IN_GS_YINGCHUQIN) * B.XZ_DAYS *
                       DECODE(B.STATUS_CODE, '1374', V_RATE, 1)),
                   0)
          INTO V_RETURN
          FROM (SELECT A.CHANGE_WAGE,
                       A.STATUS_CODE,
                       A.WAGE_TYPE,
                       (SELECT NVL(SUM(S.QUANTITY / 8), 0)
                          FROM Ar_Detail_Lgeta S
                         WHERE S.AR_DATE_STR BETWEEN A.START_DATE AND
                               A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           --AND S.DATE_TYPE IN ('1440', '1442')
                           AND S.ITEM_NO = '217876') XZ_DAYS--,
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE S.DATE_STR BETWEEN A.START_DATE AND A.END_DATE
                           AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) YCQ_DAYS,*/
                       /*(SELECT COUNT(S.DATE_STR)
                          FROM HR_EMP_HISTORY_STATUS S
                         WHERE --TO_DATE(S.DATE_STR, 'YYYY-MM-DD') BETWEEN
                              S.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')*/
                            /* TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                           /*AND S.PERSON_ID = IN_PERSONID
                           AND S.CPNY_ID = IN_CPNY_ID
                           AND S.DATE_TYPE IN ('1440', '1442')) ALL_DAYS*/
                  FROM (SELECT T.CHANGE_WAGE,
                               T.STATUS_CODE,
                               MAX(T.WAGE_TYPE) WAGE_TYPE, --工资类型
                               MIN(T.DATE_STR) START_DATE, --开始日期
                               MAX(T.DATE_STR) END_DATE --结束日期
                          FROM HR_EMP_HISTORY_STATUS T --员工每日信息状态表
                         WHERE T.PERSON_ID = IN_PERSONID
                           AND T.CPNY_ID = IN_CPNY_ID
                           AND --TO_DATE(T.DATE_STR, 'YYYY-MM-DD') BETWEEN
                                 T.DATE_STR  BETWEEN TO_CHAR(V_START_DATE,'YYYY/MM/DD')
                         AND TO_CHAR(V_END_DATE,'YYYY/MM/DD')
                           /*  TO_CHAR(GET_AR_START_DATE(IN_PAMONTH,
                                               IN_CPNY_ID,
                                               IN_STAT_NO),'YYYY/MM/DD') AND
                             TO_CHAR(GET_AR_END_DATE(IN_PAMONTH,
                                             IN_CPNY_ID,
                                             IN_STAT_NO),'YYYY/MM/DD')*/
                         GROUP BY T.CHANGE_WAGE, T.STATUS_CODE
                         ORDER BY START_DATE) A) B;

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
END GET_PA_PROJECT_VALUE;
/

