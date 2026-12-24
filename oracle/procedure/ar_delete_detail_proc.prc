CREATE OR REPLACE PROCEDURE "AR_DELETE_DETAIL_PROC" ( IN_CPNY_ID  VARCHAR2 )

AUTHID CURRENT_USER IS
 -----------删除因为晚发令而存在ar_detail的数据
 var_sql varchar2(2000);
 var_insert_sql varchar2(2000);
BEGIN


              var_sql:=  ' DELETE FROM AR_DETAIL_' || IN_CPNY_ID ||' D ' ||
                                  ' WHERE D.PK_NO IN (SELECT D.PK_NO  FROM ' ||
                                  ' HR_EMPLOYEE HR '||
                                  '  WHERE HR.DATE_LEFT IS NOT NULL '||
                                  '  AND D.PERSON_ID = HR.PERSON_ID(+) '||
                                  '  AND HR.CPNY_ID = '''||IN_CPNY_ID||''''||
                                  '  AND TO_CHAR(HR.DATE_LEFT, ''YYYY/MM/DD'') < D.AR_DATE_STR ) ';
  dbms_output.put_line(var_sql);
  ----因为离职发令晚的 删除 日考勤数据 之前 的备份
     var_insert_sql:=  '  INSERT INTO AR_DETAIL_HISTORY  (PK_NO, CPNY_ID, PERSON_ID, AR_DATE_STR, OLD_QUANTITY, OLD_ITEM_NO, OPERATION,CREATE_DATE,CREATED_BY ) '||
                       '  SELECT  AR_DETAIL_HISTORY_SEQ.NEXTVAL, '''||IN_CPNY_ID||''' ,PERSON_ID, AR_DATE_STR, QUANTITY, ITEM_NO,''BAK'',SYSDATE, ''SYS'' '||
                                  ' FROM AR_DETAIL_' || IN_CPNY_ID ||' D ' ||
                                  ' WHERE D.PK_NO IN (SELECT D.PK_NO  FROM ' ||
                                  ' HR_EMPLOYEE HR '||
                                  '  WHERE HR.DATE_LEFT IS NOT NULL '||
                                  '  AND D.PERSON_ID = HR.PERSON_ID(+) '||
                                  '  AND HR.CPNY_ID = '''||IN_CPNY_ID||''''||
                                  '  AND TO_CHAR(HR.DATE_LEFT, ''YYYY/MM/DD'') < D.AR_DATE_STR ) ';

   dbms_output.put_line(var_insert_sql);

   EXECUTE IMMEDIATE var_insert_sql;

   EXECUTE IMMEDIATE var_sql;

         delete  FROM HR_EMP_HISTORY_STATUS
         WHERE   CPNY_ID =IN_CPNY_ID AND  (PERSON_ID,DATE_STR) IN
          ( SELECT AR.PERSON_ID,AR.DATE_STR
               FROM HR_EMP_HISTORY_STATUS AR, HR_EMPLOYEE HR
                 WHERE HR.DATE_LEFT IS NOT NULL
                   AND AR.PERSON_ID = HR.PERSON_ID(+)
									 AND AR.CPNY_ID = IN_CPNY_ID
                   AND HR.CPNY_ID = IN_CPNY_ID
                   AND TO_CHAR(HR.DATE_LEFT, 'YYYY/MM/DD') < AR.DATE_STR
               );

    COMMIT;

END;
/

