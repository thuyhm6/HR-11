CREATE OR REPLACE PACKAGE BODY "PKG_VAC_MANAGE" IS
  /******************************************************************************
     NAME:       PKG_VAC_EXCEL_IMP
     PURPOSE:    年假信息
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017-10-20  lipeng           1. Created this package body.
  /******************************************************************************/

  /*********************************************************************************************
      HTSV年假计算逻辑
  
      注：入职月1日起满两个月，可以生成年假，每月一天
         入职日在当15号之前，按照当月1日进行年假计算，15号之后入职，按照次月1日进行年假计算
         入职满一年：立即可享受整年年假总数12天
         入职未满一年：按照入职月份每月一天进行累计
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_HTSV(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'HTSV'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    /*
    VAR_YEAR       VARCHAR(4)  := '2025';
    VAR_YEAR_STATRED VARCHAR(4) := '2025';
    VAR_MONTH      VARCHAR(2)  := '01'; 
    VAR_MONTH_STATRED VARCHAR(2) := '01';
    VAR_DAY        VARCHAR(2)  := '01';
    VAR_DAY_STATRED VARCHAR(2) := '01';
    */
    VAR_YEAR       VARCHAR(4)  := TO_CHAR(SYSDATE, 'YYYY');
    VAR_YEAR_STATRED VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
    VAR_MONTH      VARCHAR(2)  := TO_CHAR(SYSDATE, 'MM'); 
    VAR_MONTH_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'MM');
    VAR_DAY        VARCHAR(2)  := TO_CHAR(SYSDATE, 'DD');
    VAR_DAY_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'DD');
    
    VAR_VAC_CNT       NUMBER := 0; --年假天数
    VAR_EMP_CNT       NUMBER := 0;

    VAR_REASON_WUJIA VARCHAR(50);--未生成年假原因                                                 
                                      
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.LOCAL_NAME,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.END_PROBATION_DATE,
             T.CPNY_ID
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND DATE_STARTED IS NOT NULL
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         --AND T.EMP_TYPE_CODE NOT IN ('14015550', '14015552') --小时工 、临时工
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 --AND BASE_DATE BETWEEN VAC.STRT_DATE AND VAC.END_DATE);
                 AND VAC.VAC_ID = VAR_YEAR);
  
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
        VAR_REASON_WUJIA := '';
        
        BEGIN
          
          VAR_YEAR_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'YYYY');
          VAR_MONTH_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'MM');
          VAR_DAY_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'DD');
         
        --IF MONTHS_BETWEEN(TRUNC(SYSDATE,'MM'),TRUNC(CUR_EMP_ROW.DATE_STARTED,'MM')) >=12   AND TO_CHAR(SYSDATE, 'MM') = '09' THEN
             --VAR_VAC_CNT := 12;
        --ELSE
          
           IF TO_CHAR(SYSDATE,'YYYY/MM/DD') >= TO_CHAR(CUR_EMP_ROW.END_PROBATION_DATE,'YYYY/MM/DD') THEN
               
             IF VAR_YEAR = VAR_YEAR_STATRED THEN
             
                 IF TO_NUMBER(VAR_DAY_STATRED) <= 14 THEN   --判断入职日期,14号之前入职,入职月即生成一天年假
                   IF VAR_DAY >= 1 THEN                    --每月15号以后生成本月年假 2018/11 HTSV要求1号生成年假
                     VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED) + 1;
                   ELSE 
                     VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED);
                   END IF;  
                 ELSE                                       --14号之后入职,入职月没有年假生成
                  -- IF VAR_DAY >= 15 THEN
                     VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED);
                   --ELSE 
                    -- VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED) - 1;
                   --END IF;
                 END IF;
             
             ELSE
               --IF VAR_DAY >= 15 THEN   2018/11 HTSV要求1号生成年假
                 VAR_VAC_CNT := TO_NUMBER(VAR_MONTH);
               --ELSE
                -- VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - 1;
              -- END IF;
             END IF;
             
           ELSE
             VAR_VAC_CNT := 0;
             VAR_REASON_WUJIA := 'Probation staff no annual leave.';--试用员工
           END IF;
           
           IF VAR_VAC_CNT > 0 AND floor(months_between( sysdate, CUR_EMP_ROW.DATE_STARTED)/12) >= 5
             --AND TO_CHAR(SYSDATE, 'MMDD') >= TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'MMDD') --Đến ngày vào làm thì mới thêm phép năm
             THEN
             VAR_VAC_CNT := VAR_VAC_CNT + 1;
             IF floor(months_between( sysdate, CUR_EMP_ROW.DATE_STARTED)/12) >= 10 THEN
               VAR_VAC_CNT := VAR_VAC_CNT + 1;
                 IF floor(months_between( sysdate, CUR_EMP_ROW.DATE_STARTED)/12) >= 15 THEN
                 VAR_VAC_CNT := VAR_VAC_CNT + 1;
                   IF floor(months_between( sysdate, CUR_EMP_ROW.DATE_STARTED)/12) >= 20 THEN
                   VAR_VAC_CNT := VAR_VAC_CNT + 1;
                     IF floor(months_between( sysdate, CUR_EMP_ROW.DATE_STARTED)/12) >= 25 THEN
                       VAR_VAC_CNT := VAR_VAC_CNT + 1;
                     END IF;
                 END IF;
               END IF;
             END IF;
           END IF;
          
       -- END IF;
       
       --Ứng phép theo quý, không phải theo tháng nữa
       IF VAR_VAC_CNT >= 1 AND VAR_MONTH IN ('01','04','07','10') THEN 
         VAR_VAC_CNT := VAR_VAC_CNT + 2;
         ELSIF VAR_VAC_CNT >= 1 AND VAR_MONTH IN ('02','05','08','11') THEN 
         VAR_VAC_CNT := VAR_VAC_CNT + 1;
       END IF;

          --查询当前年假表的当前年是否包含该员工数据
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
          
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   --UPDATE_DATE   = SYSDATE,
                   REASON_WUJIA = VAR_REASON_WUJIA
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               LAST_YEAR_VAC,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               REASON_WUJIA,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0) - FLOOR(AR_GET_ATTEND_VALUE(VAR_YEAR - 1 || '/12/25', TO_CHAR(SYSDATE,'YYYY/MM/DD'), CUR_EMP_ROW.PERSON_ID, VAR_CPNY_ID, 'UNPAID_DAYS')/30)
                 - FLOOR(AR_GET_ATTEND_VALUE(VAR_YEAR - 1 || '/12/25', TO_CHAR(SYSDATE,'YYYY/MM/DD'), CUR_EMP_ROW.PERSON_ID, VAR_CPNY_ID, 'UNPAID_INSURANCE_DAYS')/60),
               0,
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               TO_DATE(VAR_YEAR || '-01-01','YYYY-MM-DD'),
               TO_DATE(VAR_YEAR || '-12-31','YYYY-MM-DD'),
               VAR_REASON_WUJIA,
               VAR_IP,
               VAR_CREATED_BY);
          END IF;
        
        END;
      
      END LOOP;
    
      CLOSE CUR_EMP;
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('---------VAR_LAST_YEAR_CNT error-----------: ' ||
                             CUR_EMP_ROW.LOCAL_NAME);
        IF CUR_EMP%ISOPEN THEN
          CLOSE CUR_EMP;
        END IF;
      
    END;
  
    COMMIT;
    update ar_vac_emp set LAST_YEAR_VAC = 0 where LAST_YEAR_VAC is null;
  END;
  
  /*********************************************************************************************
      HTSV移年年假计算逻辑
  
      注：根据前一年的最终生成的年假总数 - 前一年所有的年假休假申请（审批通过的和正在审批的）
          生成当前年的特殊年假（移年年假）
  **********************************************************************************************/
  
  PROCEDURE AR_CREATE_LAST_YEAR_VAC_HTSV(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'HTSV'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    /*
    VAR_YEAR       VARCHAR(4)  := '2025';
    VAR_YEAR_STATRED VARCHAR(4) := '2025';
    VAR_MONTH_STATRED VARCHAR(2) := '01';
    VAR_DAY_STATRED VARCHAR(2) := '01';
    */
    VAR_YEAR       VARCHAR(4)  := TO_CHAR(SYSDATE, 'YYYY');
    VAR_YEAR_STATRED VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
    VAR_MONTH_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'MM');
    VAR_DAY_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'DD');
    
    VAR_LAST_YEAR_CNT NUMBER := 0; --特殊年假天数（移年年假）
    VAR_EMP_CNT       NUMBER := 0;
    VAR_REASON_WUJIA VARCHAR(50);--未生成年假原因                                                 
                                      
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.LOCAL_NAME,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.END_PROBATION_DATE,
             T.CPNY_ID
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND DATE_STARTED IS NOT NULL
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         --AND T.EMP_TYPE_CODE NOT IN ('14015550', '14015552') --小时工 、临时工
         --AND 1 = 0 -- 2021 doesn't create last year VAC
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 --AND BASE_DATE BETWEEN VAC.STRT_DATE AND VAC.END_DATE);
                 AND VAC.VAC_ID = VAR_YEAR);
  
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
      
        VAR_EMP_CNT := 0;
      
        BEGIN
          VAR_YEAR_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'YYYY');
          VAR_MONTH_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'MM');
          VAR_DAY_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'DD');
                
          --移年年假
          BEGIN
            SELECT A.LAST_YEAR_VAC + A.TOT_VAC_CNT + A.ADD_VAC - A.USE_VAC_CNT
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'CONFIRM'))
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'AFFIRM')) AFFIRM_USE_VAC
              INTO VAR_LAST_YEAR_CNT
              FROM AR_VAC_EMP A
             WHERE A.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND A.ACTIVITY = 1
               AND A.VAC_ID = TO_CHAR(TO_NUMBER(VAR_YEAR) - 1);
          EXCEPTION
            WHEN OTHERS THEN
              VAR_LAST_YEAR_CNT := 0;
          END;
          
         -- IF VAR_LAST_YEAR_CNT < 0 THEN  VAR_LAST_YEAR_CNT := 0; END IF;
          
          --查询当前年假表的当前年是否包含该员工数据
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
          
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.LAST_YEAR_VAC = NVL(VAR_LAST_YEAR_CNT, 0)
                   --UPDATE_DATE   = SYSDATE
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               LAST_YEAR_VAC,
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
               NVL(VAR_LAST_YEAR_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               TO_DATE(VAR_YEAR || '-01-01','YYYY-MM-DD'),
               TO_DATE(VAR_YEAR || '-12-31','YYYY-MM-DD'),
               VAR_IP,
               VAR_CREATED_BY);
          END IF;
          
        END;
      
      END LOOP;
    
      CLOSE CUR_EMP;
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('---------VAR_LAST_YEAR_CNT error-----------: ' ||
                             CUR_EMP_ROW.LOCAL_NAME);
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
    VAR_YEAR_STATRED VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
    VAR_MONTH      VARCHAR(2)  := TO_CHAR(SYSDATE, 'MM'); 
    VAR_MONTH_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'MM');
    VAR_DAY        VARCHAR(2)  := TO_CHAR(SYSDATE, 'DD');
    VAR_DAY_STATRED VARCHAR(2) := TO_CHAR(SYSDATE, 'DD');
  
    VAR_VAC_CNT       NUMBER := 0; --年假天数
    VAR_EMP_CNT       NUMBER := 0;

    VAR_REASON_WUJIA VARCHAR(50);--未生成年假原因
  
    CURSOR CUR_EMP IS
                      SELECT T.EMPID,
                             T.LOCAL_NAME,
                             T.PERSON_ID,
                             T.DATE_STARTED, --入社日期
                             T.END_PROBATION_DATE,
                             T.CPNY_ID
                        FROM HR_EMPLOYEE T
                       WHERE T.CPNY_ID = VAR_CPNY_ID
                         AND DATE_STARTED IS NOT NULL
                         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
                         AND T.EMP_OFFICE <> '15120'
                         --AND T.EMP_TYPE_CODE NOT IN ('14015550', '14015552') --小时工 、临时工
                         AND T.EMPID NOT LIKE '111111%'
                         AND T.PERSON_ID NOT IN
                             (SELECT PERSON_ID
                                FROM AR_VAC_EMP VAC
                               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                                 AND VAC.IS_LOCKED = 1
                                 --AND BASE_DATE BETWEEN VAC.STRT_DATE AND VAC.END_DATE);
                                 AND VAC.VAC_ID = VAR_YEAR);
  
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
        VAR_REASON_WUJIA := '';
        
        BEGIN
          
          VAR_YEAR_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'YYYY');
          VAR_MONTH_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'MM');
          VAR_DAY_STATRED := TO_CHAR(CUR_EMP_ROW.DATE_STARTED, 'DD');
          
          IF TO_CHAR(SYSDATE,'YYYY/MM/DD') > TO_CHAR(CUR_EMP_ROW.END_PROBATION_DATE,'YYYY/MM/DD') THEN
             IF VAR_YEAR = VAR_YEAR_STATRED THEN
           
               IF TO_NUMBER(VAR_DAY_STATRED) <= 15 THEN
                  VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED);
               ELSE
                  VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - TO_NUMBER(VAR_MONTH_STATRED) - 1;
               END IF;
             
             ELSE 
               VAR_VAC_CNT := TO_NUMBER(VAR_MONTH) - 1;
             END IF;
           ELSE
             VAR_VAC_CNT := 0;
             VAR_REASON_WUJIA := 'Probation staff no annual leave.';--试用员工
           END IF;
           
          --查询当前年假表的当前年是否包含该员工数据
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
          
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   --UPDATE_DATE   = SYSDATE,
                   REASON_WUJIA = VAR_REASON_WUJIA
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               TOT_VAC_CNT,
               LAST_YEAR_VAC,
               PERSON_ID,
               VAC_TP,
               VAC_ID,
               CPNY_ID,
               CREATE_DATE,
               ACTIVITY,
               STRT_DATE,
               END_DATE,
               REASON_WUJIA,
               CREATED_IP,
               CREATED_BY)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               0,
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               TO_DATE(VAR_YEAR || '-01-01','YYYY-MM-DD'),
               TO_DATE(VAR_YEAR || '-12-31','YYYY-MM-DD'),
               VAR_REASON_WUJIA,
               VAR_IP,
               VAR_CREATED_BY);
          END IF;
        
        END;
      
      END LOOP;
    
      CLOSE CUR_EMP;
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('---------VAR_YEAR_CNT error-----------: ' ||
                             CUR_EMP_ROW.LOCAL_NAME);
        IF CUR_EMP%ISOPEN THEN
          CLOSE CUR_EMP;
        END IF;
      
    END;
  
    COMMIT;
  END;

  /*********************************************************************************************
      HAE移年年假计算逻辑
  
      注：根据前一年的最终生成的年假总数 - 前一年所有的年假休假申请（审批通过的和正在审批的）
          生成当前年的特殊年假（移年年假）
  **********************************************************************************************/
  
  PROCEDURE AR_CREATE_LAST_YEAR_VAC_HAE(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'HAE'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4)  := TO_CHAR(SYSDATE, 'YYYY');
    
    VAR_LAST_YEAR_CNT NUMBER := 0; --特殊年假天数（移年年假）
    VAR_EMP_CNT       NUMBER := 0;
    VAR_REASON_WUJIA VARCHAR(50);--未生成年假原因                                                 
                                      
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.LOCAL_NAME,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             T.END_PROBATION_DATE,
             T.CPNY_ID
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND DATE_STARTED IS NOT NULL
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         --AND T.EMP_TYPE_CODE NOT IN ('14015550', '14015552') --小时工 、临时工
         AND T.EMPID NOT LIKE '111111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 --AND BASE_DATE BETWEEN VAC.STRT_DATE AND VAC.END_DATE);
                 AND VAC.VAC_ID = VAR_YEAR);
  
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
      
        VAR_EMP_CNT := 0;
      
        BEGIN
          
          /*HAE没有工作满一年直接给12天的情况,所有年假都是上满一个月给一天年假,如此12月就会少一天年假
            所以在这里每次算移年年假的时候,给去年加一天12月份的年假*/
          IF TO_CHAR(SYSDATE,'YYYY/MM/DD') > TO_CHAR(CUR_EMP_ROW.END_PROBATION_DATE,'YYYY/MM/DD') THEN       
            UPDATE AR_VAC_EMP T
                 SET T.TOT_VAC_CNT = TOT_VAC_CNT + 1
               WHERE T.VAC_ID = VAR_YEAR - 1
                 AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
                 AND T.ACTIVITY = 1;
          END IF;
          --移年年假
          BEGIN
            SELECT A.TOT_VAC_CNT + A.ADD_VAC - A.USE_VAC_CNT -
                   AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'CONFIRM') -
                   AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'AFFIRM') AFFIRM_USE_VAC
              INTO VAR_LAST_YEAR_CNT
              FROM AR_VAC_EMP A
             WHERE A.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND A.ACTIVITY = 1
               AND A.VAC_ID = TO_CHAR(TO_NUMBER(VAR_YEAR) - 1);
          EXCEPTION
            WHEN OTHERS THEN
              VAR_LAST_YEAR_CNT := 0;
          END;
          
          IF VAR_LAST_YEAR_CNT < 0 THEN 
            VAR_LAST_YEAR_CNT := 0;
          END IF;
          
          --查询当前年假表的当前年是否包含该员工数据
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
          
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.LAST_YEAR_VAC = NVL(VAR_LAST_YEAR_CNT, 0)
                   --UPDATE_DATE   = SYSDATE
             WHERE T.VAC_ID = VAR_YEAR
               AND t.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND T.ACTIVITY = 1;
          ELSE
            INSERT INTO AR_VAC_EMP
              (VACATION_NO,
               LAST_YEAR_VAC,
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
               NVL(VAR_LAST_YEAR_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               TO_DATE(VAR_YEAR || '-01-01','YYYY-MM-DD'),
               TO_DATE(VAR_YEAR || '-12-31','YYYY-MM-DD'),
               VAR_IP,
               VAR_CREATED_BY);
          END IF;
        
        END;
      
      END LOOP;
    
      CLOSE CUR_EMP;
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('---------VAR_LAST_YEAR_CNT error-----------: ' ||
                             CUR_EMP_ROW.LOCAL_NAME);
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
    BASE_DATE   DATE := TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'),
                                'YYYY-MM-DD');
  
    
  
  BEGIN
  
    UPDATE AR_VAC_EMP T
               SET T.LAST_YEAR_VAC = (SELECT nvl((A.LAST_YEAR_VAC + A.TOT_VAC_CNT + A.ADD_VAC - A.USE_VAC_CNT
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'CONFIRM'))
                   - (AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'AFFIRM'))), 0)
              FROM AR_VAC_EMP A
             WHERE A.PERSON_ID = T.PERSON_ID
               AND A.ACTIVITY = 1
               AND A.VAC_ID = '2022')
                   --UPDATE_DATE   = SYSDATE
             WHERE T.VAC_ID = '2023'
               AND T.ACTIVITY = 1;
  
    
  
    COMMIT;
  END;

  /*********************************************************************************************
      SPC_SH年假计算逻辑
  
      注：每个员工的年假为进入公司一年开始享有年假。从1月1日开始到12月31日为统计周期，
          入职日期不满一年的按照实际天数折算，公式=当年的入职天数/365*当年年假天数。
          入职年份1年-10年 为5天。10年-20年为10天，20年以上为 15天。
          需要增加额外认定工龄。当年假年底清零。1月1日零点零分准时清零。
          12月31日前必须安排休完。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_SH(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_SH'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
    --VAR_YEAR       VARCHAR(4) := '2016';
  
    VAR_VAC_STANDARD     NUMBER := 0; --年假标准
    VAR_VAC_OLD_STANDARD NUMBER := 0; --原年假标准
    VAR_VAC_CNT          NUMBER := 0; --年假天数
    VAR_VAC_CNT_TEMP     NUMBER := 0;
    VAR_EMP_CNT          NUMBER := 0;
    VAR_START_DATE       DATE := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
    VAR_END_DATE         DATE := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
  
    --年假计算基准日期 默认为当天   可以按需要修改
    BASE_DATE DATE := TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'), 'YYYY-MM-DD');
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             ADD_MONTHS(T.DATE_STARTED, 12 - NVL(T.AFFIRM_WORK_AGE, 0)) ONEYEARDATE, -- 满一年日期
             ADD_MONTHS(T.DATE_STARTED, 120 - NVL(T.AFFIRM_WORK_AGE, 0)) TENYEARDATE, --满十年日期
             ADD_MONTHS(T.DATE_STARTED, 240 - NVL(T.AFFIRM_WORK_AGE, 0)) TWENTYYEARDATE, -- 满二十年日期
             TRUNC(MONTHS_BETWEEN(BASE_DATE + 1, T.DATE_STARTED)) INJOBTIME, --在职时间
             T.AFFIRM_WORK_AGE OUTWORKYEARS1, --认定经历月数,
             TRUNC(MONTHS_BETWEEN(TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'),
                                          'YYYY-MM-DD') + 1,
                                  T.DATE_STARTED) +
                   NVL(T.AFFIRM_WORK_AGE, 0)) WORKALLYEARS, -- 累计工龄=(认定经历月数+(SYSDATE-最初入社日期))
             TO_CHAR(DATE_STARTED, 'YYYY') JOVAR_YEAR, --入职所在年,
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') NOWDAY,
             TRUNC(MONTHS_BETWEEN(BASE_DATE - 1, T.DATE_STARTED)) +
             NVL(T.AFFIRM_WORK_AGE, 0) WORKALLYEARSOLD, -- 当前日期前累计工龄
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') CALDAY,
             TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD') LASTDAYNOWYEAR,
             CASE
               WHEN T.DATE_STARTED >
                    TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD') THEN
                T.DATE_STARTED
               ELSE
                TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD')
             END FIRSTDAYNOWYEAR
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '11111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR);
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    --基准日期   用与页面传入基准日期
    /*IF IN_BASE_DATE IS NOT NULL THEN
      BASE_DATE := TO_DATE(IN_BASE_DATE, 'YYYY.MM.DD');
    END IF;
    
    IF BASE_DATE < SYSDATE THEN
      BASE_DATE := SYSDATE;
    END IF;*/
  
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
        VAR_START_DATE   := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
        VAR_END_DATE     := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_STANDARD := AR_GET_VARCTION_BASE(CUR_EMP_ROW.WORKALLYEARS,
                                                   VAR_CPNY_ID);
          --当前年入职人员开始日期为入社日期
          IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
            VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
          END IF;
          --年假标准不是0的时候
          IF VAR_VAC_STANDARD > 0 THEN
            IF TO_CHAR(CUR_EMP_ROW.FIRSTDAYNOWYEAR, 'MMDD') = '0101' THEN
              --验证 1、10、20年日期是否在当前年,是否已经到了节点日期
              IF CUR_EMP_ROW.ONEYEARDATE BETWEEN
                 CUR_EMP_ROW.FIRSTDAYNOWYEAR AND CUR_EMP_ROW.LASTDAYNOWYEAR --一年节点
               THEN
                VAR_START_DATE := CUR_EMP_ROW.ONEYEARDATE;
                IF CUR_EMP_ROW.ONEYEARDATE > CUR_EMP_ROW.CALDAY --一年节点大于于当前日期
                 THEN
                  VAR_VAC_CNT :=    ROUND(VAR_VAC_STANDARD *
                                 ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                 CUR_EMP_ROW.ONEYEARDATE + 1) / 365),
                                            0);
                ELSIF CUR_EMP_ROW.ONEYEARDATE <= CUR_EMP_ROW.CALDAY --一年节点大于等于当前日期，开始折算
                 THEN
                  VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('12',
                                                           VAR_CPNY_ID);
                  VAR_VAC_CNT      :=    ROUND(VAR_VAC_STANDARD *
                                      ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                      CUR_EMP_ROW.ONEYEARDATE + 1) / 365),
                                            0);
                
                END IF;
              ELSIF CUR_EMP_ROW.TENYEARDATE BETWEEN
                    CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                    CUR_EMP_ROW.LASTDAYNOWYEAR --10年节点
               THEN
                IF CUR_EMP_ROW.TENYEARDATE > CUR_EMP_ROW.CALDAY --还没到满10年节点
                 THEN
                  VAR_VAC_CNT := VAR_VAC_STANDARD;
                ELSIF CUR_EMP_ROW.TENYEARDATE <= CUR_EMP_ROW.CALDAY --到满10年节点,并超出
                 THEN
                  --10年前年假标准
                  VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('12',
                                                               VAR_CPNY_ID);
                  --10年到20年之间年假标准
                  VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('120',
                                                           VAR_CPNY_ID);
                  VAR_VAC_CNT      := ROUND(VAR_VAC_STANDARD *
                                            ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                            CUR_EMP_ROW.TENYEARDATE + 1) / 365),
                                            0) +
                                     
                                      ROUND(VAR_VAC_OLD_STANDARD *
                                            ((CUR_EMP_ROW.TENYEARDATE -
                                            CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365),
                                            0);
                END IF;
              ELSIF CUR_EMP_ROW.TWENTYYEARDATE BETWEEN
                    CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                    CUR_EMP_ROW.LASTDAYNOWYEAR --20年节点
               THEN
                IF CUR_EMP_ROW.TWENTYYEARDATE > CUR_EMP_ROW.CALDAY THEN
                  VAR_VAC_CNT := VAR_VAC_STANDARD;
                ELSIF CUR_EMP_ROW.TWENTYYEARDATE <= CUR_EMP_ROW.CALDAY THEN
                  --10年到20年之间年假标准
                  VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('120',
                                                               VAR_CPNY_ID);
                
                  --20年假标准
                  VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('240',
                                                           VAR_CPNY_ID);
                
                  VAR_VAC_CNT := ROUND(VAR_VAC_STANDARD *
                                       ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                       CUR_EMP_ROW.TWENTYYEARDATE + 1) / 365),
                                       0) + ROUND(VAR_VAC_OLD_STANDARD *
                                                  ((CUR_EMP_ROW.TWENTYYEARDATE -
                                                  CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365),
                                                  0);
                
                END IF;
              ELSE
              
                --不是当年1、10、20节点的人
                IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
                  VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
                  VAR_VAC_CNT    := ROUND(VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.DATE_STARTED + 1) / 365),
                                                  0);
                ELSE
                  VAR_START_DATE := CUR_EMP_ROW.FIRSTDAYNOWYEAR;
                  VAR_VAC_CNT    := VAR_VAC_STANDARD;
                END IF;
              END IF;
            ELSE
              VAR_START_DATE := CUR_EMP_ROW.FIRSTDAYNOWYEAR;
              VAR_VAC_CNT    := ROUND(VAR_VAC_STANDARD *
                                      ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                      CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365),
                                      0);
            END IF;
          END IF;
        
          /*以日为单位折算出的年假天数有小数位的，小于0.5天的，按0.5天处理；大于0.5天的，按1天处理。 */
          IF INSTR(VAR_VAC_CNT, '.') > 0 THEN
            VAR_VAC_CNT_TEMP := TO_NUMBER('0' ||
                                          SUBSTR(VAR_VAC_CNT,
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
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   T.STRT_DATE   = VAR_START_DATE,
                   T.END_DATE    = VAR_END_DATE,
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP,
                   WORK_MONTH    = TRUNC(CUR_EMP_ROW.WORKALLYEARS)
             WHERE T.VAC_ID = VAR_YEAR
               AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID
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
               CREATED_BY,
               WORK_MONTH)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               VAR_START_DATE,
               VAR_END_DATE,
               VAR_IP,
               VAR_CREATED_BY,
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
  END;

  /*********************************************************************************************
      SPC_NJ年假计算逻辑
  
      注：每个员工的年假为进入公司一年开始享有年假。从1月1日开始到12月31日为统计周期，
          入职日期不满一年的按照实际天数折算，公式=当年的入职天数/365*当年年假天数。
          入职年份1年-10年 为5天。10年-20年为10天，20年以上为 15天。
          剩余年假移到下一年
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_NJ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_NJ'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_STANDARD     NUMBER := 0; --年假标准
    VAR_VAC_OLD_STANDARD NUMBER := 0; --原年假标准
    VAR_VAC_CNT          NUMBER := 0; --年假天数
    VAR_VAC_CNT_TEMP     NUMBER := 0;
    VAR_EMP_CNT          NUMBER := 0;
    VAR_START_DATE       DATE := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
    VAR_END_DATE         DATE := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
    VAR_LAST_YEAR_CNT    NUMBER := 0;
  
    --年假计算基准日期 默认为当天   可以按需要修改
    BASE_DATE DATE := TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'), 'YYYY-MM-DD');
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             NVL(DATE_GROUP_ENTRY, T.DATE_STARTED) DATE_STARTED, --入社日期
             ADD_MONTHS(NVL(DATE_GROUP_ENTRY, T.DATE_STARTED),
                        12 - NVL(T.AFFIRM_WORK_AGE, 0)) ONEYEARDATE, -- 满一年日期
             ADD_MONTHS(NVL(DATE_GROUP_ENTRY, T.DATE_STARTED),
                        120 - NVL(T.AFFIRM_WORK_AGE, 0)) TENYEARDATE, --满十年日期
             ADD_MONTHS(NVL(DATE_GROUP_ENTRY, T.DATE_STARTED),
                        240 - NVL(T.AFFIRM_WORK_AGE, 0)) TWENTYYEARDATE, -- 满二十年日期
             TRUNC(MONTHS_BETWEEN(BASE_DATE + 1,
                                  NVL(DATE_GROUP_ENTRY, T.DATE_STARTED))) INJOBTIME, --在职时间
             T.AFFIRM_WORK_AGE OUTWORKYEARS1, --认定经历月数,
             TRUNC(MONTHS_BETWEEN(TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'),
                                          'YYYY-MM-DD') + 1,
                                  NVL(DATE_GROUP_ENTRY, T.DATE_STARTED)) +
                   NVL(T.AFFIRM_WORK_AGE, 0)) WORKALLYEARS, -- 累计工龄=(认定经历月数+(SYSDATE-最初入社日期))
             TO_CHAR(DATE_STARTED, 'YYYY') JOVAR_YEAR, --入职所在年,
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') NOWDAY,
             TRUNC(MONTHS_BETWEEN(BASE_DATE - 1,
                                  NVL(DATE_GROUP_ENTRY, T.DATE_STARTED))) +
             NVL(T.AFFIRM_WORK_AGE, 0) WORKALLYEARSOLD, -- 当前日期前累计工龄
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') CALDAY,
             TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD') LASTDAYNOWYEAR,
             TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD') FIRSTDAYNOWYEAR,
             EMP_TYPE_CODE
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '11111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR);
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    --基准日期   用与页面传入基准日期
    /*IF IN_BASE_DATE IS NOT NULL THEN
      BASE_DATE := TO_DATE(IN_BASE_DATE, 'YYYY.MM.DD');
    END IF;
    
    IF BASE_DATE < SYSDATE THEN
      BASE_DATE := SYSDATE;
    END IF;*/
  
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
        VAR_START_DATE   := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
        VAR_END_DATE     := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_STANDARD := AR_GET_VARCTION_BASE(CUR_EMP_ROW.WORKALLYEARS,
                                                   VAR_CPNY_ID);
          --当前年入职人员开始日期为入社日期
          IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
            VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
          END IF;
          --年假标准不是0的时候
          IF VAR_VAC_STANDARD > 0 THEN
            --验证 1、10、20年日期是否在当前年,是否已经到了节点日期
            IF CUR_EMP_ROW.ONEYEARDATE BETWEEN CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
               CUR_EMP_ROW.LASTDAYNOWYEAR --一年节点
             THEN
              VAR_START_DATE := CUR_EMP_ROW.FIRSTDAYNOWYEAR;
              IF CUR_EMP_ROW.ONEYEARDATE > CUR_EMP_ROW.CALDAY --一年节点大于于当前日期
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              ELSIF CUR_EMP_ROW.ONEYEARDATE <= CUR_EMP_ROW.CALDAY --一年节点大于等于当前日期，开始折算
               THEN
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('12', VAR_CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              
              END IF;
            ELSIF CUR_EMP_ROW.TENYEARDATE BETWEEN
                  CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                  CUR_EMP_ROW.LASTDAYNOWYEAR --10年节点
             THEN
              IF CUR_EMP_ROW.TENYEARDATE > CUR_EMP_ROW.CALDAY --还没到满10年节点
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TENYEARDATE <= CUR_EMP_ROW.CALDAY --到满10年节点,并超出
               THEN
                --10年前年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('12',
                                                             VAR_CPNY_ID);
                --10年到20年之间年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('120', VAR_CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.TENYEARDATE + 1) / 365) +
                                    VAR_VAC_OLD_STANDARD *
                                    ((CUR_EMP_ROW.TENYEARDATE -
                                    CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              END IF;
            ELSIF CUR_EMP_ROW.TWENTYYEARDATE BETWEEN
                  CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                  CUR_EMP_ROW.LASTDAYNOWYEAR --20年节点
             THEN
              IF CUR_EMP_ROW.TWENTYYEARDATE > CUR_EMP_ROW.CALDAY THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TWENTYYEARDATE <= CUR_EMP_ROW.CALDAY THEN
                --10年到20年之间年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('120',
                                                             VAR_CPNY_ID);
                --20年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('240', VAR_CPNY_ID);
              
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.TWENTYYEARDATE + 1) / 365) +
                               VAR_VAC_OLD_STANDARD *
                               ((CUR_EMP_ROW.TWENTYYEARDATE -
                               CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              
              END IF;
            ELSE
            
              --不是当年1、10、20节点的人
              IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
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
        
          /*以日为单位折算出的年假天数有小数位的，小于0.5天的，按0.5天处理；大于0.5天的，按1天处理。 */
          IF INSTR(VAR_VAC_CNT, '.') > 0 THEN
            VAR_VAC_CNT_TEMP := TO_NUMBER('0' ||
                                          SUBSTR(VAR_VAC_CNT,
                                                 INSTR(VAR_VAC_CNT, '.'),
                                                 2));
            IF VAR_VAC_CNT_TEMP > 0.5 THEN
              VAR_VAC_CNT := ROUND(VAR_VAC_CNT);
            ELSE
              VAR_VAC_CNT := TO_NUMBER(SUBSTR(VAR_VAC_CNT,
                                              0,
                                              INSTR(VAR_VAC_CNT, '.') - 1) || '');
            END IF;
          END IF;
          SELECT COUNT(1)
            INTO VAR_EMP_CNT
            FROM AR_VAC_EMP T
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          --移年年假
          BEGIN
            SELECT A.LAST_YEAR_VAC + A.TOT_VAC_CNT + A.ADD_VAC - A.MENT_VAC -
                   A.USE_VAC_CNT -
                   AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'CONFIRM') -
                   AR_USE_VACATION(TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
                                   TO_CHAR(A.END_DATE, 'YYYY/MM/DD'),
                                   A.CPNY_ID,
                                   A.PERSON_ID,
                                   'AFFIRM') AFFIRM_USE_VAC
              INTO VAR_LAST_YEAR_CNT
              FROM AR_VAC_EMP A
             WHERE A.PERSON_ID = CUR_EMP_ROW.PERSON_ID
               AND A.ACTIVITY = 1
               AND A.VAC_ID = TO_CHAR(TO_NUMBER(VAR_YEAR) - 1);
          EXCEPTION
            WHEN OTHERS THEN
              VAR_LAST_YEAR_CNT := 0;
          END;
          --韩国人和临时工没有年假（后加mxq）
          IF CUR_EMP_ROW.EMP_TYPE_CODE IN ('10418','14015550','14015552') THEN 
            VAR_VAC_CNT :=0;
            VAR_LAST_YEAR_CNT :=0;
          END IF ;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT   = NVL(VAR_VAC_CNT, 0),
                   T.LAST_YEAR_VAC = VAR_LAST_YEAR_CNT,
                   T.STRT_DATE     = VAR_START_DATE,
                   T.END_DATE      = VAR_END_DATE,
                   UPDATE_DATE     = SYSDATE,
                   WORK_MONTH      = TRUNC(CUR_EMP_ROW.WORKALLYEARS)
             WHERE T.VAC_ID = VAR_YEAR
               AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID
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
               CREATED_BY,
               WORK_MONTH,
               LAST_YEAR_VAC)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               VAR_START_DATE,
               VAR_END_DATE,
               VAR_IP,
               VAR_CREATED_BY,
               CUR_EMP_ROW.WORKALLYEARS,
               VAR_LAST_YEAR_CNT);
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
  
      注：每个员工的年假为进入公司一年开始享有年假。从1月1日开始到12月31日为统计周期，
          入职日期不满一年的按照实际天数折算，公式=当年的入职天数/365*当年年假天数。
          入职年份1年-10年 为5天。10年-20年为10天，20年以上为 15天。
          需要增加额外认定工龄。当年假年底清零。1月1日零点零分准时清零。
          12月31日前必须安排休完。
  **********************************************************************************************/
  PROCEDURE AR_CREATE_VAC_SPC_HZ(IN_CREATED_IP VARCHAR2,
                                 IN_CREATED_BY VARCHAR2) IS
  
    VAR_CPNY_ID    VARCHAR(10) := 'SPC_HZ'; --法人代码
    VAR_IP         VARCHAR(20) := sys_context('userenv', 'ip_address');
    VAR_CREATED_BY VARCHAR(20) := 'AUTO';
    VAR_YEAR       VARCHAR(4) := TO_CHAR(SYSDATE, 'YYYY');
  
    VAR_VAC_STANDARD     NUMBER := 0; --年假标准
    VAR_VAC_OLD_STANDARD NUMBER := 0; --原年假标准
    VAR_VAC_CNT          NUMBER := 0; --年假天数
    VAR_VAC_CNT_TEMP     NUMBER := 0;
    VAR_EMP_CNT          NUMBER := 0;
    VAR_START_DATE       DATE := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
    VAR_END_DATE         DATE := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
  
    --年假计算基准日期 默认为当天   可以按需要修改
    BASE_DATE DATE := TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'), 'YYYY-MM-DD');
  
    CURSOR CUR_EMP IS
      SELECT T.EMPID,
             T.PERSON_ID,
             T.DATE_STARTED, --入社日期
             ADD_MONTHS(T.DATE_STARTED, 12 - NVL(T.AFFIRM_WORK_AGE, 0)) ONEYEARDATE, -- 满一年日期
             ADD_MONTHS(T.DATE_STARTED, 120 - NVL(T.AFFIRM_WORK_AGE, 0)) TENYEARDATE, --满十年日期
             ADD_MONTHS(T.DATE_STARTED, 240 - NVL(T.AFFIRM_WORK_AGE, 0)) TWENTYYEARDATE, -- 满二十年日期
             TRUNC(MONTHS_BETWEEN(BASE_DATE + 1, T.DATE_STARTED)) INJOBTIME, --在职时间
             T.AFFIRM_WORK_AGE OUTWORKYEARS1, --认定经历月数,
             TRUNC(MONTHS_BETWEEN(TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'),
                                          'YYYY-MM-DD') + 1,
                                  T.DATE_STARTED) +
                   NVL(T.AFFIRM_WORK_AGE, 0)) WORKALLYEARS, -- 累计工龄=(认定经历月数+(SYSDATE-最初入社日期))
             TO_CHAR(DATE_STARTED, 'YYYY') JOVAR_YEAR, --入职所在年,
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') NOWDAY,
             TRUNC(MONTHS_BETWEEN(BASE_DATE - 1, T.DATE_STARTED)) +
             NVL(T.AFFIRM_WORK_AGE, 0) WORKALLYEARSOLD, -- 当前日期前累计工龄
             TO_DATE(TO_CHAR(BASE_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD') CALDAY,
             TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD') LASTDAYNOWYEAR,
             TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD') FIRSTDAYNOWYEAR
        FROM HR_EMPLOYEE T
       WHERE T.CPNY_ID = VAR_CPNY_ID
         AND (T.DATE_LEFT IS NULL OR T.DATE_LEFT > SYSDATE)
         AND T.EMP_OFFICE <> '15120'
         AND T.EMPID NOT LIKE '11111%'
         AND T.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM AR_VAC_EMP VAC
               WHERE VAC.CPNY_ID = VAR_CPNY_ID
                 AND VAC.IS_LOCKED = 1
                 AND VAC.VAC_ID = VAR_YEAR);
  
  BEGIN
  
    IF IN_CREATED_IP IS NOT NULL THEN
      VAR_IP         := IN_CREATED_IP;
      VAR_CREATED_BY := IN_CREATED_BY;
    END IF;
  
    --基准日期   用与页面传入基准日期
    /*IF IN_BASE_DATE IS NOT NULL THEN
      BASE_DATE := TO_DATE(IN_BASE_DATE, 'YYYY.MM.DD');
    END IF;
    
    IF BASE_DATE < SYSDATE THEN
      BASE_DATE := SYSDATE;
    END IF;*/
  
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
        VAR_START_DATE   := TO_DATE(VAR_YEAR || '-01-01', 'YYYY-MM-DD');
        VAR_END_DATE     := TO_DATE(VAR_YEAR || '-12-31', 'YYYY-MM-DD');
      
        BEGIN
        
          --直接根据累计工龄查询出年假标准
          VAR_VAC_STANDARD := AR_GET_VARCTION_BASE(CUR_EMP_ROW.WORKALLYEARS,
                                                   VAR_CPNY_ID);
          --当前年入职人员开始日期为入社日期
          IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
            VAR_START_DATE := CUR_EMP_ROW.DATE_STARTED;
          END IF;
          --年假标准不是0的时候
          IF VAR_VAC_STANDARD > 0 THEN
            --验证 1、10、20年日期是否在当前年,是否已经到了节点日期
            IF CUR_EMP_ROW.ONEYEARDATE BETWEEN CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
               CUR_EMP_ROW.LASTDAYNOWYEAR --一年节点
             THEN
              VAR_START_DATE := CUR_EMP_ROW.ONEYEARDATE;
              IF CUR_EMP_ROW.ONEYEARDATE > CUR_EMP_ROW.CALDAY --一年节点大于于当前日期
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              ELSIF CUR_EMP_ROW.ONEYEARDATE <= CUR_EMP_ROW.CALDAY --一年节点大于等于当前日期，开始折算
               THEN
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('12', VAR_CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.ONEYEARDATE + 1) / 365);
              
              END IF;
            ELSIF CUR_EMP_ROW.TENYEARDATE BETWEEN
                  CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                  CUR_EMP_ROW.LASTDAYNOWYEAR --10年节点
             THEN
              IF CUR_EMP_ROW.TENYEARDATE > CUR_EMP_ROW.CALDAY --还没到满10年节点
               THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TENYEARDATE <= CUR_EMP_ROW.CALDAY --到满10年节点,并超出
               THEN
                --10年前年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('12',
                                                             VAR_CPNY_ID);
                --10年到20年之间年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('120', VAR_CPNY_ID);
                VAR_VAC_CNT      := VAR_VAC_STANDARD *
                                    ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                                    CUR_EMP_ROW.TENYEARDATE + 1) / 365) +
                                    VAR_VAC_OLD_STANDARD *
                                    ((CUR_EMP_ROW.TENYEARDATE -
                                    CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              END IF;
            ELSIF CUR_EMP_ROW.TWENTYYEARDATE BETWEEN
                  CUR_EMP_ROW.FIRSTDAYNOWYEAR AND
                  CUR_EMP_ROW.LASTDAYNOWYEAR --20年节点
             THEN
              IF CUR_EMP_ROW.TWENTYYEARDATE > CUR_EMP_ROW.CALDAY THEN
                VAR_VAC_CNT := VAR_VAC_STANDARD;
              ELSIF CUR_EMP_ROW.TWENTYYEARDATE <= CUR_EMP_ROW.CALDAY THEN
                --10年到20年之间年假标准
                VAR_VAC_OLD_STANDARD := AR_GET_VARCTION_BASE('120',
                                                             VAR_CPNY_ID);
                --20年假标准
                VAR_VAC_STANDARD := AR_GET_VARCTION_BASE('240', VAR_CPNY_ID);
              
                VAR_VAC_CNT := VAR_VAC_STANDARD *
                               ((CUR_EMP_ROW.LASTDAYNOWYEAR -
                               CUR_EMP_ROW.TWENTYYEARDATE + 1) / 365) +
                               VAR_VAC_OLD_STANDARD *
                               ((CUR_EMP_ROW.TWENTYYEARDATE -
                               CUR_EMP_ROW.FIRSTDAYNOWYEAR) / 365);
              
              END IF;
            ELSE
            
              --不是当年1、10、20节点的人
              IF CUR_EMP_ROW.JOVAR_YEAR = VAR_YEAR THEN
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
        
          /*以日为单位折算出的年假天数有小数位的，小于0.5天的，按0.5天处理；大于0.5天的，按1天处理。 */
          IF INSTR(VAR_VAC_CNT, '.') > 0 THEN
            VAR_VAC_CNT_TEMP := TO_NUMBER('0' ||
                                          SUBSTR(VAR_VAC_CNT,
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
           WHERE T.VAC_ID = VAR_YEAR
             AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID;
        
          IF VAR_EMP_CNT > 0 THEN
            UPDATE AR_VAC_EMP T
               SET T.TOT_VAC_CNT = NVL(VAR_VAC_CNT, 0),
                   T.STRT_DATE   = VAR_START_DATE,
                   T.END_DATE    = VAR_END_DATE,
                   UPDATE_DATE   = SYSDATE,
                   UPDATED_BY    = VAR_CREATED_BY,
                   UPDATED_IP    = VAR_IP,
                   WORK_MONTH    = TRUNC(CUR_EMP_ROW.WORKALLYEARS)
             WHERE T.VAC_ID = VAR_YEAR
               AND T.PERSON_ID = CUR_EMP_ROW.PERSON_ID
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
               CREATED_BY,
               WORK_MONTH)
            VALUES
              (AR_VAC_EMP_SEQ.NEXTVAL,
               NVL(VAR_VAC_CNT, 0),
               CUR_EMP_ROW.PERSON_ID,
               '2637',
               VAR_YEAR,
               VAR_CPNY_ID,
               SYSDATE,
               1,
               VAR_START_DATE,
               VAR_END_DATE,
               VAR_IP,
               VAR_CREATED_BY,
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
  END;

  /******************************
    获取已使用年假天数
    1 14014306  提交
    2 14014307  审批中
    3 14014308  通过
    4 14014309  否决
    5 14014310  撤回
  *******************************/
  FUNCTION GET_USE_VAC(V_YEAR      IN VARCHAR2,
                       V_CPNY_ID   IN VARCHAR2,
                       V_PERSON_ID IN VARCHAR2,
                       V_TYPE      IN VARCHAR2) RETURN VARCHAR2 IS
    VAR_NUMBER NUMBER(4, 3) := 0;
  
    VAR_START_DATE VARCHAR(10);
    VAR_END_DATE   VARCHAR(10);
    VAR_DAY_HORS   VARCHAR(10);
  BEGIN
    --先取出开始、结束时间
    SELECT TO_CHAR(A.STRT_DATE, 'YYYY/MM/DD'),
           TO_CHAR(A.END_DATE, 'YYYY/MM/DD')
      INTO VAR_START_DATE, VAR_END_DATE
      FROM AR_VAC_EMP A
     WHERE A.PERSON_ID = V_PERSON_ID
       AND A.VAC_ID = V_YEAR;
  
    IF V_TYPE = 'CONFIRM' THEN
      EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY/ ar_get_day_hours('''||V_PERSON_ID ||''',A.AR_DATE_STR)), 0) 
                              FROM AR_DETAIL_' ||
                        V_CPNY_ID || ' A
                             WHERE A.AR_DATE_STR NETWEEN ''' ||
                        VAR_START_DATE || ''' AND ''' || VAR_END_DATE || '''
                               AND A.ITEM_NO = ''141456''
                               AND A.PERSON_ID =  ''' ||
                        V_PERSON_ID || ''''
        INTO VAR_NUMBER;
    ELSE
      SELECT NVL(SUM(NVL(APPLY_LENGTH / ar_get_day_hours(V_PERSON_ID,TO_CHAR(ESS.LEAVE_FROM_TIME,'YYYY/MM/DD')), 0)), 0)
        INTO VAR_NUMBER
        FROM ESS_LEAVE_APPLY_TB ESS
       WHERE ESS.PERSON_ID = V_PERSON_ID
         AND ESS.LEAVE_TYPE_CODE = '26'
         AND (ESS.AFFIRM_FLAG NOT IN ('14014309', '14014310') AND
             ESS.CONFIRM_FLAG <> '2')
         AND ESS.CONFIRM_FLAG <> '1'
         AND ESS.ACTIVITY = '1'
         AND LEAVE_FROM_TIME BETWEEN TO_DATE(VAR_START_DATE, 'YYYY/MM/DD') AND
             TO_DATE(VAR_END_DATE, 'YYYY/MM/DD');
    END IF;
  
    RETURN VAR_NUMBER;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
    IF V_DATE IS NOT NULL THEN
      val := TO_DATE(nvl(V_DATE, 'a'), 'YYYYMMDD');
    END IF;
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE;

END PKG_VAC_MANAGE;
/

