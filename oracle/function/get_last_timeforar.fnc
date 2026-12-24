CREATE OR REPLACE FUNCTION "get_last_Timeforar" (IN_SHIFT_NO IN VARCHAR2)
   RETURN VARCHAR2
IS
   v_time   VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- get_last_Timeforar
   PURPOSE :    -- 依据传入班次SHIFT_NO,查找当天最晚上班时间
   IMPUT   :    -- SHIFT_NO 班次
   OUTPUT  :    -- none
   Author  :    -- bz
   CreateDate : -- 2013-10-22
******************************************************************************/

BEGIN
   BEGIN
      SELECT min(to_time)
        INTO v_time
        FROM AR_SHIFT020
       WHERE AR_SHIFT020.Shift_No = IN_SHIFT_NO;
       EXCEPTION
    WHEN NO_DATA_FOUND THEN
      v_time := '';

   END;

   RETURN v_time;
END;
/

