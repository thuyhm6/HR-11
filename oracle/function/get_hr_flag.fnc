CREATE OR REPLACE FUNCTION "GET_HR_FLAG" (IN_CPNY_ID  IN VARCHAR2,
                                       IN_PAMONTH  IN VARCHAR2,
                                       IN_PERSONID IN VARCHAR2,
                                       IN_STAT_NO  IN VARCHAR2,
                                       IN_FLAG     NUMBER) RETURN NUMBER Is
  V_RETURN NUMBER;
Begin
  --210564：定额，210565：小数点取正,123226：N,123225：Y
  IF IN_FLAG = 1 THEN
    --  >0爱心基金支付方式为“定额”
    SELECT count(1)
      INTO V_RETURN
      FROM HR_EMP_PA_INFO T
     WHERE T.PERSON_ID = IN_PERSONID
       AND T.IF_PAYMENT_LOVE_FUND = '123225' --支付
       AND T.LOVE_FUND_PAYMENT_TYPE = '210564'; --定额
  ELSIF IN_FLAG = 2 THEN
    --  >0爱心基金支付方式为“小数点取正”
    SELECT count(1)
      INTO V_RETURN
      FROM HR_EMP_PA_INFO T
     WHERE T.PERSON_ID = IN_PERSONID
       AND T.IF_PAYMENT_LOVE_FUND = '123225' --支付
       AND T.LOVE_FUND_PAYMENT_TYPE = '210565'; --小数点取正
  ELSIF IN_FLAG = 3 THEN
    --  >0工会费支付方式为“定额”
    SELECT count(1)
      INTO V_RETURN
      FROM HR_TRADEUNION T
     WHERE T.USER_ID = IN_PERSONID
          --AND T.CPNY_ID = IN_CPNY_ID
       AND T.PAY_FLAG = '123225' --支付
       AND T.PAY_TYPE = '210564' --定额
       AND T.ACTIVITY = 1
       AND T.ADDDATE BETWEEN
           GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO) AND
           GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
  ELSIF IN_FLAG = 4 THEN
    --  >0工会费支付方式为“小数点取正”
    SELECT count(1)
      INTO V_RETURN
      FROM HR_TRADEUNION T
     WHERE T.USER_ID = IN_PERSONID
          --AND T.CPNY_ID = IN_CPNY_ID
       AND T.PAY_FLAG = '123225' --支付
       AND T.PAY_TYPE = '210565' --小数点取正
       AND T.ACTIVITY = 1
       AND T.ADDDATE BETWEEN
           GET_AR_START_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO) AND
           GET_AR_END_DATE(IN_PAMONTH, IN_CPNY_ID, IN_STAT_NO);
  ELSE
    V_RETURN := 0;
  END IF;

  RETURN V_RETURN;
END;
/

