create or replace procedure PR_CLEAN_AR_TX_LGEH N_TEST (IN_PERSON_ID VARCHAR2) is
    VAR_CLEAN_DATE  VARCHAR(20) := TO_CHAR(SYSDATE, 'YYYY.MM.DD');
    VAR_CURRENT_USE NUMBER := 0; --当月已使用
    VAR_LEAVE       NUMBER := 0;
    VAR_FALG        VARCHAR(20);
    
BEGIN
       --插入倒休记录
   PKG_AR_TX.PR_GENERATION_AR_TX;
   SELECT MAX(1)
     INTO VAR_FALG
     FROM AR_TX_EMP T1
    WHERE (t1.update_date is null
       or to_char(t1.update_date, 'yyyymm') <> to_char(sysdate, 'yyyymm'))
       AND PERSON_ID = IN_PERSON_ID
       AND AR_MONTH = TO_CHAR(SYSDATE,'YYYYMM');
   
   IF VAR_FALG = '1' THEN 
                --月初更新上月调休使用情况
      UPDATE AR_TX_EMP TX
           SET TX.TOTAL_TX = pkg_ar_tx.AR_GET_TX_TOTAL(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE,
                                                                        -1),
                                                             TX.CPNY_ID),
                                             TX.CPNY_ID,
                                             TX.PERSON_ID),
               TX.LEAVE_TX   = pkg_ar_tx.AR_GET_TX_TOTAL(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE,
                                                                      -1),
                                                           TX.CPNY_ID),
                                           TX.CPNY_ID,
                                           TX.PERSON_ID),
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1), TX.CPNY_ID)
           AND TX.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ') AND PERSON_ID = IN_PERSON_ID;
           
      
             --更新过期的调休月的剩余及清算
        MERGE INTO AR_TX_EMP T1
        USING (SELECT PERSON_ID, pkg_ar_tx.AR_GET_TX_USE(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1),
                                                           AR.CPNY_ID),
                                           AR.CPNY_ID,
                                           AR.PERSON_ID) TIAOXIU_HOURS, CPNY_ID, EMPID
                 FROM HR_EMPLOYEE AR
                WHERE  pkg_ar_tx.AR_GET_TX_USE(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1),
                                                           AR.CPNY_ID) ,  AR.CPNY_ID, AR.PERSON_ID)  > 0  AND PERSON_ID = IN_PERSON_ID) T2
        ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(SYSDATE, -3), 'YYYYMM'))--chenchao
        WHEN MATCHED THEN  
          UPDATE
             SET T1.USE_TX   = T1.USE_TX + T2.TIAOXIU_HOURS,  
                 T1.LEAVE_TX = T1.LEAVE_TX - T2.TIAOXIU_HOURS,
                 T1.UPDATE_DATE = SYSDATE
        WHEN NOT MATCHED THEN
          INSERT
            (SEQ,
             CPNY_ID,
             EMPID,
             PERSON_ID,
             AR_MONTH,
             TOTAL_TX,
             USE_TX,
             LEAVE_TX)
          VALUES
            (AR_EMP_TX_SEQ.NEXTVAL,
             T2.CPNY_ID,
             T2.EMPID,
             T2.PERSON_ID,
             TO_CHAR(ADD_MONTHS(SYSDATE, -3), 'YYYYMM'),
             0,
             T2.TIAOXIU_HOURS,
             0 - T2.TIAOXIU_HOURS);
         --更新负数到下个月已使用
        MERGE INTO AR_TX_EMP T1
        USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                 FROM AR_TX_EMP AR
                WHERE AR.AR_MONTH =
                      TO_CHAR(ADD_MONTHS(SYSDATE, -3),
                              'YYYYMM')
                  AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                  AND AR.LEAVE_TX < 0) T2
        ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM'))
        WHEN MATCHED THEN
          UPDATE
             SET T1.USE_TX   = T1.USE_TX - T2.LEAVE_TX, 
                 T1.LEAVE_TX = T1.LEAVE_TX + T2.LEAVE_TX,
                 T1.UPDATE_DATE = SYSDATE
        WHEN NOT MATCHED THEN
          INSERT
            (SEQ,
             CPNY_ID,
             EMPID,
             PERSON_ID,
             AR_MONTH,
             TOTAL_TX,
             USE_TX,
             LEAVE_TX)
          VALUES
            (AR_EMP_TX_SEQ.NEXTVAL,
             T2.CPNY_ID,
             T2.EMPID,
             T2.PERSON_ID,
             TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM'),
             0,
             0 - T2.LEAVE_TX,
             T2.LEAVE_TX);
             
             
            --更新负数到下个月已使用,更新上个月的，即 刚结束的这个月，chenchao
        MERGE INTO AR_TX_EMP T1
        USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                 FROM AR_TX_EMP AR
                WHERE AR.AR_MONTH =
                      TO_CHAR(ADD_MONTHS(SYSDATE, -2),
                              'YYYYMM')
                  AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID
                  AND AR.LEAVE_TX < 0) T2 
        ON (T1.PERSON_ID = T2.PERSON_ID AND T1.AR_MONTH = TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'YYYYMM'))
        WHEN MATCHED THEN
          UPDATE
             SET T1.USE_TX   = T1.USE_TX - T2.LEAVE_TX, 
                 T1.LEAVE_TX = T1.LEAVE_TX + T2.LEAVE_TX,
                 T1.UPDATE_DATE = SYSDATE
        WHEN NOT MATCHED THEN
          INSERT
            (SEQ,
             CPNY_ID,
             EMPID,
             PERSON_ID,
             AR_MONTH,
             TOTAL_TX,
             USE_TX,
             LEAVE_TX)
          VALUES
            (AR_EMP_TX_SEQ.NEXTVAL,
             T2.CPNY_ID,
             T2.EMPID,
             T2.PERSON_ID,
             TO_CHAR(ADD_MONTHS(SYSDATE, -1), 'YYYYMM'),
             0,
             0 - T2.LEAVE_TX,
             T2.LEAVE_TX);   
             
         --更新清除调休数
        UPDATE AR_TX_EMP TX
           SET TX.CLEAN_TX = CASE   
                               WHEN TX.LEAVE_TX >= 0 THEN
                                TX.LEAVE_TX
                               ELSE
                                0
                             END,
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               TO_CHAR(ADD_MONTHS(SYSDATE, -3), 'YYYYMM')
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;
        --更新剩余调休数
        UPDATE AR_TX_EMP TX
           SET TX.LEAVE_TX = CASE
                               WHEN TX.LEAVE_TX >= 0 THEN
                                TX.LEAVE_TX
                               ELSE
                                0
                             END,
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               TO_CHAR(ADD_MONTHS(SYSDATE, -3), 'YYYYMM')
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
            
            --更新使用调休数
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX = CASE
                               WHEN TX.USE_TX >= TX.TOTAL_TX THEN
                                TX.TOTAL_TX
                               ELSE
                                 TX.USE_TX
                             END,
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               TO_CHAR(ADD_MONTHS(SYSDATE, -3), 'YYYYMM')
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
           
    ---------------------------更新清除调休数,ADD_MONTHS(SYSDATE, -2),chenchao
        --更新剩余调休数,ADD_MONTHS(SYSDATE, -2),chenchao
        UPDATE AR_TX_EMP TX
           SET TX.LEAVE_TX = CASE
                               WHEN TX.LEAVE_TX >= 0 THEN
                                TX.LEAVE_TX
                               ELSE
                                0
                             END,
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM')
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
            
            --更新使用调休数,ADD_MONTHS(SYSDATE, -2),chenchao
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX = CASE
                               WHEN TX.USE_TX >= TX.TOTAL_TX THEN
                                TX.TOTAL_TX
                               ELSE
                                 TX.USE_TX
                             END,
               TX.UPDATE_DATE = SYSDATE
         WHERE TX.AR_MONTH =
               TO_CHAR(ADD_MONTHS(SYSDATE, -2), 'YYYYMM')
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  AND PERSON_ID = IN_PERSON_ID;  
           
    ------------------------------------------------------------------------------------------------------       
        COMMIT;
  END IF;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_CLEAN_AR_TX_TSTO -- ' ||
                           SQLERRM);
end PR_CLEAN_AR_TX_LGEHN_TEST;
/

