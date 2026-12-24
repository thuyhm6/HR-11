CREATE OR REPLACE FUNCTION "GET_PARENT_DEPTNO" (in_deptno IN VARCHAR2,in_cpny_id VARCHAR2)
   RETURN Varchar2
Is
  v_deptno   varchar2(50);
Begin
  Begin
  Select t.parent_dept_no
    Into v_deptno
    From hr_department t
    Where T.CPNY_ID = in_cpny_id
    AND t.deptno=in_deptno;
    Exception
    When no_data_found
    Then
        v_deptno :=Null;
  End;
        dbms_output.put_line('RESULT IS '||v_deptno);
        Return v_deptno;
END;
/

