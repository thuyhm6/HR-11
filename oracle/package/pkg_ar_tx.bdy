CREATE OR REPLACE PACKAGE BODY "PKG_AR_TX" IS
  /******************************************************************************
     NAME:       PKG_AR_TX
     PURPOSE:    调休相关处理，查询，清算
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-10-28    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /*******************************
         获取调休情况
  ********************************/
  FUNCTION AR_GET_TX(IN_MONTH    VARCHAR2,
                     IN_CPNYID   VARCHAR2,
                     IN_PERSONID VARCHAR2,
                     IN_FLAG     VARCHAR2 --TOTAL:总天数 USE:已使用 LEAVE:剩余
                     ) RETURN NUMBER IS
    VAR_NUMBER        NUMBER(4, 2) := 0;
    VAR_ADJUST_TX     NUMBER(4, 2) := 0;
    VAR_MONTH         VARCHAR(20);
    VAR_CURRENT_MONTH VARCHAR(20) := TO_CHAR(SYSDATE, 'YYYYMM');
  BEGIN
  
    IF IN_MONTH IS NOT NULL THEN
      VAR_MONTH := IN_MONTH;
    ELSE
      VAR_MONTH := VAR_CURRENT_MONTH;
    END IF;
  
    BEGIN
      --审批中个数
      IF IN_FLAG = 'USE' THEN
        IF VAR_MONTH = VAR_CURRENT_MONTH THEN
          SELECT AR_GET_TX_USE(VAR_MONTH, IN_CPNYID, IN_PERSONID)
            INTO VAR_NUMBER
            FROM DUAL;
        ELSE
          SELECT AR_GET_TX_USE_LAST_MONTH(VAR_MONTH, IN_CPNYID, IN_PERSONID)
            INTO VAR_NUMBER
            FROM DUAL;
        END IF;
      ELSIF IN_FLAG = 'LEAVE' THEN
        IF VAR_MONTH = VAR_CURRENT_MONTH THEN
          SELECT AR_GET_TX_USE(VAR_MONTH, IN_CPNYID, IN_PERSONID)
            INTO VAR_NUMBER
            FROM DUAL;
        ELSE
          SELECT AR_GET_TX_USE_LAST_MONTH(VAR_MONTH, IN_CPNYID, IN_PERSONID)
            INTO VAR_NUMBER
            FROM DUAL;
        END IF;
      ELSE
        IF VAR_MONTH = VAR_CURRENT_MONTH THEN
          --已确认个数
          SELECT AR_GET_TX_TOTAL(VAR_MONTH, IN_CPNYID, IN_PERSONID)
            INTO VAR_NUMBER
            FROM DUAL;
          --调整的调休数
          SELECT NVL(SUM(TX.ADJUST_TX), 0)
            INTO VAR_ADJUST_TX
            FROM AR_TX_EMP TX
           WHERE TX.PERSON_ID = IN_PERSONID
             AND TX.AR_MONTH = VAR_MONTH;
          VAR_NUMBER := VAR_NUMBER + VAR_ADJUST_TX;
        ELSE
          --以前月的调休，直接从调休表中读取即可
          SELECT NVL(SUM(TX.ADJUST_TX + TX.TOTAL_TX), 0)
            INTO VAR_ADJUST_TX
            FROM AR_TX_EMP TX
           WHERE TX.PERSON_ID = IN_PERSONID
             AND TX.AR_MONTH = VAR_MONTH;
        
          VAR_NUMBER := VAR_ADJUST_TX;
        END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_NUMBER := 0;
    END;
  
    RETURN VAR_NUMBER;
  
  END AR_GET_TX;

  /*******************************
         获取调休总数
  ********************************/
  FUNCTION AR_GET_TX_TOTAL(IN_MONTH    VARCHAR2,
                           IN_CPNYID   VARCHAR2,
                           IN_PERSONID VARCHAR2) RETURN NUMBER IS
    VAR_ADJUST_TX  NUMBER(4, 2) := 0;
    VAR_NUMBER     NUMBER(4, 2) := 0;
    VAR_END_DATE   VARCHAR(30) := TO_CHAR(LAST_DAY(TO_DATE(NVL(IN_MONTH,
                                                               TO_CHAR(SYSDATE,
                                                                       'YYYYMM')),
                                                           'YYYYMM')),
                                          'YYYY/MM/DD');
    VAR_START_DATE VARCHAR(30) := SUBSTR(NVL(IN_MONTH,
                                             TO_CHAR(SYSDATE, 'YYYYMM')),
                                         0,
                                         4) || '/' ||
                                  SUBSTR(NVL(IN_MONTH,
                                             TO_CHAR(SYSDATE, 'YYYYMM')),
                                         5,
                                         2) || '/' || '01';
  BEGIN
  
    BEGIN
      IF IN_CPNYID IN ('HTSV', 'HAE', 'SPC_DL') THEN
        --已确认个数
        EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
                  FROM AR_DETAIL_' || IN_CPNYID || ' A
                 WHERE A.ITEM_NO IN ( ''14015981'' ,''141452'',''14016214'',''14016213'',''80000249'',''8000050'')
                   AND A.PERSON_ID = ''' ||
                          IN_PERSONID || ''''
          INTO VAR_NUMBER;
      
        SELECT nvl(SUM(ADJUST_TX), 0)
          INTO VAR_ADJUST_TX
          FROM AR_TX_EMP
         WHERE PERSON_ID = IN_PERSONID;
      ELSE
        --已确认个数
        EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
                  FROM AR_DETAIL_' || IN_CPNYID || ' A
                 WHERE A.AR_DATE_STR BETWEEN ''' ||
                          VAR_START_DATE || ''' AND ''' || VAR_END_DATE || '''
                   AND A.ITEM_NO IN ( ''14015981'' ,''141452'',''14016214'',''14016213'',''80000249'',''8000050'')
                   AND A.PERSON_ID = ''' ||
                          IN_PERSONID || ''''
          INTO VAR_NUMBER;
      
        SELECT nvl(SUM(ADJUST_TX), 0)
          INTO VAR_ADJUST_TX
          FROM AR_TX_EMP
         WHERE PERSON_ID = IN_PERSONID
           AND REPLACE(VALID_DATE, '.', '/') BETWEEN VAR_START_DATE AND
               VAR_END_DATE;
      
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_ADJUST_TX := 0;
    END;
    VAR_ADJUST_TX := VAR_ADJUST_TX + VAR_NUMBER;
    RETURN VAR_ADJUST_TX;
  
  END AR_GET_TX_TOTAL;

  /*******************************
    获取调休情况已使用
  ********************************/
  FUNCTION AR_GET_TX_USE(IN_MONTH    VARCHAR2,
                         IN_CPNYID   VARCHAR2,
                         IN_PERSONID VARCHAR2) RETURN NUMBER IS
  
    VAR_NUMBER     NUMBER(4, 2) := 0;
    VAR_NUMBER2    NUMBER(4, 2) := 0;
    VAR_END_DATE   VARCHAR(30) := TO_CHAR(LAST_DAY(TO_DATE(NVL(IN_MONTH,
                                                               TO_CHAR(SYSDATE,
                                                                       'YYYYMM')),
                                                           'YYYYMM')),
                                          'YYYY/MM/DD');
    VAR_START_DATE VARCHAR(30) := SUBSTR(NVL(IN_MONTH,
                                             TO_CHAR(SYSDATE, 'YYYYMM')),
                                         0,
                                         4) || '/' ||
                                  SUBSTR(NVL(IN_MONTH,
                                             TO_CHAR(SYSDATE, 'YYYYMM')),
                                         5,
                                         2) || '/' || '01';
  BEGIN
    BEGIN
      IF IN_CPNYID IN ('HTSV', 'HAE', 'SPC_DL') THEN
        EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
            FROM AR_DETAIL_' || IN_CPNYID || ' A
           WHERE A.ITEM_NO = ''141455''
             AND A.PERSON_ID = ''' || IN_PERSONID || ''' 
             AND A.ACTIVITY = 1'
          INTO VAR_NUMBER;
      
        SELECT NVL(SUM(LEAVE.APPLY_LENGTH), 0)
          INTO VAR_NUMBER2
          FROM ESS_LEAVE_APPLY_TB LEAVE
         WHERE LEAVE.PERSON_ID = IN_PERSONID
           AND LEAVE.LEAVE_TYPE_CODE = '14013816'
           AND LEAVE.CONFIRM_FLAG = '0'
           AND LEAVE.ACTIVITY = '1'
           AND (LEAVE.AFFIRM_FLAG NOT IN ('14014310', '14014309') AND
               LEAVE.CONFIRM_FLAG <> '2');
      
        VAR_NUMBER := NVL(VAR_NUMBER, 0) + NVL(VAR_NUMBER2, 0);
      ELSE
        EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
            FROM AR_DETAIL_' || IN_CPNYID || ' A
           WHERE A.AR_DATE_STR BETWEEN ''' ||
                          VAR_START_DATE || ''' AND ''' || VAR_END_DATE || '''
             AND A.ITEM_NO in( ''14013845'',''141455'')
             AND A.PERSON_ID = ''' || IN_PERSONID || ''' 
             AND A.ACTIVITY = 1'
          INTO VAR_NUMBER;
                
        SELECT NVL(SUM(LEAVE.APPLY_LENGTH), 0)
          INTO VAR_NUMBER2
          FROM ESS_LEAVE_APPLY_TB LEAVE
         WHERE LEAVE.PERSON_ID = IN_PERSONID
           AND LEAVE.LEAVE_TYPE_CODE = '14013816'
           AND ((TO_CHAR(LEAVE.LEAVE_FROM_TIME,'YYYY/MM/DD') >= VAR_START_DATE AND TO_CHAR(LEAVE.LEAVE_FROM_TIME,'YYYY/MM/DD') <= VAR_END_DATE)
               	OR TO_CHAR(LEAVE.LEAVE_TO_TIME,'YYYY/MM/DD') >= VAR_START_DATE AND TO_CHAR(LEAVE.LEAVE_TO_TIME,'YYYY/MM/DD') <= VAR_END_DATE
           )
           AND LEAVE.CONFIRM_FLAG = '0'
           AND LEAVE.ACTIVITY = '1'
           AND (LEAVE.AFFIRM_FLAG NOT IN ('14014310', '14014309') AND
               LEAVE.CONFIRM_FLAG <> '2');
          VAR_NUMBER := NVL(VAR_NUMBER, 0) + NVL(VAR_NUMBER2, 0);
      END IF;
    
    EXCEPTION
      WHEN OTHERS THEN
        VAR_NUMBER := 0;
    END;
  
    RETURN VAR_NUMBER;
  
  END AR_GET_TX_USE;

  /*******************************
         获取调休情况已使用
  ********************************/
  FUNCTION AR_GET_TX_LEAVE(IN_MONTH    NUMBER, --0:本月 1上月  2上上月
                           IN_CPNYID   VARCHAR2,
                           IN_PERSONID VARCHAR2) RETURN NUMBER IS
    VAR_NUMBER NUMBER(4, 2) := 0;
    VAR_MONTH  VARCHAR(20) := GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -IN_MONTH),
                                              IN_CPNYID);
  BEGIN
  
    BEGIN
      IF IN_CPNYID IN ('HTSV','SPC_DL','HAE') THEN 
      SELECT AR.TOTAL_TX + AR.ADJUST_TX - AR.USE_TX - AR.CLEAN_TX
        INTO VAR_NUMBER
        FROM AR_TX_EMP AR
       WHERE AR.PERSON_ID = IN_PERSONID
         AND AR.AR_MONTH = VAR_MONTH;
      ELSE 
        SELECT AR.TOTAL_TX + AR.ADJUST_TX - AR.USE_TX
        INTO VAR_NUMBER
        FROM AR_TX_EMP AR
       WHERE AR.PERSON_ID = IN_PERSONID
         AND AR.AR_MONTH = VAR_MONTH;
      END IF;
      IF VAR_NUMBER < 0 THEN
        VAR_NUMBER := 0;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_NUMBER := 0;
    END;
  
    RETURN VAR_NUMBER;
  
  END AR_GET_TX_LEAVE;

  /*******************************
     获取调休总剩余
  ********************************/
  FUNCTION AR_GET_TX_TOTAL_LEAVE(IN_CPNYID VARCHAR2, IN_PERSONID VARCHAR2)
    RETURN NUMBER IS
    VAR_NUMBER NUMBER(4, 2) := 0;
  BEGIN
  
    BEGIN
      SELECT A.TOTAL_TX2 + A.TOTAL_TX1 + A.TOTAL_TX0 - USE_TX
        INTO VAR_NUMBER
        FROM (SELECT round(AR_GET_TX_LEAVE(2, IN_CPNYID, IN_PERSONID), 1) TOTAL_TX2,
                     round(AR_GET_TX_LEAVE(1, IN_CPNYID, IN_PERSONID), 1) TOTAL_TX1,
                     round(AR_GET_TX('', IN_CPNYID, IN_PERSONID, 'TOTAL'), 1) TOTAL_TX0,
                     round(AR_GET_TX_USE('', IN_CPNYID, IN_PERSONID), 1) USE_TX
                FROM DUAL) A;
    
      /*SELECT NVL(SUM(AR.TOTAL_TX + AR.ADJUST_TX - AR.USE_TX), 0) -
            AR_GET_TX_USE('', IN_CPNYID, IN_PERSONID)
       INTO VAR_NUMBER
       FROM AR_TX_EMP AR
      WHERE AR.PERSON_ID = IN_PERSONID
        AND AR.VALID_DATE >= TO_CHAR(SYSDATE, 'YYYY.MM.DD');*/
    EXCEPTION
      WHEN OTHERS THEN
        VAR_NUMBER := 0;
    END;
  
    RETURN VAR_NUMBER;
  
  END AR_GET_TX_TOTAL_LEAVE;

  /*******************************
     获取上月调休使用情况
  ********************************/
  FUNCTION AR_GET_TX_USE_LAST_MONTH(IN_MONTH    VARCHAR2,
                                    IN_CPNYID   VARCHAR2,
                                    IN_PERSONID VARCHAR2) RETURN NUMBER IS
    VAR_NUMBER NUMBER(4, 2) := 0;
  BEGIN
  
    BEGIN
       IF IN_CPNYID IN ('SPC_NJ','SPC_SH','SPC_HZ') THEN
         SELECT AR.USE_TX
          INTO VAR_NUMBER
          FROM AR_TX_EMP AR
         WHERE AR.PERSON_ID = IN_PERSONID
           AND AR.AR_MONTH = IN_MONTH
           AND AR.CPNY_ID = IN_CPNYID;
        ELSE
          SELECT AR.USE_TX - AR.USE_TX_OTHER_MONTH
          INTO VAR_NUMBER
          FROM AR_TX_EMP AR
         WHERE AR.PERSON_ID = IN_PERSONID
           AND AR.AR_MONTH = IN_MONTH
           AND AR.CPNY_ID = IN_CPNYID;
        END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_NUMBER := 0;
    END;
    
  
    RETURN VAR_NUMBER;
  
  END AR_GET_TX_USE_LAST_MONTH;

  /*******************************
      调休清算逻辑
  ********************************/
  PROCEDURE PR_CLEAN_AR_TX_TSTO IS
    VAR_CLEAN_DATE  VARCHAR(20) := TO_CHAR(SYSDATE, 'YYYY.MM.DD');
    VAR_CURRENT_USE NUMBER := 0; --当月已使用
    VAR_LEAVE       NUMBER := 0;
    VAR_FALG        VARCHAR(20);
  BEGIN
    /************************************************************************************************
  调休逻辑过程
                   1.保留上个与的总数及剩余数 剩余数=总数
                   2.用上月的使用数 更新到期月的使用数 和剩余数 
                   3 到期月剩余数小于 0 更新到下个月已使用
                   4 同 3
                   5 把几个月的剩余数 和 使用数 计算下  使用数超出总数 保留使用数 ，剩余数小于 0 保留0  
  ************************************************************************************************/
       --插入倒休记录
      PKG_AR_TX.PR_GENERATION_AR_TX;
      --1月初更新上月调休使用情况 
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
           AND TX.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ');
           
      
        --2更新过期的调休月的剩余及清算
        MERGE INTO AR_TX_EMP T1
        USING (SELECT PERSON_ID, pkg_ar_tx.AR_GET_TX_USE(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1),
                                                           AR.CPNY_ID),
                                           AR.CPNY_ID,
                                           AR.PERSON_ID) TIAOXIU_HOURS, CPNY_ID, EMPID
                 FROM HR_EMPLOYEE AR
                WHERE  pkg_ar_tx.AR_GET_TX_USE(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1),
                                                           AR.CPNY_ID) ,  AR.CPNY_ID, AR.PERSON_ID)  > 0) T2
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
         --3更新负数到下个月已使用
        MERGE INTO AR_TX_EMP T1
        USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                 FROM AR_TX_EMP AR
                WHERE AR.AR_MONTH =
                      TO_CHAR(ADD_MONTHS(SYSDATE, -3),
                              'YYYYMM')
                  AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')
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
             
             
        --4更新负数到下个月已使用,更新上个月的，即 刚结束的这个月，chenchao
        MERGE INTO AR_TX_EMP T1
        USING (SELECT AR.LEAVE_TX, AR.PERSON_ID, AR.EMPID, AR.CPNY_ID
                 FROM AR_TX_EMP AR
                WHERE AR.AR_MONTH =
                      TO_CHAR(ADD_MONTHS(SYSDATE, -2),
                              'YYYYMM')
                  AND CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')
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
             
         --5更新清除调休数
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
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ');
        --5更新剩余调休数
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
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ');  
            
            --5更新使用调休数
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
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  ;  
           
    ---------------------------更新清除调休数,ADD_MONTHS(SYSDATE, -2),chenchao
        --5更新剩余调休数,ADD_MONTHS(SYSDATE, -2),chenchao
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
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  ;  
            
            --5更新使用调休数,ADD_MONTHS(SYSDATE, -2),chenchao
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
           AND CPNY_ID  IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')  ;  
    ------------------------------------------------------------------------------------------------------       
        COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_CLEAN_AR_TX_TSTO -- ' ||
                           SQLERRM);
  END PR_CLEAN_AR_TX_TSTO;
  
   /*******************************
      调休清算逻辑   Z017.06.15 备份之前的
  ********************************/
  PROCEDURE PR_CLEAN_AR_TX_TSTO_BAK IS
  
    VAR_CLEAN_DATE  VARCHAR(20) := TO_CHAR(SYSDATE, 'YYYY.MM.DD');
    VAR_CURRENT_USE NUMBER := 0; --当月已使用
    VAR_LEAVE       NUMBER := 0;
    
    
  --定义导入数据游标
    CURSOR CUR_TX_EMP IS
      SELECT T.SEQ,
             T.AR_MONTH,
             T.PERSON_ID,
             T.CPNY_ID,
             T.TOTAL_TX,
             T.USE_TX,
             T.LEAVE_TX,
             T.ADJUST_TX,
             T.USE_TX_OTHER_MONTH
        FROM AR_TX_EMP T
       WHERE T.VALID_DATE < VAR_CLEAN_DATE
         AND T.ACTIVITY = 1
         AND T.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')
       ORDER BY T.AR_MONTH;
  BEGIN
    --插入倒休记录
    PR_GENERATION_AR_TX;
  
    --月初更新上月调休使用情况
    UPDATE AR_TX_EMP TX
       SET TX.TOTAL_TX = AR_GET_TX_TOTAL(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE,
                                                                    -1),
                                                         TX.CPNY_ID),
                                         TX.CPNY_ID,
                                         TX.PERSON_ID),
           TX.USE_TX   = AR_GET_TX_USE(GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE,
                                                                  -1),
                                                       TX.CPNY_ID),
                                       TX.CPNY_ID,
                                       TX.PERSON_ID)
     WHERE TX.AR_MONTH =
           GET_AR_MONTH_HR(ADD_MONTHS(SYSDATE, -1), TX.CPNY_ID)
       AND TX.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ');
  
    --循环清算到期的调休
    FOR TX_EMP_ROW IN CUR_TX_EMP LOOP
      --获取当月使用的调休数
      SELECT AR_GET_TX(GET_AR_MONTH_HR(SYSDATE, TX_EMP_ROW.CPNY_ID),
                       TX_EMP_ROW.CPNY_ID,
                       TX_EMP_ROW.PERSON_ID,
                       'USE')
        INTO VAR_CURRENT_USE
        FROM DUAL;
      --获取到期月剩余调休数
      VAR_LEAVE := TX_EMP_ROW.TOTAL_TX + TX_EMP_ROW.ADJUST_TX -
                   TX_EMP_ROW.USE_TX + TX_EMP_ROW.USE_TX_OTHER_MONTH;
      IF VAR_CURRENT_USE >= VAR_LEAVE THEN
        --如果当前月使用 大于等于 到期月调休，清除0天
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX   = TX.USE_TX + VAR_LEAVE,
               TX.CLEAN_TX = 0,
               TX.ACTIVITY = 3
         WHERE TX.SEQ = TX_EMP_ROW.SEQ;
      
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX_OTHER_MONTH = TX.USE_TX_OTHER_MONTH + VAR_LEAVE
         WHERE TX.PERSON_ID = TX_EMP_ROW.PERSON_ID
           AND TX.AR_MONTH = GET_AR_MONTH_HR(SYSDATE, TX_EMP_ROW.CPNY_ID);
      ELSE
        --如果当前月使用 小于 到期月调休，清除VAR_LEAVE - VAR_CURRENT_USE天
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX   = TX.USE_TX + VAR_CURRENT_USE,
               TX.CLEAN_TX = VAR_LEAVE - VAR_CURRENT_USE,
               TX.ACTIVITY = 3
         WHERE TX.SEQ = TX_EMP_ROW.SEQ;
      
        UPDATE AR_TX_EMP TX
           SET TX.USE_TX_OTHER_MONTH = TX.USE_TX_OTHER_MONTH +
                                       VAR_CURRENT_USE
         WHERE TX.PERSON_ID = TX_EMP_ROW.PERSON_ID
           AND TX.AR_MONTH = GET_AR_MONTH_HR(SYSDATE, TX_EMP_ROW.CPNY_ID);
      END IF;
    END LOOP;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_CLEAN_AR_TX_TSTO -- ' ||
                           SQLERRM);
  END PR_CLEAN_AR_TX_TSTO_BAK;

  FUNCTION GET_AR_END_DATE(in_ar_month_str VARCHAR2, IN_CPNY_ID VARCHAR2)
    RETURN DATE IS
    var_end_DATE    DATE;
    var_START_DAY   DATE;
    var_END_DAY     DATE;
    var_month_year  number;
    var_month_month number;
    v_mod1          number(4);
    v_mod2          number(4);
    v_mod3          number(4);
    /******************************************************************************
    
       NAME    :    -- GET_AR_START_DATE
       PURPOSE :    -- 依据法人参数,得到考勤月的开始日期
       IMPUT   :    -- in_ar_month_str 考勤月,  IN_CPNY_ID 公司ID
       OUTPUT  :    -- none
       Author  :    -- lufeng
       CreateDate : -- 2013-07-03 10:57:33
       UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
       Description:--此函数传入的考勤月份都是以考勤区间的结束月为基准
    ******************************************************************************/
  BEGIN
  
    BEGIN
      SELECT TO_DATE(TO_CHAR(ADD_MONTHS(TO_DATE(in_ar_month_str ||
                                                A.START_DAY,
                                                'YYYYMMDD'),
                                        TO_NUMBER(A.END_MONTH_OFFSET) * -1),
                             'YYYYMMDD'),
                     'YYYYMMDD') START_DAY,
             TO_DATE(in_ar_month_str || A.END_DAY, 'YYYYMMDD') END_DAY
        INTO var_START_DAY, var_END_DAY
        FROM AR_STATISTIC_DATE A, AR_STATISTIC_DATE_PARAM B
       WHERE A.STAT_NO = B.STAT_NO
         AND B.CPNY_ID = IN_CPNY_ID
         AND TO_DATE(in_ar_month_str, 'YYYYMM') BETWEEN B.START_DATE AND
             B.END_DATE
         AND ROWNUM = 1;
    EXCEPTION
      WHEN OTHERS THEN
        if in_ar_month_str is null then
          var_end_DATE := TO_DATE(to_char(sysdate, 'yyyymm') || '01',
                                  'YYYYMMDD');
        else
          var_month_month := substr(in_ar_month_str, 5, 2);
          if (var_month_month = '02') then
            var_month_year := to_number(substr(in_ar_month_str, 0, 4));
            v_mod1         := mod(var_month_year, 4);
            v_mod2         := mod(var_month_year, 100);
            v_mod3         := mod(var_month_year, 400);
            if ((v_mod1 = 0 and v_mod2 <> 0) or v_mod3 = 0) then
              var_end_DATE := TO_DATE(in_ar_month_str || '29', 'YYYYMMDD');
            else
              var_end_DATE := TO_DATE(in_ar_month_str || '28', 'YYYYMMDD');
            end if;
          else
            if (var_month_month = '01' or var_month_month = '03' or
               var_month_month = '05' or var_month_month = '07' or
               var_month_month = '08' or var_month_month = '10' or
               var_month_month = '12') then
              var_end_DATE := TO_DATE(in_ar_month_str || '31', 'YYYYMMDD');
            else
              var_end_DATE := TO_DATE(in_ar_month_str || '30', 'YYYYMMDD');
            end if;
          end if;
        end if;
    END;
  
    IF var_END_DAY IS NOT NULL AND var_START_DAY > var_END_DAY THEN
      var_end_DATE := TO_DATE(in_ar_month_str || '30', 'YYYYMMDD');
    ELSIF var_END_DAY IS NOT NULL THEN
      var_end_DATE := var_END_DAY;
    END IF;
  
    RETURN var_end_DATE;
  END;

  /*******************************
      调休清算逻辑
  ********************************/
  PROCEDURE PR_GENERATION_AR_TX IS
  BEGIN
    --插入倒休记录
    INSERT INTO AR_TX_EMP
      (SEQ,
       CPNY_ID,
       EMPID,
       LOCAL_NAME,
       PERSON_ID,
       AR_MONTH,
       VALID_DATE,
       CREATE_DATE,
       ACTIVITY)
      SELECT AR_TX_EMP_SEQ.NEXTVAL,
             HR.CPNY_ID,
             HR.EMPID,
             HR.LOCAL_NAME,
             HR.PERSON_ID,
             TO_CHAR(SYSDATE,'YYYYMM'),
             TO_CHAR(ADD_MONTHS(GET_AR_END_DATE(TO_CHAR(SYSDATE,'YYYYMM'),
                                                HR.CPNY_ID),
                                DECODE(HR.CPNY_ID,
                                       'SPC_SH',
                                       2,
                                       'SPC_HZ',
                                       2,
                                       'SPC_NJ',
                                       2)),
                     'YYYY.MM.DD'),
             SYSDATE,
             1
        FROM HR_EMPLOYEE HR
       WHERE HR.EMP_OFFICE = '15119'
         AND HR.EMPID NOT LIKE '111111%'
         AND HR.CPNY_ID IN ('SPC_SH', 'SPC_HZ', 'SPC_NJ')
         AND NOT EXISTS
       (SELECT 1
                FROM AR_TX_EMP TX
               WHERE TX.PERSON_ID = HR.PERSON_ID
                 AND TX.AR_MONTH = TO_CHAR(SYSDATE,'YYYYMM'));
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE || '--ERROR: PR_GENERATION_AR_TX -- ' ||
                           SQLERRM);
      ROLLBACK;
  END PR_GENERATION_AR_TX;

END PKG_AR_TX;
/

