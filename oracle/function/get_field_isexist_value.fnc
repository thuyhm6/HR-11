CREATE OR REPLACE FUNCTION "GET_FIELD_ISEXIST_VALUE" (v_tableName varchar2,
                                                   v_colName   varchar2,
                                                   v_person    varchar2,
                                                   v_mon       varchar2)
  return number

 is
   cnt2  number:=0;
   cnt number:=0;
  STR   VARCHAR2(300);

begin
 select  count(*) into cnt2 from user_tab_cols where table_name=upper(v_tableName) and column_name=Upper(v_colName);


 IF  cnt2=1  then

     STR  :='select ' || Upper(v_colName) ||'   from ' ||
                    v_tableName || ' where  person_id = ' || v_person ||
                    ' and pa_month=' || v_mon ;
  EXECUTE IMMEDIATE STR into cnt;
 END IF;
  return cnt;
exception
  when others then
    raise_application_error('-20001', 'Error:get_field_IsExist_value!');
end;
/

