CREATE OR REPLACE FUNCTION PA_GET_ITEMTOTAL_F (IN_PAY_SCHEDULE_NO  IN NUMBER, --支付计划号
                                                                              IN_START_MONTH  IN VARCHAR2, --开始月
                                                                              IN_END_MONTH  IN VARCHAR2, --结束月
                                                                              IN_SALARY_DISTIN  IN VARCHAR2, --工资区分
                                                                                                    IN_PERSON_ID  IN VARCHAR2,
                                                                                                    IN_ITEM_ID  IN VARCHAR2,--项目ID,
                                                                                                    IN_CPNY_ID  IN VARCHAR2--法人ID
                                                                                                  )
  RETURN NUMBER IS
  /******************************************************************************
     NAME:       PA_GET_ITEMTOTAL_F
     PURPOSE:    获取工资某项目当年的合计

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/27   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_LOG_FLAG  NUMBER :=1 ;
  V_PAY_SCHEDULE_NO       VARCHAR2(500) ;
  VAR_RETURN_VAL NUMBER := '0';
  V_STR            VARCHAR2(2000);
  V_PAY_DATE       VARCHAR2(10) ;
  V_SALARY_DISTIN       VARCHAR2(20) ;
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE('IN_PAY_SCHEDULE_NO = '||IN_PAY_SCHEDULE_NO);
     DBMS_OUTPUT.PUT_LINE('IN_START_MONTH = '||IN_START_MONTH);
     DBMS_OUTPUT.PUT_LINE('IN_END_MONTH = '||IN_END_MONTH);
     DBMS_OUTPUT.PUT_LINE('IN_PERSON_ID = '||IN_PERSON_ID);
     DBMS_OUTPUT.PUT_LINE('IN_ITEM_ID = '||IN_ITEM_ID);
     DBMS_OUTPUT.PUT_LINE('IN_CPNY_ID = '||IN_CPNY_ID);
  END IF;
  --根据IN_PAY_SCHEDULE_NO判断调用方法是来自哪个页面 会取不同范围的金额
  IF IN_PAY_SCHEDULE_NO IS NOT NULL THEN
    SELECT TO_CHAR(PPS.PAY_DATE,'YYYY-MM-DD'),GET_GLOBAL_NAME(PPS.SALARY_DISTIN_NO,'zh')
       INTO V_PAY_DATE,V_SALARY_DISTIN
       FROM PA_PAY_SCHEDULE PPS
      WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO ;
    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('V_PAY_DATE = '||V_PAY_DATE);
       DBMS_OUTPUT.PUT_LINE('V_SALARY_DISTIN = '||V_SALARY_DISTIN);
    END IF;
    BEGIN
      V_STR := 'SELECT SUM('||IN_ITEM_ID||') FROM PA_SUMMARY_'||IN_CPNY_ID||' PA '||
                    'WHERE PA.SALARY_DISTIN LIKE''%'||V_SALARY_DISTIN||'%'' AND '||
                    'TO_CHAR(ADD_MONTHS(TO_DATE(PA.PAY_DATE,''YYYY-MM-DD''),-1),''YYYY'') = '''
                    ||TO_CHAR(ADD_MONTHS(TO_DATE(V_PAY_DATE,'YYYY-MM-DD'),-1),'YYYY')||''' AND '||
                    'TO_CHAR(ADD_MONTHS(TO_DATE(PA.PAY_DATE,''YYYY-MM-DD''),-1),''YYYY-MM-DD'') <= '''
                    ||TO_CHAR(ADD_MONTHS(TO_DATE(V_PAY_DATE,'YYYY-MM-DD'),-1),'YYYY-MM-DD')||''' AND '||
                    'PA.PERSON_ID = '''||IN_PERSON_ID||'''' ;
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('V_STR = '||V_STR);
      END IF;
       EXECUTE IMMEDIATE V_STR
          INTO VAR_RETURN_VAL;
     EXCEPTION
       WHEN OTHERS THEN
        VAR_RETURN_VAL := 0 ;
    END;
  ELSE
    BEGIN
      V_STR := 'SELECT SUM('||IN_ITEM_ID||') FROM PA_SUMMARY_'||IN_CPNY_ID||' PA '||
                    'WHERE PA.PERSON_ID = '''||IN_PERSON_ID||''' AND '||
                    'SUBSTR(PA.PAY_DATE,0,7) BETWEEN  '''||IN_START_MONTH||''' AND '''||IN_END_MONTH||'''';
                    --2017/12/11 lipeng
                    --||' AND PA.SALARY_DISTIN LIKE ''%'||IN_SALARY_DISTIN||'%''';
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('V_STR = '||V_STR);
      END IF;
       EXECUTE IMMEDIATE V_STR
          INTO VAR_RETURN_VAL;
     EXCEPTION
       WHEN OTHERS THEN
        VAR_RETURN_VAL := 0 ;
    END;

  END IF;

  RETURN VAR_RETURN_VAL ;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

