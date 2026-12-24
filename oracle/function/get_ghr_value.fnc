CREATE OR REPLACE FUNCTION "GET_GHR_VALUE" (IN_CPNY_ID  IN VARCHAR2,
                                         IN_PAMONTH  IN VARCHAR2,
                                         IN_PERSONID IN VARCHAR2,
                                         IN_FLAG     NUMBER) RETURN NUMBER Is
  V_RETURN NUMBER;
Begin
  IF IN_FLAG = 1 THEN
    --基本工资
    SELECT NVL(SUM(NVL(T.BASE_PAY, 0)), 0)
      INTO V_RETURN
      FROM HR_EMP_PA_INFO T
     WHERE T.PERSON_ID = IN_PERSONID;
  ELSIF IN_FLAG = 2 THEN
    --变动工资
    SELECT NVL(SUM(NVL(T.VARB_PAY, 0)), 0)
      INTO V_RETURN
      FROM HR_EMP_PA_INFO T
     WHERE T.PERSON_ID = IN_PERSONID;
  ELSIF IN_FLAG = 3 THEN
    --资格证津贴
    SELECT NVL(SUM(NVL(LICENSE_ALLOWANCE, 0)), 0)
      INTO V_RETURN
      FROM (SELECT T.LICENSE_ALLOWANCE
              FROM hr_allowance T
             WHERE T.PERSON_ID = IN_PERSONID
               AND T.ACTIVITY = 1
            /* 参照老系统逻辑：不做时间限制，只取最后一条
            AND T.CHANGE_DATE <=
                get_ar_end_date(IN_PAMONTH,
                                IN_CPNY_ID,
                                GET_AR_STATNO(IN_PERSONID, IN_CPNY_ID))
                                */
             ORDER BY T.CHANGE_DATE DESC)
     WHERE ROWNUM = 1;
  ELSE
    V_RETURN := 0;
  END IF;

  RETURN V_RETURN;
END;
/

