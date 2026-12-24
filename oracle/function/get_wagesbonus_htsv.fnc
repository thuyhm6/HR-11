create or replace function GET_WAGESBONUS_HTSV(IN_MONTH VARCHAR2,
                                                 IN_POST VARCHAR2,
                                                 IN_TYPE VARCHAR2)
                    return VARCHAR2 is
  VAR_TOTAL VARCHAR2(255) ;
begin
  IF IN_POST = 'DPJS' THEN
    EXECUTE IMMEDIATE 
      'SELECT SUM('||IN_TYPE||')
      FROM PA_SUMMARY_HTSV
      WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
										FROM PA_PAY_SCHEDULE 
										WHERE  SALARY_DISTIN_NO = ''14015882''
										AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
										)
            AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14015831'',''14015832'')
            AND DEPTNO NOT IN (''BJ01040102'',''BJ01'',''BJ0104'',''BJ010401'')
      '
      INTO VAR_TOTAL;
   ELSIF IN_POST = 'GCZZ' THEN 
     EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14015828'')
        '
   INTO VAR_TOTAL;
   ELSIF IN_POST = 'BGS' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND DEPTNO IN (''BJ060101'',''BJ06020101'',''	BJ06010101'',''BJ060203'',''	BJ060102'',''BJ06010102'')
        '
     INTO VAR_TOTAL;
    ELSIF IN_POST = 'YYHC' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14015827'')
        '
     INTO VAR_TOTAL;  
   ELSIF IN_POST = 'YY' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14015826'')
              AND DEPTNO NOT IN (''BJ0101'',''BJ010101'',''	BJ010102'',''BJ010204'',''BJ0103'',''BJ010301'',''BJ010302'',''BJ01030201'',''BJ01030202'',''BJ0104'',
                                ''BJ010401'',''BJ02'',''BJ0201'')
        '
     INTO VAR_TOTAL;        
   ELSIF IN_POST = 'GL' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14646'',''14015823'',''14015824'',''14015825'')
              AND DEPTNO NOT IN (''BJ0301'',''BJ0302'',''BJ0303'',''BJ0304'',''BJ0305'')
        '
     INTO VAR_TOTAL;        
     ELSIF IN_POST = 'DZYYY' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14015829'',''14015830'')
        '
     INTO VAR_TOTAL;        
     ELSIF IN_POST = 'ZZY' THEN 
      EXECUTE IMMEDIATE 
     'SELECT SUM('||IN_TYPE||')
        FROM PA_SUMMARY_HTSV
        WHERE PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                      FROM PA_PAY_SCHEDULE 
                      WHERE  SALARY_DISTIN_NO = ''14015882''
                      AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
                      )
              AND  get_code_no(WAGE_TYPE,''14643'',''HTSV'',''CODE'') IN (''14644'')
        '
     INTO VAR_TOTAL;       
   END IF;
  return(NVL(VAR_TOTAL,0));
end GET_WAGESBONUS_HTSV;
/

