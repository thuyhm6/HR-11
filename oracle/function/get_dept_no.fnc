CREATE OR REPLACE FUNCTION "GET_DEPT_NO"(IN_PERSON_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  OUT_DEPTNO VARCHAR2(400);
  /******************************************************************************
     NAME    :    -- GET_DEPT_NO
     PURPOSE :    -- 依据员工序号,得到部门编号
     IMPUT   :    -- in_person_id 员工号
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2011-12-29 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT DEPTNO
      INTO OUT_DEPTNO
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = IN_PERSON_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_DEPTNO := 'have not found this department!';
  END;

  RETURN OUT_DEPTNO;
END GET_DEPT_NO;
/

