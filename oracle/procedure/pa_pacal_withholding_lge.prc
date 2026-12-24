CREATE OR REPLACE PROCEDURE "PA_PACAL_WITHHOLDING_LGE" (V_PA_MONTH_STR   VARCHAR2,
                                         V_SUPERVISOR_NO  VARCHAR2,
                                         V_CPNY_ID        VARCHAR2,
                                         V_EMP_TYPE_NO_T        VARCHAR2,
                                         V_EXEC_MODE      VARCHAR2,
                                         V_OUTPUT_TYPE    VARCHAR2,
                                         IN_PA_SUPERVISOR VARCHAR2, --考勤员
                                         IN_DEPTNO        VARCHAR2, --部门/大区
                                         V_OUTPUT_STR     OUT VARCHAR2)
  AUTHID CURRENT_USER IS


  /*
         营业员/促销员工资预提计算用

   V_EXEC_MODE :
                 NORMAL 正常计算
                 BASIC  只计算基础部分
                 PARAM  只计算参数部分
                 PAITEM 只计算工资项目部分
                 ONLY_CREATE_TABLE 只建表 不计算
     V_OUTPUT_TYPE     输出模式
                 ALL 全部输出
                 BASIC  基础部分
                 PARAM   参数部分
                 PAITEM 工资项目部分
                 NONE   不输出
  */
  I                      INTEGER;
  V_STR                  VARCHAR2(20000); -- 创建T_PA_RESULT表的SQL
  V_BSTR                 VARCHAR2(20000); -- 更新T_PA_RESULT表的基础项目值的SQL
  V_PSTR                 VARCHAR2(20000); -- 更新T_PA_RESULT表的输入项目值的SQL
  V_CASTR                VARCHAR2(20000); -- 更新T_PA_RESULT表的工资项目值的SQL
  V_INDEX_STR            VARCHAR2(20000); -- 创建T_PA_RESULT索引SQL
  VAR_ALERT_STR          VARCHAR2(20000);
  VAR_T_STR              VARCHAR2(30000);
  V_CONDITION_COUNT      INT; -- 工资项目空条件数量
  V_FOMULAR_COUNT        INT; -- 工资项目公式数量
  R_COUNT                INT;
  V_COUNT                INT := 0; --计数器
  V_PARAM_ID             VARCHAR2(50);
  V_TIME                 DATE := SYSDATE;
  V_START_DATE           VARCHAR2(50);
  V_END_DATE             VARCHAR2(50);
  V_EMP_COUNT            VARCHAR2(6);
  V_ITEM_ID              VARCHAR2(50);
  V_BASIC_ITEM_ID        VARCHAR2(50);
  V_EMP_TYPE_NO          VARCHAR2(100);
  V_FORMULAR_NOCONDITION VARCHAR2(2000);
  VAR_LOCK_CPNY          INT; --公司本月工资标识是否锁定
  VAR_LOCK_DEPT          INT; --部门本月工资标识是否锁定
  VAR_COUNT              INT; --上月工资是否结算
  V_TABLE_NAME           VARCHAR2(30) := 'T_PA_WD_' || V_SUPERVISOR_NO;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');
  VAR_STAT_NO  VARCHAR2(30):='141436';
  VAR_EMP_TYPE_NO     VARCHAR2(100) := REPLACE(V_EMP_TYPE_NO_T, '!', ',');
  VAR_LINGSHI   VARCHAR2(30000);
  VAR_YANZHENG_COUNT   INT;

  -- 人事表游标
  CURSOR CUS_HR IS
    SELECT DISTINCT_FIELD, TABLE_NAME
      FROM PA_DISTINCT_LIST
     WHERE TABLE_NAME = 'PA_HR_V'
       AND CPNY_ID = V_CPNY_ID
    --AND DISTINCT_FIELD <> 'STAT_NO'
     ORDER BY ID;

  --考勤游标
  CURSOR CUS_AR IS
    SELECT AR_STA_ITEM.STA_ITEM_ID
      FROM AR_STA_ITEM, AR_STA_ITEM_PARAM
     WHERE AR_STA_ITEM.ITEM_NO = AR_STA_ITEM_PARAM.ITEM_NO
       AND AR_STA_ITEM_PARAM.CPNY_ID = V_CPNY_ID
       AND AR_STA_ITEM.STA_ITEM_ID IN
           (SELECT COLUMN_NAME
              FROM USER_TAB_COLUMNS PA
             WHERE PA.TABLE_NAME = 'PA_AR_' || V_CPNY_ID || '_WITHHOLDING_V')
     ORDER BY AR_STA_ITEM_PARAM.CAL_ORDER;

  -- 基础项目游标
  CURSOR CUS_BASIC_ITEM IS
    SELECT PA_BASIC_ITEM.ITEM_NO,
           PA_BASIC_ITEM_PARAM.PARAM_NO,
           ITEM_ID,
           DISTINCT_FIELD,
           DISTINCT_FIELD_2ND,
           DATA_TYPE,
           DEFAULT_VAL
      FROM PA_BASIC_ITEM, PA_BASIC_ITEM_PARAM
     WHERE PA_BASIC_ITEM.ITEM_NO = PA_BASIC_ITEM_PARAM.ITEM_NO
       AND PA_BASIC_ITEM.ACTIVITY = 1
       AND PA_BASIC_ITEM_PARAM.CPNY_ID = V_CPNY_ID;

  -- 输入项目游标
  CURSOR CUS_PARAM IS
    SELECT PARAM_NO,
           DISTINCT_FIELD,
           DISTINCT_FIELD_2ND,
           DATA_TYPE,
           DEFAULT_VAL,
           PA_PARAM_ITEM.PARAM_ITEM_ID
      FROM PA_PARAM_ITEM, PA_PARAM_ITEM_PARAM
     WHERE PA_PARAM_ITEM.PARAM_ITEM_NO = PA_PARAM_ITEM_PARAM.PARAM_ITEM_NO
       AND CPNY_ID = V_CPNY_ID;

  -- 保险输入项目游标
  CURSOR CUS_IS_PARAM_ITEM IS
    SELECT A.PARAM_ITEM_NO, PARAM_ID
      FROM IS_PARAM_ITEM A, IS_PARAM_ITEM_PARAM B
     WHERE A.PARAM_ITEM_NO = B.PARAM_ITEM_NO
       AND B.CPNY_ID = V_CPNY_ID;

  -- 保险项目游标
  CURSOR CUS_IS_ITEM IS
    SELECT A.ITEM_NO, DATATYPE, PRICISION, CARRY_BIT, ITEM_ID
      FROM IS_ITEM A, IS_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = V_CPNY_ID
     ORDER BY CALCU_ORDER;

  -- 工资项目游标
  CURSOR CUS_ITEM IS
    SELECT PA_ITEM.ITEM_NO, DATATYPE, PRICISION, CARRY_BIT, ITEM_ID
      FROM PA_ITEM, PA_ITEM_PARAM
     WHERE PA_ITEM.ITEM_NO = PA_ITEM_PARAM.ITEM_NO
       AND CPNY_ID = V_CPNY_ID
     ORDER BY CALCU_ORDER;

  -- 工资公式游标
  ---GET_TICHENG  这个函数  这里获取提成奖金时候要替换公式
  CURSOR CUS_FORMULAR(ITEM_NO_IN NUMBER) IS
    SELECT FORMULAR_NO, CONDITION,
    CASE WHEN ITEM_NO IN ('215910','215907','298966','298967') THEN NVL(GET_TICHENG(ITEM_NO,CONDITION),FORMULAR)
      ELSE FORMULAR END FORMULAR, CONDITION_SEQ
      FROM PA_FORMULAR
     WHERE ITEM_NO = ITEM_NO_IN
       AND CPNY_ID = V_CPNY_ID
     ORDER BY CONDITION_SEQ DESC;

BEGIN

  /******************************************************************************
     NAME:       PA_PACAL_LGE
     PURPOSE:    工资计算条件   V_CPNY_ID,V_PA_MONTH_STR,V_STAT_NO,IN_DEPTNO

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014/06/19   CIYLOK       1. Created this procedure.

  ******************************************************************************/

  -- 设置输出缓冲区大小
  -- SET OUTPUT ON SIZE 50000;
  DBMS_OUTPUT.ENABLE(5000000);

  /***********************验证部分暂时去掉（开始）********************
  --第一步：验证公司标识是否锁定------------------
  --1.1查询公司当月工资标识锁定情况
  SELECT NVL(MAX(PPP.PA_LOCK_FLAG), 0)
    INTO VAR_LOCK_CPNY
    FROM PA_PROGRESS T, PA_PROGRESS_PA PPP
   WHERE T.PA_MONTH_STR = PPP.PA_MONTH_STR
     AND T.STAT_NO = PPP.STAT_NO
     AND T.CPNY_ID = PPP.CPNY_ID
     AND PPP.PA_MONTH_STR = V_PA_MONTH_STR
     AND PPP.STAT_NO = V_STAT_NO
     AND PPP.CPNY_ID = V_CPNY_ID;
  --1.2验证当月公司标识是否存已锁定
  IF VAR_LOCK_CPNY = 1 THEN
    BEGIN
      V_OUTPUT_STR := '错误: 当月公司工资已锁定,不能再进行工资计算.';
      RETURN;
    END;
  END IF;
  --第二步：验证部门标识是否锁定-----------------
  SELECT NVL(MAX(PA_LOCK_FLAG), 0)
    INTO VAR_LOCK_DEPT
    FROM PA_PROGRESS_DEPT PA
   WHERE PA.PA_MONTH_STR = V_PA_MONTH_STR
     AND PA.STAT_NO = V_STAT_NO
     AND PA.CPNY_ID = V_CPNY_ID
     AND PA.PA_LOCK_FLAG = 1
     AND PA.DEPT_DISTINGUISH_NO IN
         (SELECT HD.DEPT_DISTINGUISH_NO
            FROM HR_DEPARTMENT HD
           WHERE HD.DEPT_DISTINGUISH_NO IS NOT NULL
             AND HD.DEPTNO IN
                 (SELECT HD.DEPTNO
                    FROM HR_DEPARTMENT HD
                   START WITH HD.DEPTNO = IN_DEPTNO
                  CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO));
  --2.2 验证当月部门标识是否存已锁定
  IF VAR_LOCK_DEPT = 1 THEN
    BEGIN
      V_OUTPUT_STR := '错误: ' || V_PA_MONTH_STR || '月份' ||
                      '部门工资已锁定,不能再进行工资计算.';
      RETURN;
    END;
  END IF;
  --第三步：验证此薪资担当上月临时表里的薪资是否结算------------------
  --3.1 查询是否存在此薪资担当的临时表
  BEGIN
    EXECUTE IMMEDIATE ' SELECT COUNT(*) FROM ' || V_TABLE_NAME ||
                      ' WHERE PA_MONTH  <> ' || V_PA_MONTH_STR ||
                      ' AND CPNY_ID =''' || V_CPNY_ID || ''''
      INTO VAR_COUNT;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_COUNT := 0;
  END;
  --验证上月工资是否结算
  --3.2 此薪资担当的临时表如果存在，则说明此薪资担当的账号所计算的上月薪资未结算
  IF VAR_COUNT > 0 THEN
    BEGIN
      V_OUTPUT_STR := '错误: 上次计算的薪资还没结算,请结算上次工资.';
      RETURN;
    END;
  END IF;
  ***********************验证部分暂时去掉（结束）********************/
  IF Replace(V_EMP_TYPE_NO_T,'''','') = '219946' THEN
            V_EMP_TYPE_NO := '211812';
        END IF;

  IF Replace(V_EMP_TYPE_NO_T,'''','') = '219948'   then
       V_EMP_TYPE_NO := '211814';
   END IF;
   VAR_EMP_TYPE_NO := V_EMP_TYPE_NO;


  SELECT COUNT(*) INTO VAR_YANZHENG_COUNT FROM PA_PROGRESS_WITHHOLDING PA
  WHERE PA.AR_DEPT_NO  IN ( VAR_DEPT_NO  )
  AND PA.EMP_TYPE_NO IN (  VAR_EMP_TYPE_NO  )
  AND PA.PA_MONTH_STR = V_PA_MONTH_STR;
    IF VAR_YANZHENG_COUNT > 0 THEN
    BEGIN
      V_OUTPUT_STR := '错误: 已有申请关闭的预提工资!';
      RETURN;
    END;
  END IF;
  /****************根据人员类型组判断考勤区间**************************/
      IF V_EMP_TYPE_NO ='211812' then
            VAR_STAT_NO:='219946';
        END IF;

       IF V_EMP_TYPE_NO ='211814' then
         VAR_STAT_NO:='219948';
         END IF;


 --begin
   /**  **************计算月考勤****************************/

   /*ar_month_wd_cal_p(V_PA_MONTH_STR,
                              V_CPNY_ID,
                              IN_PA_SUPERVISOR,
                             VAR_STAT_NO,
                              IN_DEPTNO,
                              V_OUTPUT_STR);*/

  -- end;





    DBMS_OUTPUT.PUT_LINE(V_OUTPUT_STR);

  --取得工资项目的最大开始结束区间
  SELECT TO_CHAR(GET_AR_START_DATE(V_PA_MONTH_STR, V_CPNY_ID, VAR_STAT_NO),
                 'YYYY-MM-DD') AS START_DATE,
         TO_CHAR(GET_AR_END_DATE(V_PA_MONTH_STR, V_CPNY_ID, VAR_STAT_NO),
                 'YYYY-MM-DD') AS END_DATE
    INTO V_START_DATE, V_END_DATE
    FROM DUAL;
  -- EXECUTE IMMEDIATE 'SET LINESIZE = 5000';
  -- 建表字符串，表的列由参数名称 || 工资项目名称组成。工资项目名称按计算顺序排列。
  V_STR := 'CREATE TABLE ' || V_TABLE_NAME || ' AS SELECT  ''' ||
           V_PA_MONTH_STR || ''' as PA_MONTH, ''' || V_SUPERVISOR_NO ||
           ''' AS CREATED_BY,''' || 'N' ||
           ''' AS ADD_FLAG, SYSDATE AS CREATE_DATE,';
  --''' AS CREATED_BY,''' || V_STAT_NO ||
  --''' AS STAT_NO, SYSDATE AS CREATE_DATE,';
  --''' AS CREATED_BY, SYSDATE AS CREATE_DATE,';

  -- 验证输入项目名称是否与接口表的字段名称重复
  BEGIN
    SELECT DISTINCT_FIELD
      INTO V_ITEM_ID
      FROM PA_DISTINCT_LIST
     WHERE DISTINCT_FIELD IN (SELECT PARAM_ITEM_ID FROM PA_PARAM_ITEM)
       AND CPNY_ID = V_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_ITEM_ID := NULL;
  END;

  -- 如果输入项目名称与接口表的字段名称重复提示错误
  IF V_ITEM_ID IS NOT NULL THEN
    BEGIN
      V_OUTPUT_STR := '错误：工资输入项目ID“' || V_ITEM_ID || '”和人事项目ID“' ||
                      V_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与接口表的字段名称重复
  BEGIN
    SELECT DISTINCT_FIELD
      INTO V_ITEM_ID
      FROM PA_DISTINCT_LIST
     WHERE CPNY_ID = V_CPNY_ID
       AND DISTINCT_FIELD IN (SELECT ITEM_ID FROM PA_ITEM)
       AND CPNY_ID = V_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_ITEM_ID := NULL;
  END;

  -- 如果计算项目名称与接口表的字段名称重复提示错误
  IF V_ITEM_ID IS NOT NULL THEN
    BEGIN
      V_OUTPUT_STR := '错误： 工资计算项目ID“' || V_ITEM_ID || '”和人事项目ID“' ||
                      V_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与基础项目名称重复
  BEGIN
    SELECT PA_BASIC_ITEM.ITEM_ID
      INTO V_BASIC_ITEM_ID
      FROM PA_BASIC_ITEM, PA_ITEM
     WHERE PA_BASIC_ITEM.ITEM_ID = PA_ITEM.ITEM_ID
       AND PA_BASIC_ITEM.ACTIVITY = 1
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_BASIC_ITEM_ID := NULL;
  END;

  -- 如果计算项目名称与基础项目名称重复提示错误
  IF V_BASIC_ITEM_ID IS NOT NULL THEN
    BEGIN
      V_OUTPUT_STR := '错误： 参数名称ID“' || V_BASIC_ITEM_ID || '”和工资项目ID“' ||
                      V_BASIC_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与输入项目名称重复
  BEGIN
    SELECT PA_PARAM_ITEM.PARAM_ITEM_ID
      INTO V_PARAM_ID
      FROM PA_PARAM_ITEM, PA_ITEM
     WHERE PA_PARAM_ITEM.PARAM_ITEM_ID = PA_ITEM.ITEM_ID
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_PARAM_ID := NULL;
  END;

  -- 如果计算项目名称与输入项目名称重复提示错误
  IF V_PARAM_ID IS NOT NULL THEN
    BEGIN
      V_OUTPUT_STR := '错误： 参数名称ID“' || V_PARAM_ID || '”和工资项目ID“' ||
                      V_PARAM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 拼接人事数据列
  FOR HR_ROW IN CUS_HR LOOP
    -- 拼接创建表T_PA_RESULT的SQL字符串
    V_STR := V_STR || HR_ROW.TABLE_NAME || '.' || HR_ROW.DISTINCT_FIELD ||
             ' AS "' || HR_ROW.DISTINCT_FIELD || '",' || CHR(13);

  END LOOP;

  -- 拼接考勤数据列
  FOR AR_ROW IN CUS_AR LOOP
    V_STR := V_STR || AR_ROW.STA_ITEM_ID || ' AS "' || AR_ROW.STA_ITEM_ID || '",' ||
             CHR(13);

  END LOOP;

  -- 拼接基础项目列
  FOR BASIC_ROW IN CUS_BASIC_ITEM LOOP
    BEGIN
      V_STR := V_STR || (CASE UPPER(SUBSTR(BASIC_ROW.DATA_TYPE, 1, 4))
                 WHEN 'NUMB' THEN
                  '0'
                 WHEN 'VARC' THEN
                  '''                                                  '''
               --此处留50空格确定此列长宽度
               END) || ' AS "' || BASIC_ROW.ITEM_ID || '" ,' || CHR(13);
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '基础项目数据类型错误: [' || BASIC_ROW.ITEM_ID || ']');
    END;

  END LOOP;

  -- 拼接输入项目列
  FOR PAR_ROW IN CUS_PARAM LOOP
    BEGIN
      V_STR := V_STR || (CASE UPPER(SUBSTR(PAR_ROW.DATA_TYPE, 1, 4))
                 WHEN 'NUMB' THEN
                  '0'
                 WHEN 'VARC' THEN
                  '''                                                                                                                                                                                                            '''
               --此处留50空格确定此列长宽度
               END) || ' AS "' || PAR_ROW.PARAM_ITEM_ID || '" ,' || CHR(13);
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '工资参数数据类型错误: [' || PAR_ROW.PARAM_ITEM_ID || ']');
    END;

  END LOOP;

  -- 拼接保险输入项目列(用于计算结果导出)
  FOR IS_PARAM_ROW IN CUS_IS_PARAM_ITEM LOOP
    V_STR := V_STR || ' NVL(IS_SUM.' || IS_PARAM_ROW.PARAM_ID || ',0) AS "' ||
             IS_PARAM_ROW.PARAM_ID || '",' || CHR(13);

  END LOOP;

  -- 拼接保险项目列
  FOR IS_ROW IN CUS_IS_ITEM LOOP
    V_STR := V_STR || ' NVL(IS_SUM.' || IS_ROW.ITEM_ID || ',0) AS "' ||
             IS_ROW.ITEM_ID || '",' || CHR(13);

  END LOOP;

  -- 拼接工资项目列
  FOR PA_ROW IN CUS_ITEM LOOP
    V_STR := V_STR || (CASE UPPER(SUBSTR(PA_ROW.DATATYPE, 1, 4))
               WHEN 'NUMB' THEN
                '0'
               WHEN 'VARC' THEN
                '''                                                                                                                                                                                                            '''
             --此处留50空格确定此列长宽度
               ELSE
                ''' '''
             END) || ' AS "' || PA_ROW.ITEM_ID || '" ,' || CHR(13);

  END LOOP;

  --去掉最后逗号
  V_STR := SUBSTR(V_STR, 0, LENGTH(V_STR) - 2);

  /*
  V_STR := V_STR || ' FROM PA_HR_V, PA_AR_' || V_CPNY_ID ||
           '_V  PA_AR_V, HR_EMP_PA_INFO, IS_SUMMARY_' || V_CPNY_ID ||
           '  IS_SUM ' ||
           ' WHERE PA_HR_V.PERSON_ID = HR_EMP_PA_INFO.PERSON_ID' ||
           ' AND PA_HR_V.PERSON_ID = PA_AR_V.PERSON_ID(+)' ||
           ' AND HR_EMP_PA_INFO.CALC_FLAG=''Y''' ||
           ' AND EXISTS( SELECT * ' || ' FROM HR_DEPARTMENT ' ||
           '  WHERE HR_DEPARTMENT.DEPTNO = PA_HR_V.DEPTNO ' ||
           '  START WITH HR_DEPARTMENT.DEPTNO = ''' || IN_DEPTNO || '''' ||
           '  CONNECT BY PRIOR HR_DEPARTMENT.DEPTNO = HR_DEPARTMENT.PARENT_DEPT_NO)' ||
           ' AND PA_HR_V.PERSON_ID = IS_SUM.PERSON_ID(+) ' ||
           ' AND IS_SUM.IS_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
          --' AND PA_AR_V.AR_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
           ' AND PA_AR_V.AR_MONTH = ''' || V_PA_MONTH_STR || '''' ||
           ' AND PA_HR_V.STAT_NO = ''' || V_STAT_NO || '''';
           */
  CASE UPPER(V_CPNY_ID)
    WHEN 'LGECH' THEN
      ---创建计算结果表 并插入人事及数据
      V_STR := V_STR || ' FROM PA_HR_V, PA_AR_' || V_CPNY_ID ||
               '_WITHHOLDING_V  PA_AR_V, HR_EMP_PA_INFO, IS_SUMMARY_' || V_CPNY_ID ||
               '  IS_SUM ' ||
               ' WHERE PA_HR_V.PERSON_ID = HR_EMP_PA_INFO.PERSON_ID' ||
               ' AND PA_HR_V.PERSON_ID = PA_AR_V.PERSON_ID(+)' ||
               ' AND HR_EMP_PA_INFO.CALC_FLAG=''Y''' ||
               ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
               ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
              --' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
              --' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
               ' AND PA_HR_V.PERSON_ID = IS_SUM.PERSON_ID(+) ' ||
               ' AND IS_SUM.IS_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
              --' AND PA_AR_V.AR_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
               ' AND PA_AR_V.AR_MONTH = ''' || V_PA_MONTH_STR || '''' ||
               ' AND PA_HR_V.EMPTYPE_GROUPNO  IN ( '|| VAR_EMP_TYPE_NO || ')' ;

      --select REPLACE(IN_DEPTNO, '!', ',') INTO VAR_DEPT_NO from dual;

      V_STR := V_STR || ' AND PA_HR_V.DEPTNO IN (SELECT HD.DEPTNO ' ||
               '   FROM HR_DEPARTMENT HD ' || '  WHERE HD.CPNY_ID = ''' ||
               V_CPNY_ID || '''' || '  START WITH HD.DEPTNO IN (' ||
               VAR_DEPT_NO || ') ' ||
               ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
    ELSE
      ---创建计算结果表 并插入人事及数据
      V_STR := V_STR || ' FROM PA_HR_V, PA_AR_' || V_CPNY_ID ||
               '_WITHHOLDING_V  PA_AR_V, HR_EMP_PA_INFO, IS_SUMMARY_' || V_CPNY_ID ||
               '  IS_SUM ' ||
               ' WHERE PA_HR_V.PERSON_ID = HR_EMP_PA_INFO.PERSON_ID' ||
               ' AND PA_HR_V.PERSON_ID = PA_AR_V.PERSON_ID(+)' ||
               ' AND HR_EMP_PA_INFO.CALC_FLAG=''Y''' ||
               ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
               ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
              --' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
              --' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
               ' AND PA_HR_V.PERSON_ID = IS_SUM.PERSON_ID(+) ' ||
               ' AND IS_SUM.IS_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
              --' AND PA_AR_V.AR_MONTH(+) = ''' || V_PA_MONTH_STR || '''' ||
               ' AND PA_AR_V.AR_MONTH = ''' || V_PA_MONTH_STR || '''' ||
               ' AND PA_HR_V.EMPTYPE_GROUPNO  IN ( '|| VAR_EMP_TYPE_NO || ')';
  END CASE;

  DBMS_OUTPUT.PUT_LINE('THIS IS CREATE TABLE STRING');
  I := 0;

  --DBMS_OUTPUT.PUT_LINE(V_STR);

  -- 日志输出
  IF V_OUTPUT_TYPE IN ('ALL') THEN
    WHILE I * 150 <= LENGTH(V_STR) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(V_STR, I * 150, 150));
      I := I + 1;
    END LOOP;
  END IF;

  SELECT COUNT(*)
    INTO R_COUNT
    FROM USER_TAB_COLUMNS
   WHERE TABLE_NAME = V_TABLE_NAME;

  IF R_COUNT > 0 THEN
    BEGIN
      EXECUTE IMMEDIATE 'DROP TABLE ' || V_TABLE_NAME || ' PURGE ';
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '删除 ' || V_TABLE_NAME || ' 失败',
                                TRUE);
    END;
  END IF;

  V_INDEX_STR := 'alter table ' || V_TABLE_NAME || ' add constraint PK_' ||
                 V_TABLE_NAME || ' primary key (PERSON_ID) ';

  -- 执行创建表T_PA_RESULT的SQL
  IF V_EXEC_MODE IN ('NORMAL', 'ONLY_CREATE_TABLE', 'PARAM', 'PAITEM') THEN
    BEGIN
      --dbms_output.put_line(v_str);
      EXECUTE IMMEDIATE V_STR;
      EXECUTE IMMEDIATE V_INDEX_STR;

      COMMIT;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '创建计算结果表失败: [' ||
                                SUBSTR(V_STR, LENGTH(V_STR) - 1000, 1000) || ']',
                                TRUE);
    END;
  END IF;

  ---------------------------------------------------------- 基础项目计算 ----------------------------------------------------------
  DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       ' ----------    THIS IS THE CALCULATE BASIC DATA STRING ----------');

  FOR BASIC_VAL IN CUS_BASIC_ITEM LOOP
    -- 创建更新T_PA_RESULT基本项目的SQL
    -- 针对有区分项目的基础项目
    V_BSTR := 'UPDATE ' || V_TABLE_NAME || ' T SET T.' || BASIC_VAL.ITEM_ID ||
              ' = NVL(' || ' (SELECT p.return_value FROM ' ||
              (CASE BASIC_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 'PA_BASIC_DATA'
                ELSE
                 'PA_BASIC_DATA_OTHER'
              END) || ' P WHERE CPNY_ID = ''' || V_CPNY_ID || ''' AND T.' ||
              BASIC_VAL.DISTINCT_FIELD || (CASE BASIC_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 ' = P.PERSON_ID'
                ELSE
                 ' = P.FIELD1_VALUE '
              END) || (CASE
                WHEN TRIM(BASIC_VAL.DISTINCT_FIELD_2ND) IS NOT NULL THEN
                 ' AND T.' || BASIC_VAL.DISTINCT_FIELD_2ND || ' = P.FIELD2_VALUE '
              END) || ' AND P.PARAM_NO=' || TO_CHAR(BASIC_VAL.PARAM_NO) ||
              ' AND UP_FLAG = ''Y''  AND TO_DATE(''' || V_END_DATE ||
              ''',''YYYY-MM-DD'') BETWEEN P.START_DATE AND NVL(P.END_DATE,TO_DATE(''9999-12-31'',''YYYY-MM-DD''))),''' ||
              BASIC_VAL.DEFAULT_VAL || ''')';

    I := 0;

    WHILE I * 150 <= LENGTH(V_BSTR) LOOP
      IF V_OUTPUT_TYPE IN ('ALL', 'BASIC') THEN
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_BSTR, I * 150, 150));
      END IF;

      I := I + 1;
    END LOOP;

    IF V_EXEC_MODE IN ('NORMAL', 'BASIC') THEN
      BEGIN
        --dbms_output.put_line(v_bstr);
        EXECUTE IMMEDIATE V_BSTR;
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  '参数计算失败: [' || V_BSTR || ']');
      END;
    END IF;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('----------CALCULATE BASIC DATA STRING FINISHED-----------');

  ----------------------------------------------------------  输入项目计算 ---------------------------------------------------------
  DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       ' ----------    THIS IS THE CALCULATE PARAM DATA STRING ----------');

  FOR PAR_VAL IN CUS_PARAM LOOP
    -- 创建更新T_PA_RESULT输入项目的SQL
    -- 针对有区分项目的输入项目
    IF PAR_VAL.DATA_TYPE LIKE 'VARC%' THEN
        V_PSTR := 'UPDATE ' || V_TABLE_NAME || ' T SET T.' ||
                PAR_VAL.PARAM_ITEM_ID || ' = NVL(' ||
                ' (SELECT MAX(NVL(p.return_value,0)) FROM ' ||
                (CASE PAR_VAL.DISTINCT_FIELD
                  WHEN 'PERSON_ID' THEN
                   'PA_PARAM_DATA'
                  ELSE
                   'PA_PARAM_DATA_OTHER'
                END) || ' P WHERE CPNY_ID = ''' || V_CPNY_ID || ''' AND T.' ||
                PAR_VAL.DISTINCT_FIELD || (CASE PAR_VAL.DISTINCT_FIELD
                  WHEN 'PERSON_ID' THEN
                   ' = P.PERSON_ID'
                  ELSE
                   ' = P.FIELD1_VALUE '
                END) || CASE
                  WHEN TRIM(PAR_VAL.DISTINCT_FIELD_2ND) IS NOT NULL THEN
                   ' AND T.' || PAR_VAL.DISTINCT_FIELD_2ND ||
                   ' = P.FIELD2_VALUE '
                END || ' AND P.PARAM_NO=' || TO_CHAR(PAR_VAL.PARAM_NO) ||
                ' AND UP_FLAG = ''Y'' AND ''' || V_PA_MONTH_STR ||
                ''' BETWEEN START_MONTH AND NVL(END_MONTH,''999912'') ' ||
                ' ),''' || PAR_VAL.DEFAULT_VAL || ''')';
      ELSE
        V_PSTR := 'UPDATE ' || V_TABLE_NAME || ' T SET T.' ||
                PAR_VAL.PARAM_ITEM_ID || ' = NVL(' ||
                ' (SELECT SUM(NVL(p.return_value,0)) FROM ' ||
                (CASE PAR_VAL.DISTINCT_FIELD
                  WHEN 'PERSON_ID' THEN
                   'PA_PARAM_DATA'
                  ELSE
                   'PA_PARAM_DATA_OTHER'
                END) || ' P WHERE CPNY_ID = ''' || V_CPNY_ID || ''' AND T.' ||
                PAR_VAL.DISTINCT_FIELD || (CASE PAR_VAL.DISTINCT_FIELD
                  WHEN 'PERSON_ID' THEN
                   ' = P.PERSON_ID'
                  ELSE
                   ' = P.FIELD1_VALUE '
                END) || CASE
                  WHEN TRIM(PAR_VAL.DISTINCT_FIELD_2ND) IS NOT NULL THEN
                   ' AND T.' || PAR_VAL.DISTINCT_FIELD_2ND ||
                   ' = P.FIELD2_VALUE '
                END || ' AND P.PARAM_NO=' || TO_CHAR(PAR_VAL.PARAM_NO) ||
                ' AND UP_FLAG = ''Y'' AND ''' || V_PA_MONTH_STR ||
                ''' BETWEEN START_MONTH AND NVL(END_MONTH,''999912'') ' ||
                ' ),''' || PAR_VAL.DEFAULT_VAL || ''')';
      END IF;

    I := 0;

    WHILE I * 150 <= LENGTH(V_PSTR) LOOP
      IF V_OUTPUT_TYPE IN ('ALL', 'PARAM') THEN
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_PSTR, I * 150, 150));
      END IF;

      I := I + 1;
    END LOOP;

    IF V_EXEC_MODE IN ('NORMAL', 'PARAM') THEN
      BEGIN
        EXECUTE IMMEDIATE V_PSTR;
        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  '参数计算失败: [' || V_PSTR || ']');
      END;
    END IF;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('----------CALCULATE PARAM DATA STRING FINISHED-----------');

  ---------------------------------------------------   工资项目计算   -------------------------------------------------------------
  DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       '  -------------------  THIS IS THE CALCU PA ITEMS STRING ---------');

  BEGIN

    FOR PAITEM_VAL IN CUS_ITEM LOOP

      -- 字符类型工资项目
      IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'VARC' THEN
        V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                   PAITEM_VAL.ITEM_ID || '" = ';
        -- 数值类型工资项目
      ELSE
        V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                   --PAITEM_VAL.ITEM_ID || '" = TRUNC((' ||
                   PAITEM_VAL.ITEM_ID || '" = NVL(TRUNC((' ||
                   PAITEM_VAL.CARRY_BIT || ' + ';
      END IF;

      /************************************************计算所有工资项目**************************************
         公式五种情况：
         1.    无公式                  0
         2.    单一公式无条件          直接列公式
         3.    单一公式有条件          CASE WHEN 条件 THEN 公式 ELSE 0 END
         4.    多公式均有条件          CASE 循环(WHEN 条件 THEN 公式) ELSE 0 END
         5.    多公式，其中一条无条件  CASE 循环(WHEN 条件 THEN 公式) ELSE 公式 END
      *******************************************************************************************************/

      -- 取得当前工资项目的公式数量
      SELECT COUNT(*)
        INTO V_FOMULAR_COUNT
        FROM PA_FORMULAR
       WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
         AND CPNY_ID = V_CPNY_ID;

      -- 取得当前工资项目的空公式条件数量
      SELECT COUNT(*)
        INTO V_CONDITION_COUNT
        FROM PA_FORMULAR
       WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
         AND CPNY_ID = V_CPNY_ID
         AND (REPLACE(REPLACE(RTRIM(LTRIM(CONDITION)), CHR(9), ''), ' ', '') = '' OR
             CONDITION IS NULL);

      IF V_FOMULAR_COUNT = 0 THEN
        V_CASTR := V_CASTR || '0';
      ELSIF V_FOMULAR_COUNT = 1 AND V_CONDITION_COUNT = 1 THEN
        SELECT V_CASTR || FORMULAR
          INTO V_CASTR
          FROM PA_FORMULAR
         WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
           AND CPNY_ID = V_CPNY_ID;
      ELSE
        V_CASTR := V_CASTR || ' CASE ';

        FOR FORMULAR_ROW IN CUS_FORMULAR(PAITEM_VAL.ITEM_NO) LOOP
          IF REPLACE(REPLACE(RTRIM(LTRIM(FORMULAR_ROW.CONDITION)),
                             CHR(9),
                             ''),
                     ' ',
                     '') = '' OR FORMULAR_ROW.CONDITION IS NULL THEN
            V_FORMULAR_NOCONDITION := FORMULAR_ROW.FORMULAR;
          ELSE
            V_CASTR := V_CASTR || ' WHEN ' || FORMULAR_ROW.CONDITION ||
                       ' THEN ' || FORMULAR_ROW.FORMULAR;
          END IF;
        END LOOP;

        IF V_CONDITION_COUNT = 0 THEN

          -- 字符类型工资项目
          IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'VARC' THEN
            V_CASTR := V_CASTR || ' ELSE '''' END ';
          ELSE
            V_CASTR := V_CASTR || ' ELSE 0 END ';
          END IF;
        ELSE
          V_CASTR := V_CASTR || ' ELSE ' || V_FORMULAR_NOCONDITION ||
                     ' END ';
        END IF;
      END IF;

      -- 数值类型工资项目
      IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) <> 'VARC' THEN
        --V_CASTR := V_CASTR || '),' || PAITEM_VAL.PRICISION || ')';
        V_CASTR := V_CASTR || '),' || PAITEM_VAL.PRICISION || '),0)';
      END IF;

      I := 0;

      WHILE I * 150 <= LENGTH(V_CASTR) LOOP
        IF V_OUTPUT_TYPE IN ('ALL', 'PAITEM') THEN
          DBMS_OUTPUT.PUT_LINE(SUBSTR(V_CASTR, I * 150, 150));
        END IF;

        I := I + 1;
      END LOOP;

      IF V_EXEC_MODE IN ('NORMAL', 'PAITEM') THEN
        BEGIN
          --DBMS_OUTPUT.PUT_LINE(V_CASTR);
          EXECUTE IMMEDIATE V_CASTR;
          COMMIT;
        EXCEPTION
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20101,
                                    '计算项目计算失败: [' || V_CASTR || ']',
                                    TRUE);
        END;
      END IF;

    END LOOP;

  END;
  /*
  EXECUTE IMMEDIATE ' SELECT COUNT(PERSON_ID) FROM ' || V_TABLE_NAME
    INTO V_EMP_COUNT;

  V_OUTPUT_STR := V_EMP_COUNT || '   人工资计算成功完成! 用时 ' ||
                  TRUNC((SYSDATE - V_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒';

  COMMIT;
  */

  ----------------------------------------------操作 pa_summary_WITHHOLD_ 开始----------------------------------
  --检验是否存在以"PA_SUMMARY_WITHHOLD_"开头
  SELECT COUNT(*)
    INTO V_COUNT
    FROM user_tables
   WHERE table_name = 'PA_SUMMARY_WITHHOLD_' || V_CPNY_ID;

  --如果不存在该表，生成该表
  IF V_COUNT = 0 THEN
    --EXECUTE IMMEDIATE 'create table PA_SUMMARY_WITHHOLD_' || V_CPNY_ID ||   '  as  select * from  T_PA_WITHHOLD_' || V_SUPERVISOR_NO;
        EXECUTE IMMEDIATE 'create table PA_SUMMARY_WITHHOLD_' || V_CPNY_ID || '( ' ||
                      'PA_MONTH  VARCHAR2(6),ADD_FLAG VARCHAR2(5) , PERSON_ID VARCHAR2(20),CREATED_BY VARCHAR2(20),CREATE_DATE DATE )';

    EXECUTE IMMEDIATE 'alter table PA_SUMMARY_WITHHOLD_' || V_CPNY_ID ||
                      ' add constraint ' || 'PK_PA_SUMMARY_WITHHOLD_' || V_CPNY_ID ||
                      ' primary key (PA_MONTH, PERSON_ID)';

  END IF;

  -- 提取列信息,更新表结构
  DECLARE
    CURSOR CUR_COLUMN_NAME IS
      SELECT COLUMN_NAME,
             MAX(DATA_TYPE) DATA_TYPE,
             MAX(DATA_LENGTH) DATA_LENGTH
        FROM USER_TAB_COLUMNS PA
       WHERE TABLE_NAME = V_TABLE_NAME
         AND (EXISTS (SELECT *
                        FROM PA_DISTINCT_LIST T
                       WHERE T.TABLE_NAME = 'PA_HR_V'
                         AND T.DISTINCT_FIELD = PA.COLUMN_NAME
                         AND T.CPNY_ID = V_CPNY_ID) OR EXISTS
              (SELECT *
                 FROM AR_STA_ITEM T
                WHERE T.STA_ITEM_ID = PA.COLUMN_NAME) OR EXISTS
              (SELECT *
                 FROM PA_PARAM_ITEM T
                WHERE T.PARAM_ITEM_ID = PA.COLUMN_NAME) OR EXISTS
              (SELECT * FROM PA_ITEM T WHERE T.ITEM_ID = PA.COLUMN_NAME) OR
              EXISTS
              (SELECT * FROM PA_BASIC_ITEM T WHERE T.ITEM_ID = PA.COLUMN_NAME) OR
              EXISTS
              (SELECT * FROM IS_ITEM T WHERE T.ITEM_ID = PA.COLUMN_NAME) OR
              EXISTS (SELECT *
                        FROM IS_PARAM_ITEM T
                       WHERE T.PARAM_ID = PA.COLUMN_NAME))
         AND NOT EXISTS
       (SELECT T.COLUMN_NAME
                FROM USER_TAB_COLUMNS T
               WHERE T.TABLE_NAME = 'PA_SUMMARY_WITHHOLD_' || V_CPNY_ID
                 AND T.COLUMN_NAME = PA.COLUMN_NAME)
       GROUP BY COLUMN_NAME
       ORDER BY MIN(COLUMN_ID);

    COLUMN_NAME_CUR CUR_COLUMN_NAME%ROWTYPE;
  BEGIN
    OPEN CUR_COLUMN_NAME;

    LOOP
      FETCH CUR_COLUMN_NAME
        INTO COLUMN_NAME_CUR;

      EXIT WHEN CUR_COLUMN_NAME%NOTFOUND;
      VAR_ALERT_STR := ' alter table TABLE_NAME_T add ' ||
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

      /*修改 T_PA_RESULT 表*/
      BEGIN
        --DBMS_OUTPUT.PUT_LINE(VAR_ALERT_STR);
        VAR_LINGSHI  :=REPLACE(VAR_ALERT_STR,
                                  'TABLE_NAME_T',
                                  'PA_SUMMARY_WITHHOLD_' || V_CPNY_ID);

        EXECUTE IMMEDIATE REPLACE(VAR_ALERT_STR,
                                  'TABLE_NAME_T',
                                  'PA_SUMMARY_WITHHOLD_' || V_CPNY_ID);

      END;
    END LOOP;

    CLOSE CUR_COLUMN_NAME;
  END;

  /*定义T_PA_RESULT表包含的列的CURSOR*/
  DECLARE
    CURSOR CUR_COLUMN_NAME IS
      SELECT COLUMN_NAME
        FROM USER_TAB_COLUMNS
       WHERE TABLE_NAME = V_TABLE_NAME
       GROUP BY COLUMN_NAME
       ORDER BY MIN(COLUMN_ID);

    COLUMN_NAME_CUR CUR_COLUMN_NAME%ROWTYPE;
  BEGIN
    OPEN CUR_COLUMN_NAME;

    LOOP
      FETCH CUR_COLUMN_NAME
        INTO COLUMN_NAME_CUR;

      EXIT WHEN CUR_COLUMN_NAME%NOTFOUND;

      EXIT WHEN CUR_COLUMN_NAME%NOTFOUND;
      VAR_T_STR := VAR_T_STR || COLUMN_NAME_CUR.COLUMN_NAME || ', ';
    END LOOP;

    CLOSE CUR_COLUMN_NAME;

    VAR_T_STR := SUBSTR(VAR_T_STR, 1, LENGTH(VAR_T_STR) - 2);
  END;

  -- 删除已存在的数据(当前计算的数据)
  EXECUTE IMMEDIATE 'DELETE PA_SUMMARY_WITHHOLD_' || V_CPNY_ID || ' T ' ||
                    'WHERE EXISTS (SELECT T2.PERSON_ID FROM ' ||
                    V_TABLE_NAME || ' T2 ' ||
                    ' WHERE T.PA_MONTH = T2.PA_MONTH AND T.PERSON_ID = T2.PERSON_ID)';
  CASE UPPER(V_CPNY_ID)
    WHEN 'LGECH' THEN
      -- 删除已存在的数据（因不满足本次计算条件，但需要整体去除的数据）
      EXECUTE IMMEDIATE 'DELETE PA_SUMMARY_WITHHOLD_' || V_CPNY_ID || ' T ' ||
                        ' WHERE T.PA_MONTH = ''' || V_PA_MONTH_STR || '''' ||
                        ' AND T.PERSON_ID IN (SELECT HE.PERSON_ID FROM HR_EMPLOYEE HE ,PA_SUPERVISOR_INFO PS ' ||
                        ' WHERE HE.DEPTNO = PS.DEPTNO AND PS.PERSON_ID =''' ||
                        IN_PA_SUPERVISOR || '''' || ' )' ||
                        ' AND T.ADD_FLAG <> ''Y'' ' ||
                        ' AND T.EMPTYPE_GROUPNO  IN ( '|| VAR_EMP_TYPE_NO || ')' ||
                        ' AND T.DEPTNO IN (SELECT HD.DEPTNO ' ||
                        '   FROM HR_DEPARTMENT HD ' ||
                        '  WHERE HD.CPNY_ID = ''' || V_CPNY_ID || '''' ||
                        '  START WITH HD.DEPTNO IN (' || VAR_DEPT_NO || ') ' ||
                        ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
    ELSE
      EXECUTE IMMEDIATE 'DELETE PA_SUMMARY_WITHHOLD_' || V_CPNY_ID || ' T ' ||
                        ' WHERE T.PA_MONTH = ''' || V_PA_MONTH_STR || '''' ||
                        ' AND T.PERSON_ID IN (SELECT HE.PERSON_ID FROM HR_EMPLOYEE HE ,PA_SUPERVISOR_INFO PS ' ||
                        ' WHERE HE.DEPTNO = PS.DEPTNO AND PS.PERSON_ID =''' ||
                        IN_PA_SUPERVISOR || '''' || ' )' ||
                        ' AND T.ADD_FLAG <> ''Y'' ' ||
                        ' AND T.EMPTYPE_GROUPNO  IN ( '|| VAR_EMP_TYPE_NO || ')';
  END CASE;

  /*将临时表的数据插入到PA_SUMMARY_表*/
  EXECUTE IMMEDIATE 'INSERT INTO PA_SUMMARY_WITHHOLD_' || V_CPNY_ID || ' (' ||
                    VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
                    V_TABLE_NAME;

  EXECUTE IMMEDIATE ' SELECT COUNT(PERSON_ID) FROM ' || V_TABLE_NAME
    INTO V_EMP_COUNT;


     pa_insert_pay_p_promor('LGECH',V_PA_MONTH_STR); ---行转列到预提工资表
  -- 删除临时表
  EXECUTE IMMEDIATE 'DROP TABLE ' || V_TABLE_NAME || ' PURGE';

  V_OUTPUT_STR := V_EMP_COUNT || '   人工资计算成功完成! 用时 ' ||
                  TRUNC((SYSDATE - V_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒';
  COMMIT;

  ----------------------------------------------操作 pa_summary_ 结束----------------------------------

END;
/

