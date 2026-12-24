CREATE OR REPLACE FUNCTION "GET_AR_SHIFTNO_WORKTIME" (
   in_shift_no         VARCHAR2
)
   RETURN VARCHAR2
IS
   var_work_time   VARCHAR2(100);
/******************************************************************************
  获取每个班次对应的工作形态

******************************************************************************/
BEGIN

      BEGIN
       -- 取公司日历表中班次信息
        select t.shift_shortname into  var_work_time from AR_SHIFT010 t where t.shift_no =in_shift_no;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_work_time := '0800-1700';
      END;
   RETURN var_work_time;
END ;
/

