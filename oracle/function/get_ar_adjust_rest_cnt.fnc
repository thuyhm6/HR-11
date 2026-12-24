CREATE OR REPLACE FUNCTION "GET_AR_ADJUST_REST_CNT" (IN_AR_MONTH_STR VARCHAR2,
                                                IN_CPNY_ID      VARCHAR2,
                                                IN_PERSON_ID    VARCHAR2,
                                                IN_COUNT        NUMBER)
  RETURN NUMBER IS
  V_MONTH VARCHAR2(20);
  V_YEAR VARCHAR2(20);
  var_create_str           VARCHAR2 (200); -- 生成查询语句
  V_RESULT NUMBER;

  /******************************************************************************

     NAME    :    -- GET_LAST_MONTH_ADJUST_REST
     PURPOSE :    -- 取剩余调休数
     IMPUT   :    -- IN_AR_MONTH_STR 考勤月,  IN_CPNY_ID 公司ID, IN_PERSON_ID, IN_COUNT实际月份
     OUTPUT  :    -- none
     Author  :    -- jiahc
     CreateDate : -- 2012-6-11 17:30:00
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN

  SELECT TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_MONTH_STR, 'YYYY-MM'), IN_COUNT),'YYYY')
         INTO V_YEAR
         FROM DUAL;

  SELECT TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_MONTH_STR, 'YYYY-MM'), IN_COUNT),'MM')
         INTO V_MONTH
         FROM DUAL;

  BEGIN
      IF V_MONTH = '01'
      THEN var_create_str := ' SELECT JAN_TOTAL - JAN_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '02'
      THEN  var_create_str := ' SELECT FEB_TOTAL - FEB_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '03'
      THEN  var_create_str := ' SELECT MAR_TOTAL - MAR_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '04'
      THEN  var_create_str := ' SELECT APR_TOTAL - APR_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '05'
      THEN  var_create_str := ' SELECT MAY_TOTAL - MAY_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '06'
      THEN  var_create_str := ' SELECT JUN_TOTAL - JUN_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '07'
      THEN  var_create_str := ' SELECT JUL_TOTAL - JUL_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '08'
      THEN  var_create_str := ' SELECT AUG_TOTAL - AUG_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '09'
      THEN  var_create_str := ' SELECT SEP_TOTAL - SEP_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '10'
      THEN  var_create_str := ' SELECT OCT_TOTAL - OCT_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '11'
      THEN  var_create_str := ' SELECT NOV_TOTAL - NOV_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSIF V_MONTH = '12'
      THEN  var_create_str := ' SELECT DEC_TOTAL - DEC_USE_TOTAL ' ||
                             ' FROM AR_ADJUST_REST ' ||
                             ' WHERE YEAR = :YEAR AND PERSON_ID = :PERSON_ID AND CPNY_ID = :CPNY_ID ';
      ELSE
           V_RESULT := 0;
      END IF;

      BEGIN
          EXECUTE IMMEDIATE var_create_str
                            INTO V_RESULT
                            USING V_YEAR, IN_PERSON_ID, IN_CPNY_ID;
      EXCEPTION
          WHEN NO_DATA_FOUND THEN
            V_RESULT := 0;
          WHEN OTHERS THEN
            V_RESULT := 0;
      END;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RESULT := 0;
    WHEN OTHERS THEN
      V_RESULT := 0;
  END;

  RETURN V_RESULT;
END GET_AR_ADJUST_REST_CNT;
/

