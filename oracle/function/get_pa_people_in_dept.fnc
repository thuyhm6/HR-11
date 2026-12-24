CREATE OR REPLACE FUNCTION "GET_PA_PEOPLE_IN_DEPT" (IN_CPNY_ID  IN VARCHAR2, --法人
                                                 IN_PERSONID IN VARCHAR2, --工号
                                                 IN_DEPT_NO  IN VARCHAR2, -- 部门
                                                 IN_ZHIZE  IN VARCHAR2) RETURN NUMBER IS
  V_RETURN NUMBER := 0; --返回值
 --专为yt法人 研究所不同的计算所设置
BEGIN
  IF(IN_ZHIZE IS NULL) THEN
  select count(*)
    into V_RETURN
    from hr_employee e, HR_DEPARTMENT D
   where e.cpny_id = IN_CPNY_ID
     AND E.Deptno = D.Deptid
     AND E.EMP_OFFICE = '15119'
     AND E.FSE_YN = 'N'

     AND E.Person_Id = IN_PERSONID
     AND D.DEPTNO IN (SELECT DEPTNO
                        FROM HR_DEPARTMENT
                       WHERE CPNY_ID = IN_CPNY_ID
                      CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO
                       START WITH DEPTNO = IN_DEPT_NO); /*'106885' 烟台lab部门*/

  ELSE
   select count(*)
    into V_RETURN
    from hr_employee e, HR_DEPARTMENT D
   where e.cpny_id = IN_CPNY_ID
     AND E.Deptno = D.Deptid
     AND E.EMP_OFFICE = '15119'
     AND E.FSE_YN = 'N'
     AND (E.POSITION_NO <> IN_ZHIZE OR E.POSITION_NO IS NULL  or E.STATUS_CODE ='1374') -- 某些职责被排除在外
     AND E.Person_Id = IN_PERSONID
     AND D.DEPTNO IN (SELECT DEPTNO
                        FROM HR_DEPARTMENT
                       WHERE CPNY_ID = IN_CPNY_ID
                      CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO
                       START WITH DEPTNO = IN_DEPT_NO); /*'106885' 烟台lab部门*/
   END IF;
   RETURN V_RETURN;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN V_RETURN;
END;
/

