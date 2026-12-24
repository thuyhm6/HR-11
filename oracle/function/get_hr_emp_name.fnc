CREATE OR REPLACE FUNCTION "GET_HR_EMP_NAME" (IN_PERSON_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  VAR_NAME VARCHAR2(30);
  /******************************************************************************
   NAME    :    -- GET_HR_EMP_NAME
   PURPOSE :    -- 根据PERSON_ID查询员工姓名
   IMPUT   :    -- IN_PERSON_ID
   OUTPUT  :    -- OUT_DUTY_NAME
   Author  :    -- lufeng
   CreateDate : -- 2013-09-22 14:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT NVL(LOCAL_NAME, CHINESE_PINYIN) LOCAL_NAME
      INTO VAR_NAME
      FROM HR_EMPLOYEE
     WHERE 1 = 1
       AND PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_NAME := '';
  END;
  IF VAR_NAME IS NULL THEN
    VAR_NAME := IN_PERSON_ID;
  END IF;

  RETURN VAR_NAME;
END GET_HR_EMP_NAME;
/

