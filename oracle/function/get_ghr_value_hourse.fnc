CREATE OR REPLACE FUNCTION "GET_GHR_VALUE_HOURSE" (IN_CPNY_ID  IN VARCHAR2,
                                         IN_PAMONTH  IN VARCHAR2,
                                         IN_PERSONID IN VARCHAR2,
                                         IN_FLAG     IN VARCHAR2) RETURN NUMBER Is
  V_RETURN NUMBER;
Begin


---FSE 获取住房个人（fse)  住房公司用  C代表工资   E 或者空代表个人
  IF  IN_FLAG = 'C' THEN
    --变动工资
    SELECT NVL(SUM(NVL(T.VARB_PAY, 0)), 0)
      INTO V_RETURN
      FROM HR_EMP_PA_INFO T
     WHERE T.PERSON_ID = IN_PERSONID
     AND T.IF_PAYMENT_RENT = IN_FLAG
     ;
   ELSIF   IN_FLAG = 'E' THEN

     --变动工资
      SELECT NVL(SUM(NVL(T.VARB_PAY, 0)), 0)
        INTO V_RETURN
        FROM HR_EMP_PA_INFO T
       WHERE T.PERSON_ID = IN_PERSONID
       AND T.IF_PAYMENT_RENT <> 'C';
  ELSE
    V_RETURN := 0;
  END IF;

  RETURN V_RETURN;
END;
/

