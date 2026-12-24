CREATE OR REPLACE FUNCTION "GET_WQ_NAME" (IN_code_NO IN VARCHAR2)
   RETURN VARCHAR2
IS
   v_name   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- GET_GLOBAL_NAME
   PURPOSE :    -- 依据传入项目NO和语言参数,查找国际化名称
   IMPUT   :    -- IN_code_NO code_no,  in_language 语言
   OUTPUT  :    -- none
   Author  :    -- WANGQIANG  这个不可删除
   CreateDate : -- 2012-3-2
******************************************************************************/

BEGIN
   BEGIN
      SELECT nvl(a.CONTENT,IN_code_NO)
        INTO v_name
        FROM sy_global_name a
       WHERE a.no = IN_code_NO
         AND a.LANGUAGE = 'zh' ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END GET_WQ_NAME;
/

