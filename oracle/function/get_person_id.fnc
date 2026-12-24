CREATE OR REPLACE FUNCTION "GET_PERSON_ID" (IN_EMPID IN VARCHAR2)
  RETURN Varchar2 Is
  V_PERSON_ID varchar2(50);
Begin
  Begin
    Select T.PERSON_ID
      Into V_PERSON_ID
      From HR_EMPLOYEE t
     Where T.EMPID = IN_EMPID;
  Exception
    When no_data_found Then
      V_PERSON_ID := Null;
  End;
  --dbms_output.put_line('RESULT IS ' || V_EMPID);
  Return V_PERSON_ID;
END;
/

