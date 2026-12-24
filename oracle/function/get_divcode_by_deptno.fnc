CREATE OR REPLACE FUNCTION "GET_DIVCODE_BY_DEPTNO"
(
  DEPT_NO IN VARCHAR2
) RETURN VARCHAR2 IS
  OUT_PARENT_DEV_NO VARCHAR2(20) := DEPT_NO;
  OUT_DIV_NO  VARCHAR2(20) :=  DEPT_NO;
  DEPT_LEVEL NUMBER(1);
  Flag CHAR(1) := 'Y';
  /******************************************************************************
   NAME    :    -- GET_DIVCODE_BY_DEPTNO
   PURPOSE :    -- 根据部门编码获取所属大区编码
   OUTPUT  :    -- OUT_DIV_NO
   Author  :    -- weizhengchen
   CreateDate : -- 2014-06-25
   UpdateDate : --
  ******************************************************************************/
BEGIN
  BEGIN
    WHILE Flag = 'Y' LOOP
      select parent_dept_no ,DEPT_LEVEL,DEPTNO
      INTO OUT_PARENT_DEV_NO, DEPT_LEVEL, OUT_DIV_NO
           from hr_department
           where deptno = OUT_PARENT_DEV_NO;
      IF DEPT_LEVEL = 2 THEN
        Flag := 'N';
      END IF;
    END LOOP;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_DIV_NO := '';
  END;

  RETURN OUT_DIV_NO;
END GET_DIVCODE_BY_DEPTNO;
/

