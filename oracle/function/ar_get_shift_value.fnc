CREATE OR REPLACE FUNCTION "AR_GET_SHIFT_VALUE"(IN_PERSON_ID   VARCHAR2,
                                                IN_AR_DATE_STR VARCHAR2,
                                                IN_FLAG        VARCHAR2)

 RETURN VARCHAR2 IS
  VAR_DATE_STR VARCHAR2(20);
  VAR_SQL_STR VARCHAR2(200);

BEGIN

  BEGIN
    IF IN_FLAG = 'ITEM_NO' THEN
      VAR_SQL_STR := ' GET_GLOBAL_NAME(ITEM_NO,''zh'') ';
    ELSE
      VAR_SQL_STR := IN_FLAG;
    END IF;
    
    EXECUTE IMMEDIATE 'SELECT ' || VAR_SQL_STR || '
                         FROM AR_SHOP_SHIFT
                        WHERE PERSON_ID = ''' || IN_PERSON_ID || ''' 
                          AND AR_DATE_STR = ''' || IN_AR_DATE_STR || ''' '
      INTO VAR_DATE_STR;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_DATE_STR := '';
  END;
  RETURN VAR_DATE_STR;
END AR_GET_SHIFT_VALUE;
/

