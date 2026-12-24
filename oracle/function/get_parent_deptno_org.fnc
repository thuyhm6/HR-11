create or replace function GET_PARENT_DEPTNO_ORG(IN_DEPTNO  VARCHAR2,
                                         IN_CPNY_ID VARCHAR2,
                                         IN_DATE_STR VARCHAR2) return VARCHAR IS
  V_DEPTNO    VARCHAR2(50) := IN_DEPTNO;
  V_PARENT_DEPT_NO VARCHAR2(50);
  /*************************************
              获取上级部门
  *************************************/
begin
  begin
        SELECT DISTINCT(PARENT_DEPT_NO) INTO V_PARENT_DEPT_NO
          FROM ORG_INFO
         WHERE DEPTNO = V_DEPTNO
           AND CPNY_ID = IN_CPNY_ID;--/.-
  END;
  return(V_PARENT_DEPT_NO);
end GET_PARENT_DEPTNO_ORG;
/

