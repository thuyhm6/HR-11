CREATE OR REPLACE FUNCTION "GET_EMP_DIS_INFO" (IN_PERSON_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  OUT_DIS_FLAG VARCHAR2(400);
  VAR_LENGTH   NUMBER := 0;
  /******************************************************************************
     NAME    :    -- GET_EMP_DIS_INFO
     PURPOSE :    -- 依据员工序号,得到是否残疾的信息
     IMPUT   :    -- in_person_id 员工号
     OUTPUT  :    -- OUT_DIS_FLAG
     Author  :    -- yorio
     CreateDate : -- 2013-9-24 19:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT COUNT(PERSON_ID)
      INTO VAR_LENGTH
      FROM HR_DISABILITYINFO T
     WHERE T.PERSON_ID = IN_PERSON_ID
       AND ((T.QUITDATE IS NOT NULL AND SYSDATE BETWEEN ADDDATE AND
           QUITDATE) OR (T.QUITDATE IS NULL AND T.ADDDATE < SYSDATE));

  EXCEPTION
    WHEN OTHERS THEN
      VAR_LENGTH := 0;
  END;

  IF VAR_LENGTH > 0 THEN
    OUT_DIS_FLAG := 'Y';
  ELSE
    OUT_DIS_FLAG := 'N';
  END IF;

  RETURN OUT_DIS_FLAG;
END GET_EMP_DIS_INFO;
/

