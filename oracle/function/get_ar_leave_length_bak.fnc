CREATE OR REPLACE FUNCTION GET_AR_LEAVE_LENGTH_BAK(IN_PERSON_ID    VARCHAR2,
                                                   IN_CPNY_ID      VARCHAR2,
                                                   LEAVE_FROM_TIME DATE,
                                                   LEAVE_TO_TIME   DATE,
                                                   APPLY_TYPE_CODE NUMBER --APPLY_TYPE_CODE
                                                   
                                                   ) RETURN NUMBER IS
  VAR_APPLY_LENGTH      NUMBER := 0;
  VAR_SHIFT_FROM_TIME   DATE;
  VAR_SHIFT_TO_TIME     DATE;
  VAR_FROM_DATE         DATE;
  VAR_TO_DATE           DATE;
  VAR_LEAVE_FROM_TIME   DATE;
  VAR_LEAVE_TO_TIME     DATE;
  VAR_SHIFT_NO          NUMBER;
  VAR_SHIFT_DEDUCT_TIME NUMBER := 0;
  VAR_DATE_TYPE         NUMBER;
  VAR_IN_DATE           DATE;
  VAR_INT_DATE_STR      VARCHAR2(30);
  VAR_ITEM_NO           NUMBER;
  DEDUCT_FLAG           VARCHAR2(2) := 'Y';
  FROM_TIME_FLAG        CHAR(1) := '1';
  TO_TIME_FLAG          CHAR(1) := '1';
  VAR_POST_FAMILY       VARCHAR2(30); --职群

BEGIN

  SELECT POST_FAMILY
    INTO VAR_POST_FAMILY
    FROM HR_EMP_HISTORY_STATUS
   WHERE PERSON_ID = IN_PERSON_ID
     AND DATE_STR = TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD');

  /*店铺、工厂员工单独计算*/
  IF VAR_POST_FAMILY IN ('14015816', '14015815') OR
     (VAR_POST_FAMILY = '14015817' AND IN_CPNY_ID IN ('HTSV', 'SPC_SH')) OR
     (VAR_POST_FAMILY IN ('14015814', '14015818') AND IN_CPNY_ID = 'SPC_SH') THEN
    RETURN PKG_TEMP_EMP_PROCESS.GET_AR_SHOP_LEAVE_LENGTH(IN_CPNY_ID,
                                                         LEAVE_FROM_TIME,
                                                         LEAVE_TO_TIME,
                                                         VAR_POST_FAMILY);
  END IF;

  VAR_APPLY_LENGTH := 0;
  --leave apply start date
  VAR_LEAVE_FROM_TIME := LEAVE_FROM_TIME;
  --leave apply end date
  VAR_LEAVE_TO_TIME := LEAVE_TO_TIME;

  VAR_IN_DATE := VAR_LEAVE_FROM_TIME;
  --请假日期时间段循环
  WHILE VAR_LEAVE_TO_TIME >= VAR_IN_DATE - 1 / 24 LOOP
  
    VAR_INT_DATE_STR := GET_AR_DAY(IN_PERSON_ID,
                                   TO_CHAR(VAR_IN_DATE, 'YYYY/MM/DD'),
                                   IN_CPNY_ID,
                                   TO_CHAR(VAR_IN_DATE,
                                           'YYYY/MM/DD HH24:MI:SS'),
                                   0);
  
    --获取该员工，该天的班次号
    VAR_SHIFT_NO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                   VAR_INT_DATE_STR,
                                   IN_CPNY_ID);
    --2013-12-12 lufeng 添加--获取该班次的扣除时间
    SELECT NVL(DEDUCT_TIME, 0)
      INTO VAR_SHIFT_DEDUCT_TIME
      FROM AR_SHIFT010
     WHERE SHIFT_NO = VAR_SHIFT_NO;
  
    ---循环班次时间段，计算时间长度
    DECLARE
      CURSOR CUR_SHIFT_TIME IS
        SELECT ITEM_NO,
               BEGIN_DAY_OFFSET -- 开始时间与考勤日的位移：当日，次日，三日
               + TO_DATE(VAR_INT_DATE_STR || ' ' ||
                         TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss') FROM_TIME,
               END_DAY_OFFSET -- 结束时间与考勤日的位移：当日，次日，三日
               + TO_DATE(VAR_INT_DATE_STR || ' ' ||
                         TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss') TO_TIME
          FROM AR_SHIFT020
         WHERE SHIFT_NO = VAR_SHIFT_NO
         ORDER BY BEGIN_DAY_OFFSET, FROM_TIME;
      SHIFT_TIME_ROW CUR_SHIFT_TIME%ROWTYPE;
    BEGIN
      /*班次循环 请假时间与班次时间对比*/
      OPEN CUR_SHIFT_TIME;
      LOOP
        FETCH CUR_SHIFT_TIME
          INTO SHIFT_TIME_ROW;
        EXIT WHEN CUR_SHIFT_TIME%NOTFOUND;
        VAR_SHIFT_FROM_TIME := SHIFT_TIME_ROW.FROM_TIME;
        VAR_SHIFT_TO_TIME   := SHIFT_TIME_ROW.TO_TIME;
        VAR_ITEM_NO         := SHIFT_TIME_ROW.ITEM_NO;
      
        FROM_TIME_FLAG := '1';
        TO_TIME_FLAG   := '1';
        IF VAR_SHIFT_FROM_TIME >= VAR_LEAVE_FROM_TIME THEN
          VAR_FROM_DATE  := VAR_SHIFT_FROM_TIME;
          FROM_TIME_FLAG := '2';
        ELSE
          VAR_FROM_DATE := VAR_LEAVE_FROM_TIME;
        END IF;
      
        IF VAR_SHIFT_TO_TIME <= VAR_LEAVE_TO_TIME THEN
          VAR_TO_DATE  := VAR_SHIFT_TO_TIME;
          TO_TIME_FLAG := '2';
        ELSE
          VAR_TO_DATE := VAR_LEAVE_TO_TIME;
        END IF;
      
        IF (VAR_TO_DATE - VAR_FROM_DATE) > 0 THEN
          --取出星期天、法定节假日
          SELECT DATATYPE
            INTO VAR_DATE_TYPE
            FROM AR_SHIFT010
           WHERE SHIFT_NO = VAR_SHIFT_NO;
        
          -- 判断，是否刨去休息日
        
          VAR_APPLY_LENGTH := VAR_APPLY_LENGTH +
                              (VAR_TO_DATE - VAR_FROM_DATE) * 24;
        
        END IF;
      END LOOP;
      CLOSE CUR_SHIFT_TIME;
    END;
    --日期自增，循环
    VAR_IN_DATE := VAR_IN_DATE + 1;
  END LOOP;
  --计算的结果如果有小数，保留两位小数
  VAR_APPLY_LENGTH := ROUND(VAR_APPLY_LENGTH, 2);

  RETURN VAR_APPLY_LENGTH;
EXCEPTION
  WHEN OTHERS THEN
    -- CONSIDER LOGGING THE ERROR AND THEN RE-RAISE
    RAISE;
END;
/

