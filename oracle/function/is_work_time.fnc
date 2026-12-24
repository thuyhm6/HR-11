CREATE OR REPLACE FUNCTION "IS_WORK_TIME" (IN_PERSON_ID    VARCHAR2,
                                        IN_CPNY_ID      VARCHAR2,
                                        LEAVE_TIME DATE) RETURN NUMBER IS
/******************************************************************************

   NAME    :    -- IS_WORK_TIME
   PURPOSE :    -- 判断日期是否在工作日内
	 Author  :    -- weizhengchen
	 CreateDate : -- 2014-12-27

******************************************************************************/
  VAR_APPLY_LENGTH      NUMBER;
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
  VAR_LOG_FLAG          NUMBER := 0;
  VAR_INT_DATE_STR      VARCHAR2(30);
  VAR_ITEM_NO           NUMBER;

  VAR_RETURN_FLAG       NUMBER := 0;

BEGIN

    --获取该员工，该天的班次号
    VAR_SHIFT_NO     := GET_AR_SHIFTNO(IN_PERSON_ID,
                                       TO_CHAR(LEAVE_TIME, 'YYYY/MM/DD'),
                                       IN_CPNY_ID);
    VAR_INT_DATE_STR := TO_CHAR(LEAVE_TIME, 'YYYY/MM/DD');

    ---循环班次时间段，计算时间长度
    DECLARE
      CURSOR CUR_SHIFT_TIME IS
        SELECT ITEM_NO,
               TO_DATE(VAR_INT_DATE_STR || ' ' ||
                         TO_CHAR(FROM_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss') FROM_TIME,

               CASE WHEN BEGIN_DAY_OFFSET = 1 AND END_DAY_OFFSET = 1 THEN
                 TO_DATE(VAR_INT_DATE_STR || ' ' ||
                         TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')
                WHEN BEGIN_DAY_OFFSET = 0 AND END_DAY_OFFSET = 0 THEN
                 TO_DATE(VAR_INT_DATE_STR || ' ' ||
                         TO_CHAR(TO_TIME, 'HH24:mi:ss'),
                         'YYYY/MM/DD HH24:mi:ss')
               WHEN BEGIN_DAY_OFFSET = 0 AND END_DAY_OFFSET = 1 THEN
                 TO_DATE(VAR_INT_DATE_STR , 'YYYY/MM/DD') + 1
               END TO_TIME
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

        IF VAR_SHIFT_FROM_TIME >= LEAVE_TIME AND VAR_SHIFT_TO_TIME <= LEAVE_TIME THEN
          VAR_RETURN_FLAG := 1;
        END IF;

        IF (VAR_TO_DATE - VAR_FROM_DATE) > 0 THEN
          --取出星期天、法定节假日
          SELECT DATATYPE
            INTO VAR_DATE_TYPE
            FROM AR_SHIFT010
           WHERE SHIFT_NO = VAR_SHIFT_NO;
        END IF;
      END LOOP;
      CLOSE CUR_SHIFT_TIME;
    END;

  RETURN VAR_APPLY_LENGTH;
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/

