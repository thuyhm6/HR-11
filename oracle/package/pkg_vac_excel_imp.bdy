CREATE OR REPLACE PACKAGE BODY "PKG_VAC_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_VAC_EXCEL_IMP
     PURPOSE:    年假信息
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-23    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /*********************************************************************************************
      HTSV年假计算逻辑
  
      注：每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
          年假不清零，一直享有，每个人的入职日期到明年的入职日期为一个统计年。
          入职年份1年-10年 为5天。10年-15年为10天，15年以上为 15天。
          如果上一个周期年度内事假累计20天以上包括20天，或病假累计2个月以上包括2个月，
          不享受当年带薪年假。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_HTSV(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'HTSV'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE, --年假结束日期
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_HTSV AR
               WHERE AR.ITEM_NO IN ('14013784')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) SICK_DAY,
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_HTSV AR
               WHERE AR.ITEM_NO IN ('141454')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) CASUAL_DAY
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          IF CUR_EMP_ROW.SICK_DAY >= 60 OR CUR_EMP_ROW.CASUAL_DAY >= 20 THEN
            VAR_VAC_CNT := 0;
          END IF;
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;



  /*********************************************************************************************
      HAE年假计算逻辑
  
      注：每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
          年假不清零，一直享有，每个人的入职日期到明年的入职日期为一个统计年。
          入职年份1年-10年 为5天。10年-20年为10天，20年以上为 15天。
          如果上一个周期年度内事假累计20天以上包括20天，或病假累计2个月以上包括2个月，
          不享受当年带薪年假。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_HAE(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'HAE'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE, --年假结束日期
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_HAE AR
               WHERE AR.ITEM_NO IN ('14013784')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) SICK_DAY,
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_HAE AR
               WHERE AR.ITEM_NO IN ('141454')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) CASUAL_DAY
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          IF CUR_EMP_ROW.SICK_DAY >= 60 OR CUR_EMP_ROW.CASUAL_DAY >= 20 THEN
            VAR_VAC_CNT := 0;
          END IF;
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;
  
  /*********************************************************************************************
      SPC_DL年假计算逻辑
  
      注： 每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
           每年入职日年假清零，每个人的入职日期到此年为一个统计年。
           1年-3年 5天。3年-5年 8天，5年以上 10天。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_DL(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_DL'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE --年假结束日期
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;
  
  /*********************************************************************************************
      SPC_SH年假计算逻辑
  
      注：每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
          年假不清零，一直享有，每个人的入职日期到明年的入职日期为一个统计年。
          入职年份1年-10年 为5天。10年-15年为10天，15年以上为 15天。
          如果上一个周期年度内事假累计20天以上包括20天，或病假累计2个月以上包括2个月，
          不享受当年带薪年假。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_SH(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_SH'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE, --年假结束日期
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('14013784')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) SICK_DAY,
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('141454')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) CASUAL_DAY
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          IF CUR_EMP_ROW.SICK_DAY >= 60 OR CUR_EMP_ROW.CASUAL_DAY >= 20 THEN
            VAR_VAC_CNT := 0;
          END IF;
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;
  
  
  /*********************************************************************************************
      SPC_NJ年假计算逻辑
  
      注：每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
          年假不清零，一直享有，每个人的入职日期到明年的入职日期为一个统计年。
          入职年份1年-10年 为5天。10年-15年为10天，15年以上为 15天。
          如果上一个周期年度内事假累计20天以上包括20天，或病假累计2个月以上包括2个月，
          不享受当年带薪年假。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_NJ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_NJ'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE, --年假结束日期
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('14013784')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) SICK_DAY,
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('141454')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) CASUAL_DAY
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          IF CUR_EMP_ROW.SICK_DAY >= 60 OR CUR_EMP_ROW.CASUAL_DAY >= 20 THEN
            VAR_VAC_CNT := 0;
          END IF;
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;
  
  
  /*********************************************************************************************
      SPC_HZ年假计算逻辑
  
      注：每个员工的年假为进入公司以后一年，到次年的入职日期开始享受年假，
          年假不清零，一直享有，每个人的入职日期到明年的入职日期为一个统计年。
          入职年份1年-10年 为5天。10年-15年为10天，15年以上为 15天。
          如果上一个周期年度内事假累计20天以上包括20天，或病假累计2个月以上包括2个月，
          不享受当年带薪年假。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_HZ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_HZ'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_CNT NUMBER := 0; --年假天数
    VAR_EMP_CNT NUMBER := 0;
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.CPNY_ID,
             TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                     'YYYYMMDD') START_DATE, --年假开始日期
             ADD_MONTHS(TO_DATE(VAR_YEAR || TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                'YYYYMMDD'),
                        12) - 1 END_DATE, --年假结束日期
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('14013784')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) SICK_DAY,
             (SELECT SUM(AR.QUANTITY) / 8
                FROM AR_DETAIL_TSTO_APPLY AR
               WHERE AR.ITEM_NO IN ('141454')
                 AND AR.AR_DATE_STR BETWEEN
                     TO_CHAR(TO_DATE(VAR_YEAR ||
                                     TO_CHAR(T.DATE_STARTED, 'MMDD'),
                                     'YYYYMMDD'),
                             'YYYY/MM/DD') AND
                     TO_CHAR(ADD_MONTHS(TO_DATE(VAR_YEAR ||
                                                TO_CHAR(T.DATE_STARTED,
                                                        'MMDD'),
                                                'YYYYMMDD'),
                                        12) - 1,
                             'YYYY/MM/DD')
                 AND AR.PERSON_ID = T.PERSON_ID) CASUAL_DAY
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR)
         AND TO_CHAR(T.DATE_STARTED, 'MMDD') <= TO_CHAR(SYSDATE, 'MMDD');
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    DECLARE
      CUR_EMP_ROW CUR_EMP%ROWTYPE;
    BEGIN
      OPEN CUR_EMP;
      LOOP
        FETCH CUR_EMP
          INTO CUR_EMP_ROW;
        EXIT WHEN CUR_EMP%NOTFOUND;
      
        VAR_VAC_CNT := 0; --年假天数
        VAR_EMP_CNT := 0;
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_CNT := AR_GET_VARCTION_BASE(MONTHS_BETWEEN(CUR_EMP_ROW.START_DATE,
                                                             CUR_EMP_ROW.DATE_STARTED),
                                              CUR_EMP_ROW.CPNY_ID);
        
          IF CUR_EMP_ROW.SICK_DAY >= 60 OR CUR_EMP_ROW.CASUAL_DAY >= 20 THEN
            VAR_VAC_CNT := 0;
          END IF;
        
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               CUR_EMP_ROW.START_DATE,
               CUR_EMP_ROW.END_DATE,
               VAR_IP,
               VAR_CREATED_BY);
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
  END;
  
  
END PKG_VAC_EXCEL_IMP;
/

