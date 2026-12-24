create or replace function get_apply_type_ess(apply_type in number,interLanguage in varchar2) return varchar2
is
  Result varchar2(100);
begin
    if
     apply_type=1  then
  Result:=GET_GLOBAL_NAME('14013932',interLanguage);
    elsif
     apply_type=2  then
   Result:=GET_GLOBAL_NAME('14013934',interLanguage);
    elsif
     apply_type=3  then
  Result:=GET_GLOBAL_NAME('14013933',interLanguage);
   
     end  if ;

  
  return(Result);
end get_apply_type_ess;
/

