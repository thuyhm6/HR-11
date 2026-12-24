CREATE OR REPLACE FUNCTION "GET_AR_UNIT_LENGTH" (in_data NUMBER, in_unit VARCHAR2)
   RETURN NUMBER
IS
   v_rtl   NUMBER;

/******************************************************************************
   NAME    :    -- GET_AR_UNIT_LENGTH
   PURPOSE :    -- 依据单位,格式化数据
   IMPUT   :    -- in_data 时间数据,  in_unit 单位
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
   v_rtl :=
      CASE in_unit
         WHEN 'HOUR'
            THEN in_data * 24
         WHEN 'DAY'
            THEN in_data
         WHEN 'MINUTE'
            THEN in_data * 24 * 60
         ELSE -1
      END;
   RETURN v_rtl;
END;
/

