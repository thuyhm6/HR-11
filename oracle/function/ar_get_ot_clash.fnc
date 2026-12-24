create or replace function AR_GET_OT_CLASH(IN_APPLY_NO   VARCHAR2,
                                           IN_PERSON_ID   VARCHAR2,
                                           IN_FROM_TIME   VARCHAR2,
                                           IN_TO_TIME     VARCHAR2,
                                           IN_OFFSET      VARCHAR2
                                         ) 
 return VARCHAR is
    V_OUT_NUM      NUMBER := 0;
    V_IS_APPLY     NUMBER := 0;
     V_IS_APPLY1     NUMBER := 0;
    V_TO_TIME      VARCHAR2(50);
    V_CPNY_ID   VARCHAR2(50);
    V_DEPT_NO   VARCHAR2(50);
    V_COUNT   NUMBER := 0;
    V_OT_TOTAIL_MONTH   NUMBER :=0;
    V_OT_TOTAIL_YEAR    number := 0;
    V_OT_LENGTH       NUMBER :=0;
    V_OT_LIMIT            NUMBER :=0;
    V_OT_LIMIT_100    NUMBER := 0;
    V_WOMEN_OT        NUMBER := 0;
    
    /********************************************************************
                         ????????
    *********************************************************************/
begin   
  SELECT CPNY_ID, DEPTNO INTO V_CPNY_ID, V_DEPT_NO FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID;
  begin
                   
     IF IN_OFFSET = '1' AND TO_CHAR(TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI'),'HH24') < TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'HH24') THEN
       V_TO_TIME := TO_CHAR(TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')+1,'YYYY.MM.DD HH24:MI');
     ELSE
       V_TO_TIME := IN_TO_TIME;
     END IF;
     --??????
    SELECT NVL(COUNT(1),0)
      INTO V_IS_APPLY
      FROM ESS_APPLY_OT ESS
     WHERE ESS.PERSON_ID = IN_PERSON_ID
       AND (ESS.AFFIRM_FLAG NOT IN ('14014309','14014310') AND ESS.CONFIRM_FLAG <> '2')
       AND ESS.ACTIVITY = '1'
       AND (( TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') >= ESS.OT_FROM_TIME AND TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') < ESS.OT_TO_TIME ) OR
           (TO_DATE(V_TO_TIME, 'YYYY.MM.DD HH24:MI') > ESS.OT_FROM_TIME AND TO_DATE(V_TO_TIME, 'YYYY.MM.DD HH24:MI') <= ESS.OT_TO_TIME) OR
           (TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI')< ESS.OT_FROM_TIME AND TO_DATE(V_TO_TIME, 'YYYY.MM.DD HH24:MI') > ESS.OT_TO_TIME))
       AND APPLY_NO <> IN_APPLY_NO;
       --??????
    select max(t.ar_lock_flag) INTO V_IS_APPLY1
  from PA_PAY_SCHEDULE t
  where t.cpny_id = V_CPNY_ID
  and t.activity = '1'
  and ((t.ar_start_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD') AND t.ar_start_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD')) OR
       (t.ar_end_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD') AND  t.ar_end_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD')) OR
       (t.ar_start_date <= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD') AND t.ar_end_date >= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD')));
       
    SELECT COUNT(1)
          INTO V_COUNT
          FROM AR_DEPARTMENT_MANAGE AR
         WHERE ((AR.LOCK_OT_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003', '90000524'))
                 OR (AR.LOCK_OT_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003', '90000524')))
           AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = IN_PERSON_ID) 
           AND AR.LOCK_DATE BETWEEN replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','-'),'/','-')
                                AND replace(replace(SUBSTR(IN_TO_TIME,0,10),'.','-'),'/','-');
                                
   V_OT_TOTAIL_MONTH := GET_AR_OT_TOTAIL(TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY/MM/DD'),V_CPNY_ID,IN_PERSON_ID,'30');
   V_OT_TOTAIL_YEAR := GET_AR_OT_TOTAIL(TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY/MM/DD'),V_CPNY_ID,IN_PERSON_ID,'200');
   V_OT_LENGTH := GET_OT_LENGTH_SPC(IN_PERSON_ID,V_CPNY_ID,TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY-MM-DD'),
                     GET_OT_TYPE_CODE(IN_PERSON_ID,V_CPNY_ID,TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY-MM-DD'),0,0),
                      TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'HH24:MI'),
                      TO_CHAR(TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI'),'HH24:MI'), IN_OFFSET) ;
                      
   SELECT HR.OT_LIMIT, hr.OT_LIMIT_100 INTO V_OT_LIMIT, V_OT_LIMIT_100 FROM HR_EMPLOYEE HR WHERE HR.PERSON_ID = IN_PERSON_ID;
   
   --Child nursing or Pregnancy
   SELECT MIN(HSM.OT_FLAG)
     INTO V_WOMEN_OT
     FROM hr_special_matter HSM
    WHERE HSM.PERSON_ID = IN_PERSON_ID
    AND HSM.ACTIVITY = '1'
     AND ((HSM.INFOR_DIS_CODE = '14014362'  --Pregnancy 2022/08/31 before:60 - after: 100
              AND TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY/MM/DD') BETWEEN TO_CHAR(HSM.END_DATE - 100, 'YYYY/MM/DD') AND TO_CHAR(HSM.END_DATE, 'YYYY/MM/DD')) 
         OR (HSM.INFOR_DIS_CODE = '14014364'  --Child nursing
              AND TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY/MM/DD') BETWEEN TO_CHAR(HSM.START_DATE, 'YYYY/MM/DD') AND TO_CHAR(HSM.END_DATE, 'YYYY/MM/DD')));
              
    
  IF V_IS_APPLY1 = 1 THEN
    V_OUT_NUM := -1;
    RETURN (V_OUT_NUM);
  ELSE
    IF V_IS_APPLY > 0 AND V_DEPT_NO <> 'D11EV640'
        AND get_ar_shiftno(IN_PERSON_ID, TO_CHAR(TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),'YYYY/MM/DD'), 'HTSV') NOT IN ('90000524', '14015838') THEN
       V_OUT_NUM :=1;
       RETURN (V_OUT_NUM);
    ELSIF V_IS_APPLY > 1 AND V_DEPT_NO = 'D11EV640' THEN
       V_OUT_NUM := -2;
       RETURN (V_OUT_NUM);
    ELSIF V_COUNT > 0 AND SYSDATE > TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,replace(replace(SUBSTR(IN_FROM_TIME,0,10),'.','/'),'-','/'),'HTSV'),'YYYY.MM.DD HH24:MI')-2/24 THEN
       V_OUT_NUM := -2;
       RETURN (V_OUT_NUM);
    ELSIF V_OT_TOTAIL_MONTH + V_OT_LENGTH > 40 AND V_OT_LIMIT = 1 THEN
       V_OUT_NUM := -3;
       RETURN (V_OUT_NUM);
    ELSIF V_OT_TOTAIL_YEAR + V_OT_LENGTH > 300 AND V_OT_LIMIT_100 = 1 THEN
       V_OUT_NUM := -3;
       RETURN (V_OUT_NUM);
    ELSIF V_WOMEN_OT  = 0 THEN
       V_OUT_NUM := -4;
       RETURN (V_OUT_NUM);
    ELSE 
      V_OUT_NUM :=0;
      RETURN (V_OUT_NUM);
    END IF;   
    
  END IF;  
  END;
end AR_GET_OT_CLASH;
/

