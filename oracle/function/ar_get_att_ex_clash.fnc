create or replace function AR_GET_ATT_EX_CLASH(IN_PERSON_ID VARCHAR2,IN_AR_DATE_STR VARCHAR2,IN_CPNY_ID VARCHAR2) return NUMBER is
  V_IS_APPLY NUMBER ;
  V_COUNT   NUMBER := 0;
begin
  ---考勤关闭判断,批量与个人并用
    select max(t.ar_lock_flag) INTO V_IS_APPLY
           from PA_PAY_SCHEDULE t
           where t.cpny_id = IN_CPNY_ID
           and t.activity = '1'
           and TO_DATE(IN_AR_DATE_STR,'YYYY.MM.DD') BETWEEN T.AR_START_DATE AND T.AR_END_DATE;

  SELECT COUNT(1)
          INTO V_COUNT
          FROM AR_DEPARTMENT_MANAGE AR
         WHERE ((AR.LOCK_ATTEN_EX_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003','90000524'))
                 OR (AR.LOCK_ATTEN_EX_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003', '90000524')))
           AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = IN_PERSON_ID)
           AND AR.LOCK_DATE BETWEEN replace(replace(IN_AR_DATE_STR,'.','-'),'/','-')
                                AND replace(replace(IN_AR_DATE_STR,'.','-'),'/','-');
  IF V_IS_APPLY = 1 THEN
    return(V_IS_APPLY);
  ELSIF V_COUNT > 0 AND SYSDATE  > TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,IN_AR_DATE_STR,'HTSV'),'YYYY.MM.DD HH24:MI')-2/24 THEN
    V_IS_APPLY := -2;
    return(V_IS_APPLY);
  ELSE
    return(V_IS_APPLY);
  END IF;
end ar_get_ATT_EX_clash;
/

