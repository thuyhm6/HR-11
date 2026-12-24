CREATE OR REPLACE FUNCTION "GET_FIELD_ISEXIST" (v_tableName   varchar2,v_colName   varchar2)  return number
--获取字段是否存在
is

    cnt number:=0; --判断字段是否存在，存在则cnt值大于0，否则为0.

begin
     select  count(*) into cnt from user_tab_cols where table_name=upper(v_tableName) and column_name=Upper(v_colName);
     return cnt;
    exception when others then
         raise_application_error('-20001','Error:get_field_IsExist!');
end;
/

