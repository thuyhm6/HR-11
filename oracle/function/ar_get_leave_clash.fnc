create or replace function AR_GET_LEAVE_CLASH(IN_APPLY_NO VARCHAR2,
                                              IN_PERSON_ID   VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_TO_TIME     VARCHAR2
                                               ) 
 return VARCHAR is
    V_OUT_NUM NUMBER := 0;
    V_IS_APPLY1     NUMBER := 0;
    V_IS_APPLY2     NUMBER := 0;
    V_LEAVE_LENGTH NUMBER;
    V_DAY_HOURS VARCHAR(20) := 8;
    V_VAC_LEAVE    NUMBER := 0;
    V_TO_TIME DATE;
    V_FROM_TIME DATE;
    V_TO_DATE DATE;
    V_FROM_DATE DATE;
    V_CPNY_ID VARCHAR2(20);
    V_COUNT   NUMBER := 0;
    V_LEAVE_TYPE VARCHAR2(10);
    V_PERSON_ID   VARCHAR2(20);
    V_SHIFT_NO        VARCHAR2(10);
begin
  
     V_PERSON_ID := substr(IN_PERSON_ID, 0,8);
     V_LEAVE_TYPE := substr(IN_PERSON_ID, 9);
     V_TO_TIME := TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') ;
     V_FROM_TIME := TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') ;
     V_TO_DATE := TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD') ;
     V_FROM_DATE := TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD') ;
     SELECT CPNY_ID INTO V_CPNY_ID FROM HR_EMPLOYEE WHERE PERSON_ID = V_PERSON_ID;
     V_SHIFT_NO := GET_AR_SHIFTNO(V_PERSON_ID, TO_CHAR(SYSDATE,'YYYY/MM/DD'), V_CPNY_ID);
     --SELECT AR.LEAVE_TYPE_NO INTO V_LEAVE_TYPE FROM ESS_LEAVE_APPLY_TB AR WHERE AR.APPLY_NO = IN_APPLY_NO;
     SELECT COUNT(1)
       INTO V_IS_APPLY1
       FROM ESS_LEAVE_APPLY_TB ESS
      WHERE ESS.PERSON_ID = V_PERSON_ID
        AND (ESS.AFFIRM_FLAG NOT IN ('14014309', '14014310') AND
            ESS.CONFIRM_FLAG <> '2')
        AND ESS.ACTIVITY = '1'
        AND ESS.LEAVE_TYPE_CODE NOT IN ('16415')
        AND ((ESS.LEAVE_FROM_TIME >= V_FROM_TIME AND ESS.LEAVE_FROM_TIME < V_TO_TIME)
             OR
            ((CASE WHEN ESS.LEAVE_TO_TIME = ESS.LEAVE_FROM_TIME AND TO_CHAR(ESS.LEAVE_TO_TIME, 'HH24:MI') = '00:00' THEN ESS.LEAVE_TO_TIME + 1 ELSE ESS.LEAVE_TO_TIME END) >
            V_FROM_TIME AND
            (CASE WHEN ESS.LEAVE_TO_TIME = ESS.LEAVE_FROM_TIME AND TO_CHAR(ESS.LEAVE_TO_TIME, 'HH24:MI') = '00:00' THEN ESS.LEAVE_TO_TIME + 1 ELSE ESS.LEAVE_TO_TIME END) <= V_TO_TIME) OR
            (ESS.LEAVE_FROM_TIME <=
            V_FROM_TIME AND
            (CASE WHEN ESS.LEAVE_TO_TIME = ESS.LEAVE_FROM_TIME AND TO_CHAR(ESS.LEAVE_TO_TIME, 'HH24:MI') = '00:00' THEN ESS.LEAVE_TO_TIME + 1 ELSE ESS.LEAVE_TO_TIME END) >= V_TO_TIME))
        AND APPLY_NO <> IN_APPLY_NO ;

  select max(t.ar_lock_flag) INTO V_IS_APPLY2
  from PA_PAY_SCHEDULE t
  where t.cpny_id = V_CPNY_ID
  and t.activity = '1'
  and ((t.ar_start_date >= V_FROM_DATE AND t.ar_start_date <= V_TO_DATE) OR
       (t.ar_end_date >= V_FROM_DATE AND  t.ar_end_date <= V_TO_DATE) OR
       (t.ar_start_date <= V_FROM_DATE AND t.ar_end_date >= V_TO_DATE));
 
   IF V_TO_DATE = V_FROM_DATE + 1 THEN
     V_TO_DATE := V_TO_DATE - 1;
   END IF;
   
  IF V_LEAVE_TYPE = '26' THEN  
  SELECT COUNT(1)
          INTO V_COUNT
          FROM AR_DEPARTMENT_MANAGE AR
         WHERE ((AR.LOCK_ATTEN_ANNUAL_FLAG = 1 AND GET_AR_SHIFTNO(V_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003'))
                 OR (AR.LOCK_ATTEN_ANNUAL_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(V_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003')))
           AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = V_PERSON_ID) 
           AND AR.LOCK_DATE BETWEEN TO_CHAR(V_FROM_DATE, 'YYYY-MM-DD') AND TO_CHAR(V_TO_DATE, 'YYYY-MM-DD');
 END IF; 
 
 IF V_LEAVE_TYPE <> '26' THEN  
  SELECT COUNT(1)
          INTO V_COUNT
          FROM AR_DEPARTMENT_MANAGE AR
         WHERE ((AR.LOCK_ATTEN_FLAG = 1 AND GET_AR_SHIFTNO(V_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003','90000524'))
                 OR (AR.LOCK_ATTEN_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(V_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003', '90000524')))
           AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = V_PERSON_ID) 
           AND AR.LOCK_DATE BETWEEN TO_CHAR(V_FROM_DATE, 'YYYY-MM-DD') AND TO_CHAR(V_TO_DATE, 'YYYY-MM-DD');
 END IF;  
 
/* IF V_SHIFT_NO IN ('14015595', '90000447','80000003') THEN
   IF TO_CHAR(SYSDATE, 'HH24') >= 0 AND TO_CHAR(SYSDATE, 'HH24') <= 12 AND TO_CHAR(SYSDATE,'YYYY/MM/DD') = replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','/'),'-','/') THEN
     V_COUNT := 0;
     END IF;
   END IF;                                  
  */                              

  SELECT NVL(SUM(A.TOT_VAC_CNT  + A.ADD_VAC  + a.last_year_vac  - A.USE_VAC_CNT - 
                     AR_USE_VACATION(TO_CHAR(A.STRT_DATE,'YYYY/MM/DD'),
                                   	 replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','/'),'-','/'),
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'CONFIRM') -
                     AR_USE_VACATION(TO_CHAR(A.STRT_DATE,'YYYY/MM/DD'),
                                   	 replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','/'),'-','/'),
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'AFFIRM')),
                 0)
        INTO V_VAC_LEAVE
        FROM AR_VAC_EMP A
       WHERE A.PERSON_ID = V_PERSON_ID
         AND A.ACTIVITY = 1
         AND (TO_DATE(SUBSTR(IN_FROM_TIME,0,10),'YYYY.MM.DD') BETWEEN STRT_DATE AND END_DATE);
         
          V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(V_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI'),
                                            '26');
                                            
         
         IF V_LEAVE_LENGTH > V_VAC_LEAVE * V_DAY_HOURS AND V_LEAVE_TYPE = '26' THEN V_VAC_LEAVE := -3; --年假剩余天数不足
        END IF;

  IF V_IS_APPLY2 = 1 THEN
    V_OUT_NUM := -1;
    RETURN (V_OUT_NUM);
  ELSE
    IF V_IS_APPLY1 > 0 THEN
       V_OUT_NUM :=1;
       RETURN (V_OUT_NUM);
    ELSIF V_COUNT > 0 THEN --AND SYSDATE > TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','/'),'-','/'),'HTSV'),'YYYY.MM.DD HH24:MI')-2/24 THEN
       V_OUT_NUM := -2;
       RETURN (V_OUT_NUM);
    ELSIF V_VAC_LEAVE = -3 THEN
       V_OUT_NUM := -3;
       RETURN (V_OUT_NUM);
    ELSE 
      V_OUT_NUM :=0;
      RETURN (V_OUT_NUM);
    END IF;     
  END IF;     
end AR_GET_LEAVE_CLASH;
/

