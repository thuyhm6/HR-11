CREATE OR REPLACE PROCEDURE HR_GET_EMP_NO(V_CPNY_ID      IN VARCHAR,
                                          V_DATE_STARTED IN VARCHAR,
                                          V_EMP_TYPE     IN VARCHAR,
                                          OUT_EMPID      OUT VARCHAR2) IS
  ---------------------------------------------------------------------------------------------------
  -- SUBJECT  : GET A NEW PERSON_ID(EMP_NO)
  -- DATE     :
  -- AUTHOR   :
  -- FUNCTION :
  -- ARGS     : NONE
  -- RETURN   :
  ---------------------------------------------------------------------------------------------------
  -- CHANGE LOG
  -- DATE       NAME           REMARK
  -- 0000/00/00
  ---------------------------------------------------------------------------------------------------
  V_COMPANY VARCHAR2(2);
  V_YY      VARCHAR2(2);
  V_NO      NUMBER;
BEGIN

  V_YY := TO_CHAR(TO_DATE(V_DATE_STARTED, 'YYYYMMDD'), 'YY');

  DBMS_OUTPUT.ENABLE(1000000);

  BEGIN
    SELECT SEQ
      INTO V_NO
      FROM HR_EMPID_RULE
     WHERE CPNY_ID = V_CPNY_ID
       AND YYYY = V_YY
       AND EMP_TYPE = V_EMP_TYPE;
  
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLERRM);
  END;

  IF V_NO IS NULL THEN
    V_NO := 1;
    INSERT INTO HR_EMPID_RULE VALUES (V_CPNY_ID, V_YY, V_EMP_TYPE, V_NO);
    COMMIT;
  ELSE
    V_NO := V_NO + 1;
    UPDATE HR_EMPID_RULE
       SET SEQ = V_NO
     WHERE CPNY_ID = V_CPNY_ID
       AND YYYY = V_YY
       AND EMP_TYPE = V_EMP_TYPE;
    COMMIT;
  END IF;

  DBMS_OUTPUT.PUT_LINE(V_COMPANY);
  DBMS_OUTPUT.PUT_LINE(V_YY);
  DBMS_OUTPUT.PUT_LINE(to_char(V_NO));

  OUT_EMPID := V_YY || LPAD(TO_CHAR(V_NO), 3, '0');

  DBMS_OUTPUT.PUT_LINE(OUT_EMPID);

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
    ROLLBACK;
  
END;
/

