CREATE OR REPLACE FUNCTION "GET_COLUMN_VALUE_BYMONTH" (COLUMN_NM IN VARCHAR2,
                                           TABLE_NM  IN VARCHAR2,
                                           PERSON_ID IN VARCHAR2,
                                           START_PA_MONTH  IN VARCHAR2,
                                           END_PA_MONTH  IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_VALUE  VARCHAR2(100);
  COUNTALL NUMBER;


  /******************************************************************************
     NAME    :    -- GET_COLUMN_VALUE
     PURPOSE :    -- 依据传入的表名和列名，查询此列是否在此表存在,然后根据条件查出value值
                     字段名，表名必须大写
     IMPUT   :    -- column_nm  列名,  table_nm  表名  ，pa_month 考勤月，person_id 人员号
     OUTPUT  :    -- 存在 1  不存在 0  列值
     Author  :    -- 张英会
     CreateDate : -- 2015-1-13
  ******************************************************************************/
BEGIN
BEGIN
  SELECT COUNT(*)
    INTO COUNTALL
    FROM USER_TAB_COLUMNS
   WHERE TABLE_NAME = UPPER(TABLE_NM)
     AND COLUMN_NAME = COLUMN_NM;
END;

IF COUNTALL > 0
THEN
BEGIN
EXECUTE IMMEDIATE 'SELECT SUM('||COLUMN_NM||') FROM '||TABLE_NM||'  WHERE PERSON_ID= '''||PERSON_ID||'''AND PA_MONTH >= '''||START_PA_MONTH||'''   AND PA_MONTH <= '''||END_PA_MONTH||'''' INTO V_VALUE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_VALUE :=0;
END;
ELSE
V_VALUE:=0;
END IF;
RETURN (V_VALUE);
END GET_COLUMN_VALUE_BYMONTH;
/

