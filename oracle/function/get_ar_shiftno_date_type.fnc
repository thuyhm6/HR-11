CREATE OR REPLACE FUNCTION "GET_AR_SHIFTNO_DATE_TYPE" (
   in_shift_no         VARCHAR2
)
   RETURN VARCHAR2
IS
   var_DATE_TYPE   VARCHAR2(100);
/******************************************************************************
  获取每个班次对应的类型

******************************************************************************/
BEGIN

      BEGIN

        select t.Datatype into  var_DATE_TYPE from AR_SHIFT010 t where t.shift_no =in_shift_no;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_DATE_TYPE := '';
      END;
   RETURN var_DATE_TYPE;
END ;
/

