CREATE OR REPLACE FUNCTION "GET_PA_INSURANCEBASE_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                      IN_PERSONID VARCHAR2,
                                                      IN_POST_FAMILY_NO VARCHAR2,--职群
                                                      IN_END_PROBATION_DATE DATE,--转正日期
                                                      IN_DATE_LEFT DATE,
                                                      IN_P_BASIC_SALARY_STD NUMBER,--基本工资标准
                                                      IN_P_LONG_ATTENDANCE_ALLOW_STD NUMBER,--工龄补贴标准
                                                      IN_P_TRANSPORTATION_ALLOW_STD NUMBER --交通补贴标准
                                                      )
  RETURN NUMBER IS
  VAR_FEE               NUMBER := 0; --保险基数
  VAR_TEMP              NUMBER ;
  VAR_REGULAR_DAYS      NUMBER := 0; --正式天数（发放日期前月的1~31号）
  VAR_UNPAIDLEAVE_DAYS  NUMBER := 0; --无薪假天数（发放日期前月的1~31号）
  VAR_PAY_DATE          DATE;
  VAR_LAST_START_DATE   VARCHAR2(20);
  VAR_LAST_END_DATE   VARCHAR2(20);
  VAR_PROB_START_DATE   VARCHAR2(20); --试用参考开始日期
  VAR_PROB_END_DATE   VARCHAR2(20);   --试用参考结束日期
  VAR_REGU_START_DATE   VARCHAR2(20); --正式参考开始日期
  VAR_REGU_END_DATE   VARCHAR2(20);   --正式参考结束日期
  VAR_REGU_REGULAR_DAYS      NUMBER := 0; --正式员工正式天数（发放日期前月的1~20号）
  VAR_REGU_UNPAIDLEAVE_DAYS  NUMBER := 0; --正式员工无薪假天数（发放日期前月的1~20号）
  VAR_PROB_UNPAIDLEAVE_DAYS  NUMBER := 0; --试用员工无薪假天数（发放日期前月的1~14号）
  VAR_INSURANCE_FLAG  NUMBER := 0;
  /******************************************************************************
     NAME:       GET_PA_INSURANCEBASE_F
     PURPOSE:    获取 保险基数
     基本工资标准 + 职责津贴标准 + 工龄补贴标准 + 交通补贴标准
     保险基数中 职责津贴和工龄补贴
     以上个月15号为基准
     如果15号之前发生了职责变化 按照变化后的 如果15号以后变化的 按照变化前的
     如果15号之前员工转正了 就有工龄补贴 如果15号以后转正的 没有工龄补贴
     
     NEW PURPOSE: 获取保险基数
     生产职:基本工资标准 + 职责津贴标准 + 工龄补贴标准 + 交通补贴标准
     管理职:基本工资标准 + 职责津贴标准
     试用期转正员工:
                 参考周期为,发放月前月的1-14号
                 如果期间内转正并且没有无薪假  则需要上保险
                 其他情况  不上保险
     正式工当月离职:
                 参考周期为,发放月签约的1-20号
                 如果期间内离职,并且(正式天数 - 无薪假天数) <= 14  则不需要上保险
                 其他情况  上保险
                 
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017/12/6  Esprince       1. Created this procedure.
     1.1        2018/5/12  lipeng         2. Updated this procedure.
  ******************************************************************************/

BEGIN
    /*获取支付日期*/
    SELECT PAY_DATE
      INTO VAR_PAY_DATE
      FROM PA_PAY_SCHEDULE
     WHERE PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO;
    
    /*获取考勤月开始日期*/
    /*SELECT TO_CHAR(TRUNC(ADD_MONTHS(VAR_PAY_DATE, -1), 'MM'), 'YYYY/MM/DD')
      INTO VAR_LAST_START_DATE
      FROM DUAL;*/
    /*获取考勤月结束日期*/
    /*SELECT TO_CHAR(TRUNC(VAR_PAY_DATE, 'MM') - 1, 'YYYY/MM/DD') 
      INTO VAR_LAST_END_DATE
      FROM DUAL;*/
      
    /*获取正式员工参考区间开始日期*/
    SELECT TO_CHAR(ADD_MONTHS(VAR_PAY_DATE, -1), 'YYYY/MM') || '/01'
      INTO VAR_REGU_START_DATE
      FROM DUAL;
    /*获取正式员工参考区间结束日期*/
    SELECT TO_CHAR(ADD_MONTHS(VAR_PAY_DATE, -1), 'YYYY/MM') || '/20'
      INTO VAR_REGU_END_DATE
      FROM DUAL;
    /*获取试用员工参考区间开始日期*/
    SELECT TO_CHAR(ADD_MONTHS(VAR_PAY_DATE, -1), 'YYYY/MM') || '/01'
      INTO VAR_PROB_START_DATE
      FROM DUAL;
    /*获取试用员工参考区间结束日期*/
    SELECT TO_CHAR(ADD_MONTHS(VAR_PAY_DATE, -1), 'YYYY/MM') || '14'
      INTO VAR_PROB_END_DATE
      FROM DUAL;
    
    /*IF IN_DATE_LEFT IS NOT NULL AND TO_CHAR(IN_DATE_LEFT,'YYYY/MM/DD') <= VAR_LAST_END_DATE THEN
       SELECT COUNT(1)
        INTO VAR_REGULAR_DAYS
        FROM (SELECT MAX(SHIFT_NO) SHIFT_NO,
                     MAX(DATE_TYPE_REAL) DATE_TYPE_REAL,
                     MAX(STATUS_CODE) STATUS_CODE
                FROM AR_DETAIL_HTSV
               WHERE PERSON_ID = IN_PERSONID
                 AND AR_DATE_STR BETWEEN (SELECT TO_CHAR(TRUNC(ADD_MONTHS(VAR_PAY_DATE, -1),'MM'),'YYYY/MM/DD') FROM DUAL) AND 
                                         (SELECT TO_CHAR(TRUNC(VAR_PAY_DATE,'MM')-1,'YYYY/MM/DD') FROM DUAL)
               GROUP BY AR_DATE_STR) AR
       WHERE (AR.SHIFT_NO <> '14015838' OR AR.DATE_TYPE_REAL IN ('90000425', '1442')) AND
        AR.STATUS_CODE <> '10420';
    ELSE
      
      --获取支付日期前月的正式天数（26-试用天数
      SELECT 26 - COUNT(1)
        INTO VAR_REGULAR_DAYS
        FROM (SELECT MAX(SHIFT_NO) SHIFT_NO,
                     MAX(DATE_TYPE_REAL) DATE_TYPE_REAL,
                     MAX(STATUS_CODE) STATUS_CODE
                FROM AR_DETAIL_HTSV
               WHERE PERSON_ID = IN_PERSONID
                 AND AR_DATE_STR BETWEEN (SELECT TO_CHAR(TRUNC(ADD_MONTHS(VAR_PAY_DATE, -1),'MM'),'YYYY/MM/DD') FROM DUAL) AND 
                                         (SELECT TO_CHAR(TRUNC(VAR_PAY_DATE,'MM')-1,'YYYY/MM/DD') FROM DUAL)
               GROUP BY AR_DATE_STR) AR
       WHERE (AR.SHIFT_NO <> '14015838' OR AR.DATE_TYPE_REAL IN ('90000425', '1442')) AND
        AR.STATUS_CODE = '10420';
      
    END IF;
    
    --获取支付日期前月的无薪假天数
    SELECT NVL(SUM(QUANTITY),0)
      INTO VAR_UNPAIDLEAVE_DAYS
      FROM AR_DETAIL_HTSV
     WHERE PERSON_ID = IN_PERSONID
       AND AR_DATE_STR BETWEEN (SELECT TO_CHAR(TRUNC(ADD_MONTHS(VAR_PAY_DATE, -1),'MM'),'YYYY/MM/DD') FROM DUAL) AND 
                               (SELECT TO_CHAR(TRUNC(VAR_PAY_DATE,'MM')-1,'YYYY/MM/DD') FROM DUAL)
       AND ITEM_NO IN ('1441443','141454','141464','90000286','90000287','141461')    --事假，一般病假，孩子病假，长期病假，矿工，产假
       AND STATUS_CODE <> '10420'; */
    
    /*获取正式员工计算期间的正式天数*/
      SELECT COUNT(1)
        INTO VAR_REGU_REGULAR_DAYS
        FROM (SELECT MAX(SHIFT_NO) SHIFT_NO,
                     MAX(DATE_TYPE_REAL) DATE_TYPE_REAL,
                     MAX(STATUS_CODE) STATUS_CODE
                FROM AR_DETAIL_HTSV
               WHERE PERSON_ID = IN_PERSONID
                 AND AR_DATE_STR BETWEEN VAR_REGU_START_DATE AND VAR_REGU_END_DATE
               GROUP BY AR_DATE_STR) AR
       WHERE (AR.SHIFT_NO <> '14015838' OR AR.DATE_TYPE_REAL IN ('90000425', '1442')) AND
        AR.STATUS_CODE <> '10420';
       
    /*获取正式员工计算期间的无薪假天数*/
    SELECT NVL(SUM(QUANTITY / AR_GET_FULL_DAY_HOURS(PERSON_ID, AR_DATE_STR, SHIFT_NO, DATE_TYPE_REAL)),0)
      INTO VAR_REGU_UNPAIDLEAVE_DAYS
      FROM AR_DETAIL_HTSV
     WHERE PERSON_ID = IN_PERSONID
       AND AR_DATE_STR BETWEEN VAR_REGU_START_DATE AND VAR_REGU_END_DATE
       AND ITEM_NO IN ('1441443','141454','141464','90000286','90000287','141461')    --事假，一般病假，孩子病假，长期病假，矿工，产假
       AND STATUS_CODE <> '10420';
       
    /*获取试用员工计算期间的无薪假天数*/
    SELECT NVL(SUM(QUANTITY / AR_GET_FULL_DAY_HOURS(PERSON_ID, AR_DATE_STR, SHIFT_NO, DATE_TYPE_REAL)),0)
      INTO VAR_PROB_UNPAIDLEAVE_DAYS
      FROM AR_DETAIL_HTSV
     WHERE PERSON_ID = IN_PERSONID
       AND AR_DATE_STR BETWEEN VAR_REGU_START_DATE AND VAR_REGU_END_DATE
       AND ITEM_NO IN ('1441443','141454','141464','90000286','90000287','141461')    --事假，一般病假，孩子病假，长期病假，矿工，产假
       AND STATUS_CODE = '10420';  
       
       
    -------------**********************************----------------
    /*首先判断是否为正式员工*/
    IF TO_CHAR(IN_END_PROBATION_DATE,'YYYY/MM/DD') < VAR_PROB_START_DATE THEN
       /*判断正式员工是否在考察期间1-20号之间离职*/
       IF IN_DATE_LEFT IS NOT NULL
         AND TO_CHAR(IN_DATE_LEFT,'YYYY/MM/DD') >= VAR_REGU_START_DATE 
         AND TO_CHAR(IN_DATE_LEFT,'YYYY/MM/DD') <= VAR_REGU_END_DATE THEN
          /*判断(正式天数 - 无薪假)是否大于14天*/
          IF (TO_NUMBER(VAR_REGU_REGULAR_DAYS) - TO_NUMBER(VAR_REGU_UNPAIDLEAVE_DAYS)) > 14 OR IN_PERSONID NOT IN ('35449629','43180890','35454373')THEN
            VAR_INSURANCE_FLAG := 1;
          ELSE
            VAR_INSURANCE_FLAG := 0;
          END IF;
         
       ELSE 
         VAR_INSURANCE_FLAG := 1;
       END IF;
    
    ELSE --考察开始日之前为试用状态
       /*如果转正日期在试用考勤周期1-14之间,并且无薪假天数等于0*/
       IF TO_CHAR(IN_END_PROBATION_DATE,'YYYY/MM/DD') >= VAR_PROB_START_DATE
         AND TO_CHAR(IN_END_PROBATION_DATE,'YYYY/MM/DD') <= VAR_PROB_END_DATE
         --AND VAR_PROB_UNPAIDLEAVE_DAYS = 0 
         THEN
         VAR_INSURANCE_FLAG := 1;
       ELSE 
         VAR_INSURANCE_FLAG := 0;
       END IF;
    
    END IF; 
    -------------**********************************----------------  
       
       
    IF VAR_INSURANCE_FLAG = 1 THEN /*(VAR_REGULAR_DAYS - VAR_UNPAIDLEAVE_DAYS) > 14*/
           
       VAR_FEE := IN_P_BASIC_SALARY_STD ;

       IF IN_POST_FAMILY_NO = '14015815'THEN
          /*转正日期小于15号有工龄补助*/
          IF TO_CHAR(IN_END_PROBATION_DATE,'YYYY/MM/DD') <= VAR_PROB_END_DATE THEN
             VAR_FEE := VAR_FEE + IN_P_LONG_ATTENDANCE_ALLOW_STD ;    --工龄补助
          END IF;
          VAR_FEE := VAR_FEE + IN_P_TRANSPORTATION_ALLOW_STD ;     --交通补助
       END IF ;

      --判断员工职责变化的情况
    /*  BEGIN
        SELECT HEED.ALLOWANCE INTO VAR_TEMP
          FROM HR_EMP_EXP_DAYS HEED
         WHERE HEED.PERSON_ID = IN_PERSONID
           AND HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
           AND HEED.START_DATE = (
               SELECT MAX(T.START_DATE)
                 FROM HR_EMP_EXP_DAYS T
                WHERE T.PERSON_ID = IN_PERSONID
                AND T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                AND TO_NUMBER(TO_CHAR(T.START_DATE,'DD')) < 10
           );
      EXCEPTION
            WHEN NO_DATA_FOUND THEN
              VAR_TEMP := 0;
      END;

   VAR_FEE := VAR_FEE + VAR_TEMP ; */
   
   END IF ;

  RETURN VAR_FEE;
END GET_PA_INSURANCEBASE_F;
/

