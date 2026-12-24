CREATE OR REPLACE PROCEDURE "AR_CREATE_VACATIONEMP_TSTO"(IN_YEAR       VARCHAR2,
                                                         IN_BASE_DATE  VARCHAR2,
                                                         IN_CREATED_IP VARCHAR2,
                                                         IN_CREATED_BY VARCHAR2) IS

  /*********************************************************************************************
      TSTO年假计算逻辑
  
      注：以日为单位折算出的年假天数有小数位的，小于0.5天的，按0.5天处理；大于0.5天的，按1天处理。
  **********************************************************************************************/

  VAR_CPNY_ID    VARCHAR(10) := 'TSTO'; --法人代码
  VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
  VAR_CREATED_BY VARCHAR(20) := 'AUTO';

  VAR_VAC_STANDARD     NUMBER := 0; --年假标准
  VAR_VAC_OLD_STANDARD NUMBER := 0; --原年假标准
  VAR_VAC_CNT          NUMBER := 0; --年假天数
  VAR_VAC_CNT_TEMP     NUMBER := 0;
  VAR_EMP_CNT          NUMBER := 0;
  VAR_START_DATE       DATE := TO_DATE(IN_YEAR || '-01-01', 'YYYY-MM-DD');
  VAR_END_DATE         DATE := TO_DATE(IN_YEAR || '-12-31', 'YYYY-MM-DD');

  BASE_DATE DATE := TO_DATE(IN_YEAR || '-01-01', 'YYYY-MM-DD');

  CURSOR CUR_EMP IS
    SELECT T.EMPID,
           T.PERSON_ID,
           T.DATE_STARTED, --入社日期
           T.TIME_STARTED, --最初日期
           ADD_MONTHS(TIME_STARTED, 12 - NVL(T.EXPERIENCE, 0)) ONEYEARDATE, -- 满一年日期
           ADD_MONTHS(TIME_STARTED, 120 - NVL(T.EXPERIENCE, 0)) TENYEARDATE, --满十年日期
           ADD_MONTHS(TIME_STARTED, 240 - NVL(T.EXPERIENCE, 0)) TWENTYYEARDATE, -- 满二十年日期
           TRUNC(MONTHS_BETWEEN(BASE_DATE + 1, T.TIME_STARTED)) INJOBTIME, --在职时间
           T.EXPERIENCE OUTWORKYEARS1, --认定经历月数,
           TRUNC(NVL(T.EXPERIENCE, 0) +
                 MONTHS_BETWEEN(T.DATE_STARTED + 1, T.TIME_STARTED)) OUTWORKYEARS2, --③  TSOE/TSEC时间
           TRUNC(MONTHS_BETWEEN(TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'),
                                        'YYYY-MM-DD') + 1,
                                T.TIME_STARTED) + NVL(T.EXPERIENCE, 0)) WORKALLYEARS, -- 累计工龄=(认定经历月数+(SYSDATE-最初入社日期))
           TO_CHAR(DATE_STARTED, 'YYYY') JOIN_YEAR, --入职所在年,
           T.CPNY_ID,
           TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') NOWDAY,
           TRUNC(MONTHS_BETWEEN(BASE_DATE - 1, T.TIME_STARTED)) +
           NVL(T.EXPERIENCE, 0) WORKALLYEARSOLD, -- 当前日期前累计工龄
           TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') CALDAY,
           TO_DATE(IN_YEAR || '-12-31', 'YYYY-MM-DD') LASTDAYNOWYEAR,
           TO_DATE(IN_YEAR || '-01-01', 'YYYY-MM-DD') FIRSTDAYNOWYEAR,
           (SELECT SUM(AR.QUANTITY) / 8 / 30
              FROM AR_DETAIL_TSTO_APPLY AR
             WHERE AR.ITEM_NO IN ('141464', '14013784')
               AND SUBSTR(AR.AR_DATE_STR, 1, 4) = TO_NUMBER(2016) - 1
               AND AR.PERSON_ID = T.PERSON_ID) SICK_MONTH
      FROM HR_EMPLOYEE T
     WHERE T.CPNY_ID = VAR_CPNY_ID
       AND (t.DATE_LEFT IS NULL OR t.DATE_LEFT > SYSDATE)
       AND T.EMP_OFFICE <> '15120'
       AND T.EMPID <> '11111111'
       AND T.PERSON_ID NOT IN
           (SELECT PERSON_ID
              FROM AR_VAC_EMP VAC
             WHERE VAC.CPNY_ID = VAR_CPNY_ID
               AND VAC.ACTIVITY = 1
               AND VAC.VAC_ID = IN_YEAR
               AND VAC.LOCKED_FLAG = 1)
       AND T.EMP_TYPE_CODE in ('10420','10414');

BEGIN

  IF IN_YEAR IS NOT NULL THEN
    VAR_IP         := IN_CREATED_IP;
    VAR_CREATED_BY := IN_CREATED_BY;
  END IF;

  --基准日期
  IF IN_BASE_DATE IS NOT NULL THEN
    BASE_DATE := TO_DATE(IN_BASE_DATE, 'YYYY.MM.DD');
  END IF;

  IF BASE_DATE < SYSDATE THEN
    BASE_DATE := SYSDATE;
  END IF;

  --更新 最初入社日  空的更新为入社日期
  UPDATE HR_EMPLOYEE HR
     SET HR.TIME_STARTED = HR.DATE_STARTED
   WHERE HR.TIME_STARTED IS NULL
     AND HR.CPNY_ID = VAR_CPNY_ID;

  DECLARE
    CUR_EMP_ROW CUR_EMP%ROWTYPE;
  BEGIN
  
    OPEN CUR_EMP;
  
    LOOP
      FETCH CUR_EMP
        INTO CUR_EMP_ROW;
      EXIT WHEN CUR_EMP%NOTFOUND;
    
      VAR_VAC_CNT      := 0; --年假天数
      VAR_VAC_CNT_TEMP := 0;
      VAR_EMP_CNT      := 0;
    
      BEGIN
      
        --直接根据累计工龄查询出年假标准
        VAR_VAC_STANDARD := AR_GET_VARCTION_BASE(CUR_EMP_ROW.WORKALLYEARS,
                                                 CUR_EMP_ROW.CPNY_ID);
        --当前年入职人员开始日期为入社日期
        IF CUR_EMP_ROW.JOIN_YEAR = IN_YEAR THEN
          VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
        END IF;
        --年假标准不是0的时候
        IF VAR_VAC_STANDARD > 0 THEN
          --验证 1、10、20年日期是否在当前年,是否已经到了节点日期
          IF CUR_EMP_ROW.ONEYEARDATE BETWEEN CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
             CUR_EMP_ROW.LASTDAYNOWYEAR --一年节点
           THEN
            IF CUR_EMP_ROW.SICK_MONTH > 2 THEN
              VAR_VAC_CNT := 0;
            ELSE
              IF CUR_EMP_ROW.ONEYEARDATE > CUR_EMP_ROW.CALDAY --一年节点大于于当前日期
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              ELSIF CUR_EMP_ROW.ONEYEARDATE <= CUR_EMP_ROW.CALDAY --一年节点大于等于当前日期，开始折算
               THEN
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('12',
                                                         CUR_EMP_ROW.CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              
              END IF;
            END IF;
          ELSIF CUR_EMP_ROW.TENYEARDATE BETWEEN CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                CUR_EMP_ROW.LASTDAYNOWYEAR --10年节点
           THEN
            IF CUR_EMP_ROW.SICK_MONTH > 3 THEN
              VAR_VAC_CNT := 0;
            ELSE
              IF CUR_EMP_ROW.TENYEARDATE > CUR_EMP_ROW.CALDAY --还没到满10年节点
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TENYEARDATE <= CUR_EMP_ROW.CALDAY --到满10年节点,并超出
               THEN
                --10年前年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('12',
                                                             CUR_EMP_ROW.CPNY_ID);
                --10年到20年之间年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('120',
                                                         CUR_EMP_ROW.CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.TENYEARDATE + 1) / 365) +
                                    VAR_VAC_OLD_STANDARD *
                                    ((CUR_EMP_ROW.TENYEARDATE -
                                    CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              END IF;
            END IF;
          ELSIF CUR_EMP_ROW.TWENTYYEARDATE BETWEEN
                CUR_EMP_ROW.FIRSTDAYNOWYEAR AND CUR_EMP_ROW.LASTDAYNOWYEAR --20年节点
           THEN
            IF CUR_EMP_ROW.SICK_MONTH > 4 THEN
              VAR_VAC_CNT := 0;
            ELSE
              IF CUR_EMP_ROW.TWENTYYEARDATE > CUR_EMP_ROW.CALDAY THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TWENTYYEARDATE <= CUR_EMP_ROW.CALDAY THEN
                --10年到20年之间年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('120',
                                                             CUR_EMP_ROW.CPNY_ID);
                --20年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('240',
                                                         CUR_EMP_ROW.CPNY_ID);
              
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.TWENTYYEARDATE + 1) / 365) +
                               VAR_VAC_OLD_STANDARD *
                               ((CUR_EMP_ROW.TWENTYYEARDATE -
                               CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              
              END IF;
            END IF;
          ELSE
          
            IF VAR_VAC_STANDARD = 5 AND CUR_EMP_ROW.SICK_MONTH > 2 THEN
              VAR_VAC_STANDARD := 0;
            ELSIF VAR_VAC_STANDARD = 10 AND CUR_EMP_ROW.SICK_MONTH > 3 THEN
              VAR_VAC_STANDARD := 0;
            ELSIF VAR_VAC_STANDARD = 15 AND CUR_EMP_ROW.SICK_MONTH > 4 THEN
              VAR_VAC_STANDARD := 0;
            END IF;
          
            --不是当年1、10、20节点的人
            IF CUR_EMP_ROW.JOIN_YEAR = IN_YEAR THEN
              VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
              VAR_VAC_CNT    := VAR_VAC_STANDARD *
                                ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                CUR_EMP_ROW.DATE_STARTED + 1) / 365);
            ELSE
              VAR_START_DATE := CUR_EMP_ROW.FIRSTDAYNOWYEAR;
              VAR_VAC_CNT    := VAR_VAC_STANDARD;
            END IF;
          END IF;
        END IF;
      
        -- END IF;
      
        /*以日为单位折算出的年假天数有小数位的，小于0.5天的，按0.5天处理；大于0.5天的，按1天处理。 */
        IF INSTR(VAR_VAC_CNT, '.') > 0 THEN
          VAR_VAC_CNT_TEMP := TO_NUMBER('0' || SUBSTR(VAR_VAC_CNT,
                                                      INSTR(VAR_VAC_CNT, '.'),
                                                      2));
          IF VAR_VAC_CNT_TEMP > 0.5 THEN
            VAR_VAC_CNT := ROUND(VAR_VAC_CNT);
          ELSE
            VAR_VAC_CNT := TO_NUMBER(SUBSTR(VAR_VAC_CNT,
                                            0,
                                            INSTR(VAR_VAC_CNT, '.') - 1) || '.5');
          END IF;
        END IF;
        SELECT COUNT(1)
          INTO VAR_EMP_CNT
          FROM AR_VAC_EMP T
         WHERE T.VAC_ID = IN_YEAR
           AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
      
        IF VAR_EMP_CNT > 0 THEN
          UPDATE AR_VAC_EMP T
             SET T.TOT_VAC_CNT    = NVL(VAR_VAC_CNT, 0),
                 T.TOT_VAC_CREATE = NVL(VAR_VAC_CNT, 0),
                 UPDATE_DATE      = SYSDATE,
                 UPDATED_BY       = VAR_CREATED_BY,
                 UPDATED_IP       = VAR_IP,
                 WORK_MONTH       = TRUNC(CUR_EMP_ROW.WORKALLYEARS)
           WHERE T.VAC_ID = IN_YEAR
             AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
             AND T.ACTIVITY = 1;
        ELSE
          INSERT INTO AR_VAC_EMP
            (VACATION_NO,
             TOT_VAC_CNT,
             TOT_VAC_CREATE,
             PERSON_ID,
             VAC_TP,
             VAC_ID,
             CPNY_ID,
             CREATE_DATE,
             ACTIVITY,
             LEAVE_TOTAL,
             STRT_DATE,
             END_DATE,
             CREATED_IP,
             CREATED_BY,
             LOCKED_FLAG,
             WORK_MONTH)
          VALUES
            (AR_VAC_EMP_SEQ.NEXTVAL,
             NVL(VAR_VAC_CNT, 0),
             NVL(VAR_VAC_CNT, 0),
             CUR_EMP_ROW.PERSON_ID,
             '2637',
             IN_YEAR,
             VAR_CPNY_ID,
             SYSDATE,
             1,
             0,
             VAR_START_DATE,
             VAR_END_DATE,
             VAR_IP,
             VAR_CREATED_BY,
             0,
             CUR_EMP_ROW.WORKALLYEARS);
        END IF;
      
      END;
    
    END LOOP;
  
    CLOSE CUR_EMP;
  EXCEPTION
    WHEN OTHERS THEN
      IF CUR_EMP%ISOPEN THEN
        CLOSE CUR_EMP;
      END IF;
    
  END;

  COMMIT;
END AR_CREATE_VACATIONEMP_TSTO;
/

