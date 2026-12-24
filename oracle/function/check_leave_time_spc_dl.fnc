CREATE OR REPLACE FUNCTION "CHECK_LEAVE_TIME_SPC_DL"(IN_AR_DATE_STR VARCHAR2,
                                                  IN_FROM_TIME   VARCHAR2,
                                                  IN_TO_TIME     VARCHAR2,
                                                  IN_PERSON_ID   VARCHAR2,
                                                  IN_APPLY_TYPE  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR      VARCHAR2(200) := 'OK';
 -- V_FROM_TIME    DATE;
  V_LEAVE_LENGTH NUMBER;
  V_VAC_LEAVE    NUMBER := 0;
  V_IS_APPLY     NUMBER := 0;
  V_IS_APPLY1     NUMBER := 0;
  V_CPNY_ID      VARCHAR(10) := 'SPC_DL';
  V_WORK_LENGTH NUMBER;--入职到现在的月份
  V_DAY_HOURS VARCHAR(20) := 1;

  /******************************************************************************
     NAME:       CHECK_LEAVE_TIME_SST
     PURPOSE:    SST休假check
  
  ******************************************************************************/
BEGIN
   V_DAY_HOURS := ar_get_day_hours(IN_PERSON_ID,REPLACE(REPLACE(IN_FROM_TIME,'-','/'),'.','/'));
  BEGIN
   -- V_FROM_TIME := TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI');
    --事后申请判断 15821:病假   14015204:夜班
/**    IF V_FROM_TIME < SYSDATE AND IN_APPLY_TYPE NOT IN ('15821', '14015204') THEN
      RETURN '不能进行事后申请';
    END IF;*/

  
    IF SUBSTR(IN_FROM_TIME, 0, 10) <> SUBSTR(IN_TO_TIME, 0, 10) THEN
      V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            IN_APPLY_TYPE);
      IF V_LEAVE_LENGTH > 40 AND IN_APPLY_TYPE = '15821'  THEN
        RETURN '申请病假时长超过5天,请选择长期病假';
      END IF;
    END IF;
    
 /**   SELECT NVL(MAX(GET_CODE_NAME(A.APPLY_TYPE, 'zh') || '申请必须以' ||
                   UNIT_VALUE ||
                   DECODE(A.UNIT, 'HOUR', '小时', 'MINUTE', '分') || '为单位'),
               'OK')
      INTO V_OUT_STR
      FROM AR_ITEM_PARAM A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND APPLY_TYPE = IN_APPLY_TYPE
       AND MOD(TO_NUMBER(GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                             V_CPNY_ID,
                                             TO_DATE(IN_FROM_TIME,
                                                     'YYYY.MM.DD HH24:MI'),
                                             TO_DATE(IN_TO_TIME,
                                                     'YYYY.MM.DD HH24:MI'),
                                             IN_APPLY_TYPE)) * 60,
               DECODE(A.UNIT, 'HOUR', UNIT_VALUE * 60, 'MINUTE', UNIT_VALUE)) <> 0;
  
    IF V_OUT_STR <> 'OK' THEN
      RETURN V_OUT_STR;
    END IF;**/
  
 /**   SELECT COUNT(1)
      INTO V_IS_APPLY
      FROM AR_DETAIL_HTSV AR
     WHERE AR.PERSON_ID = IN_PERSON_ID
       AND AR.ITEM_NO NOT IN ('141444',
                              '141445',
                              '141446',
                              '141452',
                              '14013783',
                              '141441', 
                              '141443',
                              '141440',
                              '141442',
                              '141439')
       AND AR.ACTIVITY = '1'
       AND ((AR.FROM_TIME <= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND AR.FROM_TIME >= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')) OR
           (AR.TO_TIME >= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND AR.FROM_TIME <= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI')) OR
           (AR.FROM_TIME <= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') AND  AR.TO_TIME >= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')));
   **/  
    select max(t.ar_lock_flag) INTO V_IS_APPLY
        from PA_PAY_SCHEDULE t
        where t.cpny_id = V_CPNY_ID
        and t.activity = '1'
        and ((t.ar_start_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND t.ar_start_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')) OR
             (t.ar_end_date >= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND  t.ar_end_date <= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')) OR
             (t.ar_start_date <= TO_DATE(SUBSTR(IN_FROM_TIME,0,10), 'YYYY.MM.DD HH24:MI') AND t.ar_end_date >= TO_DATE(SUBSTR(IN_TO_TIME,0,10), 'YYYY.MM.DD HH24:MI')));
      --考勤关闭
    IF V_IS_APPLY > 0 THEN
      RETURN '包含考勤关闭的时间';
    END IF;
   
         SELECT COUNT(1)
      INTO V_IS_APPLY1
      FROM ESS_LEAVE_APPLY_TB ESS
     WHERE ESS.PERSON_ID = IN_PERSON_ID
       AND (ESS.AFFIRM_FLAG NOT IN ('14014309','14014310') AND ESS.CONFIRM_FLAG <> '2')
       AND ESS.ACTIVITY = '1'
       AND ESS.LEAVE_TYPE_CODE <> '16415'
 AND ((TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') >= ESS.LEAVE_FROM_TIME AND TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') < ESS.LEAVE_TO_TIME) OR 
           (TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') > ESS.LEAVE_FROM_TIME AND TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') <= ESS.LEAVE_TO_TIME) OR 
           (TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') <= ESS.LEAVE_FROM_TIME AND TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI') >= ESS.LEAVE_TO_TIME));      

    --与已有考勤申请时间冲突
    IF V_IS_APPLY1 > 0 THEN
      RETURN '与已有考勤申请时间冲突';
    END IF;
  
    --获取日期类型
 /**   V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,
                                   REPLACE(IN_AR_DATE_STR, '.', '-'),
                                   V_CPNY_ID);
    IF V_DATE_TYPE <> '1440' THEN
      RETURN '加班开始日期不是工作日';
    END IF;**/
    --年假剩余判断
    IF IN_APPLY_TYPE = '26' THEN
      SELECT NVL(SUM(A.TOT_VAC_CNT + A.ADD_VAC + a.last_year_vac - 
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
         AND (TO_DATE(SUBSTR(IN_FROM_TIME,0,10),'YYYY.MM.DD') BETWEEN STRT_DATE AND END_DATE);
      V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            IN_APPLY_TYPE);                 
        IF V_LEAVE_LENGTH > V_VAC_LEAVE * V_DAY_HOURS THEN
          RETURN '年假剩余天数不足';
        END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_OUT_STR := 'ERROR';
  END;
  --倒休剩余判断
  IF IN_APPLY_TYPE = '14013816' THEN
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
  --婚假
  IF IN_APPLY_TYPE = '22' THEN 
     V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                          V_CPNY_ID,
                                          TO_DATE(IN_FROM_TIME,
                                                  'YYYY.MM.DD HH24:MI'),
                                          TO_DATE(IN_TO_TIME,
                                                  'YYYY.MM.DD HH24:MI'),
                                          IN_APPLY_TYPE)/V_DAY_HOURS;
    SELECT 
     months_between(SYSDATE,DATE_STARTED) INTO V_WORK_LENGTH 
    FROM HR_EMPLOYEE
    WHERE PERSON_ID = IN_PERSON_ID
          AND CPNY_ID = V_CPNY_ID ;
   IF V_LEAVE_LENGTH > 10 THEN 
     IF V_WORK_LENGTH > 6 THEN
        RETURN '婚假不能超过10天' ;
     ELSE 
       RETURN '入职不满6个月';
     END IF;
   END IF;
   IF V_LEAVE_LENGTH <= 10 THEN 
     IF V_WORK_LENGTH < 6 THEN
       RETURN '入职不满6个月';
       END IF;
   END IF;
  END IF;  
--丧假 
  IF IN_APPLY_TYPE = '23' THEN 
   V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                          V_CPNY_ID,
                                          TO_DATE(IN_FROM_TIME,
                                                  'YYYY.MM.DD HH24:MI'),
                                          TO_DATE(IN_TO_TIME,
                                                  'YYYY.MM.DD HH24:MI'),
                                          IN_APPLY_TYPE)/V_DAY_HOURS;
   IF V_LEAVE_LENGTH >3 THEN
     RETURN '丧假不能超过3天';
   END IF;
  END IF;  
  RETURN V_OUT_STR;
END;
/

