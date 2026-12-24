CREATE OR REPLACE FUNCTION "GET_CODE_NAME" (IN_code_NO IN VARCHAR2,in_language VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (200);

/******************************************************************************
   NAME    :    -- GET_CODE_NAME
   PURPOSE :    -- 依据CODE_NO和语言参数,查找code名称
   IMPUT   :    -- IN_code_NO code_no,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   BEGIN
      SELECT B.CONTENT
        INTO v_name
        FROM sy_code a, sy_global_name b
       WHERE a.code_no = b.no
         AND code_NO = in_code_NO
         AND B.LANGUAGE = in_language ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END get_code_name;
/

