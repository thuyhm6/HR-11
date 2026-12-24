CREATE OR REPLACE FUNCTION "GET_PARENT_CODE_NO" (
   in_code_no           IN   VARCHAR2
)
   RETURN VARCHAR2
IS
   v_parent_code_no   VARCHAR2 (50);
/******************************************************************************
   NAME    :    -- GET_PARENT_CODE_NO
   PURPOSE :    -- 依据传入code_no,得到父级code_no
   IMPUT   :    -- in_ar_month_str 考勤月,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
   SELECT parent_code_no
     INTO v_parent_code_no
     FROM SY_CODE
    WHERE code_no = in_code_no;

   RETURN v_parent_code_no;
EXCEPTION
   WHEN NO_DATA_FOUND
   THEN
      v_parent_code_no := '';
      RETURN v_parent_code_no ;
   WHEN OTHERS
   THEN
   	  v_parent_code_no := '';
      RETURN v_parent_code_no ;
END Get_Parent_Code_no ;
/

