CREATE OR REPLACE FUNCTION "GET_HR_EMP_ID" (IN_PERSON_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  VAR_EMPID VARCHAR2(30);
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
    SELECT EMPID
      INTO VAR_EMPID
      FROM HR_EMPLOYEE
     WHERE 1 = 1
       AND PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_EMPID := '';
  END;
  IF VAR_EMPID IS NULL THEN
    VAR_EMPID := IN_PERSON_ID;
  END IF;

  RETURN VAR_EMPID;
END GET_HR_EMP_ID;
/

