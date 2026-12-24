CREATE OR REPLACE PROCEDURE "TEMP_AR_MONTH_CAL_P" (IN_AR_MONTH_STR  IN VARCHAR2, --考勤月 ('YYYYMM')
                                             IN_CPNY_ID       IN VARCHAR2,
                                             IN_SUPERVISOR_NO IN VARCHAR2, --考勤员工号
                                             IN_STAT_NO       IN VARCHAR2,
                                             IN_AR_DEPT_NO    IN VARCHAR2,
                                             OUT_INFO         OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  /*
         1492, --货币型
         1494, --字符型(50)
         1491, --数值型
         1493, --字符型

  */

  VAR_PRIOR_ARMONTH VARCHAR2(20) := GET_PRIOR_PAMONTH(IN_AR_MONTH_STR); --上月
  VAR_COUNT         INT := 0; --计数器
  VAR_STIME         DATE := SYSDATE; --计算开始时间
  VAR_CREATE_STR    VARCHAR2(20000); --建表表达式
  VAR_UPDATE_STR    VARCHAR2(20000); --计算表达式
  VAR_ALERT_STR     VARCHAR2(20000);
  --var_sdate                DATE;                                                  --考勤月开始时间
  --var_edate                DATE;                                                  --考勤月结束时间
  VAR_CONDITION        VARCHAR2(5000); --公式条件
  VAR_FORMULAR         VARCHAR2(5000); --公式表达式
  VAR_T_STR            VARCHAR2(5000);
  VAR_LOG_FLAG         NUMBER := 1;
  VAR_T_AR_RESULT_NAME VARCHAR2(30) := 'TEMP_ARR_' || IN_SUPERVISOR_NO;
  VAR_T_AR_DETAIL_NAME VARCHAR2(30) := 'TEMP_ARD_' || IN_SUPERVISOR_NO;
  VAR_AR_DEPT_NO VARCHAR2(100);
  VAR_UPDATEDETAIL_STR    VARCHAR2(20000); --更新语句
   VAR_UPDATEDAILYEMP_STR    VARCHAR2(20000); --更新语句
   VAR_CALENDER_DAYS INT := 0; --日历天数
   VAR_GONGSI_YINGCHUQIN_DAYS INT := 0; --公司应出勤天数
  VAR_DATE_START    VARCHAR2(10); --区间开始时间
   VAR_DATE_END    VARCHAR2(10); --区间结束时间
  -- 人事相关字段条件游标
  CURSOR CUS_HR IS
    SELECT DISTINCT_FIELD FIELD_ID
      FROM PA_DISTINCT_LIST
     WHERE TABLE_NAME = 'PA_HR_V'
       AND CPNY_ID = IN_CPNY_ID;

  -- 考勤汇总项目游标
  CURSOR CUS_STA_ITEM IS
    SELECT A.ITEM_NO, STA_ITEM_ID, B.UNIT, MIN_UNIT, CAL_ORDER, DATATYPE
      FROM AR_STA_ITEM A, AR_STA_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID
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
  DBMS_OUTPUT.ENABLE(5000000);

  /*取得考勤月开始、结束时间*/
  --var_sdate := Ar_Get_Startdate (in_ar_month_str, in_cpny_id);
  --var_edate := Ar_Get_Enddate (in_ar_month_str, in_cpny_id);
  VAR_DATE_START := TO_CHAR(GET_AR_START_DATE( IN_AR_MONTH_STR ,  IN_CPNY_ID , IN_STAT_NO), 'YYYY/MM/DD');
  VAR_DATE_END := TO_CHAR(GET_AR_END_DATE( IN_AR_MONTH_STR ,  IN_CPNY_ID , IN_STAT_NO ), 'YYYY/MM/DD');
  ------更新ar_detail 因职级所变更的考勤区间月份 以变更后的职级为准
  /*
  UPDATE AR_DETAIL_LGECH T
   SET T.AR_MONTH_STR = '201410'
 WHERE T.AR_DATE_STR BETWEEN
       TO_CHAR(GET_AR_START_DATE('201410', 'LGECH', '219948'), 'YYYY/MM/DD') AND
       TO_CHAR(GET_AR_END_DATE('201410', 'LGECH', '219948'), 'YYYY/MM/DD')
   AND T.PERSON_ID IN (SELECT HR.PERSON_ID
                         FROM HR_EMPLOYEE_FOR_CAL HR
                        WHERE HR.CPNY_ID = 'LGECH'
                          AND HR. EMP_TYPE_CODE IN
                              (SELECT EMP_TYPE_CODE
                                 FROM AR_STATISTIC_EMPTYPE
                                WHERE STAT_NO = '219948'))
   AND T.AR_MONTH_STR <> '201410'

  */

  VAR_UPDATEDETAIL_STR :=' UPDATE AR_DETAIL_'||IN_CPNY_ID||' T '||
                         ' SET T.AR_MONTH_STR = '''|| IN_AR_MONTH_STR || ''''||
                         '  WHERE T.AR_DATE_STR BETWEEN '''||VAR_DATE_START||''' AND '''||VAR_DATE_END||''''||
                         ' AND T.PERSON_ID IN (SELECT HR.PERSON_ID '||
                         ' FROM HR_EMPLOYEE_FOR_CAL HR '||
                         ' WHERE HR.CPNY_ID =  '''||IN_CPNY_ID||'''' ||
                         ' AND HR. EMP_TYPE_CODE IN '||
                         '     (SELECT EMP_TYPE_CODE '||
                         '        FROM AR_STATISTIC_EMPTYPE '||
                         '       WHERE STAT_NO ='''||IN_STAT_NO||'''))  '||
                         ' AND T.AR_MONTH_STR <> '''|| IN_AR_MONTH_STR || '''';
 --- DBMS_OUTPUT.PUT_LINE(VAR_UPDATEDETAIL_STR);
  VAR_UPDATEDAILYEMP_STR:=' UPDATE HR_EMP_HISTORY_STATUS T '||
                         ' SET T.AR_MONTH = '''|| IN_AR_MONTH_STR || ''''||
                         '  WHERE T.CPNY_ID =  '''||IN_CPNY_ID||''' AND T.DATE_STR BETWEEN '''||VAR_DATE_START||''' AND '''||VAR_DATE_END||''''||
                         ' AND T.PERSON_ID IN (SELECT HR.PERSON_ID '||
                         ' FROM HR_EMPLOYEE_FOR_CAL HR '||
                         ' WHERE HR.CPNY_ID =  '''||IN_CPNY_ID||'''' ||
                         ' AND HR. EMP_TYPE_CODE IN '||
                         '     (SELECT EMP_TYPE_CODE '||
                         '        FROM AR_STATISTIC_EMPTYPE '||
                         '       WHERE STAT_NO ='''||IN_STAT_NO||'''))  '||
                         ' AND T.AR_MONTH <> '''|| IN_AR_MONTH_STR || '''';
   -- DBMS_OUTPUT.PUT_LINE(VAR_UPDATEDAILYEMP_STR);
 --DBMS_OUTPUT.put_line ('VAR_UPDATEDETAIL_STR前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  EXECUTE IMMEDIATE VAR_UPDATEDETAIL_STR;

  --DBMS_OUTPUT.put_line ('VAR_UPDATEDETAIL_STR后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

 --DBMS_OUTPUT.put_line ('VAR_UPDATEDAILYEMP_STR前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  EXECUTE IMMEDIATE VAR_UPDATEDAILYEMP_STR;

  --DBMS_OUTPUT.put_line ('VAR_UPDATEDAILYEMP_STR后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  Commit;
 --- DBMS_OUTPUT.put_line ('VAR_UPDATEDETAIL_STR'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  ------

  /*定义建表"T_AR_RESULT"语句*/
  VAR_CREATE_STR := 'CREATE TABLE ' || VAR_T_AR_RESULT_NAME ||
                    ' AS SELECT ''' || IN_AR_MONTH_STR || ''' "AR_MONTH",''N'' AS ADD_FLAG, '''
                    || IN_SUPERVISOR_NO ||
           ''' AS CREATED_BY, SYSDATE AS CREATE_DATE,';

  /*循环人事表数据, 创建建表语句*/
  FOR HR_ROW IN CUS_HR LOOP
    VAR_CREATE_STR := VAR_CREATE_STR || HR_ROW.FIELD_ID || ' "' ||
                      HR_ROW.FIELD_ID || '", ';
  END LOOP;

  /*循环考勤汇总项目, 创建建表语句*/
  FOR STA_ITEM_ROW IN CUS_STA_ITEM LOOP
    VAR_CREATE_STR := VAR_CREATE_STR || CASE STA_ITEM_ROW.DATATYPE
                        WHEN '1491' THEN
                         '0'
                        WHEN '1492' THEN
                         '0'
                        ELSE
                         '''                                                  '''
                      END || ' "' || STA_ITEM_ROW.STA_ITEM_ID || '", ';
  END LOOP;

  /*去掉末尾逗号,加入搜索条件*/
  VAR_CREATE_STR := SUBSTR(VAR_CREATE_STR, 1, LENGTH(VAR_CREATE_STR) - 2) ||
                    ' FROM PA_HR_V WHERE ' || -- CALC_FLAG = ''Y'' AND ' ||
                    ' STAT_NO = ''' || IN_STAT_NO || '''' ||

                 --   ' AND (PA_HR_V.DATE_LEFT IS NULL OR '||
                 --   ' PA_HR_V.DATE_LEFT >= '||
                 --   ' TO_DATE('''||IN_AR_MONTH_STR||''', ''YYYYMM''))' ||
                    ' AND PA_HR_V.DEPTNO IN (SELECT T.DEPTNO ' ||
                    '           FROM AR_SUPERVISOR_INFO T ' ||
                    '          WHERE T.PERSON_ID = ''' || IN_SUPERVISOR_NO ||
                    ''')';

     VAR_CREATE_STR:=VAR_CREATE_STR||'   AND PERSON_ID IN (SELECT distinct( D.PERSON_ID )  FROM AR_DETAIL_'||IN_CPNY_ID||' D WHERE D.AR_MONTH_STR = '''||IN_AR_MONTH_STR||''' '||
                                   ' AND ( D.AR_DATE_STR  BETWEEN '''||VAR_DATE_START||''' AND '''||VAR_DATE_END||''''||
                                   ' ) )';

    IF  IN_AR_DEPT_NO <> '' OR IN_AR_DEPT_NO IS NOT NULL  THEN
       select REPLACE(IN_AR_DEPT_NO, '!', ',') INTO VAR_AR_DEPT_NO  from dual;
   ---加入大区 条件
      if   IN_STAT_NO = '219947'  then
        if IN_AR_DEPT_NO like '%106172%' then
           VAR_CREATE_STR:=VAR_CREATE_STR||' AND  DEPTNO IN (SELECT HD.DEPTNO '||
                 '   FROM HR_DEPARTMENT HD '||
                 '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                 '  START WITH HD.DEPTNO IN ('||VAR_AR_DEPT_NO ||') '||
                 ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
        else
           VAR_CREATE_STR:=VAR_CREATE_STR||' AND  DEPTNO IN (SELECT HD.DEPTNO '||
                 '   FROM HR_DEPARTMENT HD '||
                 '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                 '  START WITH HD.DEPTNO IN ('||VAR_AR_DEPT_NO ||',''198659'') '||
                 ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
        end if;
      else
        VAR_CREATE_STR:=VAR_CREATE_STR||' AND  DEPTNO IN (SELECT HD.DEPTNO '||
                 '   FROM HR_DEPARTMENT HD '||
                 '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                 '  START WITH HD.DEPTNO IN ('||VAR_AR_DEPT_NO ||') '||
                 ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';

        end if ;
      END IF;
  /**/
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
       DBMS_OUTPUT.put_line ('创建T_AR_RESULT表前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
    END IF;
    EXECUTE IMMEDIATE VAR_CREATE_STR;
    EXECUTE IMMEDIATE 'alter table ' || VAR_T_AR_RESULT_NAME ||
                      ' add constraint PK_' || VAR_T_AR_RESULT_NAME ||
                      ' primary key (PERSON_ID) ';
    IF VAR_LOG_FLAG > 0 THEN
       DBMS_OUTPUT.put_line ('创建T_AR_RESULT表后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
    END IF;
 EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20101,
                              'Create T_AR_RESULT Error: [' ||
                              VAR_CREATE_STR || ']');
  END;

  --ADD_STRING_CHRS2TEST_P(VAR_CREATE_STR,'创建TABLE T_AR_RESULT 完成！','VAR_COUNT----:'||VAR_COUNT);

  /*------------------------------------------------------------------------------------------------------------

  循环考勤项目, 将 AR_DETAIL 行转列, 同时加入日历信息, 生成 T_AR_DETAIL*/
  VAR_CREATE_STR := 'CREATE TABLE ' || VAR_T_AR_DETAIL_NAME ||
                    ' AS SELECT AR_DETAIL.PERSON_ID, AR_DETAIL.AR_DATE_STR, MIN(AR_DETAIL.FROM_TIME) AS FROM_TIME, MAX(AR_DETAIL.TO_TIME) AS TO_TIME,' ||
                    'MAX(AR_DETAIL.SHIFT_NO) AS SHIFT_NO '||
                    --', MAX(AR_CALENDER.IWEEK) AS IWEEK, MAX(AR_CALENDER.TYPEID) AS OT_TYPE_ID, MAX(AR_CALENDER.WORKDAYFLAG) AS WORKDAYFLAG ' ||
                    ',MAX((SELECT SHIFT_ID FROM AR_SHIFT010 WHERE SHIFT_NO= AR_DETAIL.SHIFT_NO)) AS SHIFT_ID ' ||
                    ',GET_GLOBAL_NAME(MAX(AR_DETAIL.SHIFT_NO), ''zh'') AS SHIFT_NAME ' ||
                    ',MAX(GET_GLOBAL_NAME(AR_DETAIL.DATE_TYPE, ''zh'')) AS DATE_TYPE_NAME ' ||
                    ',MAX(AR_DETAIL.STATUS_NAME) AS STATUS_NAME ';
  IF  IN_AR_DEPT_NO <> '' OR IN_AR_DEPT_NO IS NOT NULL  THEN
       ---加入大区 条件
     VAR_CREATE_STR:=VAR_CREATE_STR||' ,MAX(AC.IWEEK)IWEEK  ';
  END IF;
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
                    ' AR_DETAIL ' ;
     IF  IN_AR_DEPT_NO <> '' OR IN_AR_DEPT_NO IS NOT NULL  THEN
       ---加入大区 条件
     VAR_CREATE_STR:=VAR_CREATE_STR||' ,PA_HR_V AR,AR_CALENDER AC  ';
      END IF;

           VAR_CREATE_STR := VAR_CREATE_STR || ' WHERE ';

     IF  IN_AR_DEPT_NO <> '' OR IN_AR_DEPT_NO IS NOT NULL  THEN

     ---加入大区 条件
     VAR_CREATE_STR:=VAR_CREATE_STR||' AR_DETAIL.Person_Id =AR.PERSON_ID AND AR_DETAIL.AR_DATE_STR = AC.DDATE_STR AND AC.CPNY_ID = ''LGECH'' AND ';
      END IF;

                   -- 'TO_DATE(AR_DETAIL.AR_DATE_STR,''YYYY-MM-DD'') = TO_DATE(AR_CALENDER.DDATE_STR,''YYYY-MM-DD'') ' ||
                  --  '   AND AR_CALENDER.CPNY_ID = ''' || IN_CPNY_ID || ''' and' ||
     VAR_CREATE_STR := VAR_CREATE_STR || '   AR_DETAIL.AR_MONTH_STR = ''' || IN_AR_MONTH_STR || '''' ||
                                      ' AND ( AR_DETAIL.AR_DATE_STR BETWEEN '''||VAR_DATE_START||''' AND '''||VAR_DATE_END||''''||
                                     ' ) '||




               --     '   AND GET_AR_STATNO(AR_DETAIL.PERSON_ID, ''' ||
               ---      IN_CPNY_ID || ''' ) = ''' || IN_STAT_NO || '''' ||
          --' AND (SELECT STAT_NO FROM ar_statistic_emptype ASE,HR_EMPLOYEE_FOR_CAL HRE '||
          --'  WHERE ASE.EMP_TYPE_CODE = HRE.EMP_TYPE_CODE '||
          --'   AND HRE.PERSON_ID = AR_DETAIL.PERSON_ID '||
          --'    AND ASE.CPNY_ID = '''||IN_CPNY_ID|| '''  and rownum=1 ) = ''' || IN_STAT_NO || ''''||
            'AND AR_DETAIL.PERSON_ID NOT LIKE ''111111%'''   ||
            '   AND AR_DETAIL.PERSON_ID IN (SELECT HR.PERSON_ID ' ||
                    '    FROM HR_EMPLOYEE_FOR_CAL HR, AR_SUPERVISOR_INFO AR,ar_statistic_emptype ASE ' ||
                    '   WHERE HR.DEPTNO = AR.DEPTNO ' ||
										' AND HR.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
										' AND HR.CPNY_ID = ASE.CPNY_ID ' ||
                    ' AND HR.EMP_TYPE_CODE = ASE.EMP_TYPE_CODE ' ||
                    ' AND ASE.STAT_NO = ''' || IN_STAT_NO || ''''||
                    '     AND AR.PERSON_ID = ''' || IN_SUPERVISOR_NO ||
                    ''' ) ';

  IF  IN_AR_DEPT_NO <> '' OR IN_AR_DEPT_NO IS NOT NULL  THEN
       select REPLACE(IN_AR_DEPT_NO, '!', ',') INTO VAR_AR_DEPT_NO  from dual;
   ---加入大区 条件
     if   IN_STAT_NO = '219947'  then
        VAR_CREATE_STR:=VAR_CREATE_STR||' AND  DEPTNO IN (SELECT HD.DEPTNO '||
                 '   FROM HR_DEPARTMENT HD '||
                 '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                 '  START WITH HD.DEPTNO IN ('||VAR_AR_DEPT_NO ||',''198659'') '||
                 '  CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';

      else

        VAR_CREATE_STR:=VAR_CREATE_STR||' AND  DEPTNO IN (SELECT HD.DEPTNO '||
                 '   FROM HR_DEPARTMENT HD '||
                 '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                 '  START WITH HD.DEPTNO IN ('||VAR_AR_DEPT_NO ||') '||
                 '  CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';

         end if ;
      END IF;
  IF IN_CPNY_ID = 'LGECH'THEN
    VAR_CREATE_STR:=VAR_CREATE_STR||'   AND AR_DETAIL.AR_DATE_STR IN '||
    ' (SELECT HEHS.DATE_STR FROM HR_EMP_HISTORY_STATUS HEHS '||
    ' WHERE AR_DETAIL.PERSON_ID = HEHS.PERSON_ID AND HEHS.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
    ' AND HEHS.DATE_STR BETWEEN '''||VAR_DATE_START||''' AND '''||VAR_DATE_END||''''||
    ' AND HEHS.EMP_TYPE_CODE IN ( '||
   ' SELECT ASE.EMP_TYPE_CODE FROM AR_STATISTIC_EMPTYPE ASE '||
   ' WHERE ASE.STAT_NO = ''' || IN_STAT_NO || ''''||
                    ' )) ';
  END IF;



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
       DBMS_OUTPUT.put_line ('创建T_AR_DETAIL表前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
    END IF;
    --  dbms_output.put_line('创建T_ARD：'||VAR_CREATE_STR);
    EXECUTE IMMEDIATE VAR_CREATE_STR;
    EXECUTE IMMEDIATE 'alter table ' || VAR_T_AR_DETAIL_NAME ||
                      ' add constraint PK_' || VAR_T_AR_DETAIL_NAME ||
                      ' primary key (PERSON_ID,AR_DATE_STR) ';
    IF VAR_LOG_FLAG > 0 THEN
       DBMS_OUTPUT.put_line ('创建T_AR_DETAIL表后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN

      RAISE_APPLICATION_ERROR(-20101,
                              'Create T_AR_DETAIL Error: [' ||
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
         INSTR(UPPER(VAR_FORMULAR), 'MAX') = 0 THEN
        VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ROWNUM = 1';
      END IF;

      /*对汇总项目的值四舍五入*/
      VAR_UPDATE_STR := VAR_UPDATE_STR || ')/' ||
                        TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ' + ' ||
                        CASE STA_ITEM_ROW.MIN_UNIT
                          WHEN 0.01 THEN
                           0.5      ----以前是0.01
                          ELSE
                           0.5
                        END || ' ) * '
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
        IF INSTR(VAR_FORMULAR, 'STA_ITEM') > 0 AND
           INSTR(UPPER(VAR_FORMULAR), 'COUNT') = 0 AND
           INSTR(UPPER(VAR_FORMULAR), 'MAX') = 0 THEN
          VAR_UPDATE_STR := VAR_UPDATE_STR || ' AND ROWNUM = 1';
        END IF;

        VAR_UPDATE_STR := VAR_UPDATE_STR || ')) + ';
      END LOOP;

      VAR_UPDATE_STR := SUBSTR(VAR_UPDATE_STR,
                               1,
                               LENGTH(VAR_UPDATE_STR) - 3);

      /*对汇总项目的值四舍五入*/
      VAR_UPDATE_STR := VAR_UPDATE_STR || ')/' ||
                        TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ' + ' ||
                        CASE STA_ITEM_ROW.MIN_UNIT
                          WHEN 0.01 THEN
                           0.5
                           WHEN 0.05 THEN
                           0.05    ----以前是0.01
                          ELSE
                           0.5
                        END || ' ) * '
                       --|| ' + 0.5) * '
                        || TO_CHAR(STA_ITEM_ROW.MIN_UNIT) || ', 0)';
    END IF;

    IF VAR_LOG_FLAG > 0 THEN
      VAR_COUNT := 0;

      WHILE VAR_COUNT * 120 <= LENGTH(VAR_UPDATE_STR) LOOP
         DBMS_OUTPUT.PUT_LINE(SUBSTR(VAR_UPDATE_STR,VAR_COUNT * 120 + 1,120));
        VAR_COUNT := VAR_COUNT + 1;
      END LOOP;
    END IF;

    BEGIN
      IF VAR_LOG_FLAG > 0 THEN
         DBMS_OUTPUT.put_line ('UPDATE前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
      END IF;
      DBMS_OUTPUT.put_line (VAR_UPDATE_STR);
      EXECUTE IMMEDIATE VAR_UPDATE_STR;
      --ADD_STRING_CHRS2TEST_P(VAR_UPDATE_STR,VAR_CONDITION,STA_ITEM_ROW.STA_ITEM_ID);
      IF VAR_LOG_FLAG > 0 THEN
         DBMS_OUTPUT.put_line ('UPDATE后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
      END IF;
     COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101, VAR_UPDATE_STR);
    END;
  END LOOP;
  /********************************* 循环汇总项目, 生成计算用SQL 结束***********************************/

  ----------------------------------------------个别 汇总项目 特殊处理 开始----------------------------------
  if IN_CPNY_ID = 'LGECH' and IN_STAT_NO <> '219949' then  --非svc区间
    --DBMS_OUTPUT.put_line ('UPDATE别 汇总项目 特殊处理前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
      SELECT GET_AR_YINGCHUQIN_GONGSI ( IN_STAT_NO , IN_CPNY_ID , IN_AR_MONTH_STR ) INTO VAR_GONGSI_YINGCHUQIN_DAYS  FROM DUAL;

      BEGIN
          VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                           'GONGSI_YINGCHUQIN_DAYS = '||VAR_GONGSI_YINGCHUQIN_DAYS
                           || ' WHERE CPNY_ID = '''|| IN_CPNY_ID || ''''
                           || ' AND STAT_NO = ''' || IN_STAT_NO || '''';

          EXECUTE IMMEDIATE VAR_UPDATE_STR;

         COMMIT;
        EXCEPTION
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20101, VAR_UPDATE_STR);
        END;
        -- DBMS_OUTPUT.put_line ('UPDATE别 汇总项目 特殊处理后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  end if;

  /*if IN_CPNY_ID = 'LGECH' then
    --DBMS_OUTPUT.put_line ('UPDATE别 汇总项目 特殊处理前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
      SELECT GET_AR_END_DATE(IN_AR_MONTH_STR,
                               IN_CPNY_ID,
                               IN_STAT_NO) -
               GET_AR_START_DATE(IN_AR_MONTH_STR,
                                 IN_CPNY_ID,
                                 IN_STAT_NO) + 1
               INTO VAR_CALENDER_DAYS
      FROM DUAL;

      BEGIN
          VAR_UPDATE_STR := 'UPDATE ' || VAR_T_AR_RESULT_NAME || ' SET ' ||
                           'CALENDAR_DAYS = '|| VAR_CALENDER_DAYS
                           || ' WHERE CPNY_ID = '''|| IN_CPNY_ID || ''''
                           || ' AND STAT_NO = ''' || IN_STAT_NO || '''';

          EXECUTE IMMEDIATE VAR_UPDATE_STR;

         COMMIT;
        EXCEPTION
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20101, VAR_UPDATE_STR);
        END;
        -- DBMS_OUTPUT.put_line ('UPDATE别 汇总项目 特殊处理后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));

  end if;*/

  ----------------------------------------------个别 汇总项目 特殊处理 结束----------------------------------

  ----------------------------------------------操作 ar_summary_ 开始----------------------------------

  /********************删除已经存在该月的备份数据*******************************/

   --检验是否存在以"AR_SUMMARY_"开头
  SELECT COUNT (*)
    INTO var_count
    FROM user_tables
   WHERE table_name = 'TEMP_AR_SUMMARY_' || in_cpny_id ;

  --如果不存在该表，生成该表
  IF var_count = 0
  THEN
     EXECUTE IMMEDIATE 'create table TEMP_AR_SUMMARY_' || in_cpny_id || '( '
     || 'AR_MONTH  VARCHAR2(6), PERSON_ID VARCHAR2(20), DEPT_NO   VARCHAR2(30),UPDATE_DATE DATE ,UPDATED_BY VARCHAR2(30) )' ;

     EXECUTE IMMEDIATE 'alter table TEMP_AR_SUMMARY_' || in_cpny_id || ' add constraint '
     || 'PK_TEMP_AR_SUMMARY_' || in_cpny_id || ' primary key (AR_MONTH, PERSON_ID)' ;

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
               WHERE T.TABLE_NAME = 'TEMP_AR_SUMMARY_' || IN_CPNY_ID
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
                       COLUMN_NAME_CUR.DATA_TYPE ||
                       CASE COLUMN_NAME_CUR.DATA_TYPE
                         WHEN 'VARCHAR2' THEN
                          ' (' || TO_CHAR(COLUMN_NAME_CUR.DATA_LENGTH) || ') '
                         WHEN 'CHAR' THEN
                          ' (' || TO_CHAR(COLUMN_NAME_CUR.DATA_LENGTH) || ') '
                         ELSE
                          ''
                       END;

      /*修改 AR_SUMMARY_ 表*/
      BEGIN
        IF VAR_LOG_FLAG = 1 THEN
          DBMS_OUTPUT.PUT_LINE('----VAR_ALERT_STR:'||VAR_ALERT_STR);
        END IF;

       EXECUTE IMMEDIATE REPLACE(VAR_ALERT_STR,
                                  'TABLE_NAME_T',
                                  'TEMP_AR_SUMMARY_' || IN_CPNY_ID);


      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  VAR_ALERT_STR || 'Error:' || SQLERRM);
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

  -- 删除已存在的数据
  EXECUTE IMMEDIATE 'DELETE TEMP_AR_SUMMARY_' || IN_CPNY_ID || ' T ' ||
                    'WHERE EXISTS (SELECT T2.PERSON_ID FROM ' ||
                    VAR_T_AR_RESULT_NAME || ' T2 ' ||
                    ' WHERE T.AR_MONTH = T2.AR_MONTH AND T.PERSON_ID = T2.PERSON_ID)';
  COMMIT;



 --  Dbms_Output.put_line('将临时表的数据插入到AR_SUMMARY_表'||VAR_T_STR||'---'||'VAR_T_AR_RESULT_NAME');
 --  Dbms_Output.put_line('KOKOKO:'|| 'INSERT INTO AR_SUMMARY_' || IN_CPNY_ID || ' (' ||
  --                  VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
  --                  VAR_T_AR_RESULT_NAME);


  /*将临时表的数据插入到AR_SUMMARY_表*/
  EXECUTE IMMEDIATE 'INSERT INTO TEMP_AR_SUMMARY_' || IN_CPNY_ID || ' (' ||
                    VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
                    VAR_T_AR_RESULT_NAME;
  COMMIT;

  -- 重建 PA_AR_V 试图
  EXECUTE IMMEDIATE 'CREATE OR REPLACE VIEW PA_AR_' || IN_CPNY_ID ||
                    '_V AS SELECT * FROM TEMP_AR_SUMMARY_' || IN_CPNY_ID;





  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(PERSON_ID) FROM ' ||
                      VAR_T_AR_RESULT_NAME
      INTO VAR_COUNT;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_COUNT := 0;
  END;

  -- 删除临时表
  --  DBMS_OUTPUT.put_line (VAR_T_AR_RESULT_NAME);
  EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_RESULT_NAME || ' PURGE';
  --   DBMS_OUTPUT.put_line (VAR_T_AR_DETAIL_NAME);
  EXECUTE IMMEDIATE 'DROP TABLE ' || VAR_T_AR_DETAIL_NAME || ' PURGE';

  OUT_INFO := TO_CHAR(VAR_COUNT) || ' 位员工计算完毕, 用时 ' ||
              TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2) ||
              ' 秒. ' || ' <br>Attendance calculation for ' ||
              TO_CHAR(VAR_COUNT) || ' employees are finished. (Time: ' ||
              TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2) ||
              ' second)';
  --DBMS_OUTPUT.put_line (out_info);
END;
/

