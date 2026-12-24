CREATE OR REPLACE FUNCTION "GET_EMP_PERSONID" (IN_EMPID IN VARCHAR2,
                                              IN_CNPY_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  OUT_PERSONID VARCHAR2(20);
  /******************************************************************************
   NAME    :    -- GET_EMP_LOCAL_NAME
   PURPOSE :    -- 根据EMP_ID
   IMPUT   :    -- IN_EMP_ID, IN_CNPY_ID
   OUTPUT  :    -- OUT_OUT_PERSONID
   Author  :    -- CHENCHAO
   CreateDate : -- 2014-07-03
   UpdateDate : -- 2014-07-03函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT EMP.PERSON_ID
      INTO OUT_PERSONID
      FROM HR_EMPLOYEE EMP
     WHERE EMP.EMPID = IN_EMPID
       AND EMP.CPNY_ID= IN_CNPY_ID
       ;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_PERSONID := '';
  END;
  RETURN OUT_PERSONID;
END;
/

