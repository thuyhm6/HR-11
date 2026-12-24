create or replace function get_activity_ess(activity in number,interLanguage in varchar2) return varchar2

 is
  Result varchar2(200);
begin
   if
     activity=1  then
  Result:=GET_GLOBAL_NAME('14013927',interLanguage);
    elsif
     activity=2  then
   Result:=GET_GLOBAL_NAME('14013928',interLanguage);
    elsif
     activity=3  then
  Result:=GET_GLOBAL_NAME('14013929',interLanguage);
    elsif
     activity=4 then
   Result:=GET_GLOBAL_NAME('14013930',interLanguage);
     end  if ;

  
  return(Result);
end get_activity_ess;
/

