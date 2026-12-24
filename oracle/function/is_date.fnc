CREATE OR REPLACE FUNCTION "IS_DATE" (str varchar2, fmt varchar2 )
RETURN NUMBER
IS
  v_date date;
  v_fmt varchar2(100) default fmt;

BEGIN
  IF str IS NULL OR str = 'NULL' OR REPLACE(str,' ','')='' THEN 
    RETURN 0;
  END IF;
  v_date := to_date(str, v_fmt);
  RETURN 1;

  EXCEPTION
    WHEN OTHERS THEN
      /*如果你希望看到报错, 就把下面的注释行打开*/
      --raise;
      RETURN str;

end IS_DATE;
/

