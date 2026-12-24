CREATE OR REPLACE FUNCTION "GENERATE_ACCOUNT_REPORT"(IN_REPORT_TYPE  VARCHAR2,
                                                     IN_MONTH     VARCHAR2,
                                                     IN_CPNY      VARCHAR2 ) RETURN Clob IS
  
  VAR_SQL Clob ;
  VAR_SQL_SUFFIX VARCHAR(4000) ;
  VAR_SQL_PREFIX VARCHAR(4000) ;
  VAR_SQL_ORDER VARCHAR(500) ;
  
    --财务科目游标
    CURSOR BATCH_FORMULA IS
      SELECT ITEM_NAME,
             DR_CR,
             ACCOUNT,
             PARENT_ACCOUNT,
             FORMULA,
             REMARK,
             SUM_TYPE,
             FAN_JIZHANG,
             WBS,
             CPNY_ID,
             ORDER_NO,
             SEQ,
             CONTENT
        FROM PA_ITEM_MANAGE_FORMULA
       WHERE CPNY_ID = IN_CPNY
         AND REPORT_TYPE = IN_REPORT_TYPE
         AND ACTIVITY = '14013912'
       ORDER BY TO_NUMBER(ORDER_NO);
BEGIN

  BEGIN
    VAR_SQL_SUFFIX := ' FROM PA_SUMMARY_TSTO PA WHERE SUBSTR(REPLACE(PAY_DATE, ''-'', ''''), 1, 6) = ''' || IN_MONTH || ''' AND SALARY_DISTIN = ''正式工'' ';
    
    FOR BATCH_FORMULA_ROW IN BATCH_FORMULA LOOP
      IF BATCH_FORMULA_ROW.SUM_TYPE = 1 THEN
        VAR_SQL_PREFIX := ' SELECT SUM(' || BATCH_FORMULA_ROW.FORMULA || ' ) NET_PAY,
                             DEPT_NAME || ''' || IN_MONTH || BATCH_FORMULA_ROW.ITEM_NAME || ''' TEXT,
                             PA.DEPTNO COST_CENTER,
                             ''' || BATCH_FORMULA_ROW.DR_CR || ''' A,
                             ''' || BATCH_FORMULA_ROW.ACCOUNT || ''' B,
                             ''KF01'' C,
                             ''SS'' D,
                             ''' || REPLACE(BATCH_FORMULA_ROW.CONTENT,'{MONTH}',SUBSTR(IN_MONTH,5,2)) || ''' ITEM_NAME,
                             ''' || BATCH_FORMULA_ROW.PARENT_ACCOUNT || ''' PARENT_ACCOUNT,
                             ''' || BATCH_FORMULA_ROW.WBS || ''' WBS,
                             ''' || BATCH_FORMULA_ROW.FAN_JIZHANG || ''' FAN_JIZHANG ';
        VAR_SQL_ORDER := ' GROUP BY DEPT_NAME,DEPTNO,PAY_DATE';
      ELSE
        VAR_SQL_PREFIX := ' SELECT SUM(' || BATCH_FORMULA_ROW.FORMULA || ' ) NET_PAY,
                             ''' || IN_MONTH || BATCH_FORMULA_ROW.ITEM_NAME || ''' TEXT,
                             '''' COST_CENTER,
                             ''' || BATCH_FORMULA_ROW.DR_CR || ''' A,
                             ''' || BATCH_FORMULA_ROW.ACCOUNT || ''' B,
                             ''KF01'' C,
                             ''SS'' D,
                             ''' || REPLACE(BATCH_FORMULA_ROW.CONTENT,'{MONTH}',SUBSTR(IN_MONTH,5,2)) || ''' ITEM_NAME,
                             ''' || BATCH_FORMULA_ROW.PARENT_ACCOUNT || ''' PARENT_ACCOUNT,
                             ''' || BATCH_FORMULA_ROW.WBS || ''' WBS,
                             ''' || BATCH_FORMULA_ROW.FAN_JIZHANG || ''' FAN_JIZHANG ';
        VAR_SQL_ORDER := ' GROUP BY PAY_DATE';
      END IF;
      VAR_SQL := VAR_SQL || VAR_SQL_PREFIX || VAR_SQL_SUFFIX || VAR_SQL_ORDER || ' UNION ALL ';
    END LOOP;
    VAR_SQL := ' SELECT * FROM (' || SUBSTR(VAR_SQL,0,LENGTH(VAR_SQL) - 10) || ' ) WHERE NET_PAY <> 0 ';
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: GENERATE_ACCOUNT_REPORT -- ' ||
                           SQLERRM);
      VAR_SQL := '';
  END;

  RETURN VAR_SQL;
END GENERATE_ACCOUNT_REPORT;
/

