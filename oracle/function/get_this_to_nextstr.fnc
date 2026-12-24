CREATE OR REPLACE FUNCTION "GET_THIS_TO_NEXTSTR"
(
  IN_AR_DATE_STR VARCHAR2
) RETURN NUMBER IS
  VAR_DATE             VARCHAR2(100);
  VAR_COUNT             NUMBER;
  /******************************************************************************
     NAME:       GET_THIS_TO_NEXTSTR
     PURPOSE:    查询今天到下次入职日期的天数
IN_AR_DATE_STR：入职日期

  ******************************************************************************/
BEGIN
  SELECT  TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'),'MMDD')INTO VAR_DATE FROM DUAL;
  SELECT  floor(to_date(VAR_DATE,'MMDD')-sysdate) into VAR_COUNT  FROM  dual;
  IF VAR_COUNT > 0 THEN
      -- 如果月份在当天之后，入职减当天
      SELECT floor(to_date(VAR_DATE,'MMDD')-sysdate ) INTO VAR_COUNT FROM DUAL;

   ELSE
      -- 如果月份在当天之前，当天减入职日期
      SELECT FLOOR(TO_DATE(TO_CHAR(TO_CHAR(SYSDATE,'YYYY')+1)||VAR_DATE,'YYYYMMDD')-SYSDATE) INTO VAR_COUNT FROM DUAL;
   END IF;

  RETURN VAR_COUNT;
END GET_THIS_TO_NEXTSTR;
/

