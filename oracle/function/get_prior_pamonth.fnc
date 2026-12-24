CREATE OR REPLACE FUNCTION "GET_PRIOR_PAMONTH" (pa_month_str VARCHAR2)
   RETURN VARCHAR2
IS
   RESULT   VARCHAR2 (6);
   v_mon    VARCHAR2 (2);
   v_year   VARCHAR2 (4);
/******************************************************************************
   NAME    :    -- GET_PRIOR_PAMONTH
   PURPOSE :    -- 依据当前工资月,返回前月
   IMPUT   :    -- pa_month_str 工资月
   OUTPUT  :    -- none
   Author  :    -- system
	 CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
   v_mon := SUBSTR (pa_month_str, 5, 2);
   v_year := SUBSTR (pa_month_str, 1, 4);

   IF v_mon > 1
   THEN
      v_mon := v_mon - 1;
   ELSE
      v_year := v_year - 1;
      v_mon := '12';
   END IF;

   IF LENGTH (v_mon) = 1
   THEN
      v_mon := '0' || v_mon;
   END IF;

   RESULT := v_year || v_mon;
   RETURN (RESULT);
END ;
/

