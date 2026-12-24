CREATE OR REPLACE FUNCTION "GET_PA_VALUE_BY_FILED" (IN_PERSON_ID   VARCHAR2,
                                           IN_PA_MONTH VARCHAR2,
                                           IN_CPNY_ID   VARCHAR2,
                                           IN_FILED VARCHAR2)
  RETURN NUMBER IS
  VAR_RETURN          NUMBER;
  VAR_STR             VARCHAR2(1000);

BEGIN
  BEGIN
         -- by:wangqiang 修改 多减去了退社补偿金 P_LEFT_FEE

        VAR_STR :='SELECT ' || IN_FILED ||' FROM PA_SUMMARY_' || IN_CPNY_ID || ' T  WHERE T.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                  ' AND T.AR_END_DATE = '''|| IN_PA_MONTH || '''';
     EXECUTE IMMEDIATE
           VAR_STR
         INTO VAR_RETURN;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN := 0;
  END;

  RETURN VAR_RETURN;
END ;
/

