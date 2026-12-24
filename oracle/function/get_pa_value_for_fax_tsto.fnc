CREATE OR REPLACE FUNCTION "GET_PA_VALUE_FOR_FAX_TSTO" (IN_PERSON_ID   VARCHAR2,
                                           IN_PAY_DATE VARCHAR2,
                                           IN_PAY_SCHEDULE_NO VARCHAR2,
                                           IN_FILED VARCHAR2)
  /******************************************************************************
     NAME:       GET_PA_VALUE_FOR_FAX_TSTO
     PURPOSE:    获取指定的字段为了合并计税

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_NUM        NUMBER := 0;
  VAR_STR             VARCHAR2(1000);

BEGIN
  BEGIN

    VAR_STR := 'SELECT MAX(PST.'||IN_FILED||')'||
                     'FROM PA_SUMMARY_TSTO PST '||
                     ' WHERE PST.PERSON_ID = '''||IN_PERSON_ID||''''||
                     ' AND PST.PAY_SCHEDULE_NO <> '''||IN_PAY_SCHEDULE_NO ||''''||
                     ' AND TO_CHAR(TO_DATE(PST.PAY_DATE,''YYYY/MM/DD''),''YYYYMM'') = '''||TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY/MM/DD'),'YYYYMM')||'''';
    --DBMS_OUTPUT.put_line (VAR_STR);
    EXECUTE IMMEDIATE
             VAR_STR
           INTO VAR_NUM;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_NUM := 0;
    WHEN OTHERS THEN
      VAR_NUM := 0;
  END;

  RETURN VAR_NUM;
END ;
/

