CREATE OR REPLACE FUNCTION "GET_EMP_DEPT_NAME"
(
  IN_EXP_INSIDE_NO IN VARCHAR2,
  IN_LANGUAGE  VARCHAR2
) RETURN VARCHAR2 IS
  OUT_DEPT_NAME VARCHAR2(80);
  /******************************************************************************
   NAME    :    -- GET_EMP_DEPT_NAME
   PURPOSE :    -- 根据PERSON_ID和语言类型获得原部门
   IMPUT   :    -- IN_EXP_INSIDE_NO 发令NO,IN_LANGUAGE 语言类型ID
   OUTPUT  :    -- OUT_DEPT_NAME
   Author  :    -- zhoulei
   CreateDate : -- 2012-02-23 14:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT B.CONTENT
      INTO OUT_DEPT_NAME
      FROM HR_EMPLOYEE A,
           HR_DEPARTMENT_NAME B
     WHERE A.DEPTNO = B.DEPTNO(+)
       AND B.LANGUAGE = IN_LANGUAGE
       AND A.person_id = IN_EXP_INSIDE_NO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_DEPT_NAME := '';
  END;
  RETURN OUT_DEPT_NAME;
END GET_EMP_DEPT_NAME;
/

