create or replace function GET_PAY_INFO_EXCEL(IN_MONTH VARCHAR2,
                                              IN_TYPE  VARCHAR2,
                                              IN_WAGE_TYPE  VARCHAR2,
                                              IN_EMP_OWNED VARCHAR2
                                              ) 
        RETURN VARCHAR2 IS VAR_TOTAL VARCHAR2(255) := 0;
        VAR_WAGE_TYPE VARCHAR2(500);
        VAR_EMP_OWNED VARCHAR2(50);
        /************************************************************
                 工资决裁表bj   mxq
        **************************************************************/
begin
  IF IN_WAGE_TYPE = 'ZZY' THEN
    VAR_WAGE_TYPE := '''14644''';
  ELSIF IN_WAGE_TYPE = 'GL' THEN
    VAR_WAGE_TYPE := '''14645'',''14646'',''14015823'',''14015824'',''14015825'',''14015826'',''14015827''';
  ELSIF IN_WAGE_TYPE = 'DP' THEN
    VAR_WAGE_TYPE := '''14015829'',''14015830'',''14015831'',''14015832''';
  ELSIF IN_WAGE_TYPE = 'CJ' THEN
    VAR_WAGE_TYPE := '''14015828''';
  END IF;
  
  IF IN_EMP_OWNED = 'SPC' THEN
    VAR_EMP_OWNED := '''14015586''';
  ELSIF IN_EMP_OWNED = 'WB' THEN
    VAR_EMP_OWNED := '''14015588'',''14015589'',''14015590''';
  ELSIF IN_EMP_OWNED = 'PQ' THEN  
    VAR_EMP_OWNED := '''14015587''';
  END IF;
  
  IF IN_WAGE_TYPE = 'ZZY' THEN
   EXECUTE IMMEDIATE
        'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_HTSV PA
        WHERE  PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
										FROM PA_PAY_SCHEDULE 
										WHERE  SALARY_DISTIN_NO = ''14015882''
										AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
										)
        AND GET_CODE_NO(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN ('||VAR_WAGE_TYPE||')'
    INTO VAR_TOTAL;
   ELSE
     EXECUTE IMMEDIATE
      'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_HTSV PA
        WHERE  PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
										FROM PA_PAY_SCHEDULE 
										WHERE  SALARY_DISTIN_NO = ''14015882''
										AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
										)
        AND GET_CODE_NO(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN ('||VAR_WAGE_TYPE||')
        AND GET_CODE_NO(EMPLOYEE_OWNED, ''14015585'', ''HTSV'', ''CODE'') IN ('||VAR_EMP_OWNED||')'
  INTO VAR_TOTAL;
  END IF;
  return(NVL(VAR_TOTAL,0));
end GET_PAY_INFO_EXCEL;
/

