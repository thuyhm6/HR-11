create or replace function GET_ORG_LEVE(IN_DEPTNO  VARCHAR2,
                                         IN_CPNY_ID VARCHAR2,
                                         IN_DATE_STR VARCHAR2) return NUMBER IS
  V_DEPT_LEVE NUMBER := 0;
  I           NUMBER := 0;
  V_NUM       VARCHAR2(50);
  V_DEPTNO    VARCHAR2(50) := IN_DEPTNO;
  /*************************************
              获取部门在部门树的位置
  *************************************/
begin
  begin
    LOOP
      I := I + 1;
        SELECT DISTINCT(PARENT_DEPT_NO) INTO V_NUM
          FROM ORG_INFO
         WHERE DEPTNO = V_DEPTNO
           AND CPNY_ID = IN_CPNY_ID;--/.-
           IF V_NUM = '0' THEN 
             V_DEPT_LEVE := I ;
             EXIT;
           END IF;
           V_DEPTNO:=V_NUM;
    END LOOP;
  END;
  return(V_DEPT_LEVE);
  EXCEPTION
    WHEN OTHERS THEN
      return 0;
end GET_ORG_LEVE;
/

