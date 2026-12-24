create or replace function GET_DATE_PERSON_SUM(IN_CPNY_ID VARCHAR2,
                                               IN_DATE    VARCHAR2,
                                               IN_DEPT    VARCHAR2)
  return NUMBER IS
  V_NUM VARCHAR2(50);

  /*************************************
              获取日期人数
  *************************************/
begin
  /** EXECUTE IMMEDIATE 'SELECT COUNT(1)
  FROM AR_SUMMARY_'|| IN_CPNY_ID ||'
  WHERE CPNY_ID = '''|| IN_CPNY_ID ||'''
  AND DEPTNO = '''|| IN_DEPT ||'''
  AND PAY_SCHEDULE_NO = (SELECT PAY_SCHEDULE_NO FROM pa_pay_schedule 
  WHERE CPNY_ID = '''||IN_CPNY_ID||''' AND TO_CHAR(PAY_DATE, ''YYYY/MM/DD'') = '''|| IN_DATE ||''')'
  INTO V_NUM;**/

  SELECT COUNT(1)
    INTO V_NUM
    FROM HR_EMPLOYEE
   WHERE CPNY_ID = IN_CPNY_ID
     AND (TO_CHAR(DATE_LEFT, 'YYYY/MM/DD') > IN_DATE OR DATE_LEFT IS NULL)
     AND PERSON_ID NOT LIKE '111111%'
     AND DEPTNO IN
   (SELECT HD.DEPTNO
            FROM HR_DEPARTMENT HD
           WHERE  HD.CPNY_ID = IN_CPNY_ID
           START WITH HD.DEPTNO = IN_DEPT
          CONNECT BY PRIOR HD.DEPTNO = HD.PARENT_DEPT_NO);

  return V_NUM;
end GET_DATE_PERSON_SUM;
/

