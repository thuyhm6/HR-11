CREATE OR REPLACE FUNCTION "GET_PA_STDFEE_VALUE_BY_HREND" (IN_PERSON_ID   VARCHAR2,
                                           IN_HR_END_DATE VARCHAR2,
                                           IN_CPNY_ID   VARCHAR2,
                                           IN_FILED VARCHAR2)
  /******************************************************************************
     NAME:       GET_PA_STDFEE_VALUE_BY_HREND
     PURPOSE:    获取某个金额根据发令结束日所在的工资基本金标准

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_RETURN          NUMBER;
  VAR_STR             VARCHAR2(1000);
/*  VAR_SALARY_DISTIN_NO NUMBER;
  VAR_PAY_SCHEDULE_NO NUMBER;*/

BEGIN
  BEGIN
    --根据IN_PERSON_ID取得发令结束日所在的工资月的工资项目值
    VAR_STR :='SELECT MAX(' || IN_FILED ||') FROM PA_SUMMARY_' || IN_CPNY_ID || ' T  WHERE T.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                  ' AND T.PAY_DATE = ( '||
                  'SELECT MAX(TT.PAY_DATE) FROM PA_SUMMARY_' || IN_CPNY_ID || ' TT  WHERE TT.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                  ' AND TO_CHAR(TO_DATE(TT.PAY_DATE,''YYYY/MM/DD''),''YYYYMM'') <= '''|| 
                  TO_CHAR(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),'YYYYMM')||''')';
     --DBMS_OUTPUT.put_line ('1:'||VAR_STR);
     EXECUTE IMMEDIATE
           VAR_STR
         INTO VAR_RETURN;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN := '';
    WHEN OTHERS THEN
      VAR_RETURN := '';
  END;
  
  IF VAR_RETURN IS NULL OR VAR_RETURN = '' THEN
  
    BEGIN
      --如果没有取到说明员工是年底新入职的 则取离入职日期最近的一次工资的基本金标准
      VAR_STR :='SELECT MAX(' || IN_FILED ||') FROM PA_SUMMARY_' || IN_CPNY_ID || ' T  WHERE T.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                    ' AND T.PAY_DATE = ( '||
                    'SELECT MIN(TT.PAY_DATE) FROM PA_SUMMARY_' || IN_CPNY_ID || ' TT  WHERE TT.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                    ' AND TO_CHAR(TO_DATE(TT.PAY_DATE,''YYYY/MM/DD''),''YYYYMM'') > '''|| 
                    TO_CHAR(TO_DATE(IN_HR_END_DATE,'YYYY/MM/DD'),'YYYYMM')||''')';
       --DBMS_OUTPUT.put_line ('2:'||VAR_STR);
       EXECUTE IMMEDIATE
             VAR_STR
           INTO VAR_RETURN;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_RETURN := 0;
      WHEN OTHERS THEN
        VAR_RETURN := 0;
    END;
    
   END IF;

  RETURN VAR_RETURN;
END ;
/

