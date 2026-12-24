create or replace function GET_SUMMARY_TOTAL_HTSV(IN_MONTH VARCHAR2,
                                                    IN_TYPE  VARCHAR2,
                                                    IN_TABLE VARCHAR2,
                                                    IN_DUTY  VARCHAR2
                                                    ) 
        RETURN VARCHAR2 IS VAR_TOTAL VARCHAR2(255) := 0;
        VAR_DUTY VARCHAR2(500);
        /************************************************************
                 工资决裁表bj   mxq
        **************************************************************/
begin
  IF IN_DUTY = 'GL' THEN
    VAR_DUTY := '''14015641'',''14015642'',''14015643'',''14015644'',''14015645'',''14015646'',''14015647'',''14015648'',''14015649'',''14015650'',''14016398'',
                ''14016399'',''14016400'',''14016401'',''14016402'',''80000024''';
	ELSIF IN_DUTY = 'WL' THEN
    VAR_DUTY :='''14015673'',''14015674'',''14016395'',''14016396'',''14016397''';
  ELSIF IN_DUTY = 'YYGL' THEN
    VAR_DUTY :='''14015651'',''14015652'',''14015653'',''14015654'',''14015655'',''14015656'',''14015657'',''14015658'',''14015659'',''14015660'',
             ''14015661'',''14015675'',''14015676'',''14015678'',''14015679'',''14015680'',''14015681'',''14015682'',''80000009'',''80000011'',''80000012'',
             ''14015697'',''14015683'',''14015663'',''14015669'',''80000024''';
  ELSIF IN_DUTY = 'SCGL' THEN
    VAR_DUTY :='''80000007'',''80000008'',''14015662'',''14015701'',''14015666'',''14015664'',''14015665''';
  ELSIF IN_DUTY = 'SCCJ' THEN
    VAR_DUTY :='''14015672'',''14015702''';
  ELSIF IN_DUTY = 'DPYY' THEN
    VAR_DUTY :='''80000010''';
  ELSIF IN_DUTY = 'DPZZ' THEN
    VAR_DUTY := '''14015690'',''14015669''';
  END IF;
  
  IF IN_TABLE = 'PA' THEN
    EXECUTE IMMEDIATE
        'SELECT SUM('||IN_TYPE||')
        FROM  PA_SUMMARY_HTSV PA
        WHERE  PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
										FROM PA_PAY_SCHEDULE 
										WHERE  SALARY_DISTIN_NO = ''14015882''
										AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
										)
        AND DUTY_NO IN ('||VAR_DUTY||')'
      INTO VAR_TOTAL;
  ELSIF IN_TABLE = 'AR' THEN
   EXECUTE IMMEDIATE
        'SELECT SUM('||IN_TYPE||')
        FROM  AR_SUMMARY_HTSV PA
        WHERE  PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
										FROM PA_PAY_SCHEDULE 
										WHERE  SALARY_DISTIN_NO = ''14015882''
										AND TO_CHAR(PAY_DATE,''YYYY/MM'') = '''||IN_MONTH||'''
										)
        AND DUTY_NO IN ('||VAR_DUTY||')'
      INTO VAR_TOTAL;
  END IF; 
  
  return(VAR_TOTAL);
end GET_SUMMARY_TOTAL_HTSV;
/

