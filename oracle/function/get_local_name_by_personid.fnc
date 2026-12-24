CREATE OR REPLACE FUNCTION "GET_LOCAL_NAME_BY_PERSONID" (IN_PERONID IN VARCHAR2,
                                              IN_CNPY_ID IN VARCHAR2)
  RETURN VARCHAR2 IS
  OUT_LOCAL_NAME VARCHAR2(80);
  /******************************************************************************
   NAME    :    -- GET_EMP_LOCAL_NAME
   PURPOSE :    -- 根据EMP_ID
   IMPUT   :    -- IN_EMP_ID, IN_CNPY_ID
   OUTPUT  :    -- OUT_LOCAL_NAME
   Author  :    -- yorio
   CreateDate : -- 2013-09-02
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    SELECT EMP.LOCAL_NAME
      INTO OUT_LOCAL_NAME
      FROM HR_EMPLOYEE EMP
     WHERE   EMP.PERSON_ID = IN_PERONID
       AND EMP.CPNY_ID= IN_CNPY_ID

       ;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_LOCAL_NAME := '';
  END;
  RETURN OUT_LOCAL_NAME;
END;
/

