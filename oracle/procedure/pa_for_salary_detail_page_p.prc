CREATE OR REPLACE PROCEDURE PA_FOR_SALARY_DETAIL_PAGE_P (IN_CPNY_ID       IN VARCHAR2,--法人ID
                                                                                                     IN_PAY_SCHEDULE_NO IN NUMBER, --支付计划号
                                                                                                    IN_PERSON_ID  IN VARCHAR2,
                                                                                                    IN_CREATE_BY  IN VARCHAR2
                                                                                                     )
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       PA_FOR_SALARY_DETAIL_PAGE_P
     PURPOSE:    生成工资详细明细页面数据用

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/27   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_INSERT_STR    VARCHAR2(20000); --拼接插入语句sql
  VAR_LOG_FLAG       NUMBER :=0;
  VAR_INDEX       NUMBER :=1;
  -- 工资项目游标
   CURSOR CUS_ITEM(TYPE_IN NUMBER)  IS
     SELECT PII.ITEM_NO,PII.ITEM_NAME,PII.ITEM_ID,PII.ORDERNO
        FROM PA_ITEM_INPUT PII
       WHERE PII.CPNY_ID = IN_CPNY_ID
          AND PII.IS_USE = 5
          AND PII.ITEM_TYPE = TYPE_IN
          AND PII.ACTIVITY = 1
  ORDER BY PII.ORDERNO;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE('IN_PAY_SCHEDULE_NO = '||IN_PAY_SCHEDULE_NO);
     DBMS_OUTPUT.PUT_LINE('IN_PERSON_ID = '||IN_PERSON_ID);
     DBMS_OUTPUT.PUT_LINE('IN_CPNY_ID = '||IN_CPNY_ID);
     DBMS_OUTPUT.PUT_LINE('IN_CREATE_BY = '||IN_CREATE_BY);
  END IF;
  --清除掉之前的临时数据
  DELETE FROM PA_SALARY_DETAIL_PAGE_DATA P WHERE ( P.CREATE_BY = IN_CREATE_BY OR P.PERSON_ID = IN_PERSON_ID) AND P.CPNY_ID = IN_CPNY_ID ;
  --生成数据
  FOR VAR_INDEX IN REVERSE 1..3 LOOP   --reverse由大到小
    FOR ITEM_ROW IN CUS_ITEM(VAR_INDEX) LOOP
      IF VAR_LOG_FLAG > 0 THEN
         DBMS_OUTPUT.PUT_LINE('ITEM_NO = '||ITEM_ROW.ITEM_NO);
         DBMS_OUTPUT.PUT_LINE('ITEM_ID = '||ITEM_ROW.ITEM_ID);
         DBMS_OUTPUT.PUT_LINE('ITEM_NAME = '||ITEM_ROW.ITEM_NAME);
         DBMS_OUTPUT.PUT_LINE('ORDERNO = '||ITEM_ROW.ORDERNO);
      END IF;
      VAR_INSERT_STR := 'INSERT INTO PA_SALARY_DETAIL_PAGE_DATA '||
                'SELECT '''||IN_CPNY_ID||''','''||IN_PERSON_ID||''','||VAR_INDEX||','''||ITEM_ROW.ITEM_NAME||''','||ITEM_ROW.ITEM_ID||
                ',(SELECT P.FORMULAR_VALUE FROM PA_CAL_FORMULAR_'||IN_CPNY_ID||' P WHERE P.PERSON_ID='||IN_PERSON_ID||
                ' AND P.PAY_SCHEDULE_NO='||IN_PAY_SCHEDULE_NO||' AND P.ITEM_ID='''||ITEM_ROW.ITEM_ID||''''||
                '),'||ITEM_ROW.ORDERNO||','''||IN_CREATE_BY||''',SYSDATE, '''||ITEM_ROW.ITEM_NO||''''||
                ' FROM PA_SUMMARY_'||IN_CPNY_ID||
                ' WHERE PAY_SCHEDULE_NO='||IN_PAY_SCHEDULE_NO||' AND PERSON_ID='''||IN_PERSON_ID||'''' ;
      IF VAR_LOG_FLAG > 0 THEN
          DBMS_OUTPUT.PUT_LINE(VAR_INSERT_STR);
      END IF;
      EXECUTE IMMEDIATE VAR_INSERT_STR ;
    END LOOP;
  END LOOP;
  --把没有公式的UPDATE成数值
  UPDATE PA_SALARY_DETAIL_PAGE_DATA P
  SET P.ITEM_FORMULAR = P.ITEM_VALUE
  WHERE P.ITEM_FORMULAR IS NULL;

  DELETE FROM PA_SALARY_DETAIL_PAGE_DATA P WHERE P.CREATE_BY = IN_CREATE_BY AND P.CPNY_ID = IN_CPNY_ID
  AND P.ITEM_VALUE = 0 ;
  COMMIT;
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

