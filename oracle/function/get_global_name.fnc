CREATE OR REPLACE FUNCTION "GET_GLOBAL_NAME" (IN_code_NO IN VARCHAR2,in_language VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- GET_GLOBAL_NAME
   PURPOSE :    -- 依据传入项目NO和语言参数,查找国际化名称
   IMPUT   :    -- IN_code_NO code_no,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- hj
   CreateDate : -- 2012-3-2
******************************************************************************/

BEGIN
   BEGIN
      SELECT a.CONTENT
        INTO v_name
        FROM sy_global_name a
       WHERE a.no = IN_code_NO
         AND a.LANGUAGE = in_language ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END GET_GLOBAL_NAME;
/

