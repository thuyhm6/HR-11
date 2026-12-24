create or replace function HR_GET_PAREANTS_DEPT(IN_DEPT_NO in varchar2 ) return varchar2 is
  Result varchar2(2000);
  flag varchar2(2000);
  CURSOR CUS_ITEM IS
   select * from ( SELECT HD.ORG_NAME_LOCAL,hd.order_no,hd.deptno 
                  FROM HR_DEPARTMENT HD
                 START WITH HD.DEPTNO = IN_DEPT_NO
                CONNECT BY PRIOR HD.PARENT_DEPT_NO = HD.DEPTNO
               ORDER BY HD.ORDER_NO )
               where DEPTNO <> IN_DEPT_NO
                ORDER BY ORDER_NO
               ;
  
begin

   FOR DEPTS IN CUS_ITEM LOOP  
     
    IF Result IS NOT NULL THEN 
    Result:= Result||'-'||DEPTS.Org_Name_Local ;
     ELSE  
      Result:= DEPTS.Org_Name_Local ;
     END IF;
     
     
  END LOOP;
   
  return(Result);
end HR_GET_PAREANTS_DEPT;
/

