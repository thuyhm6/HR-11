CREATE OR REPLACE FUNCTION "GET_EMPID" (IN_PERSONID IN VARCHAR2)
  RETURN Varchar2 Is
  V_EMPID varchar2(50);
Begin
  Begin
    Select T.EMPID
      Into V_EMPID
      From HR_EMPLOYEE t
     Where T.PERSON_ID = IN_PERSONID;
  Exception
    When no_data_found Then
      V_EMPID := Null;
  End;
  --dbms_output.put_line('RESULT IS ' || V_EMPID);
  Return V_EMPID;
END;
/

