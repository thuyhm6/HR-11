CREATE OR REPLACE FUNCTION "GET_TUISHE_TR" (in_cpny_id VARCHAR2,
                                         STRAT_DATE VARCHAR2,
                                         END_DATE   VARCHAR2,
                                         VAR_FLAG   VARCHAR2) RETURN CLOB IS
  VAR_STR         CLOB;
  VAR_TIAOJIAN    CLOB;
  VAR_MILLOB      CLOB;
  VAR_START       CLOB;
  VAR_ZAIZHI      CLOB;
  VAR_BAIFENBI    CLOB;
  VAR_EMPTYPECODE VARCHAR2(2000);
  /******************************************************************************

  ******************************************************************************/

  --取得年月，人员类型，事业部1
  CURSOR CUR_TOTAL IS
    SELECT TO_CHAR(DATE_LEFT, 'YYYYMM') DATETIME
      FROM HR_EMPLOYEE B
     WHERE DATE_LEFT IS NOT NULL
       AND B.CPNY_ID = in_cpny_id
       AND TO_CHAR(DATE_LEFT, 'YYYYMM') BETWEEN STRAT_DATE AND END_DATE
     GROUP BY TO_CHAR(DATE_LEFT, 'YYYYMM')
     ORDER BY TO_CHAR(DATE_LEFT, 'YYYYMM');
  --取得在职年月
  CURSOR CUR_ZAIZHI IS
    SELECT TO_CHAR(DATE_STARTED, 'YYYYMM') DATETIME
      FROM HR_EMPLOYEE B
     WHERE DATE_STARTED IS NOT NULL
       AND B.CPNY_ID = in_cpny_id
       AND TO_CHAR(DATE_STARTED, 'YYYYMM') BETWEEN STRAT_DATE AND END_DATE
     GROUP BY TO_CHAR(DATE_STARTED, 'YYYYMM')
     ORDER BY TO_CHAR(DATE_STARTED, 'YYYYMM');
BEGIN
  FOR DATE_ROW IN CUR_TOTAL LOOP
    IF VAR_TIAOJIAN IS NULL THEN
      VAR_TIAOJIAN := ' MAX(CASE WHEN  DATETIME= ''' || DATE_ROW.DATETIME ||
                      '''THEN TOTAL  ELSE 0 END) "' || DATE_ROW.DATETIME || '"';
    ELSE
      VAR_TIAOJIAN := VAR_TIAOJIAN || ',  MAX(CASE WHEN  DATETIME= ''' ||
                      DATE_ROW.DATETIME || '''THEN TOTAL ELSE 0  END) "' ||
                      DATE_ROW.DATETIME || '" ';
    END IF;
  END LOOP;
  --条件判断 如果是1，是合同工  2. 不含实习生 其他 全部
  IF VAR_FLAG = '1' THEN
    VAR_EMPTYPECODE := ' AND  b.Emp_Type_Code IN (SELECT distinct b.Emp_Type_Code  FROM HR_CONTRACT A, HR_EMPLOYEE B  WHERE A.PERSON_ID = B.PERSON_ID(+) AND A.ACTIVITY = ''1''' ||
                       ' AND B.CPNY_ID=''' || in_cpny_id || ''')';
  ELSIF VAR_FLAG = '2' THEN
    VAR_EMPTYPECODE := '  AND  b.Emp_Type_Code  NOT  IN (SELECT CODE_NO FROM SY_CODE t WHERE' ||
                       ' get_global_name(CODE_NO, ''zh'') like ''%实习生%'' and parent_code_no = ''1368'')';
  ELSE
    VAR_EMPTYPECODE := '';

  END IF;
  VAR_MILLOB := ' SELECT TO_CHAR(DATE_LEFT, ''YYYYMM'') DATETIME,' ||
                ' COUNT(1) COUNT1,GET_GLOBAL_NAME(EMP_TYPE_CODE, ''zh'') EMP_TYPE_CODE, A.ACC_DIV_CODE ACC_DIV_CODE' ||
                ' FROM HR_EMPLOYEE B, HR_DEPARTMENT A  WHERE DATE_LEFT IS NOT NULL AND A.DEPTID = B.DEPTNO' ||
                VAR_EMPTYPECODE || ' AND B.CPNY_ID =''' || in_cpny_id ||
                '''  GROUP BY TO_CHAR(DATE_LEFT, ''YYYYMM''), EMP_TYPE_CODE, A.ACC_DIV_CODE　' ||
                ' UNION ALL (SELECT TO_CHAR(DATE_LEFT, ''YYYYMM'') DATETIME,  COUNT(1) COUNT1,' ||
                '  '''' EMP_TYPE_CODE,  max(A.ACC_DIV_CODE || ''汇总'') ACC_DIV_CODE  FROM HR_EMPLOYEE B, HR_DEPARTMENT A' ||
                ' WHERE DATE_LEFT IS NOT NULL AND A.DEPTID = B.DEPTNO AND B.CPNY_ID =''' ||
                in_cpny_id || '''' || VAR_EMPTYPECODE ||
                ' GROUP BY TO_CHAR(DATE_LEFT, ''YYYYMM''), A.ACC_DIV_CODE)' ||
                ' UNION ALL (SELECT TO_CHAR(DATE_LEFT, ''YYYYMM'') DATETIME, COUNT(1) COUNT1,'''' EMP_TYPE_CODE,' ||
                ' max(''总计'') ACC_DIV_CODE  FROM HR_EMPLOYEE B, HR_DEPARTMENT A WHERE DATE_LEFT IS NOT NULL' ||
                '    AND A.DEPTID = B.DEPTNO AND B.CPNY_ID =''' ||
                in_cpny_id || '''' || VAR_EMPTYPECODE ||
                '  GROUP BY TO_CHAR(DATE_LEFT, ''YYYYMM''))';
  --退社人员
  VAR_STR := 'SELECT * FROM (SELECT ACC_DIV_CODE,EMP_TYPE_CODE,' ||
             VAR_TIAOJIAN ||
             '  FROM (SELECT DATETIME, ACC_DIV_CODE, EMP_TYPE_CODE, COUNT1 TOTAL FROM (' ||
             VAR_MILLOB || '  ORDER BY DATETIME, ACC_DIV_CODE)' ||
             ') GROUP BY ACC_DIV_CODE,EMP_TYPE_CODE order by ACC_DIV_CODE) ';

  --在职for循环
  VAR_TIAOJIAN := '';
  FOR ZAIZHI_ROW IN CUR_ZAIZHI LOOP
    IF VAR_TIAOJIAN IS NULL THEN
      VAR_TIAOJIAN := ' MAX(CASE WHEN  DATETIME= ''' || ZAIZHI_ROW.DATETIME ||
                      '''THEN TOTAL  ELSE 0 END) "' || ZAIZHI_ROW.DATETIME || '"';
    ELSE
      VAR_TIAOJIAN := VAR_TIAOJIAN || ',  MAX(CASE WHEN  DATETIME= ''' ||
                      ZAIZHI_ROW.DATETIME || '''THEN TOTAL ELSE 0  END) "' ||
                      ZAIZHI_ROW.DATETIME || '" ';
    END IF;
    IF VAR_ZAIZHI IS NOT NULL THEN
      VAR_ZAIZHI := VAR_ZAIZHI || '  UNION ALL  ';
    END IF;
    --在职人数
    VAR_ZAIZHI := VAR_ZAIZHI || '　 SELECT　''' || ZAIZHI_ROW.DATETIME ||
                  ''' DATETIME, COUNT(1) COUNT1, '''' EMP_TYPE_CODE, A.ACC_DIV_CODE ' ||
                  'FROM HR_EMPLOYEE B, HR_DEPARTMENT A    WHERE A.DEPTID = B.DEPTNO  AND B.CPNY_ID = ''' ||
                  in_cpny_id || ''' ' || VAR_EMPTYPECODE ||
                  ' AND TO_CHAR(DATE_STARTED, ''YYYYMM'') <=  ''' ||
                  ZAIZHI_ROW.DATETIME ||
                  ''' AND(TO_CHAR(DATE_LEFT, ''YYYYMM '') > ''' ||
                  ZAIZHI_ROW.DATETIME ||
                  '''　or TO_CHAR(DATE_LEFT, ''YYYYMM'') is null)　　 GROUP BY A.ACC_DIV_CODE　' ||
                  ' UNION ALL  　SELECT　''' || ZAIZHI_ROW.DATETIME ||
                  '''　 DATETIME,　COUNT(1) COUNT1,　'''' EMP_TYPE_CODE,''TR'' ACC_DIV_CODE　 FROM HR_EMPLOYEE B, HR_DEPARTMENT A' ||
                  '  WHERE A.DEPTID = B.DEPTNO　　  AND B.CPNY_ID =''' ||
                  in_cpny_id || '''' || VAR_EMPTYPECODE ||
                  ' AND TO_CHAR(DATE_STARTED, ''YYYYMM'') <=  ''' ||
                  ZAIZHI_ROW.DATETIME ||
                  ''' AND(TO_CHAR(DATE_LEFT, ''YYYYMM '') > ''' ||
                  ZAIZHI_ROW.DATETIME ||
                  '''　or TO_CHAR(DATE_LEFT, ''YYYYMM'') is null)';
    IF VAR_BAIFENBI IS NOT NULL THEN
      VAR_BAIFENBI := VAR_BAIFENBI || ' UNION ALL ';
    END IF;
    --退社率
    VAR_BAIFENBI := VAR_BAIFENBI || ' SELECT ''' || ZAIZHI_ROW.DATETIME ||
                    ''' DATETIME,DECODE(ROUND((COUNT2 / COUNT1) * 100, 2),'''',0,ROUND((COUNT2 / COUNT1) * 100, 2)) COUNT1,' ||
                    '  '''' EMP_TYPE_CODE, A.ACC_DIV_CODE　　 from (SELECT　COUNT(1) COUNT1, A.ACC_DIV_CODE FROM HR_EMPLOYEE B,　' ||
                    '   HR_DEPARTMENT A WHERE 　A.DEPTID = B.DEPTNO AND B.CPNY_ID =  ''' ||
                    in_cpny_id || '''　' || VAR_EMPTYPECODE ||
                    ' AND TO_CHAR(DATE_STARTED, ''YYYYMM'') <=  ''' ||
                    ZAIZHI_ROW.DATETIME ||
                    ''' AND(TO_CHAR(DATE_LEFT, ''YYYYMM '') > ''' ||
                    ZAIZHI_ROW.DATETIME ||
                    '''　or TO_CHAR(DATE_LEFT, ''YYYYMM'') is null)　　 GROUP BY A.ACC_DIV_CODE　) a　 LEFT JOIN(SELECT　 COUNT(1) COUNT2, A.ACC_DIV_CODE' ||
                    ' FROM HR_EMPLOYEE B, HR_DEPARTMENT A　 WHERE 　A.DEPTID = B.DEPTNO　AND B.CPNY_ID = ''' ||
                    in_cpny_id || '''' || VAR_EMPTYPECODE ||
                    ' AND TO_CHAR(DATE_LEFT, ''YYYYMM'') = ''' ||
                    ZAIZHI_ROW.DATETIME || '''' ||
                    '  AND TO_CHAR(DATE_LEFT, ''YYYYMM'') is NOT null 　GROUP BY A.ACC_DIV_CODE) B　 ON A.ACC_DIV_CODE = B.ACC_DIV_CODE' ||
                    ' UNION ALL   SELECT ''' || ZAIZHI_ROW.DATETIME ||
                    ''' DATETIME,DECODE(ROUND((COUNT2 / COUNT1) * 100, 2),'''',0,ROUND((COUNT2 / COUNT1) * 100, 2)) COUNT1,' ||
                    ' '''' EMP_TYPE_CODE,  ''TR'' ACC_DIV_CODE  from (SELECT　COUNT(1) COUNT1 FROM HR_EMPLOYEE B, HR_DEPARTMENT A WHERE ' ||
                    ' A.DEPTID = B.DEPTNO AND B.CPNY_ID =  ''' ||
                    in_cpny_id || '''　' || VAR_EMPTYPECODE ||
                    ' AND TO_CHAR(DATE_STARTED, ''YYYYMM'') <=  ''' ||
                    ZAIZHI_ROW.DATETIME ||
                    ''' AND(TO_CHAR(DATE_LEFT, ''YYYYMM '') > ''' ||
                    ZAIZHI_ROW.DATETIME ||
                    '''　or TO_CHAR(DATE_LEFT, ''YYYYMM'') is null)) a,' ||
                    ' (SELECT　 COUNT(1) COUNT2 FROM HR_EMPLOYEE B, HR_DEPARTMENT A WHERE 　A.DEPTID = B.DEPTNO AND B.CPNY_ID =''' ||
                    in_cpny_id || '''' || VAR_EMPTYPECODE ||
                    'AND TO_CHAR(DATE_LEFT, ''YYYYMM'') =''' ||
                    ZAIZHI_ROW.DATETIME || '''' ||
                    ' AND  TO_CHAR(DATE_LEFT, ''YYYYMM'') is NOT null 　) B';
  END LOOP;

  VAR_START := ' SELECT * FROM(SELECT ACC_DIV_CODE, EMP_TYPE_CODE, ' ||
               VAR_TIAOJIAN ||
               ' FROM(SELECT DATETIME, ACC_DIV_CODE, EMP_TYPE_CODE, COUNT1 TOTAL FROM(' ||
               VAR_ZAIZHI || ' ORDER BY DATETIME, ACC_DIV_CODE) ' ||
               ') GROUP BY ACC_DIV_CODE, EMP_TYPE_CODE order by ACC_DIV_CODE) ';
  VAR_STR   := VAR_STR || ' UNION ALL ' || VAR_START;

  VAR_START := ' SELECT * FROM(SELECT ACC_DIV_CODE, EMP_TYPE_CODE, ' ||
               VAR_TIAOJIAN ||
               ' FROM(SELECT DATETIME, ACC_DIV_CODE, EMP_TYPE_CODE, COUNT1 TOTAL FROM(' ||
               VAR_BAIFENBI || ' ORDER BY DATETIME, ACC_DIV_CODE) ' ||
               ') GROUP BY ACC_DIV_CODE, EMP_TYPE_CODE order by ACC_DIV_CODE) ';
  VAR_STR   := VAR_STR || ' UNION ALL ' || VAR_START;
  RETURN VAR_STR;
END GET_TUISHE_TR;
/

