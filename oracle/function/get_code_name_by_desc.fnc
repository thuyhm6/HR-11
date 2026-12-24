CREATE OR REPLACE FUNCTION "GET_CODE_NAME_BY_DESC" (
        IN_CODE_NO IN VARCHAR2
       ,IN_PARENT_CODE_NO IN VARCHAR2
       ,in_language VARCHAR2
       )
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (50);

/******************************************************************************
   NAME    :    -- GET_CODE_NAME_BY_DESC
   PURPOSE :    -- 依据description和语言参数,查找code名称
   INPUT   :    -- IN_CODE_NO sy_code.description,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- PengHaixia
   CreateDate : -- 2014-7-16
******************************************************************************/

BEGIN
   BEGIN
      SELECT B.CONTENT
        INTO v_name
        FROM sy_code A,
             sy_global_name b
       WHERE a.code_no             = b.NO
         AND a.PARENT_CODE_NO      = IN_PARENT_CODE_NO
         AND NVL(A.DESCRIPTION,'') = IN_CODE_NO
         AND B.LANGUAGE            = in_language ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END GET_CODE_NAME_BY_DESC;
/

