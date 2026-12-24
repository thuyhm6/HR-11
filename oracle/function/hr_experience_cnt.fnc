create or replace function HR_EXPERIENCE_CNT(IN_AR_DATE_STR VARCHAR2,
                                             IN_TRANS_CODE VARCHAR2,
                                             IN_DEPTNO VARCHAR2,
                                             IN_CPNY_ID VARCHAR2,
                                             IN_TYPE VARCHAR2) return VARCHAR2 is
  V_TOTAL VARCHAR2(30) ;
begin
  IF IN_TYPE = 'DAY' THEN
    SELECT COUNT(1)
      INTO V_TOTAL
      FROM HR_EXPERIENCE_INSIDE
     WHERE TRANS_CODE = IN_TRANS_CODE
       AND REPLACE(START_DATE, '.', '/') = IN_AR_DATE_STR
       AND IN_CPNY_ID = IN_CPNY_ID
       AND DEPTNO IN (SELECT HD.DEPTNO
					            FROM HR_DEPARTMENT HD
					           WHERE  HD.CPNY_ID = IN_CPNY_ID
					           START WITH HD.DEPTNO = IN_DEPTNO
					          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO)
       AND ACTIVITY = '1';
    ELSIF IN_TYPE = 'MONTH' THEN
      SELECT COUNT(1)
      INTO V_TOTAL
      FROM HR_EXPERIENCE_INSIDE
     WHERE TRANS_CODE = IN_TRANS_CODE
       AND SUBSTR(REPLACE(START_DATE, '.', '/'),'0','7') = SUBSTR(IN_AR_DATE_STR,'0','7')
       AND IN_CPNY_ID = IN_CPNY_ID
       AND DEPTNO IN (SELECT HD.DEPTNO
					            FROM HR_DEPARTMENT HD
					           WHERE  HD.CPNY_ID = IN_CPNY_ID
					           START WITH HD.DEPTNO = IN_DEPTNO
					          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO)
       AND ACTIVITY = '1';
     END IF;
  return(V_TOTAL);
end HR_EXPERIENCE_CNT;
/

