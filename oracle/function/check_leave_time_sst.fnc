CREATE OR REPLACE FUNCTION "CHECK_LEAVE_TIME_SST"(IN_AR_DATE_STR VARCHAR2,
                                                  IN_FROM_TIME   VARCHAR2,
                                                  IN_TO_TIME     VARCHAR2,
                                                  IN_PERSON_ID   VARCHAR2,
                                                  IN_APPLY_TYPE  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR      VARCHAR2(200) := 'OK';
  V_FROM_TIME    DATE;
  V_DATE_TYPE    VARCHAR2(20);
  V_LEAVE_LENGTH NUMBER;
  V_VAC_LEAVE    NUMBER := 0;
  V_IS_APPLY     NUMBER := 0;
  V_CPNY_ID      VARCHAR(10) := 'HTSV';
  V_AR_DETAIL_CNT NUMBER := 0;

  /******************************************************************************
     NAME:       CHECK_LEAVE_TIME_SST
     PURPOSE:    SST休假check
  
  ******************************************************************************/
BEGIN
  BEGIN
    V_FROM_TIME := TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI');
    --事后申请判断 15821:病假   14015204:夜班
    /*IF V_FROM_TIME < SYSDATE AND IN_APPLY_TYPE NOT IN ('15821', '14015204') THEN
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
      IF mod(V_LEAVE_LENGTH, 8) != 0 THEN
        RETURN '跨天考勤必须整天申请';
      END IF;
    END IF;
    
    SELECT NVL(MAX(GET_CODE_NAME(A.APPLY_TYPE, 'zh') || '申请必须以' ||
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
    END IF;
  
    SELECT COUNT(1)
      INTO V_IS_APPLY
      FROM AR_DETAIL_SST_APPLY AR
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
       AND AR.AFFIRM_FLAG NOT IN ('14014306', '14014309', '14014310')
       AND ((AR.FROM_TIME <= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND
           AR.FROM_TIME >= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')) OR
           (AR.TO_TIME >= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND
           AR.TO_TIME <= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')) OR
           (AR.FROM_TIME <= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND
           AR.TO_TIME >= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')) OR
           (AR.FROM_TIME >= TO_DATE(IN_FROM_TIME, 'YYYY.MM.DD HH24:MI') AND
           AR.TO_TIME <= TO_DATE(IN_TO_TIME, 'YYYY.MM.DD HH24:MI')));
    --与已有考勤申请时间冲突
    IF V_IS_APPLY > 0 THEN
      RETURN '与已有考勤申请时间冲突';
    END IF;
  
    --获取日期类型
    V_DATE_TYPE := GET_AR_DATETYPE(IN_PERSON_ID,
                                   REPLACE(IN_AR_DATE_STR, '.', '-'),
                                   V_CPNY_ID);
    IF V_DATE_TYPE <> '1440' THEN
      RETURN '加班开始日期不是工作日';
    END IF;
    --年假剩余判断
    IF IN_APPLY_TYPE = '26' THEN
      SELECT NVL(SUM(A.TOT_VAC_CNT -
                     AR_USE_VACATION(A.VAC_ID,
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'CONFIRM') -
                     AR_USE_VACATION(A.VAC_ID,
                                     A.CPNY_ID,
                                     A.PERSON_ID,
                                     'AFFIRM')),
                 0)
        INTO V_VAC_LEAVE
        FROM AR_VAC_EMP A
       WHERE A.PERSON_ID = IN_PERSON_ID
         AND A.ACTIVITY = 1
         AND A.VAC_ID = SUBSTR(IN_FROM_TIME,1,4);
      V_LEAVE_LENGTH := GET_AR_LEAVE_LENGTH(IN_PERSON_ID,
                                            V_CPNY_ID,
                                            TO_DATE(IN_FROM_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            TO_DATE(IN_TO_TIME,
                                                    'YYYY.MM.DD HH24:MI'),
                                            IN_APPLY_TYPE);
      IF V_LEAVE_LENGTH > V_VAC_LEAVE * 8 THEN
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
                                          IN_APPLY_TYPE)/8;
    IF V_LEAVE_LENGTH >
       PKG_AR_TX.AR_GET_TX_TOTAL_LEAVE(V_CPNY_ID, IN_PERSON_ID) THEN
      RETURN '倒休剩余时数不足';
    END IF;
  
  END IF;

  RETURN V_OUT_STR;
END;
/

