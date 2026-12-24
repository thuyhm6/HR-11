CREATE OR REPLACE PROCEDURE "SY_SYNC_EMP_MAPPING" (IN_FLAG VARCHAR2, --1,年假 2,调休
                                                  IN_NO   VARCHAR2) IS

  V_NEW_PERSON_ID VARCHAR2(50);
  V_OLD_PERSON_ID VARCHAR2(50);
  V_CPNY_ID       VARCHAR2(10);
  V_LEAVE         NUMBER := 0;
  V_CNT_NEW       NUMBER := 0;
  V_CNT_OLD       NUMBER := 0;
  V_YEAR          VARCHAR2(10);
  V_SYNC_VAC      VARCHAR2(10);
  V_SYNC_TX       VARCHAR2(10);

BEGIN

  SELECT NEW_PERSON_ID, OLD_PERSON_ID, CPNY_ID,SYNC_VAC,SYNC_TX
    INTO V_NEW_PERSON_ID, V_OLD_PERSON_ID, V_CPNY_ID,V_SYNC_VAC,V_SYNC_TX
    FROM HR_EMP_MAPPING
   WHERE NO = IN_NO;

   IF (V_SYNC_VAC = 1 AND IN_FLAG = 1) OR (V_SYNC_TX = 1 AND IN_FLAG = 2) THEN
     RETURN;
   END IF;

  SELECT GET_AR_CURRENT_YEAR(V_OLD_PERSON_ID, V_CPNY_ID)
    INTO V_YEAR
    FROM DUAL;
  --2，调休； 1，年假
  IF IN_FLAG = 2 THEN
    --同步完更新标示
    UPDATE HR_EMP_MAPPING SET SYNC_TX = 1 WHERE NO = IN_NO;
    SELECT AR_GET_TX(V_YEAR, V_OLD_PERSON_ID, V_CPNY_ID, 'TOTAL', '') * 8 -
           AR_GET_TX(V_YEAR, V_OLD_PERSON_ID, V_CPNY_ID, 'USE', '') * 8
      INTO V_LEAVE
      FROM DUAL;
    --同步调休信息
    MERGE INTO ESS_TIAOXIU_HOUR T1
    USING (SELECT V_NEW_PERSON_ID PERSON_ID FROM DUAL) T2
    ON (T1.PERSON_ID = T2.PERSON_ID)
    WHEN MATCHED THEN
      UPDATE SET T1.LEAVE_TIAOXIU = T1.LEAVE_TIAOXIU + V_LEAVE
    WHEN NOT MATCHED THEN
      INSERT VALUES (V_CPNY_ID, '', V_LEAVE, NULL, NULL, V_NEW_PERSON_ID,NULL);
    --更新PERSON_ID
    UPDATE ESS_TIAOXIU_HOUR
       SET EMPID =
           (SELECT EMPID FROM HR_EMPLOYEE WHERE PERSON_ID = V_NEW_PERSON_ID)
     WHERE PERSON_ID = V_NEW_PERSON_ID;
  ELSE
    --获取已使用年假
    SELECT AR_USE_VACATION_NEW(V_YEAR,V_OLD_PERSON_ID,V_CPNY_ID,'')/8
      INTO V_LEAVE
      FROM DUAL;
    --法定年假处理
    SELECT COUNT(1)
      INTO V_CNT_NEW
      FROM AR_VAC_EMP
     WHERE PERSON_ID = V_NEW_PERSON_ID
       AND VAC_TP = 2637
       AND VAC_ID = V_YEAR;
    SELECT COUNT(1)
      INTO V_CNT_OLD
      FROM AR_VAC_EMP
     WHERE PERSON_ID = V_OLD_PERSON_ID
       AND VAC_TP = 2637
       AND VAC_ID = V_YEAR;
    IF V_CNT_OLD > 0 THEN
      IF V_CNT_NEW > 0 THEN
        UPDATE AR_VAC_EMP A
           SET (TOT_VAC_CNT,
                LAST_YEAR_VAC,
                ADD_VAC,
                NEXT_VAC,
                USE_VAC_CNT,
                LIQUIDATION,
                DEL_VAC,
                LIQUIDATION_LAST,
                LEAVE_TOTAL,
                UPDATE_DATE,
                UPDATED_BY,
                VAC_ADJUST_CNT,
                LAST_VAC_TOTAL) =
               (SELECT TOT_VAC_CNT,
                       LAST_YEAR_VAC,
                       ADD_VAC,
                       NEXT_VAC,
                       USE_VAC_CNT,
                       LIQUIDATION,
                       A.DEL_VAC + B.DEL_VAC + V_LEAVE,
                       LIQUIDATION_LAST,
                       LEAVE_TOTAL,
                       UPDATE_DATE,
                       UPDATED_BY,
                       VAC_ADJUST_CNT,
                       LAST_VAC_TOTAL
                  FROM AR_VAC_EMP B
                 WHERE PERSON_ID = V_OLD_PERSON_ID
                   AND VAC_TP = 2637
                   AND VAC_ID = V_YEAR)
         WHERE PERSON_ID = V_NEW_PERSON_ID
           AND VAC_TP = 2637
           AND VAC_ID = V_YEAR;
      ELSE
        INSERT INTO AR_VAC_EMP
          (VACATION_NO,
           PERSON_ID,
           CPNY_ID,
           VAC_TP,
           VAC_ID,
           STRT_DATE,
           END_DATE,
           TOT_VAC_CNT,
           LAST_YEAR_VAC,
           ADD_VAC,
           NEXT_VAC,
           ITEMNO,
           USE_VAC_CNT,
           LIQUIDATION,
           DEL_VAC,
           LIQUIDATION_LAST,
           LEAVE_TOTAL,
           CREATE_DATE,
           CREATED_BY,
           ACTIVITY,
           VAC_ADJUST_CNT,
           LAST_VAC_TOTAL)
          (SELECT AR_VACATION_SEQ.NEXTVAL,
                  V_NEW_PERSON_ID,
                  CPNY_ID,
                  VAC_TP,
                  VAC_ID,
                  STRT_DATE,
                  END_DATE,
                  TOT_VAC_CNT,
                  LAST_YEAR_VAC,
                  ADD_VAC,
                  NEXT_VAC,
                  ITEMNO,
                  USE_VAC_CNT,
                  LIQUIDATION,
                  DEL_VAC + V_LEAVE,
                  LIQUIDATION_LAST,
                  LEAVE_TOTAL,
                  CREATE_DATE,
                  CREATED_BY,
                  ACTIVITY,
                  VAC_ADJUST_CNT,
                  LAST_VAC_TOTAL
             FROM AR_VAC_EMP
            WHERE PERSON_ID = V_OLD_PERSON_ID
              AND VAC_TP = 2637
              AND VAC_ID = V_YEAR);
      END IF;
    END IF;


    --福利年假处理
    SELECT COUNT(1)
      INTO V_CNT_NEW
      FROM AR_VAC_EMP
     WHERE PERSON_ID = V_NEW_PERSON_ID
       AND VAC_TP = 2648
       AND VAC_ID = V_YEAR;
    SELECT COUNT(1)
      INTO V_CNT_OLD
      FROM AR_VAC_EMP
     WHERE PERSON_ID = V_OLD_PERSON_ID
       AND VAC_TP = 2648
       AND VAC_ID = V_YEAR;
    IF V_CNT_OLD > 0 THEN
      IF V_CNT_NEW > 0 THEN
        UPDATE AR_VAC_EMP A
           SET (TOT_VAC_CNT,
                LAST_YEAR_VAC,
                ADD_VAC,
                NEXT_VAC,
                USE_VAC_CNT,
                LIQUIDATION,
                DEL_VAC,
                LIQUIDATION_LAST,
                LEAVE_TOTAL,
                UPDATE_DATE,
                UPDATED_BY,
                VAC_ADJUST_CNT,
                LAST_VAC_TOTAL) =
               (SELECT TOT_VAC_CNT,
                       LAST_YEAR_VAC,
                       A.ADD_VAC + B.ADD_VAC,
                       NEXT_VAC,
                       USE_VAC_CNT,
                       LIQUIDATION,
                       A.DEL_VAC + B.DEL_VAC,
                       LIQUIDATION_LAST,
                       LEAVE_TOTAL,
                       UPDATE_DATE,
                       UPDATED_BY,
                       VAC_ADJUST_CNT,
                       LAST_VAC_TOTAL
                  FROM AR_VAC_EMP B
                 WHERE PERSON_ID = V_OLD_PERSON_ID
                   AND VAC_TP = 2648
                   AND VAC_ID = V_YEAR)
         WHERE PERSON_ID = V_NEW_PERSON_ID
           AND VAC_TP = 2648
           AND VAC_ID = V_YEAR;
      ELSE
        INSERT INTO AR_VAC_EMP
          (VACATION_NO,
           PERSON_ID,
           CPNY_ID,
           VAC_TP,
           VAC_ID,
           STRT_DATE,
           END_DATE,
           TOT_VAC_CNT,
           LAST_YEAR_VAC,
           ADD_VAC,
           NEXT_VAC,
           ITEMNO,
           USE_VAC_CNT,
           LIQUIDATION,
           DEL_VAC,
           LIQUIDATION_LAST,
           LEAVE_TOTAL,
           CREATE_DATE,
           CREATED_BY,
           ACTIVITY,
           VAC_ADJUST_CNT,
           LAST_VAC_TOTAL)
          (SELECT AR_VACATION_SEQ.NEXTVAL,
                  V_NEW_PERSON_ID,
                  CPNY_ID,
                  VAC_TP,
                  VAC_ID,
                  STRT_DATE,
                  END_DATE,
                  TOT_VAC_CNT,
                  LAST_YEAR_VAC,
                  ADD_VAC,
                  NEXT_VAC,
                  ITEMNO,
                  USE_VAC_CNT,
                  LIQUIDATION,
                  DEL_VAC,
                  LIQUIDATION_LAST,
                  LEAVE_TOTAL,
                  CREATE_DATE,
                  CREATED_BY,
                  ACTIVITY,
                  VAC_ADJUST_CNT,
                  LAST_VAC_TOTAL
             FROM AR_VAC_EMP
            WHERE PERSON_ID = V_OLD_PERSON_ID
              AND VAC_TP = 2648
              AND VAC_ID = V_YEAR);
      END IF;
    END IF;

    --同步年假基准日期
    UPDATE HR_EMPLOYEE HR
       SET HR.YY_VAC_STD_DATE =
           (SELECT YY_VAC_STD_DATE
              FROM HR_EMPLOYEE
             WHERE PERSON_ID = V_OLD_PERSON_ID)
     WHERE PERSON_ID = V_NEW_PERSON_ID;
    --同步完更新标示
    UPDATE HR_EMP_MAPPING SET SYNC_VAC = 1 WHERE NO = IN_NO;
  END IF;

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(SQLCODE ||
               '--SY_SYNC_EMP_MAPPING--' ||
               SQLERRM);
    ROLLBACK;
END SY_SYNC_EMP_MAPPING;
/

