CREATE OR REPLACE FUNCTION "GET_IS_SET_INFO" (IN_CPNY_ID     IN VARCHAR2,
                                           IN_PAY_AREA_CD IN VARCHAR2,
                                           IN_INSRAREA_ID IN VARCHAR2,
                                           IN_INSURE_ID   IN VARCHAR2,
                                           IN_FLAG        IN VARCHAR2)
  RETURN NUMBER IS
  V_RETURN NUMBER;
BEGIN

  BEGIN
    IF IN_CPNY_ID = 'LGECH' THEN
      --比例
      IF IN_FLAG = 'R' THEN
        SELECT T.INSURE_RATE
          INTO V_RETURN
          FROM IS_SETUP_INFO T
         WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.PAY_AREA_CD = IN_PAY_AREA_CD
           AND T.INSRAREA_ID = IN_INSRAREA_ID
           AND T.INSURE_ID = IN_INSURE_ID
           AND T.ACTIVITY = 1;
        --数值
      ELSIF IN_FLAG = 'V' THEN
        SELECT T.INSURE_VALUE
          INTO V_RETURN
          FROM IS_SETUP_INFO T
         WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.PAY_AREA_CD = IN_PAY_AREA_CD
           AND T.INSRAREA_ID = IN_INSRAREA_ID
           AND T.INSURE_ID = IN_INSURE_ID
           AND T.ACTIVITY = 1;
      END IF;
    ELSE
      --比例
      IF IN_FLAG = 'R' THEN
        SELECT T.INSURE_RATE
          INTO V_RETURN
          FROM IS_SETUP_INFO T
         WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.INSRAREA_ID = IN_INSRAREA_ID
           AND T.INSURE_ID = IN_INSURE_ID
           AND T.ACTIVITY = 1;
        --数值
      ELSIF IN_FLAG = 'V' THEN
        SELECT T.INSURE_VALUE
          INTO V_RETURN
          FROM IS_SETUP_INFO T
         WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.INSRAREA_ID = IN_INSRAREA_ID
           AND T.INSURE_ID = IN_INSURE_ID
           AND T.ACTIVITY = 1;
      END IF;
    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := 0;
  END;

  V_RETURN := NVL(V_RETURN, 0);
  RETURN V_RETURN;
END;
/

