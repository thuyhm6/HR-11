CREATE OR REPLACE FUNCTION "GET_FORMAT_NUMBER" (in_val NUMBER)
   RETURN VARCHAR2
IS
   v_result		    VARCHAR2(50);
/******************************************************************************
   NAME    :    -- GET_FORMAT_NUMBER
   PURPOSE :    -- 格式化传入的数字
   IMPUT   :    -- in_val
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN

   BEGIN

   SELECT DECODE(in_val,0,'0.00',trim(to_char(in_val,'999,999,999,999,999,999,999,999.99')))
     INTO v_result
     FROM DUAL;
   EXCEPTION
        WHEN OTHERS
        THEN
		   RETURN in_val;
   END;

   RETURN v_result;

END ;
/

