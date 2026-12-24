CREATE OR REPLACE FUNCTION "CHECK_OT_TIME_SST"(IN_AR_DATE_STR VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_OT_TIME     VARCHAR2,
                                               IN_PERSON_ID   VARCHAR2,
                                               IN_APPLY_TYPE  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR        VARCHAR2(200);
  V_FROM_TIME      DATE;
  V_CPNY_ID        VARCHAR2(20);
  V_DEPTNO         NUMBER := 0;
  V_WORK_TIME_TYPE VARCHAR2(20);
  V_IS_BURU        NUMBER := 0;
  V_DATE_TYPE      VARCHAR2(20);
  V_AR_MONTH       VARCHAR2(10);
  V_OT_LENGTH_OLD  NUMBER;
  V_OT_LENGTH      NUMBER;
  V_FROM_TIME_FLAG VARCHAR(20) := '18:00'; --平日加班开始时间
  V_IS_APPLY       NUMBER:=0;
  
  V_AR_DETAIL_CNT  NUMBER:=0;

  /******************************************************************************
     NAME:       GET_OT_LENGTH_SST
     PURPOSE:    计算sst加班时长

  ******************************************************************************/
BEGIN
  BEGIN

    IF IN_FROM_TIME > IN_OT_TIME THEN
      V_FROM_TIME := TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                             'YYYY.MM.DD HH24:MI');
    ELSE
      V_FROM_TIME := TO_DATE(IN_AR_DATE_STR || IN_FROM_TIME,
                             'YYYY.MM.DDHH24:MI');
    END IF;
    --事后申请判断
    IF V_FROM_TIME > SYSDATE THEN
      V_OUT_STR := 'OK';
    ELSE
      RETURN '不能进行事后申请';
    END IF;

    SELECT NVL(SUM(AR.QUANTITY),0)
      INTO V_IS_APPLY
      FROM AR_DETAIL_SST_APPLY AR
     WHERE AR.PERSON_ID = IN_PERSON_ID
       AND AR.AR_DATE_STR = REPLACE(IN_AR_DATE_STR,'.','/')
       AND AR.ITEM_NO IN ('141444', '141445', '141446','141452')
       AND AR.AFFIRM_FLAG NOT IN ('14014306','14014309','14014310');
    --该天已经申请过加班
    IF V_IS_APPLY > 0 THEN
      RETURN '该天已经申请过加班';
    END IF;
    --不是周末加班调休才走此判断
    IF IN_APPLY_TYPE <> '141471' THEN
      --获取员工工时类型
      SELECT HR.WORK_HOUR_TYPE,HR.CPNY_ID
        INTO V_WORK_TIME_TYPE,V_CPNY_ID
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID = IN_PERSON_ID;
      --获取考勤月
      SELECT MAX(AR.AR_MONTH_STR)
        INTO V_AR_MONTH
        FROM AR_DETAIL_SST_APPLY AR
       WHERE AR.PERSON_ID = IN_PERSON_ID
         AND AR.AR_DATE_STR = REPLACE(IN_AR_DATE_STR, '.', '/');
      --本月已申请加班时数
       SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO V_OT_LENGTH_OLD
                FROM (SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                 PERSON_ID = IN_PERSON_ID
                 AND TO_CHAR(APPLY_OT_DATE,'YYYY/MM') =V_AR_MONTH
                 AND AFFIRM_FLAG IN('14014306','14014307')
                 AND CPNY_ID=V_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                AND  AR_MONTH_STR =V_AR_MONTH
                 AND ITEM_NO IN ('141444','141445','141446')
                 AND CPNY_ID=V_CPNY_ID
                 AND ACTIVITY = '1') T;
      V_OT_LENGTH := GET_OT_LENGTH_SST(IN_AR_DATE_STR, IN_FROM_TIME,IN_OT_TIME);
      IF V_OT_LENGTH_OLD + V_OT_LENGTH  >= 36 THEN
          RETURN '本月已申请付薪加班' || V_OT_LENGTH_OLD || '小时,本次申请' || V_OT_LENGTH || '小时,总数不能超出36小时';
      END IF;
      --获取日期类型
      V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,
                                     REPLACE(IN_AR_DATE_STR, '.', '-'),
                                     'SST');
      --不定时人员不能申请周末加班及平日加班，只能申请节假日加班
      IF V_WORK_TIME_TYPE = '14014301' THEN
        IF V_DATE_TYPE <> '1442' THEN
          RETURN '不定时人员不能申请周末加班及平日加班，只能申请节假日加班';
        END IF;
      END IF;
      --申请平日加班时，除SS事业部外，其他部门员工只能在18:00以后申请加班。
      SELECT COUNT(1)
        INTO V_DEPTNO
        FROM HR_EMPLOYEE HR
       WHERE HR.PERSON_ID = IN_PERSON_ID
         AND HR.DEPTNO IN
             (SELECT DEPTNO
                FROM HR_DEPARTMENT HRD
               WHERE HRD.CPNY_ID = 'SST'
               START WITH DEPTNO = 'D11ER000'
              CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO);
      IF V_DEPTNO = 0 AND V_DATE_TYPE = '1440' THEN
        --是否哺乳假判断
        SELECT COUNT(1)
          INTO V_IS_BURU
          FROM AR_DETAIL_SST_APPLY AR
         WHERE AR.AR_DATE_STR = REPLACE(IN_AR_DATE_STR, '.', '/')
           AND AR.PERSON_ID = IN_PERSON_ID
           AND AR.ITEM_NO = '141462'
           AND AR.ACTIVITY = 1;
        IF V_IS_BURU > 0 THEN
          V_FROM_TIME_FLAG := '17:00';
        END IF;
        IF IN_FROM_TIME < V_FROM_TIME_FLAG THEN
          RETURN '加班开始时间不能早于' || V_FROM_TIME_FLAG;
        END IF;
      END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_OUT_STR := 'ERROR';
  END;

  RETURN V_OUT_STR;
END;
/

