CREATE OR REPLACE FUNCTION "GET_SHOP_NAME"(in_deptno   IN VARCHAR2,
                                           in_language VARCHAR2)
  RETURN VARCHAR2 IS
  out_department VARCHAR2(200);
  VAR_DEPT_STR  VARCHAR2(200) := NULL;
begin
  SELECT a.org_name_local
        INTO out_department
        FROM hr_department a
       WHERE a.deptno = in_deptno
         and rownum = 1;
  IF INSTR(out_department,'-') > 0 THEN
   VAR_DEPT_STR := SUBSTR(out_department,INSTR(out_department,'-')+1,LENGTH(out_department));
   IF VAR_DEPT_STR <> '前厅' AND VAR_DEPT_STR IS NOT NULL THEN
     out_department := SUBSTR(out_department,0,INSTR(out_department,'-'))||'后厨';
   END IF ;
  END IF ;
  return(out_department);
end GET_SHOP_NAME;
/

