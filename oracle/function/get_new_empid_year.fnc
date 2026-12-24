CREATE OR REPLACE FUNCTION "GET_NEW_EMPID_YEAR"(V_CPNY_ID      IN VARCHAR,
                                                V_DATE_STARTED IN VARCHAR,
                                                V_EMP_TYPE     IN VARCHAR)
  RETURN VARCHAR2 IS
  OUT_EMPID VARCHAR2(10);
  
  PRAGMA AUTONOMOUS_TRANSACTION;
  /******************************************************************************
     NAME    :    -- GET_NEW_EMPID
     PURPOSE :    -- 获取员工序号
     IMPUT   :    -- in_person_id 员工号
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2015-9-28 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
  
    UPDATE HR_EMPID_RULE SET SEQ = 12 WHERE 1 = 0;
  
    SELECT YYYY || TRIM(TO_CHAR(SEQ, '000'))
      INTO OUT_EMPID
      FROM HR_EMPID_RULE
     WHERE CPNY_ID = V_CPNY_ID
       AND YYYY = SUBSTR(V_DATE_STARTED, 3, 2)
       AND EMP_TYPE = V_EMP_TYPE;
  
    UPDATE HR_EMPID_RULE
       SET SEQ = SEQ + 1
     WHERE CPNY_ID = V_CPNY_ID
       AND YYYY = SUBSTR(V_DATE_STARTED, 3, 2)
       AND EMP_TYPE = V_EMP_TYPE;
  
    COMMIT;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_EMPID := 'ERROR';
  END;

  RETURN OUT_EMPID;
END GET_NEW_EMPID_YEAR;
/

