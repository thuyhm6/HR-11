create or replace function GET_ORG_MAXDEPTNO(IN_PARENT_DEPTNO VARCHAR2,
                                             IN_RESUME_NO  VARCHAR2,
                                             IN_CPNY_ID VARCHAR2) return VARCHAR2 is
  VAR_DEPTNO VARCHAR2(30) ;
  /***
             获取部门编号 最大值 去除前两位，新增组织时利用
  **/
begin
     
      EXECUTE IMMEDIATE 'SELECT  nvl(substr(max(deptno),length(max(deptno))-1 ,length(max(deptno))),0) 
        FROM ORG_INFO 
        WHERE deptno like '''||IN_PARENT_DEPTNO||'%''
        AND RESUME_NO = '''||IN_RESUME_NO||'''
        AND CPNY_ID = '''||IN_CPNY_ID||'''
        AND ACTIVITY = ''1''
        AND LENGTH(deptno) = LENGTH('''||IN_PARENT_DEPTNO||''')+2'
      INTO VAR_DEPTNO;
  return(VAR_DEPTNO);
end GET_ORG_MAXDEPTNO;
/

