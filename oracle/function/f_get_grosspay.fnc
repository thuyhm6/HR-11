CREATE OR REPLACE FUNCTION "F_GET_GROSSPAY" (
                 ag_com_cd PAY_PAY_HIST_BY_PAY_ITM.subsd_cd%type,
                 ag_yyyymm PAY_PAY_HIST_BY_PAY_ITM.paymnt_mon%type,
                 ag_empno  PAY_PAY_HIST_BY_PAY_ITM.empno%type
                 ) return  number is
   return_val   number := 0;
begin

   select nvl(a.za01,0) into  return_val
    from PAY_PAY_HIST_BY_PAY_ITM a
   where a.subsd_cd   = DECODE(SUBSTR(ag_com_cd,1,3),'LGE',ag_com_cd,'LGECH')
     and a.pay_area_cd = ag_com_cd
     and a.paymnt_mon   = ag_yyyymm
     and a.empno    = ag_empno
     ;

     return return_val;
EXCEPTION
   WHEN NO_DATA_FOUND THEN
     RETURN  0;
   WHEN OTHERS THEN
      RETURN 0;
end F_GET_GROSSPAY;
/

