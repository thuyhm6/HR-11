CREATE OR REPLACE FUNCTION "CHECK_OT_TIME_HTSV"(IN_AR_DATE_STR VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_OT_TIME     VARCHAR2,
                                               IN_PERSON_ID   VARCHAR2,
                                               IN_APPLY_TYPE  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR        VARCHAR2(200);
  V_FROM_TIME      DATE;
  V_OT_TIME        DATE;
  V_CPNY_ID        VARCHAR2(20) := 'HTSV';
  V_DEPTNO         NUMBER := 0;
  V_WORK_TIME_TYPE VARCHAR2(20);
  V_DATE_TYPE      VARCHAR2(20);
  V_AR_MONTH       VARCHAR2(10);
  V_FROM_TIME_FLAG VARCHAR(20) := '17:30'; --平日加班开始时间
  V_IS_APPLY       NUMBER:=0;
 VAR_POST_FAMILY VARCHAR2(10);
 V_IS_APPLY1       NUMBER:=0;
  V_COUNT          NUMBER:=0;
  /******************************************************************************
     NAME:       GET_OT_LENGTH_HTSV
     PURPOSE:    计算HTSV加班时长

  ******************************************************************************/
BEGIN
  V_FROM_TIME_FLAG := TO_CHAR(TO_DATE(get_ar_shift_end_time(IN_PERSON_ID,IN_AR_DATE_STR,V_CPNY_ID),'YYYY-MM-DD HH24:MI'),'HH24:MI');
  VAR_POST_FAMILY  := get_post_family(IN_PERSON_ID,V_CPNY_ID);
  BEGIN
     select max(t.ar_lock_flag) INTO V_IS_APPLY1
        from PA_PAY_SCHEDULE t
        where t.cpny_id = V_CPNY_ID
        and t.activity = '1'
        and TO_DATE(SUBSTR(IN_AR_DATE_STR,0,10),'YYYY.MM.DD') BETWEEN T.AR_START_DATE AND T.AR_END_DATE;
        
        
    --考勤关闭
    IF V_IS_APPLY1 > 0 THEN
      RETURN 'Gồm thời gian chấm công đóng';--包含考勤关闭的时间
    END IF;  
  
 /*店铺、工厂员工单独计算*/
  /*IF VAR_POST_FAMILY IN ('14015816', '14015815') OR
     (VAR_POST_FAMILY = '14015817' AND V_CPNY_ID IN ('HTSV', 'SPC_SH')) OR
     (VAR_POST_FAMILY IN ( '14015814','14015818') AND V_CPNY_ID = 'SPC_SH') THEN
      RETURN '该职群不能在此处申请';
  END IF;*/
    IF IN_FROM_TIME < IN_OT_TIME THEN
      V_FROM_TIME := TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                             'YYYY.MM.DD HH24:MI');
       V_OT_TIME := TO_DATE(IN_AR_DATE_STR || ' ' || IN_OT_TIME,
                             'YYYY.MM.DD HH24:MI');
    ELSE
      V_FROM_TIME := TO_DATE(IN_AR_DATE_STR || IN_FROM_TIME,
                             'YYYY.MM.DD HH24:MI');
      V_OT_TIME := TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                             'YYYY.MM.DD HH24:MI')+1;
    END IF;
    V_OUT_STR := 'OK';
    SELECT NVL(SUM(OT.OT_APPLY_HOUR),0)
      INTO V_IS_APPLY
      FROM ESS_APPLY_OT OT
     WHERE OT.PERSON_ID = IN_PERSON_ID
       AND OT.CPNY_ID = 'HTSV'
       AND TO_CHAR(OT.APPLY_OT_DATE,'YYYY/MM/DD')= REPLACE(IN_AR_DATE_STR,'.','/')
       AND ((OT.OT_FROM_TIME < V_FROM_TIME AND OT.OT_TO_TIME > V_FROM_TIME) OR 
           (OT.OT_FROM_TIME < V_OT_TIME AND OT.OT_TO_TIME > V_OT_TIME) OR 
           (V_FROM_TIME <= OT.OT_FROM_TIME AND V_OT_TIME >= OT.OT_TO_TIME))
       AND (OT.AFFIRM_FLAG NOT IN ('14014309','14014310')AND OT.CONFIRM_FLAG<>'2');
    --该天已经申请过加班
    IF V_IS_APPLY > 0 THEN
      RETURN 'Đã xin tăng ca trong khoảng thời gian này';--该时段或该时段内已申请过加班
    END IF;
    
    SELECT COUNT(1)
          INTO V_COUNT
          FROM AR_DEPARTMENT_MANAGE AR
         WHERE AR.LOCK_OT_FLAG = 1
           AND AR.DEPT_NO = (SELECT DEPTNO FROM HR_EMPLOYEE E WHERE E.PERSON_ID = IN_PERSON_ID) 
           AND AR.LOCK_DATE = replace(replace(IN_AR_DATE_STR,'.','-'),'/','-');
           --AND get_ar_shiftno(IN_PERSON_ID,REPLACE(IN_AR_DATE_STR,'.','/'),V_CPNY_ID) <>  '90000447';
    --该天加班申请已锁定
    IF V_COUNT > 0 AND SYSDATE > TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,IN_AR_DATE_STR,'HTSV'),'YYYY.MM.DD HH24:MI')-2/24 THEN
       RETURN 'Thời gian xin phép trùng với ngày đóng xin chấm công, không thể xin phép!'; --申请时间包含考勤申请锁定日期,不能申请!
    END IF;
    --不是周末加班调休才走此判断
    /**IF IN_APPLY_TYPE <> '141471' THEN
      --获取员工工时类型
      SELECT HR.WORK_HOUR_TYPE,HR.CPNY_ID
        INTO V_WORK_TIME_TYPE,V_CPNY_ID
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID = IN_PERSON_ID;
      --获取考勤月
      SELECT MAX(AR.AR_MONTH_STR)
        INTO V_AR_MONTH
        FROM AR_DETAIL_HTSV AR
       WHERE AR.PERSON_ID = IN_PERSON_ID
         AND AR.AR_DATE_STR = REPLACE(IN_AR_DATE_STR, '.', '/');
      --获取日期类型
      V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,
                                     REPLACE(IN_AR_DATE_STR, '.', '-'),
                                     'HTSV');
       --不定时人员不能申请周末加班及平日加班，只能申请节假日加班
      IF V_WORK_TIME_TYPE = '14014301' THEN
        IF V_DATE_TYPE <> '1442' THEN
          RETURN '不定时人员不能申请周末加班及平日加班，只能申请节假日加班';
        END IF;
      END IF;
      --申请平日加班时，除事业部外，其他部门员工只能在18:00以后申请加班。
     SELECT COUNT(1)
        INTO V_DEPTNO
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID = IN_PERSON_ID
         AND HR.DEPTNO IN
             (SELECT DEPTNO
                FROM HR_DEPARTMENT HRD
               WHERE HRD.CPNY_ID = 'HTSV'
               START WITH DEPTNO = ''
              CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
      IF V_DEPTNO = 0 AND V_DATE_TYPE = '1440' THEN
        IF IN_APPLY_TYPE NOT IN (218181,277592,278597,14016211,14016212) THEN
          IF IN_FROM_TIME < V_FROM_TIME_FLAG THEN
            RETURN '加班开始时间不能早于' || V_FROM_TIME_FLAG;
          END IF;
         END IF;
      END IF;
    END IF;**/
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_OUT_STR := 'ERROR';
  END;
  RETURN V_OUT_STR;
END;
/

