CREATE OR REPLACE FUNCTION "GET_GRADE_STEP_DAY_MONTH" (IN_CPNY_ID   IN VARCHAR2,
                                          IN_PAMONTH   IN VARCHAR2,
                                          IN_PAY_GRADE IN VARCHAR2,
                                          IN_PAY_STEP  IN VARCHAR2,
                                          IN_FLAG      IN VARCHAR2,
                                          IN_TYPE   IN VARCHAR2)
  RETURN VARCHAR2 IS
  V_RETURN VARCHAR2(10);
  /*
  IN_FLAG：BASE基本工资，BIAN变动工资，F1津贴1，F2津贴2,TYPE类型日别D/月别M工资；
  IN_TYPE : D 日别 M 月别

  BY: WANG QIANG   CREATE DATE :2014/10/23
  */
BEGIN

  BEGIN
    IF IN_FLAG = 'BASE' THEN
      --基本工资
      SELECT NVL(T.BASE_PAY, 0)
        INTO V_RETURN
        FROM PA_GRADE_HAOFENG T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PAY_GRADE = IN_PAY_GRADE
         AND T.PAY_STEP = IN_PAY_STEP
         AND T.DAY_MON = IN_TYPE
         AND IN_PAMONTH BETWEEN T.PAY_STEP_STRT_MON AND
             NVL(T.PAY_STEP_END_MON, '999912')
         AND T.USE_YN = '1'
         AND ROWNUM = 1;
    ELSIF IN_FLAG = 'BIAN' THEN
      --变动工资
      SELECT NVL(T.BIAN_PAY, 0)
        INTO V_RETURN
        FROM PA_GRADE_HAOFENG T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PAY_GRADE = IN_PAY_GRADE
         AND T.PAY_STEP = IN_PAY_STEP
         AND T.DAY_MON = IN_TYPE
         AND IN_PAMONTH BETWEEN T.PAY_STEP_STRT_MON AND
             NVL(T.PAY_STEP_END_MON, '999912')
         AND T.USE_YN = '1'
         AND ROWNUM = 1;
    ELSIF IN_FLAG = 'F1' THEN
      --津贴1
      SELECT NVL(T.QITA_PAY, 0)
        INTO V_RETURN
        FROM PA_GRADE_HAOFENG T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PAY_GRADE = IN_PAY_GRADE
         AND T.PAY_STEP = IN_PAY_STEP
         AND T.DAY_MON = IN_TYPE
         AND IN_PAMONTH BETWEEN T.PAY_STEP_STRT_MON AND
             NVL(T.PAY_STEP_END_MON, '999912')
         AND T.USE_YN = '1'
         AND ROWNUM = 1;
    ELSIF IN_FLAG = 'F2' THEN
      --津贴2
      SELECT NVL(T.FXD_ALOWN2, 0)
        INTO V_RETURN
        FROM PA_GRADE_HAOFENG T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PAY_GRADE = IN_PAY_GRADE
         AND T.PAY_STEP = IN_PAY_STEP
         AND T.DAY_MON = IN_TYPE
         AND IN_PAMONTH BETWEEN T.PAY_STEP_STRT_MON AND
             NVL(T.PAY_STEP_END_MON, '999912')
         AND T.USE_YN = '1'
         AND ROWNUM = 1;
         ELSIF IN_FLAG = 'TYPE' THEN
      --日别/月别工资
      SELECT NVL(T.DAY_MON, 0)
        INTO V_RETURN
        FROM PA_GRADE_HAOFENG T
       WHERE T.CPNY_ID = IN_CPNY_ID
         AND T.PAY_GRADE = IN_PAY_GRADE
         AND T.PAY_STEP = IN_PAY_STEP
         AND IN_PAMONTH BETWEEN T.PAY_STEP_STRT_MON AND
             NVL(T.PAY_STEP_END_MON, '999912')
         AND T.USE_YN = '1'
         AND ROWNUM = 1;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      V_RETURN := '0';
  END;

  RETURN V_RETURN;
END;
/

