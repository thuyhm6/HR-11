CREATE OR REPLACE FUNCTION GET_AR_LEAVE_LENGTH(IN_PERSON_ID    VARCHAR2,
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
  VAR_IN_DATE           DATE;
  VAR_INT_DATE_STR      VARCHAR2(30);
  VAR_ITEM_NO           NUMBER;
  VAR_POST_FAMILY       VARCHAR2(30); --??
  VAR_DATE_TYPE         VARCHAR2(30); --????????????
  VAR_DATE_TYPE_TEMP    VARCHAR2(30); --???????
  VAR_TEMP_NUM          NUMBER := 0;
  VAR_HAFT_WORK_HOURS   NUMBER := 4;

BEGIN

  /*SELECT POST_FAMILY
    INTO VAR_POST_FAMILY
    FROM HR_EMP_HISTORY_STATUS
   WHERE PERSON_ID = IN_PERSON_ID
     AND DATE_STR = TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD');*/

  --???????????
  IF GET_AR_SHIFTNO(IN_PERSON_ID,TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD'),IN_CPNY_ID) IN ('90000463','90000465') THEN
    VAR_HAFT_WORK_HOURS := 3.5;
  END IF;

  --????????????
  BEGIN
    SELECT DISTINCT AIP.DATE_TYPE
      INTO VAR_DATE_TYPE
      FROM AR_ITEM_PARAM AIP
     WHERE AIP.CPNY_ID = IN_CPNY_ID
       AND AIP.APPLY_TYPE = APPLY_TYPE_CODE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATE_TYPE := '1440';
    WHEN OTHERS THEN
      VAR_DATE_TYPE := '1440';
  END;

  VAR_APPLY_LENGTH := 0;
  --leave apply start date
  VAR_LEAVE_FROM_TIME := LEAVE_FROM_TIME;
  --leave apply end date
  VAR_LEAVE_TO_TIME := LEAVE_TO_TIME;

  VAR_IN_DATE := VAR_LEAVE_FROM_TIME;
  --?????????
  WHILE VAR_LEAVE_TO_TIME >= VAR_IN_DATE - 1 / 24 LOOP
  
    VAR_INT_DATE_STR := GET_AR_DAY(IN_PERSON_ID,
                                   TO_CHAR(VAR_IN_DATE, 'YYYY/MM/DD'),
                                   IN_CPNY_ID,
                                   TO_CHAR(VAR_IN_DATE,
                                           'YYYY/MM/DD HH24:MI:SS'),
                                   0);
  
    --?????,??????
    VAR_SHIFT_NO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                   VAR_INT_DATE_STR,
                                   IN_CPNY_ID);
  
    --2013-12-12 lufeng ??--??????????
    SELECT NVL(DEDUCT_TIME, 0)
      INTO VAR_SHIFT_DEDUCT_TIME
      FROM AR_SHIFT010
     WHERE SHIFT_NO = VAR_SHIFT_NO;
  
    ---???????,??????
    DECLARE
      CURSOR CUR_SHIFT_TIME IS
        SELECT ITEM_NO,
               BEGIN_DAY_OFFSET -- ???????????:??,??,??
               + TO_DATE(VAR_INT_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss') FROM_TIME,
               END_DAY_OFFSET -- ???????????:??,??,??
               + TO_DATE(VAR_INT_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss') TO_TIME
          FROM AR_SHIFT020
         WHERE SHIFT_NO = VAR_SHIFT_NO
         ORDER BY BEGIN_DAY_OFFSET, FROM_TIME;
      SHIFT_TIME_ROW CUR_SHIFT_TIME%ROWTYPE;
    BEGIN
      
      VAR_TEMP_NUM := 0;    --清零临时计数变量
      
      /*???? ???????????*/
      OPEN CUR_SHIFT_TIME;
      LOOP
        FETCH CUR_SHIFT_TIME
          INTO SHIFT_TIME_ROW;
        EXIT WHEN CUR_SHIFT_TIME%NOTFOUND;
        VAR_SHIFT_FROM_TIME := SHIFT_TIME_ROW.FROM_TIME;
        VAR_SHIFT_TO_TIME   := SHIFT_TIME_ROW.TO_TIME;
        VAR_ITEM_NO         := SHIFT_TIME_ROW.ITEM_NO;
        
        VAR_TEMP_NUM := VAR_TEMP_NUM + 1;
        
        IF VAR_SHIFT_FROM_TIME >= VAR_LEAVE_FROM_TIME THEN
          VAR_FROM_DATE := VAR_SHIFT_FROM_TIME;
        ELSE
          VAR_FROM_DATE := VAR_LEAVE_FROM_TIME;
        END IF;
      
        IF VAR_SHIFT_TO_TIME <= VAR_LEAVE_TO_TIME THEN
          VAR_TO_DATE := VAR_SHIFT_TO_TIME;
        ELSE
          VAR_TO_DATE := VAR_LEAVE_TO_TIME;
        END IF;
        /*IF (VAR_TO_DATE - VAR_FROM_DATE) > 0 THEN
        
          -- ??,???????
          VAR_APPLY_LENGTH := VAR_APPLY_LENGTH +
                              (VAR_TO_DATE - VAR_FROM_DATE) * 24;
        END IF;*/
        -- ??,???????
        IF (VAR_TO_DATE - VAR_FROM_DATE) > 0 THEN
          --?????????
          /*SELECT AC.TYPEID INTO VAR_DATE_TYPE_TEMP
           FROM AR_CALENDER AC
          WHERE AC.CPNY_ID = IN_CPNY_ID
            AND AC.DDATE_STR = TO_CHAR(VAR_IN_DATE,'YYYY/MM/DD');*/
        
          VAR_DATE_TYPE_TEMP := GET_AR_DATETYPE(IN_PERSON_ID,
                                                VAR_INT_DATE_STR,
                                                IN_CPNY_ID);
          --如果当天的日期类型在该假别的有效日期类型范围内 则累计时长
          IF VAR_DATE_TYPE LIKE '%' || VAR_DATE_TYPE_TEMP || '%' THEN
            --如果是周末或者节假日则直接加8小时
            IF VAR_DATE_TYPE_TEMP IN ('1441', '1442') THEN
              IF VAR_TEMP_NUM = 1 THEN --周末或者节假日，多条班次也只加一次
                VAR_APPLY_LENGTH := VAR_APPLY_LENGTH + 8;
              END IF;
            ELSE
              
              IF (VAR_TO_DATE - VAR_FROM_DATE) * 24 >= 4 AND (VAR_TO_DATE - VAR_FROM_DATE) * 24 < 8 THEN 
                   VAR_APPLY_LENGTH := VAR_APPLY_LENGTH + 4;
                 ELSE 
              VAR_APPLY_LENGTH := VAR_APPLY_LENGTH + (VAR_TO_DATE - VAR_FROM_DATE) * 24;
              END IF;
            END IF;
          END IF;
        END IF;
      END LOOP;
      CLOSE CUR_SHIFT_TIME;
    END;
    --????,??
    VAR_IN_DATE := VAR_IN_DATE + 1;
    DBMS_OUTPUT.PUT_LINE('VAR_TO_DATE - ' || TO_CHAR(VAR_TO_DATE, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('VAR_FROM_DATE - ' || TO_CHAR(VAR_FROM_DATE, 'YYYY-MM-DD HH24:MI:SS'));
  END LOOP;
  --??????????,??????
  VAR_APPLY_LENGTH := ROUND(VAR_APPLY_LENGTH, 2);
  DBMS_OUTPUT.PUT_LINE('VAR_APPLY_LENGTH - ' || VAR_APPLY_LENGTH);

  RETURN VAR_APPLY_LENGTH;
EXCEPTION
  WHEN OTHERS THEN
    -- CONSIDER LOGGING THE ERROR AND THEN RE-RAISE
    RAISE;
END;
/

