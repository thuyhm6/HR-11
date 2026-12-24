CREATE OR REPLACE PROCEDURE "AR_SUMMARY_MANAGE_P" (IN_PAY_SCHEDULE_NO  IN NUMBER, --工资支付计划No
                                             IN_CPNY_ID       IN VARCHAR2,
                                             IN_ADMIN_ID     IN VARCHAR2,
                                             IN_ADMIN_IP     IN VARCHAR2)
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       AR_SUMMARY_MANAGE_P
     PURPOSE:    考勤总计管理数据   生成考勤总计数据 有例外的则更改AR_SUMMARY

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/12/24   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_INSERT_STR    VARCHAR2(20000); --拼接插入语句sql
  VAR_UPDATE_STR    VARCHAR2(20000); --拼接更新语句sql
  VAR_UPDATE_STR2    VARCHAR2(20000); --拼接更新语句sql
  VAR_DELETE_STR    VARCHAR2(20000); --拼接更新语句sql
  VAR_LOG_FLAG       NUMBER :=0;
  -- 考勤汇总项目游标
  CURSOR CUS_STA_ITEM IS
    SELECT A.ITEM_NO, STA_ITEM_ID,GET_GLOBAL_NAME(A.ITEM_NO,'zh')ITEM_NAME
      FROM AR_STA_ITEM A, AR_STA_ITEM_PARAM B
     WHERE A.ITEM_NO = B.ITEM_NO
       AND B.CPNY_ID = IN_CPNY_ID
       AND B.MANAGE_FLAG = 1
     ORDER BY CAL_ORDER;
  -- 考勤例外人员游标 HTSV
  CURSOR CUS_ARS_PER_HTSV IS
    SELECT ASMT.AR_SUMMARY_MANAGE_NO,ASMT.PERSON_ID,
             ASMT.ITEM_NO,ASMT.ITEM_ID,ASMT.FINAL_VALUE
      FROM AR_SUMMARY_MANAGE_HTSV ASMT
     WHERE ASMT.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     AND ASMT.Cal_Value<>ASMT.Final_Value AND ASMT.FINAL_VALUE IS NOT NULL
     ORDER BY ASMT.PERSON_ID,ASMT.FINAL_VALUE;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  --清楚所有例外以外的数据
  VAR_DELETE_STR := ' DELETE FROM AR_SUMMARY_MANAGE_'||IN_CPNY_ID||
                            ' WHERE PAY_SCHEDULE_NO='''||IN_PAY_SCHEDULE_NO||''' AND FINAL_VALUE IS NULL ';
  EXECUTE IMMEDIATE VAR_DELETE_STR ;

  /*循环考勤汇总项目, 创建建表语句*/
  FOR STA_ITEM_ROW IN CUS_STA_ITEM LOOP
    VAR_INSERT_STR := ' INSERT INTO AR_SUMMARY_MANAGE_'||IN_CPNY_ID||'(AR_SUMMARY_MANAGE_NO,PAY_SCHEDULE_NO, '||
                              ' PERSON_ID,ITEM_NO,ITEM_ID,ITEM_NAME,CAL_VALUE,CREATE_DATE,CREATED_BY,CREATED_IP) '||
                              ' SELECT AR_SUMMARY_MANAGE_SEQ.NEXTVAL,AR_SUMMARY.PAY_SCHEDULE_NO,'||
                              ' AR_SUMMARY.PERSON_ID,'''||STA_ITEM_ROW.ITEM_NO||''','''||STA_ITEM_ROW.STA_ITEM_ID||''','||
                              ' '''||STA_ITEM_ROW.ITEM_NAME||''',AR_SUMMARY.'||STA_ITEM_ROW.STA_ITEM_ID||','||
                              ' SYSDATE,'''||IN_ADMIN_ID||''','''||IN_ADMIN_IP||''''||
                              ' FROM AR_SUMMARY_'||IN_CPNY_ID||' AR_SUMMARY '||
                              ' WHERE AR_SUMMARY.PAY_SCHEDULE_NO = '''||IN_PAY_SCHEDULE_NO||'''';
    IF VAR_LOG_FLAG > 0 THEN
        DBMS_OUTPUT.PUT_LINE(VAR_INSERT_STR);
    END IF;
    EXECUTE IMMEDIATE VAR_INSERT_STR ;
  END LOOP;

  IF IN_CPNY_ID = 'HTSV'THEN
      /*循环更新例外数据倒AR_SUMMARY */
    FOR ARS_PER_ROW IN CUS_ARS_PER_HTSV LOOP
      VAR_UPDATE_STR := ' UPDATE AR_SUMMARY_HTSV AR_SUMMARY '||
                                ' SET '||ARS_PER_ROW.ITEM_ID||' = '||ARS_PER_ROW.FINAL_VALUE||
                                ' WHERE AR_SUMMARY.PAY_SCHEDULE_NO = '''||IN_PAY_SCHEDULE_NO||''''||
                                ' AND AR_SUMMARY.PERSON_ID = '''||ARS_PER_ROW.PERSON_ID||'''';

      IF VAR_LOG_FLAG > 0 THEN
          DBMS_OUTPUT.PUT_LINE(VAR_UPDATE_STR);
      END IF;
      EXECUTE IMMEDIATE VAR_UPDATE_STR ;
      --更新例外数据表到考勤总计表
      UPDATE AR_SUMMARY_MANAGE_HTSV ASMT
      SET ASMT.FINAL_VALUE = ARS_PER_ROW.FINAL_VALUE
      WHERE ASMT.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
      AND ASMT.PERSON_ID = ARS_PER_ROW.PERSON_ID
      AND ASMT.ITEM_NO = ARS_PER_ROW.ITEM_NO
      AND ASMT.FINAL_VALUE IS NULL;

      --删除原来例外的数据
      DELETE FROM AR_SUMMARY_MANAGE_HTSV ASMT
      WHERE ASMT.AR_SUMMARY_MANAGE_NO = ARS_PER_ROW.AR_SUMMARY_MANAGE_NO ;
    END LOOP;
  END IF;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

