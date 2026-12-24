create or replace function GET_SUMMARY_TOTAL_SPC_NJ(IN_MONTH_STR   VARCHAR2,
                                                         IN_STR      VARCHAR2,
                                                         IN_TYPE        VARCHAR2)  
      RETURN VARCHAR2 IS VAR_TOTAL VARCHAR2(255);
      
  --顶班
  V_DBDEPT_STR VARCHAR2(255):= '''NJ030109'',''NJ030209'',''NJ030309'',''NJ030409''';
  --后厨以外
  V_HCNDEPT_STR VARCHAR2(255):= '''NJ030109'',''NJ030209'',''NJ030309'',''NJ030409'',''NJ0308''';
BEGIN

  BEGIN
    IF IN_STR = 'YYQZ' THEN   
      EXECUTE IMMEDIATE
        'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN ( SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         WHERE DEPTNO NOT IN (''NJ0201'',''NJ0202'')
                         START WITH DEPTNO IN (''NJ0201'',''NJ0202'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )
        AND HR.DEPTNO NOT IN (''NJ020101'',''NJ020102'')
        AND HR.POSITION_NO <> ''80000013''
        AND HR.EMP_TYPE_CODE <> ''14015552'''
      INTO VAR_TOTAL;
    ELSIF IN_STR = 'YYAR' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN ( SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         WHERE DEPTNO NOT IN (''NJ0201'',''NJ0202'')
                         START WITH DEPTNO IN (''NJ0201'',''NJ0202'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )
        AND HR.DEPTNO NOT IN (''NJ020101'',''NJ020102'')
        AND HR.POSITION_NO <> ''80000013''
        AND HR.EMP_TYPE_CODE = ''14015552'''
      INTO VAR_TOTAL;
     ELSIF IN_STR = 'ZZZY' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR,HR_DEPARTMENT HD
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND HR.DEPTNO = HD.DEPTNO
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN ( SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         WHERE DEPTNO NOT IN (''NJ03'')
                         START WITH DEPTNO IN (''NJ03'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )
        AND HR.DEPTNO NOT IN ('||V_HCNDEPT_STR||')
        AND HR.DUTY_NO <> ''14015678''
        AND HD.DEPT_TYPE <> ''14016371'''
      INTO VAR_TOTAL;
     ELSIF IN_STR = 'ZZJM' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR,HR_DEPARTMENT HD
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND HR.DEPTNO = HD.DEPTNO
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN ( SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         WHERE DEPTNO NOT IN (''NJ03'')
                         START WITH DEPTNO IN (''NJ03'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )
        AND HR.DEPTNO NOT IN ('||V_HCNDEPT_STR||')
        AND HR.DUTY_NO <> ''14015678''
        AND HD.DEPT_TYPE = ''14016371'''
      INTO VAR_TOTAL;
     ELSIF IN_STR = 'ZZDB' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN ('||V_DBDEPT_STR||')
        AND HR.DUTY_NO <> ''14015678'''
       INTO VAR_TOTAL;
     ELSIF IN_STR = 'GL' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND HR.DEPTNO = HD.DEPTNO
        AND PA.PERSON_ID = HR.PERSON_ID
        AND HR.DEPTNO IN (SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         START WITH DEPTNO IN (''NJ01'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )'
       INTO VAR_TOTAL;
     ELSIF IN_STR = 'ZZ' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND PA.PERSON_ID = HR.PERSON_ID
        AND (HR.DEPTNO IN (''NJ0308'') OR HR.DUTY_NO = ''14014040'')'
       INTO VAR_TOTAL;
      ELSIF IN_STR = 'YY' THEN  
      EXECUTE IMMEDIATE
       'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_SPC_NJ PA ,HR_EMPLOYEE HR
        WHERE  TO_CHAR(TO_DATE(PA.PAY_DATE,''YYYY.MM.DD''),''YYYY.MM'') = '||IN_MONTH_STR|| '
        AND PA.PERSON_ID = HR.PERSON_ID
        AND (HR.DEPTNO IN (SELECT DEPTNO 
                         FROM HR_DEPARTMENT
                         START WITH DEPTNO IN (''NJ0203'')
                         CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO )
                          OR HR.DEPTNO = ''NJ020101''
                          OR HR.DEPTNO = ''NJ020102''
                          OR HR.DUTY_NO = ''14015678''
                          OR HR.POSITION = ''80000013'')'
       INTO VAR_TOTAL; 
       
   END IF ;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_TOTAL := 0;
  END;
  RETURN NVL(VAR_TOTAL,'0');
end GET_SUMMARY_TOTAL_SPC_NJ;
/

