CREATE OR REPLACE PROCEDURE PA_FOR_MY_SALARY_DETAIL_PAGE_P (IN_CPNY_ID       IN VARCHAR2,--法人ID
                                                                                                     IN_PAY_SCHEDULE_NO IN NUMBER, --支付计划号
                                                                                                    IN_START_MONTH  IN VARCHAR2, --开始月
                                                                                                    IN_END_MONTH  IN VARCHAR2, --结束月
                                                                                                    IN_SALARY_DISTIN  IN VARCHAR2, --工资区分
                                                                                                    IN_PAY_DATE  IN VARCHAR2, --支付日期
                                                                                                    IN_PERSON_ID  IN VARCHAR2,
                                                                                                    IN_CREATE_BY  IN VARCHAR2,
                                                                                                    IN_TYPE  IN VARCHAR2--1给予项目2扣除3保险(公司)
                                                                                                     )
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       PA_FOR_MY_SALARY_DETAIL_PAGE_P
     PURPOSE:    生成月/年工资明细页面右边数据用

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/27   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_INSERT_STR    VARCHAR2(20000); --拼接插入语句sql
  VAR_LOG_FLAG       NUMBER :=1;
  VAR_START_MONTH  VARCHAR2(20);
  VAR_END_MONTH  VARCHAR2(20);
  -- 工资项目游标
   CURSOR CUS_ITEM IS
     SELECT PII.ITEM_NO,PII.ITEM_NAME,PII.ITEM_ID,PII.ORDERNO
        FROM PA_ITEM_INPUT PII
       WHERE PII.CPNY_ID = IN_CPNY_ID
          AND PII.IS_USE = 5
          AND PII.ITEM_TYPE = IN_TYPE
          AND PII.ACTIVITY = 1
  ORDER BY PII.ORDERNO;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE('IN_PAY_SCHEDULE_NO = '||IN_PAY_SCHEDULE_NO);
     DBMS_OUTPUT.PUT_LINE('IN_START_MONTH = '||IN_START_MONTH);
     DBMS_OUTPUT.PUT_LINE('IN_END_MONTH = '||IN_END_MONTH);
     DBMS_OUTPUT.PUT_LINE('IN_SALARY_DISTIN = '||IN_SALARY_DISTIN);
     DBMS_OUTPUT.PUT_LINE('IN_PERSON_ID = '||IN_PERSON_ID);
     DBMS_OUTPUT.PUT_LINE('IN_PAY_DATE = '||IN_PAY_DATE);
     DBMS_OUTPUT.PUT_LINE('IN_CPNY_ID = '||IN_CPNY_ID);
     DBMS_OUTPUT.PUT_LINE('IN_CREATE_BY = '||IN_CREATE_BY);
     DBMS_OUTPUT.PUT_LINE('IN_TYPE = '||IN_TYPE);
  END IF;
  
  IF IN_START_MONTH IS NOT NULL THEN
    VAR_START_MONTH := TO_CHAR(TO_DATE(IN_START_MONTH,'MM/YYYY'),'YYYY-MM');
     DBMS_OUTPUT.PUT_LINE('VAR_START_MONTH = '||VAR_START_MONTH);
  END IF ;
  
  IF IN_END_MONTH IS NOT NULL THEN
    VAR_END_MONTH := TO_CHAR(TO_DATE(IN_END_MONTH,'MM/YYYY'),'YYYY-MM');
     DBMS_OUTPUT.PUT_LINE('VAR_END_MONTH = '||VAR_END_MONTH);
  END IF ;
  
  --清除掉之前的临时数据
  DELETE FROM PA_MY_SALARY_PAGE_DATA P WHERE ( P.CREATE_BY = IN_CREATE_BY OR P.PERSON_ID = IN_PERSON_ID) AND P.CPNY_ID = IN_CPNY_ID 
  AND P.ITEM_TYPE = IN_TYPE;
  
  IF IN_PAY_SCHEDULE_NO IS NOT NULL THEN
    FOR ITEM_ROW IN CUS_ITEM LOOP
      IF VAR_LOG_FLAG > 0 THEN
         DBMS_OUTPUT.PUT_LINE('ITEM_ID = '||ITEM_ROW.ITEM_ID);
         DBMS_OUTPUT.PUT_LINE('ITEM_NAME = '||ITEM_ROW.ITEM_NAME);
         DBMS_OUTPUT.PUT_LINE('ORDERNO = '||ITEM_ROW.ORDERNO);
      END IF;
      VAR_INSERT_STR := 'INSERT INTO PA_MY_SALARY_PAGE_DATA '||
                'SELECT '||IN_PERSON_ID||', '||IN_TYPE||','''||ITEM_ROW.ITEM_NAME||''','||ITEM_ROW.ITEM_ID||
                ','||PA_GET_ITEMTOTAL_F(IN_PAY_SCHEDULE_NO,NULL,NULL,NULL,IN_PERSON_ID,ITEM_ROW.ITEM_ID,IN_CPNY_ID)||
                ','||IN_CREATE_BY||','''||IN_CPNY_ID||''','||ITEM_ROW.ORDERNO||','||ITEM_ROW.ITEM_NO||
                ' FROM PA_SUMMARY_'||IN_CPNY_ID||
                ' WHERE PAY_SCHEDULE_NO='||IN_PAY_SCHEDULE_NO||' AND PERSON_ID='''||IN_PERSON_ID||'''' ;
      IF VAR_LOG_FLAG > 0 THEN
          DBMS_OUTPUT.PUT_LINE(VAR_INSERT_STR);
      END IF;
      EXECUTE IMMEDIATE VAR_INSERT_STR ;
    END LOOP;
  ELSE
    FOR ITEM_ROW IN CUS_ITEM LOOP
      IF VAR_LOG_FLAG > 0 THEN
         DBMS_OUTPUT.PUT_LINE('ITEM_ID = '||ITEM_ROW.ITEM_ID);

         DBMS_OUTPUT.PUT_LINE('ITEM_NAME = '||ITEM_ROW.ITEM_NAME);
         DBMS_OUTPUT.PUT_LINE('ORDERNO = '||ITEM_ROW.ORDERNO);
      END IF;
      VAR_INSERT_STR := 'INSERT INTO PA_MY_SALARY_PAGE_DATA '||
                'SELECT '||IN_PERSON_ID||', '||IN_TYPE||','''||ITEM_ROW.ITEM_NAME||''','||ITEM_ROW.ITEM_ID||
                ','||PA_GET_ITEMTOTAL_F(NULL,VAR_START_MONTH,VAR_END_MONTH,IN_SALARY_DISTIN,IN_PERSON_ID,ITEM_ROW.ITEM_ID,IN_CPNY_ID)||
                ','||IN_CREATE_BY||','''||IN_CPNY_ID||''','||ITEM_ROW.ORDERNO||','||ITEM_ROW.ITEM_NO||
                ' FROM PA_SUMMARY_'||IN_CPNY_ID||
                ' WHERE PAY_DATE='''||IN_PAY_DATE||''' AND PERSON_ID='''||IN_PERSON_ID||'''';
                --2017/12/11 lipeng
                --AND '||' SALARY_DISTIN='''||IN_SALARY_DISTIN||'''';
      IF VAR_LOG_FLAG > 0 THEN
          DBMS_OUTPUT.PUT_LINE(VAR_INSERT_STR);
      END IF;
      EXECUTE IMMEDIATE VAR_INSERT_STR ;
    END LOOP;
  END IF;
  DELETE FROM PA_MY_SALARY_PAGE_DATA P WHERE P.CREATE_BY = IN_CREATE_BY AND P.CPNY_ID = IN_CPNY_ID 
  AND P.ITEM_VALUE = 0 AND P.ITEM_YEAR_VALUE = 0 AND P.ITEM_TYPE = IN_TYPE;
  COMMIT;
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

