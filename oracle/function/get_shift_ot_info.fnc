CREATE OR REPLACE FUNCTION "GET_SHIFT_OT_INFO"(IN_PERSONID   VARCHAR2,
                                               IN_START_DATE VARCHAR2,
                                               IN_END_DATE   VARCHAR2,
                                               IN_FLAG       VARCHAR2 --1：实际出勤:  2:应出勤 3：申请加班
                                               ) RETURN NUMBER IS
  VAR_NUMBER NUMBER := 0;

  VAR_START_DATE VARCHAR(10) := TO_CHAR(SYSDATE, 'YYYY/MM/DD');
  VAR_END_DATE   VARCHAR(10) := TO_CHAR(SYSDATE, 'YYYY/MM/DD');
  /*******************************
         获取超出勤相关信息
  ********************************/
BEGIN

  IF IN_START_DATE IS NOT NULL THEN
    VAR_START_DATE := IN_START_DATE;
  END IF;

  IF IN_END_DATE IS NOT NULL THEN
    VAR_END_DATE := IN_END_DATE;
  END IF;

  BEGIN
    IF IN_FLAG = '1' THEN
      SELECT sum(A)
        INTO VAR_NUMBER
        FROM (SELECT PERSON_ID,
                     DECODE(GROUP_ID,
                            '400228',
                            '11',
                            '400229',
                            '11',
                            '400226',
                            '11',
                            '8') A,
                     8 B
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.PERSON_ID = IN_PERSONID
                 AND AR.DATE_TYPE = '1440'
                 AND AR_DATE_STR >= VAR_START_DATE
                 AND AR_DATE_STR <= VAR_END_DATE
               GROUP BY AR.PERSON_ID, AR.AR_DATE_STR, AR.GROUP_ID)
       GROUP BY PERSON_ID;
    ELSIF IN_FLAG = '2' THEN
      SELECT sum(B)
        INTO VAR_NUMBER
        FROM (SELECT PERSON_ID,
                     DECODE(GROUP_ID,
                            '400228',
                            '11',
                            '400229',
                            '11',
                            '400226',
                            '11',
                            '8') A,
                     8 B
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.PERSON_ID = IN_PERSONID
                 AND AR.DATE_TYPE = '1440'
                 AND AR_DATE_STR >= VAR_START_DATE
                 AND AR_DATE_STR <= VAR_END_DATE
               GROUP BY AR.PERSON_ID, AR.AR_DATE_STR, AR.GROUP_ID)
       GROUP BY PERSON_ID;
    ELSIF IN_FLAG = '3' THEN
      SELECT SUM(AR.QUANTITY)
        INTO VAR_NUMBER
        FROM AR_DETAIL_TSTO_APPLY AR
       WHERE AR.PERSON_ID = IN_PERSONID
         AND AR.item_no IN ('141444', '141445')
         AND AR_DATE_STR >= VAR_START_DATE
         AND AR_DATE_STR <= VAR_END_DATE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_NUMBER := 0;
  END;

  RETURN VAR_NUMBER;
END GET_SHIFT_OT_INFO;
/

