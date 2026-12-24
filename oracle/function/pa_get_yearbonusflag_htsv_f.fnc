CREATE OR REPLACE FUNCTION PA_GET_YEARBONUSFLAG_HTSV_F (IN_PAY_DATE  IN VARCHAR2, --支付日期
                                                                                                    IN_PERSONID  IN VARCHAR2,--扣税基准
                                                                                                    IN_DATE_STARTED  IN DATE,--入职日期
                                                                                                    IN_DATE_LEFT  IN DATE--离职日期
                                                                                                  )
  RETURN NUMBER IS
  /******************************************************************************
     NAME:       PA_GET_YEARBONUSFLAG_HTSV_F
     PURPOSE:    获取年终奖发放标示
     奖金发放标准：
      1、入职满一年，且工资发放日仍然在职；
      以下人员不享受奖金
      1、统计年度内，病假、停薪留职累计30天（含）以上者；
      2、统计年度内，事假累计15天（含）以上者；
      3、统计年度内，旷工累计3天（含）以上者；
      4、警告2次以上者及警告以上行政处罚者；
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/26   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_LOG_FLAG  NUMBER :=0 ;
  VAR_RETURN_VAL NUMBER := '0';
  VAR_START_DATE VARCHAR2(10);--开始日期
  VAR_END_DATE VARCHAR2(10);--结束日期
  VAR_COUNT NUMBER := 0 ;--临时存数
  VAR_COUNT2 NUMBER := 0 ;--临时存数
  VAR_COUNT3 NUMBER := 0 ;--临时存数
  VAR_COUNT4 NUMBER := 0 ;--临时存数
  VAR_COUNT5 NUMBER := 0 ;--临时存数
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  DBMS_OUTPUT.PUT_LINE('IN_PAY_DATE = '||IN_PAY_DATE);
  --根据支付日期获取去年的开始和结束日期
  SELECT TO_NUMBER(SUBSTR(IN_PAY_DATE,0，4))-1 || '/01/01'，TO_NUMBER(SUBSTR(IN_PAY_DATE,0，4))-1 || '/12/31'
     INTO VAR_START_DATE,VAR_END_DATE
     FROM DUAL ;
  
  DBMS_OUTPUT.PUT_LINE('VAR_START_DATE = '||VAR_START_DATE);
  DBMS_OUTPUT.PUT_LINE('VAR_END_DATE = '||VAR_END_DATE);
  --入职满一年
  IF MONTHS_BETWEEN( TO_DATE(VAR_END_DATE,'YYYY/MM/DD')+1,IN_DATE_STARTED ) > 12 THEN
     --工资发放日仍然在职
     IF IN_DATE_LEFT IS NULL OR TO_CHAR(IN_DATE_LEFT,'YYYY-MM-DD')>IN_PAY_DATE THEN
       --以下人员不享受奖金
       --1、统计年度内，病假、停薪留职累计30天（含）以上者； 不发放
       SELECT COUNT(AD.PK_NO) 
          INTO VAR_COUNT
          FROM AR_DETAIL_HTSV AD
         WHERE AD.PERSON_ID = IN_PERSONID
            AND AD.AR_DATE_STR BETWEEN VAR_START_DATE AND VAR_END_DATE
            AND AD.ITEM_NO = 141464
            AND AD.ACTIVITY = 1;
      --DBMS_OUTPUT.PUT_LINE('VAR_COUNT= '||VAR_COUNT);
       IF VAR_COUNT < 30 THEN
          --2、统计年度内，事假累计15天（含）以上者；
          SELECT COUNT(AD.PK_NO) 
            INTO VAR_COUNT2
            FROM AR_DETAIL_HTSV AD
           WHERE AD.PERSON_ID = IN_PERSONID
              AND AD.AR_DATE_STR BETWEEN VAR_START_DATE AND VAR_END_DATE
              AND AD.ITEM_NO = 141454
              AND AD.ACTIVITY = 1;
      --DBMS_OUTPUT.PUT_LINE('VAR_COUNT2= '||VAR_COUNT2);
          IF VAR_COUNT2 < 15 THEN
             --3、统计年度内，旷工累计3天（含）以上者；
             SELECT COUNT(AD.PK_NO) 
                INTO VAR_COUNT3
                FROM AR_DETAIL_HTSV AD
               WHERE AD.PERSON_ID = IN_PERSONID
                  AND AD.AR_DATE_STR BETWEEN VAR_START_DATE AND VAR_END_DATE
                  AND AD.ITEM_NO = 141443
                  AND AD.ACTIVITY = 1;
      --DBMS_OUTPUT.PUT_LINE('VAR_COUNT3= '||VAR_COUNT3);
              IF VAR_COUNT3 < 3 THEN
                 --4、警告2次以上者及警告以上行政处罚者；
                 --先获取警告以外的惩罚信息
                 SELECT COUNT(HP.PUNISH_NO)
                    INTO VAR_COUNT4
                    FROM HR_PUNISHMENT HP
                   WHERE HP.PERSON_ID = IN_PERSONID
                      AND TO_CHAR(HP.PUNISH_DATE,'YYYY/MM/DD')BETWEEN VAR_START_DATE AND VAR_END_DATE
                      AND HP.PUNISH_CODE <> '13103';
      --DBMS_OUTPUT.PUT_LINE('VAR_COUNT4= '||VAR_COUNT4);
                 IF VAR_COUNT4 = 0 THEN
                   --获取警告次数
                   SELECT COUNT(HP.PUNISH_NO)
                      INTO VAR_COUNT5
                      FROM HR_PUNISHMENT HP
                     WHERE HP.PERSON_ID = IN_PERSONID
                        AND TO_CHAR(HP.PUNISH_DATE,'YYYY/MM/DD')BETWEEN VAR_START_DATE AND VAR_END_DATE
                        AND HP.PUNISH_CODE = '13103';
      --DBMS_OUTPUT.PUT_LINE('VAR_COUNT5= '||VAR_COUNT5);
                    IF VAR_COUNT5 <= 2 THEN
                      VAR_RETURN_VAL := 1 ;
                    END IF;
                 END IF ;
              END IF;
          END IF;
       END IF;
       
     END IF;
  END IF;
  RETURN VAR_RETURN_VAL ;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

