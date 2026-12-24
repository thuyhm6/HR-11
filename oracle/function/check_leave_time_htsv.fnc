CREATE OR REPLACE FUNCTION "CHECK_LEAVE_TIME_HTSV"(IN_AR_DATE_STR VARCHAR2,
                                                  IN_FROM_TIME   VARCHAR2,
                                                  IN_TO_TIME     VARCHAR2,
                                                  IN_PERSON_ID   VARCHAR2,
                                                  IN_APPLY_TYPE  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR      VARCHAR2(200) := 'OK';
--  V_FROM_TIME    DATE;
  V_DATE_TYPE    VARCHAR2(20);
  V_LEAVE_LENGTH NUMBER;
  V_VAC_LEAVE    NUMBER := 0;
  V_IS_APPLY     NUMBER := 0;
  V_IS_APPLY1     NUMBER := 0;
  V_CPNY_ID      VARCHAR(10) := 'HTSV';
  V_POST_FAMILY VARCHAR(10);
  V_DAY_HOURS VARCHAR(20) := 1;
  V_COUNT     NUMBER := 0;
  V_TO_DATE DATE;
  V_FROM_DATE DATE;

  /******************************************************************************
     NAME:       CHECK_LEAVE_TIME_SST
     PURPOSE:    SST休假check
  
  ******************************************************************************/
BEGIN
   V_POST_FAMILY := get_post_family(IN_PERSON_ID,V_CPNY_ID);   
   V_DAY_HOURS := ar_get_day_hours(IN_PERSON_ID,REPLACE(REPLACE(IN_FROM_TIME,'-','/'),'.','/'));
   V_TO_DATE := TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI') ;
   V_FROM_DATE := TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') ;
  BEGIN

       select max(t.ar_lock_flag) INTO V_IS_APPLY
        from PA_PAY_SCHEDULE t
        where t.cpny_id = V_CPNY_ID
        and t.activity = '1'
        and ((t.ar_start_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND t.ar_start_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')) OR
             (t.ar_end_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND  t.ar_end_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')) OR
             (t.ar_start_date <= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND t.ar_end_date >= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')));
      --考勤关闭
    IF V_IS_APPLY > 0 THEN
      RETURN 'Công trong khoảng thời gian này đã đóng, xin liên hệ bộ phận nhân sự!'; --包含考勤关闭的时间
    END IF;
     
         SELECT COUNT(1)
      INTO V_IS_APPLY1
      FROM ESS_LEAVE_APPLY_TB ESS
     WHERE ESS.PERSON_ID = IN_PERSON_ID
       AND (ESS.AFFIRM_FLAG NOT IN ('14014309','14014310') AND ESS.CONFIRM_FLAG <> '2')
       AND ESS.ACTIVITY = '1'
       AND ESS.LEAVE_TYPE_CODE <> '16415'
       AND ESS.LEAVE_TYPE_CODE NOT IN( '16415','80000108')
       AND ((TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') >= ESS.LEAVE_FROM_TIME AND TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') < ESS.LEAVE_TO_TIME) OR 
           (TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') > ESS.LEAVE_FROM_TIME AND TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') <= ESS.LEAVE_TO_TIME) OR 
           (TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') <= ESS.LEAVE_FROM_TIME AND TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') >= ESS.LEAVE_TO_TIME));      
  
    --与已有考勤申请时间冲突
    IF V_IS_APPLY1 > 0 THEN
      RETURN 'Trùng với thời gian xin nghỉ trước đây'; --与已有考勤申请时间冲突
    END IF;
  
    --获取日期类型
  /**  V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,REPLACE(IN_AR_DATE_STR, '.', '-'),V_CPNY_ID);
    IF V_DATE_TYPE <> '1440' THEN
      RETURN '加班开始日期不是工作日';
    END IF;**/
    --年假剩余判断
    IF IN_APPLY_TYPE = '26' THEN
      SELECT NVL(SUM(A.TOT_VAC_CNT + A.ADD_VAC - A.Use_Vac_Cnt + a.last_year_vac  -
                     AR_USE_VACATION(TO_CHAR(A.STRT_DATE,'YYYY/MM/DD'),
                                   	 TO_CHAR(A.END_DATE,'YYYY/MM/DD'),
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'CONFIRM') -
                     AR_USE_VACATION(TO_CHAR(A.STRT_DATE,'YYYY/MM/DD'),
                                   	 TO_CHAR(A.END_DATE,'YYYY/MM/DD'),
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'AFFIRM')),
                 0)
        INTO V_VAC_LEAVE
        FROM AR_VAC_EMP A
       WHERE A.PERSON_ID = IN_PERSON_ID
         AND A.ACTIVITY = 1
         AND A.VAC_ID = SUBSTR(IN_FROM_TIME,0,4);
         --AND (TO_DATE(SUBSTR(IN_FROM_TIME,0,10),'YYYY.MM.DD') BETWEEN STRT_DATE AND END_DATE);
      V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI'),
                                            IN_APPLY_TYPE);
       
        IF V_LEAVE_LENGTH > V_VAC_LEAVE * V_DAY_HOURS THEN
          RETURN 'Ngày phép năm còn lại không đủ'; --年假剩余天数不足
        END IF;
      END IF;
      
      IF V_TO_DATE = V_FROM_DATE + 1 THEN
       V_TO_DATE := V_TO_DATE - 1;
     END IF;
   
      IF IN_APPLY_TYPE = '26' THEN
      SELECT COUNT(1)
        INTO V_COUNT
        FROM AR_DEPARTMENT_MANAGE AR
       WHERE ((AR.LOCK_ATTEN_ANNUAL_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003','90000524'))
                 OR (AR.LOCK_ATTEN_ANNUAL_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003','90000524')))
         AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = IN_PERSON_ID) 
         AND AR.LOCK_DATE BETWEEN TO_CHAR(V_FROM_DATE, 'YYYY-MM-DD') AND TO_CHAR(V_TO_DATE, 'YYYY-MM-DD');
      END IF;
      
      IF IN_APPLY_TYPE <> '26' THEN
      SELECT COUNT(1)
        INTO V_COUNT
        FROM AR_DEPARTMENT_MANAGE AR
       WHERE ((AR.LOCK_ATTEN_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) NOT IN ('14015595','90000447', '80000003','90000524'))
                 OR (AR.LOCK_ATTEN_NIGHT_FLAG = 1 AND GET_AR_SHIFTNO(IN_PERSON_ID, AR.LOCK_DATE, AR.CPNY_ID) IN ('14015595','90000447', '80000003','90000524')))
         AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = IN_PERSON_ID) 
         AND AR.LOCK_DATE BETWEEN TO_CHAR(V_FROM_DATE, 'YYYY-MM-DD') AND TO_CHAR(V_TO_DATE, 'YYYY-MM-DD');
      END IF;
      
      IF V_COUNT > 0 THEN-- AND SYSDATE > TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,IN_AR_DATE_STR,'HTSV'),'YYYY.MM.DD HH24:MI')-2/24 THEN
         RETURN 'Công trong khoảng thời gian này đã đóng, xin liên hệ bộ phận nhân sự!';--申请时间包含考勤申请锁定日期,不能申请!
      END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_OUT_STR := 'ERROR';
  END;
  --倒休剩余判断
  /*IF IN_APPLY_TYPE = '14013816' THEN
      V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            IN_APPLY_TYPE);
        
                                      
    IF V_LEAVE_LENGTH >
       PKG_AR_TX.AR_GET_TX_TOTAL(TO_CHAR(TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),'YYYYMM'),V_CPNY_ID, IN_PERSON_ID) - PKG_AR_TX.AR_GET_TX_USE(TO_CHAR(TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),'YYYYMM'),V_CPNY_ID, IN_PERSON_ID) THEN
      RETURN '倒休剩余时数不足';
    END IF;
 END IF; 
  IF IN_APPLY_TYPE = '80000108' THEN
    IF TO_CHAR(TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI'),'YYYYMMDD') <> TO_CHAR(TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI'),'YYYYMMDD') THEN 
      RETURN '请选择“哺乳假”';
    END IF;
  END IF;*/
  RETURN V_OUT_STR;
END;
/

