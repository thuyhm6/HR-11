CREATE OR REPLACE PROCEDURE "ESS_WAGE_BACK_APPLICATION" (WAGE_ID_I NUMBER,
                                                      CPNY_ID_I VARCHAR2) IS
  /***************************************************************************
  费用申请个人撤销
  ***************************************************************************/
  NOWTIME   VARCHAR2(20);
  LASTTIME  VARCHAR2(20);
  NEXTTIME  VARCHAR2(20);
  STARTTIME VARCHAR2(20);
  ENDTIME   VARCHAR2(20);
  LOCK_FLAG VARCHAR2(20);
BEGIN
  IF WAGE_ID_I = 0 THEN
    RETURN;
  END IF;
  BEGIN
    SELECT TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'YYYYMM'),
           TO_CHAR(SYSDATE, 'YYYYMM'),
           TO_CHAR(ADD_MONTHS(SYSDATE, 1), 'YYYYMM')
      INTO LASTTIME, NOWTIME, NEXTTIME
      FROM DUAL;

    SELECT NVL(ROUND(AVG(DECODE(PA_LOCK_FLAG, 0, 1, 2)), 0), 0)
      INTO LOCK_FLAG
      FROM PA_PROGRESS T
     WHERE CPNY_ID = CPNY_ID_I
       AND PA_MONTH_STR = NOWTIME;
  END;

  IF LOCK_FLAG = 0 THEN
    BEGIN
      SELECT TO_CHAR(T.START_DATE, 'YYYYMM'), TO_CHAR(T.END_DATE, 'YYYYMM')
        INTO STARTTIME, ENDTIME
        FROM ESS_WAGEAPPLICATION_DETAIL T
       WHERE T.ID = WAGE_ID_I;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RETURN;
    END;
    BEGIN
      IF NOWTIME <= STARTTIME THEN
        UPDATE ESS_WAGEAPPLICATION_DETAIL L
           SET L.REALSTATE = 'N'
         WHERE L.ID = WAGE_ID_I;
      END IF;

      IF NOWTIME > STARTTIME AND NOWTIME <= ENDTIME THEN

        INSERT INTO ESS_WAGEAPPLICATION_DETAIL L
          (ID,
           CREATED_BY,
           CREATE_DATE,
           ACTIVITY,
           APPLYID,
           COSTEMP,
           TYPE,
           START_DATE,
           END_DATE,
           MONEY,
           DEMO,
           REALSTATE,
           CPNY_ID,
           TYPENAME,
           BROTHERID)
          SELECT ESS_WAGEAPPLICATION_DETAIL_SEQ.NEXTVAL,
                 CREATED_BY,
                 SYSDATE,
                 '1',
                 APPLYID,
                 COSTEMP,
                 TYPE,
                 TO_DATE(TO_CHAR(SYSDATE, 'YYYY/MM') || '/01', 'YYYY/MM/DD'),
                 END_DATE,
                 MONEY,
                 DEMO,
                 'N',
                 CPNY_ID,
                 TYPENAME,
                 WAGE_ID_I
            FROM ESS_WAGEAPPLICATION_DETAIL
           WHERE ID = WAGE_ID_I;

        UPDATE ESS_WAGEAPPLICATION_DETAIL L
           SET L.END_DATE = TO_DATE(TO_CHAR(ADD_MONTHS(SYSDATE, -1),
                                            'YYYY/MM/DD'),
                                    'YYYY/MM/DD')
         WHERE L.ID = WAGE_ID_I;
      END IF;
    END;
  END IF;

  --如果工资确认标识为1，则工资已确认
  IF LOCK_FLAG = 1 THEN
    BEGIN
      SELECT TO_CHAR(T.START_DATE, 'YYYYMM'), TO_CHAR(T.END_DATE, 'YYYYMM')
        INTO STARTTIME, ENDTIME
        FROM ESS_WAGEAPPLICATION_DETAIL T
       WHERE T.ID = WAGE_ID_I;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RETURN;
    END;
    BEGIN
      IF NOWTIME < STARTTIME THEN
        UPDATE ESS_WAGEAPPLICATION_DETAIL L
           SET L.REALSTATE = 'N'
         WHERE L.ID = WAGE_ID_I;
      END IF;

      IF NOWTIME >= STARTTIME AND NOWTIME < ENDTIME THEN

        INSERT INTO ESS_WAGEAPPLICATION_DETAIL L
          (ID,
           CREATED_BY,
           CREATE_DATE,
           ACTIVITY,
           APPLYID,
           COSTEMP,
           TYPE,
           START_DATE,
           END_DATE,
           MONEY,
           DEMO,
           REALSTATE,
           CPNY_ID,
           TYPENAME,
           BROTHERID)
          SELECT ESS_WAGEAPPLICATION_DETAIL_SEQ.NEXTVAL,
                 CREATED_BY,
                 SYSDATE,
                 '1',
                 APPLYID,
                 COSTEMP,
                 TYPE,
                 TO_DATE(TO_CHAR(ADD_MONTHS(SYSDATE, 1), 'YYYY/MM') ||
                         '/01',
                         'YYYY/MM/DD'),
                 END_DATE,
                 MONEY,
                 DEMO,
                 'N',
                 CPNY_ID,
                 TYPENAME,
                 WAGE_ID_I
            FROM ESS_WAGEAPPLICATION_DETAIL
           WHERE ID = WAGE_ID_I;

        UPDATE ESS_WAGEAPPLICATION_DETAIL L
           SET L.END_DATE = SYSDATE
         WHERE L.ID = WAGE_ID_I;
      END IF;
    END;
  END IF;
END ESS_WAGE_BACK_APPLICATION;
/

