CREATE OR REPLACE FUNCTION "GET_YEAR_SICK_DAYS" (IN_PAMONTH VARCHAR2,IN_CPNY_ID VARCHAR2,IN_PERSONID VARCHAR2)
   RETURN number
IS
   var_days   number;
   V_PSTR     varchar(200);
  V_TABLE_NAME      VARCHAR2(30) := 'AR_DETAIL_' || UPPER(IN_CPNY_ID)||'_FOR_CAL';

BEGIN
   BEGIN
      V_PSTR := 'select  ROUND(sum(a.quantity)/8,2) from '|| V_TABLE_NAME ||' a where substr(a.ar_month_str,0,4)=  substr('''
                   || IN_PAMONTH||''',0,4)' ||  ' AND a.PERSON_ID = ''' || IN_PERSONID || '''' ||
                   'AND A.ITEM_NO=''141464''';

                   EXECUTE IMMEDIATE V_PSTR
                       INTO  var_days;
   EXCEPTION
      WHEN OTHERS
      THEN
         var_days :=0;
   END;

   IF var_days IS NULL THEN var_days :=0; END IF;

   RETURN var_days;
END GET_YEAR_SICK_DAYS;
/

