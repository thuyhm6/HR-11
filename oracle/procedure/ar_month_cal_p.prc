CREATE OR REPLACE PROCEDURE "AR_MONTH_CAL_P"(IN_PAY_SCHEDULE_NO IN NUMBER, --工资支付计划No
                                             IN_CPNY_ID         IN VARCHAR2,
                                             IN_SUPERVISOR_NO   IN VARCHAR2, --考勤员工号
                                             IN_ADMIN_IP        IN VARCHAR2,
                                             OUT_INFO           OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  /*
         1492, --货币型
         1494, --字符型(50)
         1491, --数值型
         1493, --字符型

  */
  VAR_COUNT                  INT := 0; --计数器
  VAR_STIME                  DATE := SYSDATE; --计算开始时间
  VAR_CREATE_STR             VARCHAR2(20000); --建表表达式
  VAR_UPDATE_STR             VARCHAR2(20000); --计算表达式
  VAR_ALERT_STR              VARCHAR2(20000);
  VAR_CONDITION              VARCHAR2(5000); --公式条件
  VAR_FORMULAR               VARCHAR2(5000); --公式表达式
  VAR_T_STR                  VARCHAR2(5000);
  VAR_LOG_FLAG               NUMBER := 1;
  VAR_T_AR_RESULT_NAME       VARCHAR2(30) := 'T_ARR_' || IN_SUPERVISOR_NO;
  VAR_T_AR_DETAIL_NAME       VARCHAR2(30) := 'T_ARD_' || IN_SUPERVISOR_NO;
  VAR_UPDATEDETAIL_STR       VARCHAR2(20000); --更新语句
  VAR_UPDATEDAILYEMP_STR     VARCHAR2(20000); --更新语句
  VAR_DATE_START             VARCHAR2(10); --区间开始时间
  VAR_DATE_END               VARCHAR2(10); --区间结束时间
  VAR_DATE_START_TEMP        VARCHAR2(10); --区间开始时间
  VAR_DATE_END_TEMP          VARCHAR2(10); --区间结束时间
  VAR_PAY_DATE               VARCHAR2(10); --工资支付日期
  VAR_PAY_START_DATE         VARCHAR2(10); --工资开始日期
  VAR_PAY_END_DATE           VARCHAR2(10); --工资开始日期
  VAR_SALARY_DISTIN          VARCHAR2(15); --工资区分
  VAR_SALARY_DISTIN_NO       VARCHAR2(10); --工资区分
  VAR_PAY_SCHEDULE_NO        VARCHAR2(10); --工资支付计划No
  VAR_AR_MONTH               VARCHAR2(6); --临时的考勤月为了查询AR_DETAIL
  VAR_NEXT_AR_MONTH          VARCHAR2(6); --临时的考勤月为了查询AR_DETAIL
  VAR_GONGSI_YINGCHUQIN_DAYS NUMBER := 0; --公司应出勤
  VAR_OBJ_LOCK               INT := 0; --公司本月工资对象是否生成
  V_STD_WORKHOURS            NUMBER; --公司日历当月总工时数
  VAR_TRAINEE_START_DATE     VARCHAR2(10); --实习开始日期
  VAR_TRAINEE_END_DATE       VARCHAR2(10); --实习结束日期
  V_SHOULD_WORK              NUMBER; --公司应出勤天数
  VAR_MONTH_DAYS             NUMBER; --日历天数 自然月天数
  V_TEMP_NUM                  NUMBER; --临时数字

  --人员实际信息游标
  CURSOR CUS_TRUE_HRINFO(IN_DATE_STR VARCHAR2) IS
    SELECT HEHS.PERSON_ID,
           HEHS.DEPTNO,
           GET_DEPT_NAME(HEHS.DEPTNO, 'vi') DEPT_NAME,
           HEHS.EMP_TYPE_CODE,
           GET_GLOBAL_NAME(HEHS.EMP_TYPE_CODE, 'vi') EMP_TYPE_NAME,
           HEHS.POSITION_NO,
           GET_GLOBAL_NAME(HEHS.POSITION_NO, 'vi') POSITION_NAME,
           HEHS.POST_GRADE_NO,
           GET_GLOBAL_NAME(HEHS.POST_GRADE_NO, 'vi') POST_GRADE,
           HEHS.POST_FAMILY_NO,
           GET_GLOBAL_NAME(HEHS.POST_FAMILY_NO, 'vi') POST_FAMILY,
           HEHS.PAY_STEP_NO,
           GET_GLOBAL_NAME(HEHS.PAY_STEP_NO, 'vi') PAYSTEPNM
      FROM HR_EMP_HISTORY_STATUS HEHS
     WHERE HEHS.CPNY_ID = IN_CPNY_ID
       AND HEHS.DATE_STR =
           (SELECT MAX(TT.DATE_STR)
              FROM HR_EMP_HISTORY_STATUS TT
             WHERE TT.PERSON_ID = HEHS.PERSON_ID
               AND TT.DATE_STR <= IN_DATE_STR)
       AND HEHS.PERSON_ID IN
           (SELECT PPO.PERSON_ID
              FROM PA_PAY_OBJECT PPO
             WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
               AND PPO.INCLUDE_TYPE = 1
               AND PPO.ACTIVITY = 1);

  -- 人事相关字段条件游标
  CURSOR CUS_HR IS
    SELECT DISTINCT_FIELD FIELD_ID
      FROM PA_DISTINCT_LIST
     WHERE TABLE_NAME = 'PA_HR_V'
       AND CPNY_ID = IN_CPNY_ID
 ORDER BY ORDERNO;

  -- 考勤汇总项目游标
  CURSOR CUS_STA_ITEM IS
    SELECT A.ITEM_NO, STA_ITEM_ID, B.UNIT, MIN_UNIT, CAL_ORDER, DATATYPE
      FROM AR_STA_ITEM A, AR_STA_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID
       AND A.ACTIVITY = 1
    --  and a.sta_item_id<>'L_EARLY_TO_ABSENT_HOUR_BELOW'--chenchao
     ORDER BY CAL_ORDER;

  -- 考勤明细项目游标
  CURSOR CUS_ITEM_DETAIL IS
    SELECT DISTINCT A.ITEM_NO, A.ITEM_ID, B.UNIT
      FROM AR_ITEM A, AR_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID;

  -- 考勤公式游标(以汇总项目为条件)
  CURSOR CUS_FORMULAR(IN_ITEM_NO NUMBER) IS
    SELECT FORMULAR_NO, ITEM_NO, CONDITION, FORMULAR
      FROM AR_STA_FORMULAR
     WHERE ITEM_NO = IN_ITEM_NO
       AND CPNY_ID = IN_CPNY_ID;
  /******************************************************************************
     NAME:       AR_MONTH_CAL
     PURPOSE:    汇总月考勤数据
  ******************************************************************************/
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);

  --1.验证是否生成工资对象
  SELECT COUNT(PPO.PAY_SCHEDULE_NO)
    INTO VAR_OBJ_LOCK
    FROM PA_PAY_OBJECT PPO
   WHERE PPO.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     AND PPO.ACTIVITY = 1
     AND PPO.INCLUDE_TYPE = 1;
  IF VAR_OBJ_LOCK = 0 THEN
    BEGIN
      --当月工资对象还未生成,不能进行月考勤计算
      OUT_INFO := 'ERROR: The salary object of the month is have not created, and cannot be counted in monthly attendance.';
      RETURN;
    END;
  END IF;

  /*获取工资支付计划信息*/
  SELECT PPS.PAY_SCHEDULE_NO,
         TO_CHAR(PPS.PAY_DATE, 'YYYY-MM-DD') PAY_DATE,
         get_global_name(PPS.SALARY_DISTIN_NO, 'vi') SALARY_DISTIN,
         PPS.SALARY_DISTIN_NO,
         TO_CHAR(PPS.AR_START_DATE, 'YYYY/MM/DD') AR_START_DATE,
         TO_CHAR(PPS.AR_END_DATE, 'YYYY/MM/DD') AR_END_DATE,
         TO_CHAR(PPS.HR_START_DATE, 'YYYY/MM/DD') HR_START_DATE,
         TO_CHAR(PPS.HR_END_DATE, 'YYYY/MM/DD') HR_END_DATE
    INTO VAR_PAY_SCHEDULE_NO,
         VAR_PAY_DATE,
         VAR_SALARY_DISTIN,
         VAR_SALARY_DISTIN_NO,
         VAR_DATE_START,
         VAR_DATE_END,
         VAR_PAY_START_DATE,
         VAR_PAY_END_DATE
    FROM PA_PAY_SCHEDULE PPS
   WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO;

  /*定义建表"T_AR_RESULT"语句*/
  VAR_CREATE_STR := 'CREATE TABLE ' || VAR_T_AR_RESULT_NAME ||
                    ' AS SELECT ''' || VAR_PAY_SCHEDULE_NO ||
                    ''' AS PAY_SCHEDULE_NO,''' || VAR_PAY_DATE ||
                    ''' AS PAY_DATE, ''' || VAR_SALARY_DISTIN_NO ||
                    ''' AS SALARY_DISTIN_NO, ''' || VAR_SALARY_DISTIN ||
                    ''' AS SALARY_DISTIN, ''' || VAR_DATE_START ||
                    ''' AS AR_START_DATE, ''' || VAR_DATE_END ||
                    ''' AS AR_END_DATE, ''' || VAR_PAY_START_DATE ||
                    ''' AS HR_START_DATE, ''' || VAR_PAY_END_DATE ||
                    ''' AS HR_END_DATE, ''' || IN_SUPERVISOR_NO ||
                    ''' AS CREATED_BY, SYSDATE AS CREATE_DATE,';

  /*循环人事表数据, 创建建表语句*/
  FOR HR_ROW IN CUS_HR LOOP
    VAR_CREATE_STR := VAR_CREATE_STR || 'PA_HR_V.' || HR_ROW.FIELD_ID || ' "' ||
                      HR_ROW.FIELD_ID || '", ';
  END LOOP;

  /*循环考勤汇总项目, 创建建表语句*/
  FOR STA_ITEM_ROW IN CUS_STA_ITEM LOOP
    VAR_CREATE_STR := VAR_CREATE_STR || CASE STA_ITEM_ROW.DATATYPE WHEN '1491' THEN '0' WHEN '1492' THEN '0' ELSE '''                                                  ''' END || ' "' || STA_ITEM_ROW.STA_ITEM_ID || '", ';
  END LOOP;

  /*去掉末尾逗号,加入搜索条件*/
  VAR_CREATE_STR := SUBSTR(VAR_CREATE_STR, 1, LENGTH(VAR_CREATE_STR) - 2) ||
                    ' FROM PA_HR_V,PA_PAY_OBJECT PPO WHERE ' ||
                    ' PPO.PAY_SCHEDULE_NO = ' || IN_PAY_SCHEDULE_NO ||
                    ' AND PA_HR_V.PERSON_ID = PPO.PERSON_ID ' ||
                    ' AND PPO.INCLUDE_TYPE = 1 AND PPO.ACTIVITY = 1 ';

  --VAR_CREATE_STR:=VAR_CREATE_STR||' AND PA_HR_V.PERSON_ID IN (SELECT distinct( D.PERSON_ID )  FROM AR_DETAIL_'||IN_CPNY_ID||'_APPLY D WHERE D.AR_MONTH_STR = '''||VAR_AR_MONTH||''' ) ';

  IF VAR_LOG_FLAG > 0 THEN
    VAR_COUNT := 0;
    WHILE VAR_COUNT * 120 <= LENGTH(VAR_CREATE_STR) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(VAR_CREATE_STR, VAR_COUNT * 120 + 1, 120));
      VAR_COUNT := VAR_COUNT + 1;
    END LOOP;
  END IF;

  --验证表T_AR_RESULT是否存在
  SELECT COUNT(*)
    INTO VAR_COUNT
    FROM USER_TABLES
   WHERE TABLE_NAME = VAR_T_AR_RESULT_NAME;
  --删除已经存在的T_AR_RESULT表
  IF VAR_COUNT > 0 THEN
    EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_RESULT_NAME || ' PURGE ';
  END IF;

  /*创建T_AR_RESULT表*/
  BEGIN

    IF VAR_LOG_FLAG > 0 THEN
      DBMS_OUTPUT.put_line('创建T_AR_RESULT表前' ||
                           TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                 0.005,
                                 2));
    END IF;
    EXECUTE IMMEDIATE VAR_CREATE_STR;
    EXECUTE IMMEDIATE 'alter table ' || VAR_T_AR_RESULT_NAME ||
                      ' add constraint PK_' || VAR_T_AR_RESULT_NAME ||
                      ' primary key (PERSON_ID) ';
    IF VAR_LOG_FLAG > 0 THEN
      DBMS_OUTPUT.put_line('创建T_AR_RESULT表后' ||
                           TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                 0.005,
                                 2));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20101,
                              'Create T_AR_RESULT ERROR: [' || SQLERRM || ']');
  END;
  --根据支付计划的发令结束日期 获取当天的人员信息状态
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('获取员工计算工资的信息前' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                                 0.005,
                                                 2));
  END IF;
  FOR EMPINFO_ROW IN CUS_TRUE_HRINFO(VAR_PAY_END_DATE) LOOP
    VAR_UPDATE_STR := ' UPDATE ' || VAR_T_AR_RESULT_NAME || ' ';
    VAR_UPDATE_STR := VAR_UPDATE_STR || ' SET  DEPTNO=''' ||
                      EMPINFO_ROW.DEPTNO || ''', DEPT_NAME=''' ||
                      EMPINFO_ROW.DEPT_NAME || ''',EMP_TYPE_NAME=''' ||
                        EMPINFO_ROW.EMP_TYPE_NAME || ''',POSITION_NO = '''||
                           EMPINFO_ROW.POSITION_NO || ''',POSITION_NAME=''' ||
                        EMPINFO_ROW.POSITION_NAME || ''',POST_GRADE_NO=''' ||
                      EMPINFO_ROW.POST_GRADE_NO || ''', POST_GRADE=''' ||
                      EMPINFO_ROW.POST_GRADE || ''',POST_FAMILY_NO=''' ||
                      EMPINFO_ROW.POST_FAMILY_NO || ''', POST_FAMILY=''' ||
                      EMPINFO_ROW.POST_FAMILY || '''';
    IF IN_CPNY_ID IN ('HAE') THEN
      VAR_UPDATE_STR := VAR_UPDATE_STR || ',PAY_STEP_NO=''' ||
                        EMPINFO_ROW.PAY_STEP_NO || ''', PAY_STEP_NM=''' ||
                        EMPINFO_ROW.PAYSTEPNM || '''';
    END IF;
    VAR_UPDATE_STR := VAR_UPDATE_STR || '  WHERE PERSON_ID=''' ||
                      EMPINFO_ROW.PERSON_ID || '''';

    IF VAR_LOG_FLAG > 10 THEN
      VAR_COUNT := 0;
      WHILE VAR_COUNT * 120 <= LENGTH(VAR_UPDATE_STR) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(VAR_UPDATE_STR,
                                    VAR_COUNT * 120 + 1,
                                    120));
        VAR_COUNT := VAR_COUNT + 1;
      END LOOP;
    END IF;

    BEGIN
      EXECUTE IMMEDIATE VAR_UPDATE_STR;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '获取员工计算工资的信息 ERROR: [' || SQLERRM || ']');
    END;
  END LOOP;
  
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('获取员工计算工资的信息后' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                                 0.005,
                                                 2));
  END IF;

  /*------------------------------------------------------------------------------------------------------------

  循环考勤项目, 将 AR_DETAIL 行转列, 同时加入日历信息, 生成 T_AR_DETAIL*/
  VAR_CREATE_STR := 'CREATE TABLE ' || VAR_T_AR_DETAIL_NAME ||
                    ' AS SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR, MIN(AR_DETAIL.FROM_TIME) AS FROM_TIME, MAX(AR_DETAIL.TO_TIME) AS TO_TIME,' ||
                    'MAX(AR_DETAIL.SHIFT_NO) AS SHIFT_NO,MAX(AR_DETAIL.DATE_TYPE_REAL) AS DXJFLAG ' ||
                    --',MAX((SELECT 1 FROM AR_CALENDER AC WHERE AC.CPNY_ID = '''||IN_CPNY_ID||''' AND AC.DDATE_STR=AR_DETAIL.AR_DATE_STR AND  AC.TYPEID = ''1442''  )) PAIDDAY'||
                   --', MAX(AR_CALENDER.IWEEK) AS IWEEK, MAX(AR_CALENDER.TYPEID) AS OT_TYPE_ID, MAX(AR_CALENDER.WORKDAYFLAG) AS WORKDAYFLAG ' ||
                    --',MAX((SELECT SHIFT_ID FROM AR_SHIFT010 WHERE SHIFT_NO= AR_DETAIL.SHIFT_NO)) AS SHIFT_ID ' ||
                    --',GET_GLOBAL_NAME(MAX(AR_DETAIL.SHIFT_NO), ''vi'') AS SHIFT_NAME ' ||
                    --',MAX(GET_GLOBAL_NAME(AR_DETAIL.DATE_TYPE, ''vi'')) AS DATE_TYPE_NAME ' ||
                    ',MAX(AR_DETAIL.STATUS_NAME) AS STATUS_NAME ';
  --||',MAX(AR_DETAIL.ALLOWANCE) AS ALLOWANCE ';
  FOR DETAIL_ITEM_ROW IN CUS_ITEM_DETAIL LOOP
    /*将日考勤的项目值统一换算成分钟*/
    VAR_CREATE_STR := VAR_CREATE_STR ||
                      ', SUM(CASE AR_DETAIL.ITEM_NO WHEN ''' ||
                      TO_CHAR(DETAIL_ITEM_ROW.ITEM_NO) ||
                      ''' THEN DECODE(AR_DETAIL.UNIT,'
                     -- HOUR 小时, 1462 分钟
                      ||
                      '''DAY'',AR_DETAIL.QUANTITY*8*60,''HOUR'',AR_DETAIL.QUANTITY*60,AR_DETAIL.QUANTITY) ELSE 0 END) AS "' ||
                      DETAIL_ITEM_ROW.ITEM_ID || '"';
  END LOOP;

  VAR_CREATE_STR := VAR_CREATE_STR || ' FROM AR_DETAIL_' || IN_CPNY_ID ||
                    ' AR_DETAIL WHERE ';
  --VAR_CREATE_STR := VAR_CREATE_STR || ' AR_DETAIL.AR_MONTH_STR = ''' || VAR_AR_MONTH || '''' ||
  VAR_CREATE_STR := VAR_CREATE_STR || '  AR_DETAIL.AR_DATE_STR BETWEEN ''' ||
                    VAR_DATE_START || ''' AND ''' || VAR_DATE_END || '''' ||
                    ' AND AR_DETAIL.ACTIVITY = 1  AND AR_DETAIL.PERSON_ID NOT LIKE ''111111%''AND AR_DETAIL.PERSON_ID IN (SELECT PPO.PERSON_ID ' ||
                    ' FROM PA_PAY_OBJECT PPO WHERE PPO.PAY_SCHEDULE_NO = ' ||
                    IN_PAY_SCHEDULE_NO ||
                    ' AND PPO.INCLUDE_TYPE = 1 AND PPO.ACTIVITY = 1 ) ';

  VAR_CREATE_STR := VAR_CREATE_STR ||
                    ' GROUP BY AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR';

  VAR_COUNT := 0;

  IF VAR_LOG_FLAG > 0 THEN
    WHILE VAR_COUNT * 120 <= LENGTH(VAR_CREATE_STR) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(VAR_CREATE_STR, VAR_COUNT * 120 + 1, 120));
      VAR_COUNT := VAR_COUNT + 1;
    END LOOP;
  END IF;

  /*验证表T_AR_DETAIL是否存在*/
  SELECT COUNT(*)
    INTO VAR_COUNT
    FROM USER_TABLES
   WHERE TABLE_NAME = VAR_T_AR_DETAIL_NAME;

  /*删除已经存在的T_AR_DETAIL表*/
  IF VAR_COUNT > 0 THEN
    EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_DETAIL_NAME || ' PURGE ';
  END IF;

  /*创建T_AR_DETAIL表*/
  BEGIN
    IF VAR_LOG_FLAG > 0 THEN
      DBMS_OUTPUT.put_line('创建T_AR_DETAIL表前' ||
                           TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                 0.005,
                                 2));
    END IF;
    --  dbms_output.put_line('创建T_ARD：'||VAR_CREATE_STR);
    EXECUTE IMMEDIATE VAR_CREATE_STR;
    EXECUTE IMMEDIATE 'alter table ' || VAR_T_AR_DETAIL_NAME ||
                      ' add constraint PK_' || VAR_T_AR_DETAIL_NAME ||
                      ' primary key (PERSON_ID,AR_DATE_STR) ';
    IF VAR_LOG_FLAG > 0 THEN
      DBMS_OUTPUT.put_line('创建T_AR_DETAIL表后' ||
                           TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                 0.005,
                                 2));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN

      RAISE_APPLICATION_ERROR(-20101,
                              'Create T_AR_DETAIL ERROR: [' ||
                              VAR_CREATE_STR || ']');
  END;

  /********************************* 循环汇总项目, 生成计算用SQL***********************************/
  FOR STA_ITEM_ROW IN CUS_STA_ITEM LOOP
    /*取得汇总公式数*/
    SELECT COUNT(*)
      INTO VAR_COUNT
      FROM AR_STA_FORMULAR
     WHERE ITEM_NO = STA_ITEM_ROW.ITEM_NO
       AND CPNY_ID = IN_CPNY_ID;

    /*无公式*/
    IF VAR_COUNT = 0 THEN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET "' ||
                        STA_ITEM_ROW.STA_ITEM_ID || '" = 0';

      /*单一公式*/
    ELSIF VAR_COUNT = 1 THEN
      /*取得唯一的汇总公式*/
      SELECT CONDITION, FORMULAR
        INTO VAR_CONDITION, VAR_FORMULAR
        FROM AR_STA_FORMULAR
       WHERE ITEM_NO = STA_ITEM_ROW.ITEM_NO
         AND CPNY_ID = IN_CPNY_ID;

      /*联合T_AR_RESULT和T_AR_DETAIL表，将汇总计算SQL加上汇总公式(将项目值按照汇总单位换算)
        说明：如果这个考勤汇总项目 公式中 出现 COUNT(班次) MAX(考勤日期)
             班次与考勤日期不会在 第209行进行时间单位转换
             所以这个考勤汇总项目单位必须用"次"做单位
      */
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET "' ||
                        STA_ITEM_ROW.STA_ITEM_ID ||
                        '" = NVL(TRUNC((SELECT DECODE(''' ||
                        STA_ITEM_ROW.UNIT || ''',''DAY'',NVL(' ||
                        VAR_FORMULAR || ', 0)/8/60,''HOUR'',NVL(' ||
                        VAR_FORMULAR || ', 0)/60,NVL(' || VAR_FORMULAR ||
                        ',0) ) FROM ' || VAR_T_AR_RESULT_NAME ||
                        ' STA_ITEM, ' || VAR_T_AR_DETAIL_NAME ||
                        ' ATT_ITEM' ||
                        ' WHERE STA_ITEM.PERSON_ID = ATT_ITEM.PERSON_ID' ||
                        '   AND STA_ITEM.PERSON_ID = ' ||
                        VAR_T_AR_RESULT_NAME || '.PERSON_ID';

      /*如果存在汇总公式的条件，将条件追加到汇总计算SQL*/
      IF VAR_CONDITION IS NOT NULL THEN
        VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ' || VAR_CONDITION;
      END IF;

      --ADD_STRING_CHRS2TEST_P(VAR_UPDATE_STR,VAR_CONDITION,STA_ITEM_ROW.STA_ITEM_ID);
      /*如果汇总公式包含汇总项目,并且不包含count()、max()*/
      IF INSTR(VAR_FORMULAR, 'STA_ITEM') > 0 AND
         INSTR(UPPER(VAR_FORMULAR), 'COUNT') = 0 AND
         INSTR(UPPER(VAR_FORMULAR), 'MAX') = 0 AND
         INSTR(UPPER(VAR_FORMULAR), 'SUM') = 0 THEN
        VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ROWNUM = 1';
        DBMS_OUTPUT.PUT_LINE(INSTR(UPPER(VAR_FORMULAR), 'SUM'));
      END IF;

      /*对汇总项目的值四舍五入*/
      VAR_UPDATE_STR := VAR_UPDATE_STR || ')/' ||
                        TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ' + ' || CASE
                        STA_ITEM_ROW.MIN_UNIT WHEN 0.01 THEN 0.5 ----以前是0.01
       ELSE 0.5 END || ' ) * '
      --|| ' + 0.5) * '
       || TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ', 0)';

      /*多公式*/
    ELSIF VAR_COUNT > 1 THEN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET "' ||
                        STA_ITEM_ROW.STA_ITEM_ID || '" = NVL(TRUNC((';



      /*循环汇总公式CURSOR*/
      FOR FORMULAR_ROW IN CUS_FORMULAR(STA_ITEM_ROW.ITEM_NO) LOOP
        VAR_UPDATE_STR := VAR_UPDATE_STR || '((SELECT DECODE(''' ||
                          STA_ITEM_ROW.UNIT || ''',''DAY'',NVL(' ||
                          FORMULAR_ROW.FORMULAR ||
                          ', 0)/8/60,''HOUR'',NVL(' ||
                          FORMULAR_ROW.FORMULAR || ', 0)/60,NVL(' ||
                          FORMULAR_ROW.FORMULAR || ',0) ) FROM ' ||
                          VAR_T_AR_RESULT_NAME || ' STA_ITEM, ' ||
                          VAR_T_AR_DETAIL_NAME || ' ATT_ITEM' ||
                          ' WHERE STA_ITEM.PERSON_ID = ATT_ITEM.PERSON_ID' ||
                          ' AND STA_ITEM.PERSON_ID = ' ||
                          VAR_T_AR_RESULT_NAME || '.PERSON_ID';

        /*如果存在汇总公式的条件，将条件追加到汇总计算SQL*/
        IF FORMULAR_ROW.CONDITION IS NOT NULL THEN
          VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ' ||
                            FORMULAR_ROW.CONDITION;
        END IF;
        /*如果汇总公式包含汇总项目,并且不包含count()、max()*/
        IF INSTR(FORMULAR_ROW.FORMULAR, 'STA_ITEM') > 0 AND
           INSTR(UPPER(FORMULAR_ROW.FORMULAR), 'COUNT') = 0 AND
           INSTR(UPPER(FORMULAR_ROW.FORMULAR), 'MAX') = 0 AND
           INSTR(UPPER(FORMULAR_ROW.FORMULAR), 'SUM') = 0 THEN
          VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ROWNUM = 1';

        END IF;

        VAR_UPDATE_STR := VAR_UPDATE_STR || ')) + ';
      END LOOP;

      VAR_UPDATE_STR := SUBSTR(VAR_UPDATE_STR,
                               1,
                               LENGTH(VAR_UPDATE_STR) - 3);

      /*对汇总项目的值四舍五入*/
      VAR_UPDATE_STR := VAR_UPDATE_STR || ')/' ||
                        TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ' + ' || CASE
                        STA_ITEM_ROW.MIN_UNIT WHEN 0.01 THEN 0.5 WHEN 0.05 THEN 0.05 ----以前是0.01
       ELSE 0.5 END || ' ) * '
      --|| ' + 0.5) * '
       || TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ', 0)';
    END IF;

    IF VAR_LOG_FLAG > 0 THEN
      VAR_COUNT := 0;

      WHILE VAR_COUNT * 120 <= LENGTH(VAR_UPDATE_STR) LOOP
        DBMS_OUTPUT.PUT_LINE(SUBSTR(VAR_UPDATE_STR,
                                    VAR_COUNT * 120 + 1,
                                    120));
        VAR_COUNT := VAR_COUNT + 1;
      END LOOP;
    END IF;

    BEGIN
      IF VAR_LOG_FLAG > 0 THEN
        DBMS_OUTPUT.put_line('UPDATE前' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                                0.005,
                                                2));
      END IF;
      --DBMS_OUTPUT.put_line (VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;
      --ADD_STRING_CHRS2TEST_P(VAR_UPDATE_STR,VAR_CONDITION,STA_ITEM_ROW.STA_ITEM_ID);
      IF VAR_LOG_FLAG > 0 THEN
        DBMS_OUTPUT.put_line('UPDATE后' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                                0.005,
                                                2));
      END IF;
      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
  END LOOP;
  /********************************* 循环汇总项目, 生成计算用SQL 结束***********************************/

  ----------------------------------------------个别 汇总项目 特殊处理 开始----------------------------------
  --IF IN_CPNY_ID = 'HTSV' THEN
    --HTSV法人特殊化处理 HAE同样
    --HTSV法人应出勤天数统一 26 天  每年由于2月份天数少 需要特殊处理 正式天数    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'WORK_SCHEDULE_DAYS = 26' ||
                        ' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || '''';

      EXECUTE IMMEDIATE VAR_UPDATE_STR;
      
       VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'WORK_SCHEDULE_DAYS = GET_SCHEDULED_DAYS(CPNY_ID,PERSON_ID,''' || VAR_DATE_START ||''','''||VAR_DATE_END||''')' || 
                        ' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''' AND (get_dept_no(PERSON_ID) = ''D11EV930'' OR PERSON_ID IN (''35454939''))';

      EXECUTE IMMEDIATE VAR_UPDATE_STR;
      
      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    --HTSV 当月转正的员工  试用天数为26-正式天数
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'PROBATION_DAYS = PROBATION_DAYS - 1'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND PROBATION_DAYS > 0 AND PROBATION_DAYS + REGULAR_DAYS > 26 ';--AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE )';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    /*
     BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'PROBATION_DAYS = PROBATION_DAYS + 1'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND PROBATION_DAYS > 0 AND REGULAR_DAYS = 0 AND PROBATION_DAYS + REGULAR_DAYS = 25 ';--AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE )';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    */
    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'PROBATION_DAYS = PROBATION_DAYS + 2'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND PROBATION_DAYS > 0 AND PROBATION_DAYS + REGULAR_DAYS = 24 AND TO_CHAR(DATE_STARTED,''YYYY/MM/DD'') <= HR_START_DATE ';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    --HTSV 当月不是入离职的 并且没有正式天数的 试用天数为26
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = WORK_SCHEDULE_DAYS - PROBATION_DAYS' --REGULAR_DAYS-1 --'REGULAR_DAYS = WORK_SCHEDULE_DAYS - PROBATION_DAYS'
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND REGULAR_DAYS > 0 AND PROBATION_DAYS > 0 AND PROBATION_DAYS + REGULAR_DAYS >= 25 ';
                        --||'AND REGULAR_DAYS > 0 AND PROBATION_DAYS > 0 AND PROBATION_DAYS + REGULAR_DAYS > 26';
DBMS_OUTPUT.put_line('处理试用天数:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    --HTSV 当月不是入离职的 并且没有试用天数的 正式天数为26
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = WORK_SCHEDULE_DAYS' --26
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND PROBATION_DAYS = 0 AND ( REGULAR_DAYS > 26 OR ( REGULAR_DAYS < 26 AND TO_CHAR(DATE_STARTED,''YYYY/MM/DD'') <= HR_START_DATE AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE ) ) )';
DBMS_OUTPUT.put_line('处理正式天数:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    --HTSV 当月转正的员工  试用天数为26-正式天数
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'PROBATION_DAYS = 26'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND PROBATION_DAYS > 26 AND REGULAR_DAYS = 0 ';--AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE )';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
   
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'PROBATION_DAYS = PROBATION_DAYS - PROB_SHUTDOWN_LEAVE_DAYS - PROB_SHUTDOWN_50PER_DAYS, REGULAR_DAYS = REGULAR_DAYS - SHUTDOWN_LEAVE_DAYS - SHUTDOWN_50PER_DAYS'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND 1=1 ';--AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE )';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = 22, WORK_SCHEDULE_DAYS = 22'  --26-REGULAR_DAYS
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND REGULAR_DAYS = 23 AND WORK_SCHEDULE_DAYS = 23 ';--AND (DATE_LEFT IS NULL OR TO_CHAR(DATE_LEFT,''YYYY/MM/DD'')>HR_END_DATE )';
DBMS_OUTPUT.put_line('处理正式天数 26-PROBATION_DAYS:'||VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    --Covid 2021/06
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = REGULAR_DAYS + 0, SHUTDOWN_LEAVE_DAYS = SHUTDOWN_LEAVE_DAYS - 0'  --26-REGULAR_DAYS 27 ngay thi  +-1
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND  SHUTDOWN_LEAVE_DAYS > 1 ';
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = REGULAR_DAYS + 0, SHUTDOWN_50PER_DAYS = SHUTDOWN_50PER_DAYS - 0'  --26-REGULAR_DAYS 27 ngay thi  +-1
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND  SHUTDOWN_50PER_DAYS > 1 AND SHUTDOWN_LEAVE_DAYS = 0';
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = REGULAR_DAYS -0, PROBATION_DAYS = PROBATION_DAYS + 0'  --26-REGULAR_DAYS 27 ngay thi  +-1
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND  PROBATION_DAYS > 0 AND PROBATION_DAYS < 26';
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
    
    BEGIN
      VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                        'REGULAR_DAYS = REGULAR_DAYS +0, PROBATION_DAYS = PROBATION_DAYS - 0'  --26-REGULAR_DAYS 27 ngay thi  +-1
                        ||' WHERE PAY_SCHEDULE_NO = ''' || IN_PAY_SCHEDULE_NO || ''''
                        ||'AND  PROBATION_DAYS > 0 AND REGULAR_DAYS = -1';
      EXECUTE IMMEDIATE VAR_UPDATE_STR;

      --COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, 'ERROR:' || VAR_UPDATE_STR);
    END;
     
    
    DBMS_OUTPUT.put_line('UPDATE别 汇总项目 特殊处理后' ||
                         TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                               0.005,
                               2));

  --END IF;

  ----------------------------------------------个别 汇总项目 特殊处理 结束----------------------------------

  ----------------------------------------------操作 ar_summary_ 开始----------------------------------

  /********************删除已经存在该月的备份数据*******************************/

  --检验是否存在以"AR_SUMMARY_"开头
  SELECT COUNT(*)
    INTO var_count
    FROM user_tables
   WHERE table_name = 'AR_SUMMARY_' || in_cpny_id;

  --如果不存在该表，生成该表
  IF var_count = 0 THEN
    EXECUTE IMMEDIATE 'create table AR_SUMMARY_' || in_cpny_id || '( ' ||
                      'PAY_SCHEDULE_NO  VARCHAR2(6), PERSON_ID VARCHAR2(20) )';

    EXECUTE IMMEDIATE 'alter table AR_SUMMARY_' || in_cpny_id ||
                      ' add constraint ' || 'PK_AR_SUMMARY_' || in_cpny_id ||
                      ' primary key (PAY_SCHEDULE_NO, PERSON_ID)';

  END IF;
  /*  */

  -- 更新表结构
  DECLARE
    /* 动态修改AR_SUMMARY_结构 */
    CURSOR CUR_COLUMN_NAME IS
      SELECT COLUMN_NAME,
             MAX(DATA_TYPE) DATA_TYPE,
             MAX(DATA_LENGTH) DATA_LENGTH
        FROM USER_TAB_COLUMNS PA
       WHERE TABLE_NAME = VAR_T_AR_RESULT_NAME
         AND NOT EXISTS
       (SELECT T.COLUMN_NAME
                FROM USER_TAB_COLUMNS T
               WHERE T.TABLE_NAME = 'AR_SUMMARY_' || IN_CPNY_ID
                 AND T.COLUMN_NAME = PA.COLUMN_NAME)
       GROUP BY COLUMN_NAME
       ORDER BY MIN(COLUMN_ID);

    COLUMN_NAME_CUR CUR_COLUMN_NAME%ROWTYPE;
  BEGIN
    -- 添加列信息
    OPEN CUR_COLUMN_NAME;

    LOOP
      FETCH CUR_COLUMN_NAME
        INTO COLUMN_NAME_CUR;

      EXIT WHEN CUR_COLUMN_NAME%NOTFOUND;
      --   DBMS_OUTPUT.put_line ('------------var_alert_str=' || var_alert_str);
      VAR_ALERT_STR := ' alter table TABLE_NAME_T  add ' ||
                       COLUMN_NAME_CUR.COLUMN_NAME || ' ' ||
                       COLUMN_NAME_CUR.DATA_TYPE || CASE
                       COLUMN_NAME_CUR.DATA_TYPE WHEN 'VARCHAR2' THEN ' (' || TO_CHAR(COLUMN_NAME_CUR.DATA_LENGTH) || ') ' WHEN 'CHAR' THEN ' (' || TO_CHAR(COLUMN_NAME_CUR.DATA_LENGTH) || ') ' ELSE '' END;

      /*修改 AR_SUMMARY_ 表*/
      BEGIN
        IF VAR_LOG_FLAG = 1 THEN
          DBMS_OUTPUT.PUT_LINE('----VAR_ALERT_STR:' || VAR_ALERT_STR);
        END IF;

        EXECUTE IMMEDIATE REPLACE(VAR_ALERT_STR,
                                  'TABLE_NAME_T',
                                  'AR_SUMMARY_' || IN_CPNY_ID);

      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  VAR_ALERT_STR || 'ERROR:' || SQLERRM);
      END;

    END LOOP;

    CLOSE CUR_COLUMN_NAME;

  END;

  /*定义T_AR_RESULT表包含的列的CURSOR*/
  DECLARE
    CURSOR CUR_COLUMN_NAME IS
      SELECT COLUMN_NAME
        FROM USER_TAB_COLUMNS
       WHERE TABLE_NAME = VAR_T_AR_RESULT_NAME
       GROUP BY COLUMN_NAME
       ORDER BY MIN(COLUMN_ID);

    COLUMN_NAME_CUR CUR_COLUMN_NAME%ROWTYPE;

    /*取得T_AR_RESULT表的列名的字符串*/
  BEGIN
    OPEN CUR_COLUMN_NAME;

    LOOP
      FETCH CUR_COLUMN_NAME
        INTO COLUMN_NAME_CUR;

      EXIT WHEN CUR_COLUMN_NAME%NOTFOUND;
      VAR_T_STR := VAR_T_STR || '"' || COLUMN_NAME_CUR.COLUMN_NAME || '", ';
    END LOOP;

    CLOSE CUR_COLUMN_NAME;

    VAR_T_STR := SUBSTR(VAR_T_STR, 1, LENGTH(VAR_T_STR) - 2);
  END;

  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('删除已存在的数据前' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                              0.005,
                                              2));
  END IF;
  -- 删除已存在的数据
  EXECUTE IMMEDIATE 'DELETE AR_SUMMARY_' || IN_CPNY_ID || ' T ' ||
                    'WHERE T.PAY_SCHEDULE_NO = ' || IN_PAY_SCHEDULE_NO;
  /*'WHERE EXISTS (SELECT T2.PERSON_ID FROM ' ||
  VAR_T_AR_RESULT_NAME || ' T2 ' ||
  ' WHERE T.PAY_SCHEDULE_NO = T2.PAY_SCHEDULE_NO AND T.PERSON_ID = T2.PERSON_ID)';*/
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('删除已存在的数据后' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                              0.005,
                                              2));
  END IF;
  --COMMIT;

  --  Dbms_Output.put_line('将临时表的数据插入到AR_SUMMARY_表'||VAR_T_STR||'---'||'VAR_T_AR_RESULT_NAME');
  --  Dbms_Output.put_line('KOKOKO:'|| 'INSERT INTO AR_SUMMARY_' || IN_CPNY_ID || ' (' ||
  --                  VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
  --                  VAR_T_AR_RESULT_NAME);

  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('将临时表的数据插入到AR_SUMMARY_表 前' ||
                         TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                               0.005,
                               2));
  END IF;
  /*将临时表的数据插入到AR_SUMMARY_表*/
  EXECUTE IMMEDIATE 'INSERT INTO AR_SUMMARY_' || IN_CPNY_ID || ' (' ||
                    VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
                    VAR_T_AR_RESULT_NAME;
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('将临时表的数据插入到AR_SUMMARY_表 后' ||
                         TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                               0.005,
                               2));
  END IF;
  --COMMIT;
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('重建 PA_AR_V 试图 前' ||
                         TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                               0.005,
                               2));
  END IF;
  -- 重建 PA_AR_V 试图
  EXECUTE IMMEDIATE 'CREATE OR REPLACE VIEW PA_AR_' || IN_CPNY_ID ||
                    '_V AS SELECT * FROM AR_SUMMARY_' || IN_CPNY_ID;
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('重建 PA_AR_V 试图 后' ||
                         TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                               0.005,
                               2));
  END IF;

  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(PERSON_ID) FROM ' ||
                      VAR_T_AR_RESULT_NAME
      INTO VAR_COUNT;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_COUNT := 0;
  END;

  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('处理考勤例外 前' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                             0.005,
                                             2));
  END IF;
  --生成考勤总计管理表
  AR_SUMMARY_MANAGE_P(IN_PAY_SCHEDULE_NO,
                      IN_CPNY_ID,
                      IN_SUPERVISOR_NO,
                      IN_ADMIN_IP);
  IF VAR_LOG_FLAG > 0 THEN
    DBMS_OUTPUT.put_line('处理考勤例外 后' || TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 +
                                             0.005,
                                             2));
  END IF;

  -- 删除临时表
  --  DBMS_OUTPUT.put_line (VAR_T_AR_RESULT_NAME);
  EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_RESULT_NAME || ' PURGE';
  --   DBMS_OUTPUT.put_line (VAR_T_AR_DETAIL_NAME);
  --EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_DETAIL_NAME || ' PURGE';
  
  -- HTSV法人 职级为Worker的员工 基本工资、交通补贴、工龄补助、满勤奖 自动根据PA_WORKER_SALARY_TABLE获取
  --2018/06/15 lipeng 由于有时需导入考勤汇总计算工资,以至于没有执行此方法匹配基本工资等,所以此方法移到 PA_MONTH_CAL_P 中执行
  /*IF IN_CPNY_ID = 'HTSV'THEN
     PA_WORKER_SALARY_TABLE_HTSV_P(IN_PAY_SCHEDULE_NO,VAR_PAY_DATE,VAR_DATE_END);
  END IF;*/
  
  --月考勤已生成, 用时
  OUT_INFO := ' Monthly attendance has been generated and used ' ||
              TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2) ||
              ' seconds. ' || ' <br>Attendance calculation for ' ||
              TO_CHAR(VAR_COUNT) || ' employees are finished. (Time: ' ||
              TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2) ||
              ' seconds)';
  --DBMS_OUTPUT.put_line (out_info);
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

