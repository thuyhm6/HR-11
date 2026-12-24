CREATE OR REPLACE FUNCTION "GET_AFFIRM_FLAG" (IN_code_NO IN VARCHAR2)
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
      SELECT a.Affirm_Flag
        INTO v_name
        FROM ESS_APPLY_OT a
       WHERE  A.APPLY_NO=IN_code_NO  ;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_name := '';
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN v_name;
END GET_AFFIRM_FLAG;
/

