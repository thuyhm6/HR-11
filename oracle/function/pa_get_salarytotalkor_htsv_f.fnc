CREATE OR REPLACE FUNCTION PA_GET_SALARYTOTALKOR_HTSV_F (IN_NET_PAY  IN NUMBER, --实发工资
                                                                                                    IN_TAX_STD  IN NUMBER,--扣税基准
                                                                                                    IN_INSURANCE_TOTAL  IN NUMBER--个人保险合计
                                                                                                  )
  RETURN NUMBER IS
  /******************************************************************************
     NAME:       PA_GET_SALARYTOTALKOR_HTSV_F
     PURPOSE:    根据实发工资倒推出税前工资来
     EXCEL公式: IF(B3<=3500,B3,ROUND(MAX((B3-3500-5*{0,21,111,201,551,1101,2701})/(1-5%*{0.6,2,4,5,6,7,9}))+3500,2))
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/26   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_LOG_FLAG  NUMBER :=0 ;
  V_TEMP_NUMBER        NUMBER ;
  V_MAX_NUMBER        NUMBER := 0;
  VAR_RETURN_VAL NUMBER := '0';
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  V_MAX_NUMBER := 0 ;
  IF IN_NET_PAY <= IN_TAX_STD THEN
    VAR_RETURN_VAL := IN_NET_PAY ;
  ELSE
    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 0 ----- 0.6 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;
      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*0)/(1-0.05*0.6);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 21 ----- 2 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*21)/(1-0.05*2);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 111 ----- 4 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*111)/(1-0.05*4);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 201 ----- 5 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*201)/(1-0.05*5);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 551 ----- 6 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*551)/(1-0.05*6);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 1101 ----- 7 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*1101)/(1-0.05*7);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    IF VAR_LOG_FLAG = 1 THEN
       DBMS_OUTPUT.PUT_LINE('------- 2701 ----- 9 ');
       DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
       DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
    END IF;

      V_TEMP_NUMBER := (IN_NET_PAY-IN_TAX_STD-5*2701)/(1-0.05*9);
    IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
      V_MAX_NUMBER := V_TEMP_NUMBER ;
    END IF;

    VAR_RETURN_VAL := ROUND(V_MAX_NUMBER+IN_TAX_STD,2)+IN_INSURANCE_TOTAL;

  END IF;

  RETURN VAR_RETURN_VAL ;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

