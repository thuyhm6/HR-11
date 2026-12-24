CREATE OR REPLACE PROCEDURE "IS_PACAL_LGE" (IN_IS_MONTH_STR  VARCHAR2,
                                           IN_SUPERVISOR_NO VARCHAR2,
                                           IN_CPNY_ID       VARCHAR2,
                                           V_STAT_NO        VARCHAR2,
                                           IN_EXEC_MODE     VARCHAR2,
                                           IN_OUTPUT_TYPE   VARCHAR2,
                                           IN_PA_SUPERVISOR VARCHAR2, --考勤员
                                           IN_DEPTNO        VARCHAR2, --部门/大区
                                           IN_OUTPUT_STR    OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  /* V_EXEC_MODE :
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
  I     INTEGER;
  V_STR VARCHAR2(20000); -- 创建T_PA_RESULT表的SQL
  --V_BSTR                 VARCHAR2(20000); -- 更新T_PA_RESULT表的基础项目值的SQL
  V_PSTR            VARCHAR2(20000); -- 更新T_PA_RESULT表的输入项目值的SQL
  V_CASTR           VARCHAR2(20000); -- 更新T_PA_RESULT表的工资项目值的SQL
  V_INDEX_STR       VARCHAR2(20000); -- 创建T_PA_RESULT索引SQL
  VAR_ALERT_STR     VARCHAR2(20000);
  VAR_T_STR         VARCHAR2(30000);
  V_CONDITION_COUNT INT; -- 工资项目空条件数量
  V_FOMULAR_COUNT   INT; -- 工资项目公式数量
  --R_COUNT                INT;
  V_COUNT                INT := 0; --计数器
  V_PARAM_ID             VARCHAR2(50);
  V_TIME                 DATE := SYSDATE;
  V_EMP_COUNT            VARCHAR2(6);
  V_ITEM_ID              VARCHAR2(50);
  V_BASIC_ITEM_ID        VARCHAR2(50);
  V_FORMULAR_NOCONDITION VARCHAR2(2000);
  V_TABLE_NAME           VARCHAR2(30) := 'T_IS_' || IN_SUPERVISOR_NO;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');
  V_COLUMN_CNT           INT := 0;

  -- 人事表游标
  CURSOR CUS_HR IS
    SELECT ID, DISTINCT_FIELD, TABLE_NAME
      FROM PA_DISTINCT_LIST
     WHERE TABLE_NAME = 'PA_HR_V'
       AND CPNY_ID = IN_CPNY_ID
     ORDER BY ID;

  -- 基础项目游标
  CURSOR CUS_BASIC_ITEM IS
    SELECT B.PARAM_NO,
           ITEM_ID,
           DISTINCT_FIELD,
           DISTINCT_FIELD_2ND,
           DATA_TYPE,
           DEFAULT_VAL
      FROM PA_BASIC_ITEM A, PA_BASIC_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID
       AND 1 = 2;

  -- 输入项目游标
  CURSOR CUS_PARAM IS
    SELECT B.PARAM_NO,
           DISTINCT_FIELD,
           DISTINCT_FIELD_2ND,
           DATA_TYPE,
           DEFAULT_VAL,
           PARAM_ID
      FROM IS_PARAM_ITEM A, IS_PARAM_ITEM_PARAM B
     WHERE A.PARAM_ITEM_NO = B.PARAM_ITEM_NO
          --AND PA_MONTH_STR = IN_IS_MONTH_STR
       AND B.CPNY_ID = IN_CPNY_ID;

  -- 工资项目游标
  CURSOR CUS_ITEM IS
    SELECT A.ITEM_NO, DATATYPE, PRICISION, CARRY_BIT, ITEM_ID
      FROM IS_ITEM A, IS_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID
     ORDER BY CALCU_ORDER;

  -- 工资公式游标
  CURSOR CUS_FORMULAR(ITEM_NO_IN NUMBER) IS
    SELECT FORMULAR_NO, CONDITION, FORMULAR, CONDITION_SEQ, ITEM_NO
      FROM IS_FORMULAR
     WHERE ITEM_NO = ITEM_NO_IN
       AND CPNY_ID = IN_CPNY_ID
     ORDER BY CONDITION_SEQ DESC;

BEGIN

  /*
  SELECT NVL(MAX(PA_LOCK_FLAG), 0)
    INTO V_COUNT
    FROM PA_PROGRESS
   WHERE PA_MONTH_STR = IN_IS_MONTH_STR
     AND STAT_NO = V_STAT_NO
     AND CPNY_ID = IN_CPNY_ID;

  -- 验证当月是否存已锁定
  IF V_COUNT = 1 THEN
    BEGIN
      IN_OUTPUT_STR := '错误: 当月工资已锁定,不能再进行计算.';
      RETURN;
    END;
  END IF;
  */

  -- 设置输出缓冲区大小
  -- SET OUTPUT ON SIZE 50000;
  DBMS_OUTPUT.ENABLE(5000000);
  -- EXECUTE IMMEDIATE 'SET LINESIZE = 5000';
  -- 建表字符串，表的列由参数名称 || 工资项目名称组成。工资项目名称按计算顺序排列。
  V_STR := 'CREATE TABLE ' || V_TABLE_NAME || ' AS SELECT  ''' ||
           IN_IS_MONTH_STR || ''' AS IS_MONTH, ''' || IN_SUPERVISOR_NO ||
          --''' AS CREATED_BY, SYSDATE AS CREATE_DATE,';
           ''' AS CREATED_BY,''' || 'N' ||
           ''' AS ADD_FLAG, SYSDATE AS CREATE_DATE,';

  -- 验证输入项目名称是否与接口表的字段名称重复
  BEGIN
    SELECT DISTINCT_FIELD
      INTO V_ITEM_ID
      FROM PA_DISTINCT_LIST
     WHERE DISTINCT_FIELD IN (SELECT PARAM_ID FROM IS_PARAM_ITEM)
       AND CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_ITEM_ID := NULL;
  END;

  -- 如果输入项目名称与接口表的字段名称重复提示错误
  IF V_ITEM_ID IS NOT NULL THEN
    BEGIN
      IN_OUTPUT_STR := '错误：保险输入项目ID“' || V_ITEM_ID || '”和人事项目ID“' ||
                       V_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与接口表的字段名称重复
  BEGIN
    SELECT DISTINCT_FIELD
      INTO V_ITEM_ID
      FROM PA_DISTINCT_LIST
     WHERE DISTINCT_FIELD IN (SELECT ITEM_ID FROM IS_ITEM)
       AND CPNY_ID = IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_ITEM_ID := NULL;
  END;

  -- 如果计算项目名称与接口表的字段名称重复提示错误
  IF V_ITEM_ID IS NOT NULL THEN
    BEGIN
      IN_OUTPUT_STR := '错误： 保险计算项目ID“' || V_ITEM_ID || '”和保险项目ID“' ||
                       V_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与基础项目名称重复
  BEGIN
    SELECT PA_BASIC_ITEM.ITEM_ID
      INTO V_BASIC_ITEM_ID
      FROM PA_BASIC_ITEM, IS_ITEM
     WHERE PA_BASIC_ITEM.ITEM_ID = IS_ITEM.ITEM_ID
       AND PA_BASIC_ITEM.ACTIVITY = 1
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_BASIC_ITEM_ID := NULL;
  END;

  -- 如果计算项目名称与基础项目名称重复提示错误
  IF V_BASIC_ITEM_ID IS NOT NULL THEN
    BEGIN
      IN_OUTPUT_STR := '错误： 基础项目ID“' || V_BASIC_ITEM_ID || '”和保险项目ID“' ||
                       V_BASIC_ITEM_ID || '”出现重复。请修改后再次计算！';
      RETURN;
    END;
  END IF;

  -- 验证计算项目名称是否与输入项目名称重复
  BEGIN
    SELECT IS_PARAM_ITEM.PARAM_ID
      INTO V_PARAM_ID
      FROM IS_PARAM_ITEM, IS_ITEM
     WHERE IS_PARAM_ITEM.PARAM_ID = IS_ITEM.ITEM_ID
       AND ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_PARAM_ID := NULL;
  END;

  -- 如果计算项目名称与输入项目名称重复提示错误
  IF V_PARAM_ID IS NOT NULL THEN
    BEGIN
      IN_OUTPUT_STR := '错误： 参数名称ID“' || V_PARAM_ID || '”和保险项目ID“' ||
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

  -- 拼接基础项目列
  FOR BASIC_ROW IN CUS_BASIC_ITEM LOOP
    BEGIN
      V_STR := V_STR || (CASE UPPER(SUBSTR(BASIC_ROW.DATA_TYPE, 1, 4))
                 WHEN 'NUMB' THEN
                  '0'
                 WHEN 'VARC' THEN
                  '''                                                                                                             '''
               --此处留100空格确定此列长宽度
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
                  '''                                                                                                              '''
               --此处留100空格确定此列长宽度
               END) || ' AS "' || PAR_ROW.PARAM_ID || '" ,' || CHR(13);
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20101,
                                '工资参数数据类型错误: [' || PAR_ROW.PARAM_ID || ']');
    END;

  END LOOP;

  -- 拼接工资项目列
  FOR PA_ROW IN CUS_ITEM LOOP
    V_STR := V_STR || (CASE UPPER(SUBSTR(PA_ROW.DATATYPE, 1, 4))
               WHEN 'NUMB' THEN
                '0'
               WHEN 'VARC' THEN
                '''                                                                                                    '''
             --此处留100空格确定此列长宽度
               ELSE
                ''' '''
             END) || ' AS "' || PA_ROW.ITEM_ID || '" ,' || CHR(13);
  END LOOP;
  --去 掉最后逗号
  V_STR := SUBSTR(V_STR, 0, LENGTH(V_STR) - 2);

  CASE UPPER(IN_CPNY_ID)
    WHEN 'LGECH' THEN
      ---创建计算结果表 并插入人事及数据
      V_STR := V_STR || ' FROM PA_HR_V, IS_CALC_OBJECT' ||
               ' WHERE PA_HR_V.PERSON_ID = IS_CALC_OBJECT.PERSON_ID' ||
               ' AND IS_CALC_OBJECT.PA_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
               ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
               ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''') ' ||
               ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
               ' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
               ' AND IS_CALC_OBJECT.CALC_FLAG =''Y''' ||
               ' AND PA_HR_V.STAT_NO = ''' || V_STAT_NO || '''';

      --select REPLACE(IN_DEPTNO, '!', ',') INTO VAR_DEPT_NO from dual;

      V_STR := V_STR || ' AND PA_HR_V.DEPTNO IN (SELECT HD.DEPTNO ' ||
               '   FROM HR_DEPARTMENT HD ' || '  WHERE HD.CPNY_ID = ''' ||
               IN_CPNY_ID || '''' || '  START WITH HD.DEPTNO IN (' ||
               VAR_DEPT_NO || ') ' ||
               ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
     WHEN 'LGEHN' THEN

       V_STR := V_STR || ', IS_CALC_OBJECT.CALC_FLAG, IS_CALC_OBJECT.CALC_GJJ_FLAG  FROM PA_HR_V, IS_CALC_OBJECT' ||
           ' WHERE PA_HR_V.PERSON_ID = IS_CALC_OBJECT.PERSON_ID' ||
           ' AND IS_CALC_OBJECT.PA_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
           ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
           ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''') ' ||
           ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
           ' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
           ' AND ( IS_CALC_OBJECT.CALC_FLAG =''Y'' OR IS_CALC_OBJECT.CALC_GJJ_FLAG = ''Y'' ) ' ||
           ' AND PA_HR_V.STAT_NO = ''' || V_STAT_NO || '''';

      WHEN 'LGEHZ' THEN

       V_STR := V_STR || ', IS_CALC_OBJECT.CALC_FLAG, IS_CALC_OBJECT.CALC_GJJ_FLAG  FROM PA_HR_V, IS_CALC_OBJECT' ||
           ' WHERE PA_HR_V.PERSON_ID = IS_CALC_OBJECT.PERSON_ID' ||
           ' AND IS_CALC_OBJECT.PA_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
           ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
           ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''') ' ||
           ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
           ' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
           ' AND ( IS_CALC_OBJECT.CALC_FLAG =''Y'' OR IS_CALC_OBJECT.CALC_GJJ_FLAG = ''Y'' ) ' ||
           ' AND PA_HR_V.STAT_NO = ''' || V_STAT_NO || '''';
    ELSE
      V_STR := V_STR || ' FROM PA_HR_V, IS_CALC_OBJECT' ||
               ' WHERE PA_HR_V.PERSON_ID = IS_CALC_OBJECT.PERSON_ID' ||
               ' AND IS_CALC_OBJECT.PA_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
               ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_INFO PS WHERE PS.DEPTNO = PA_HR_V.DEPTNO' ||
               ' AND PS.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''') ' ||
              ' AND EXISTS (SELECT * FROM PA_SUPERVISOR_EMPTYPE_INFO PE WHERE PE.EMP_TYPE_CODE = PA_HR_V.EMP_TYPE_CODE' ||
               ' AND PE.PERSON_ID = ''' || IN_PA_SUPERVISOR || ''')' ||
               ' AND IS_CALC_OBJECT.CALC_FLAG =''Y''' ||
               ' AND PA_HR_V.STAT_NO = ''' || V_STAT_NO || '''';
  END CASE;
  DBMS_OUTPUT.PUT_LINE('THIS IS CREATE TABLE STRING');
  --DBMS_OUTPUT.PUT_LINE('THIS IS CREATE TABLE STRING---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));
  I := 0;

  --DBMS_OUTPUT.PUT_LINE(V_STR);
  --DBMS_OUTPUT.PUT_LINE('V_STR---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

  -- 日志输出
  IF IN_OUTPUT_TYPE IN ('ALL') THEN
    WHILE I * 150 <= LENGTH(V_STR) LOOP
      DBMS_OUTPUT.PUT_LINE(SUBSTR(V_STR, I * 150, 150));
      I := I + 1;
    END LOOP;
  END IF;
  --DBMS_OUTPUT.PUT_LINE('V_STR*150---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

  SELECT COUNT(*)
    INTO V_COUNT
    FROM USER_TAB_COLUMNS
   WHERE TABLE_NAME = V_TABLE_NAME;

  IF V_COUNT > 0 THEN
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
  IF IN_EXEC_MODE IN ('NORMAL', 'ONLY_CREATE_TABLE', 'PARAM', 'PAITEM') THEN
    BEGIN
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

  ----------------------------------------------------------  输入项目计算 ---------------------------------------------------------
  DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       ' ----------    THIS IS THE CALCULATE PARAM DATA STRING ----------');
  --DBMS_OUTPUT.PUT_LINE('HIS IS THE CALCULATE PARAM DATA STRING---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

  FOR PAR_VAL IN CUS_PARAM LOOP
    -- 创建更新T_PA_INSURANCE_RESULT输入项目的SQL
    IF PAR_VAL.PARAM_ID IN ('P_IS_AJUST_PER','P_IS_AJUST_COR')THEN
      V_PSTR := 'UPDATE ' || V_TABLE_NAME || ' T SET "' || PAR_VAL.PARAM_ID ||
              '" = NVL(' || ' (SELECT SUM(p.return_value) FROM ' ||
              (CASE PAR_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 'IS_PARAM_DATA'
                ELSE
                 'IS_PARAM_DATA_OTHER'
              END) || ' P WHERE CPNY_ID = ''' || IN_CPNY_ID || ''' AND T.' ||
              PAR_VAL.DISTINCT_FIELD || (CASE PAR_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 ' = P.PERSON_ID'
                ELSE
                 ' = P.FIELD1_VALUE '
              END) || CASE
                WHEN TRIM(PAR_VAL.DISTINCT_FIELD_2ND) IS NOT NULL THEN
                 ' AND  T.' || PAR_VAL.DISTINCT_FIELD_2ND || ' = P.FIELD2_VALUE '
              --END || ' AND P.PARAM_NO=' || TO_CHAR(PAR_VAL.PARAM_NO) ||
              END || ' AND P.PARAM_NO=''' || TO_CHAR(PAR_VAL.PARAM_NO)|| '''' ||
              ' AND ''' || IN_IS_MONTH_STR ||
              ''' BETWEEN START_MONTH AND NVL(END_MONTH,''999912'') ' ||
              ' ),''' || PAR_VAL.DEFAULT_VAL || ''')';
    ELSE
      V_PSTR := 'UPDATE ' || V_TABLE_NAME || ' T SET "' || PAR_VAL.PARAM_ID ||
              '" = NVL(' || ' (SELECT MAX(p.return_value) FROM ' ||
              (CASE PAR_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 'IS_PARAM_DATA'
                ELSE
                 'IS_PARAM_DATA_OTHER'
              END) || ' P WHERE CPNY_ID = ''' || IN_CPNY_ID || ''' AND T.' ||
              PAR_VAL.DISTINCT_FIELD || (CASE PAR_VAL.DISTINCT_FIELD
                WHEN 'PERSON_ID' THEN
                 ' = P.PERSON_ID'
                ELSE
                 ' = P.FIELD1_VALUE '
              END) || CASE
                WHEN TRIM(PAR_VAL.DISTINCT_FIELD_2ND) IS NOT NULL THEN
                 ' AND  T.' || PAR_VAL.DISTINCT_FIELD_2ND || ' = P.FIELD2_VALUE '
              --END || ' AND P.PARAM_NO=' || TO_CHAR(PAR_VAL.PARAM_NO) ||
              END || ' AND P.PARAM_NO=''' || TO_CHAR(PAR_VAL.PARAM_NO)|| '''' ||
              ' AND ''' || IN_IS_MONTH_STR ||
              ''' BETWEEN START_MONTH AND NVL(END_MONTH,''999912'') ' ||
              ' ),''' || PAR_VAL.DEFAULT_VAL || ''')';
    END IF;

    IF IN_OUTPUT_TYPE IN ('ALL', 'PARAM') THEN
      I := 0;
      WHILE I * 150 <= LENGTH(V_PSTR) LOOP

        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_PSTR, I * 150, 150));
        I := I + 1;

      END LOOP;
    END IF;
  --DBMS_OUTPUT.PUT_LINE('V_PSTR, I * 150---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

    IF IN_EXEC_MODE IN ('NORMAL', 'PARAM') THEN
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
  --DBMS_OUTPUT.PUT_LINE('CALCULATE PARAM DATA STRING FINISHED---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

  ---------------------------------------------------   工资项目计算   -------------------------------------------------------------
  DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       '  -------------------  THIS IS THE CALCU PA ITEMS STRING ---------');
  --DBMS_OUTPUT.PUT_LINE('THIS IS THE CALCU PA ITEMS STRING---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

  FOR PAITEM_VAL IN CUS_ITEM LOOP

    -- 字符类型工资项目
    IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'VARC' THEN
      V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                 PAITEM_VAL.ITEM_ID || '" = ';
      -- 数值类型工资项目
    ELSE
      V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                 PAITEM_VAL.ITEM_ID || '" = TRUNC((' ||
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

    SELECT COUNT(*)
      INTO V_FOMULAR_COUNT
      FROM IS_FORMULAR
     WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
       AND CPNY_ID = IN_CPNY_ID;

    -- 取得当前工资项目的空公式条件数量
    SELECT COUNT(*)
      INTO V_CONDITION_COUNT
      FROM IS_FORMULAR
     WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
       AND CPNY_ID = IN_CPNY_ID
       AND (REPLACE(REPLACE(RTRIM(LTRIM(CONDITION)), CHR(9), ''), ' ', '') = '' OR
           CONDITION IS NULL);

    IF V_FOMULAR_COUNT = 0 THEN
      V_CASTR := V_CASTR || '0';
    ELSIF V_FOMULAR_COUNT = 1 AND V_CONDITION_COUNT = 1 THEN
      SELECT V_CASTR || FORMULAR
        INTO V_CASTR
        FROM IS_FORMULAR
       WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
         AND CPNY_ID = IN_CPNY_ID;
    ELSE
      V_CASTR := V_CASTR || ' CASE ';

      FOR FORMULAR_ROW IN CUS_FORMULAR(PAITEM_VAL.ITEM_NO) LOOP
        IF REPLACE(REPLACE(RTRIM(LTRIM(FORMULAR_ROW.CONDITION)), CHR(9), ''),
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
        V_CASTR := V_CASTR || ' ELSE ' || V_FORMULAR_NOCONDITION || ' END ';
      END IF;
    END IF;

    -- 数值类型工资项目
    IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'NUMB' THEN
      V_CASTR := V_CASTR || '),' || PAITEM_VAL.PRICISION || ')';
    END IF;
    I := 0;
    WHILE I * 150 <= LENGTH(V_CASTR) LOOP
      IF IN_OUTPUT_TYPE IN ('ALL', 'PAITEM') THEN
        DBMS_OUTPUT.PUT_LINE(SUBSTR(V_CASTR, I * 150, 150));
      END IF;

      I := I + 1;
    END LOOP;
  --DBMS_OUTPUT.PUT_LINE('V_CASTR, I * 150---time---'|| to_char(sysdate,'yyyy-mm-dd HH24:MI:SS'));

    IF IN_EXEC_MODE IN ('NORMAL', 'PAITEM') THEN
      BEGIN
        DBMS_OUTPUT.PUT_LINE(V_CASTR);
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

  /*
  EXECUTE IMMEDIATE ' SELECT COUNT(PERSON_ID) FROM ' || V_TABLE_NAME
    INTO V_EMP_COUNT;

  IN_OUTPUT_STR := V_EMP_COUNT || '   人保险计算成功完成! 用时 ' ||
                   TRUNC((SYSDATE - V_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒';

  COMMIT;
  */

  ----------------------------------------------操作 IS_summary_ 开始----------------------------------
  --检验是否存在以"IS_SUMMARY_"开头
  SELECT COUNT(*)
    INTO V_COUNT
    FROM user_tables
   WHERE table_name = 'IS_SUMMARY_' || IN_CPNY_ID;

  --如果不存在该表，生成该表
  IF V_COUNT = 0 THEN
    EXECUTE IMMEDIATE 'create table IS_SUMMARY_' || IN_CPNY_ID || '( ' ||
                      'IS_MONTH  VARCHAR2(6),ADD_FLAG VARCHAR2(5), PERSON_ID VARCHAR2(20),CREATED_BY VARCHAR2(20),CREATE_DATE DATE )';

    EXECUTE IMMEDIATE 'alter table IS_SUMMARY_' || IN_CPNY_ID ||
                      ' add constraint ' || 'PK_IS_SUMMARY_' || IN_CPNY_ID ||
                      ' primary key (IS_MONTH, PERSON_ID)';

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
                         AND T.CPNY_ID = IN_CPNY_ID) OR EXISTS
              (SELECT *
                 FROM IS_PARAM_ITEM T
                WHERE T.PARAM_ID = PA.COLUMN_NAME) OR EXISTS
              (SELECT * FROM IS_ITEM T WHERE T.ITEM_ID = PA.COLUMN_NAME) OR
              EXISTS
              (SELECT * FROM PA_BASIC_ITEM T WHERE T.ITEM_ID = PA.COLUMN_NAME))
         AND NOT EXISTS
       (SELECT T.COLUMN_NAME
                FROM USER_TAB_COLUMNS T
               WHERE T.TABLE_NAME = 'IS_SUMMARY_' || IN_CPNY_ID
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
      /*修改 T_IS_RESULT 表*/
      BEGIN
        --DBMS_OUTPUT.PUT_LINE(VAR_ALERT_STR);
        EXECUTE IMMEDIATE REPLACE(VAR_ALERT_STR,
                                  'TABLE_NAME_T',
                                  'IS_SUMMARY_' || IN_CPNY_ID);

      END;
    END LOOP;

    CLOSE CUR_COLUMN_NAME;
  END;

   IF IN_CPNY_ID ='LGEHN'    THEN
    SELECT count(COLUMN_NAME) INTO V_COLUMN_CNT
      FROM USER_TAB_COLUMNS PA
     WHERE TABLE_NAME = 'IS_SUMMARY_LGEHN'
       AND (PA.COLUMN_NAME = 'CALC_FLAG' OR PA.COLUMN_NAME = 'CALC_GJJ_FLAG');
       IF V_COLUMN_CNT = 0 THEN
           EXECUTE IMMEDIATE 'alter table IS_SUMMARY_' || IN_CPNY_ID || ' ADD  CALC_FLAG varchar2(4)';
           EXECUTE IMMEDIATE 'alter table IS_SUMMARY_' || IN_CPNY_ID || ' ADD  CALC_GJJ_FLAG varchar2(4)';
       END IF;
   ELSIF  IN_CPNY_ID ='LGEHZ' THEN
          SELECT count(COLUMN_NAME) INTO V_COLUMN_CNT
      FROM USER_TAB_COLUMNS PA
     WHERE TABLE_NAME = 'IS_SUMMARY_LGEHZ'
       AND (PA.COLUMN_NAME = 'CALC_FLAG' OR PA.COLUMN_NAME = 'CALC_GJJ_FLAG');
       IF V_COLUMN_CNT = 0 THEN
           EXECUTE IMMEDIATE 'alter table IS_SUMMARY_' || IN_CPNY_ID || ' ADD  CALC_FLAG varchar2(4)';
           EXECUTE IMMEDIATE 'alter table IS_SUMMARY_' || IN_CPNY_ID || ' ADD  CALC_GJJ_FLAG varchar2(4)';
       END IF;
  END IF;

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

  -- 删除已存在的数据
  EXECUTE IMMEDIATE 'DELETE IS_SUMMARY_' || IN_CPNY_ID || ' T ' ||
                    'WHERE EXISTS (SELECT T2.PERSON_ID FROM ' ||
                    V_TABLE_NAME || ' T2 ' ||
                    ' WHERE T.IS_MONTH = T2.IS_MONTH AND T.PERSON_ID = T2.PERSON_ID)';

  CASE UPPER(IN_CPNY_ID)
    WHEN 'LGECH' THEN
      -- 删除已存在的数据（因不满足本次计算条件，但需要整体去除的数据）
      EXECUTE IMMEDIATE 'DELETE IS_SUMMARY_' || IN_CPNY_ID || ' T ' ||
                        ' WHERE T.IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                        ' AND T.PERSON_ID IN (SELECT HE.PERSON_ID FROM HR_EMPLOYEE_FOR_CAL HE ,PA_SUPERVISOR_INFO PS ' ||
                        ' WHERE HE.DEPTNO = PS.DEPTNO AND PS.PERSON_ID =''' ||
                        IN_PA_SUPERVISOR || '''' || ' )' ||
                        ' AND T.ADD_FLAG <> ''Y'' ' ||
                        ' AND T.STAT_NO = ''' || V_STAT_NO || '''' ||
                        ' AND T.DEPTNO IN (SELECT HD.DEPTNO ' ||
                        '   FROM HR_DEPARTMENT HD ' ||
                        '  WHERE HD.CPNY_ID = ''' || IN_CPNY_ID || '''' ||
                        '  START WITH HD.DEPTNO IN (' || VAR_DEPT_NO || ') ' ||
                        ' CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO) ';
    ELSE
      EXECUTE IMMEDIATE 'DELETE IS_SUMMARY_' || IN_CPNY_ID || ' T ' ||
                        ' WHERE T.IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                        ' AND T.PERSON_ID IN (SELECT HE.PERSON_ID FROM HR_EMPLOYEE_FOR_CAL HE ,PA_SUPERVISOR_INFO PS ' ||
                        ' WHERE HE.DEPTNO = PS.DEPTNO AND PS.PERSON_ID =''' ||
                        IN_PA_SUPERVISOR || '''' || ' )' ||
                        ' AND T.ADD_FLAG <> ''Y'' ' ||
                        ' AND T.STAT_NO = ''' || V_STAT_NO || '''';
  END CASE;
  /*将临时表的数据插入到PA_SUMMARY_表*/
  EXECUTE IMMEDIATE 'INSERT INTO IS_SUMMARY_' || IN_CPNY_ID || ' (' ||
                    VAR_T_STR || ') SELECT ' || VAR_T_STR || ' FROM ' ||
                    V_TABLE_NAME;

  EXECUTE IMMEDIATE ' SELECT COUNT(PERSON_ID) FROM ' || V_TABLE_NAME
    INTO V_EMP_COUNT;

  -- 删除临时表
  EXECUTE IMMEDIATE 'DROP TABLE ' || V_TABLE_NAME || ' PURGE';

  /*--杭州法人根据 保险和公积金计算对象 更新 保险与公积金*/
  IF IN_CPNY_ID = 'LGEHN' THEN
        --更新公积金计算对象为N的公积金为0
        EXECUTE IMMEDIATE ' UPDATE  IS_SUMMARY_LGEHN  SET IS_FUND_RER = 0 ,IS_FUND_COR = 0 ' ||
                           ' WHERE  IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                           ' AND CALC_GJJ_FLAG = ''N'' ';

        --更新保险计算对象为N的保险为0
        EXECUTE IMMEDIATE ' UPDATE  IS_SUMMARY_LGEHN  SET IS_ENDOWMENT_PER = 0 ,IS_MEDICAL_PER = 0, ' ||
                           ' IS_UNEMPLOY_PER = 0,  IS_SERIOUS_PER = 0,  IS_ENDOWMENT_COR = 0,  IS_MEDICAL_COR =0, ' ||
                           ' IS_UNEMPLOY_COR = 0,  IS_INJURY_COR = 0,  IS_FERTILITY_COR = 0 ' ||
                           ' WHERE  IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                           ' AND CALC_FLAG = ''N'' ';
       --更新五险一金合计 个人/公司
     EXECUTE IMMEDIATE  ' UPDATE IS_SUMMARY_LGEHN SET IS_TOTAL_PER=  IS_ENDOWMENT_PER +  IS_MEDICAL_PER +  IS_UNEMPLOY_PER +  IS_FUND_RER + P_IS_AJUST_PER + IS_SERIOUS_PER , ' ||
                                 ' IS_TOTAL_COR =  IS_ENDOWMENT_COR +  IS_MEDICAL_COR +  IS_UNEMPLOY_COR +  IS_INJURY_COR +  IS_FERTILITY_COR +  IS_FUND_COR  ' ||
                         ' WHERE IS_MONTH = ''' || IN_IS_MONTH_STR || ''''  ;

   END IF;
   /*--惠州法人根据 保险和公积金计算对象 更新 保险与公积金*/
  IF IN_CPNY_ID = 'LGEHZ' THEN
        --更新公积金计算对象为N的公积金为0
        EXECUTE IMMEDIATE ' UPDATE  IS_SUMMARY_LGEHZ  SET IS_FUND_RER = 0 ,IS_FUND_COR = 0 ' ||
                           ' WHERE  IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                           ' AND CALC_GJJ_FLAG = ''N'' ';

        --更新保险计算对象为N的保险为0
        EXECUTE IMMEDIATE ' UPDATE  IS_SUMMARY_LGEHZ  SET IS_ENDOWMENT_PER = 0 , IS_MEDICAL_ZONGHE_PER = 0, ' ||
                           ' IS_UNEMPLOY_PER  = 0,  IS_SERIOUS_PER  = 0,  IS_ENDOWMENT_COR  = 0,  IS_UNEMPLOY_COR  =0, ' ||
                           '  IS_INJURY_COR = 0,  IS_MEDICAL_ZONGHE_COP = 0,  IS_MEDICAL_LIVE_COP  = 0 , IS_MEDICAL_BUCHONG_COP = 0 , IS_SERIOUS_COR = 0, ' ||
                           ' IS_BIGDISEASE_COR = 0 , P_IS_AJUST_PER = 0, P_IS_AJUST_COR = 0 ' ||
                           ' WHERE  IS_MONTH = ''' || IN_IS_MONTH_STR || '''' ||
                           ' AND CALC_FLAG = ''N'' ';
       --更新五险一金合计 个人/公司
     EXECUTE IMMEDIATE  ' UPDATE IS_SUMMARY_LGEHZ SET IS_TOTAL_PER =   IS_ENDOWMENT_PER    +    IS_UNEMPLOY_PER   +    IS_MEDICAL_ZONGHE_PER +    IS_FUND_RER + P_IS_AJUST_PER   , ' ||
                                 ' IS_TOTAL_COR =   IS_FUND_COR    +  IS_MEDICAL_ZONGHE_COP + IS_INJURY_COR  +   IS_ENDOWMENT_COR   +    IS_UNEMPLOY_COR   + IS_MEDICAL_LIVE_COP + IS_MEDICAL_BUCHONG_COP  + IS_BIGDISEASE_COR + P_IS_AJUST_COR   ' ||
                         ' WHERE IS_MONTH = ''' || IN_IS_MONTH_STR || ''''  ;

   END IF;

  IN_OUTPUT_STR := V_EMP_COUNT || '   人保险计算成功完成! 用时 ' ||
                   TRUNC((SYSDATE - V_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒';

  COMMIT;

  ----------------------------------------------操作 IS_summary_ 结束----------------------------------

END;
/

