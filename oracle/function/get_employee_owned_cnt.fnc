create or replace function GET_EMPLOYEE_OWNED_CNT(IN_CPNY_ID     VARCHAR2,
                                                  IN_DATE VARCHAR2,
                                                  IN_DEPT VARCHAR2,
                                                  IN_OWNED VARCHAR2,
                                                  IN_TYPE VARCHAR2)
                                                  
  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN
  IF IN_TYPE = 'EQ' THEN
    SELECT COUNT(1)
    INTO EMP_CNT
    FROM HR_EMPLOYEE
   WHERE CPNY_ID = IN_CPNY_ID
     AND (TO_CHAR(DATE_LEFT, 'YYYY/MM/DD') > IN_DATE OR DATE_LEFT IS NULL)
     AND PERSON_ID NOT LIKE '111111%'
     AND EMPLOYEE_OWNED = IN_OWNED
     AND DEPTNO IN
   (SELECT HD.DEPTNO
            FROM HR_DEPARTMENT HD
           WHERE  HD.CPNY_ID = IN_CPNY_ID
           START WITH HD.DEPTNO = IN_DEPT
          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO);
    ELSE
       SELECT COUNT(1)
    INTO EMP_CNT
    FROM HR_EMPLOYEE
   WHERE CPNY_ID = IN_CPNY_ID
     AND (TO_CHAR(DATE_LEFT, 'YYYY/MM/DD') > IN_DATE OR DATE_LEFT IS NULL)
     AND EMPLOYEE_OWNED <> IN_OWNED
     AND PERSON_ID NOT LIKE '111111%'
     AND DEPTNO IN
   (SELECT HD.DEPTNO
            FROM HR_DEPARTMENT HD
           WHERE  HD.CPNY_ID = IN_CPNY_ID
           START WITH HD.DEPTNO = IN_DEPT
          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO);
    END  IF;
  RETURN EMP_CNT;
END GET_EMPLOYEE_OWNED_CNT;
/

