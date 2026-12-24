create or replace procedure PA_AR_SEARCH_VIEW(
        
       IN_PAY_SCHEDULE_NO IN VARCHAR2 ,  --支付计划
       IN_CREATED_BY IN VARCHAR2
       
      ) is
        /******************************************************************************
     NAME    :    
     PURPOSE :    -- 考勤汇总搜索  调用者每次查询之前先清理自己生成的临时表,然后生成被查询者的调用明细表
     OUTPUT  :     null
     Author
     -----------------------------------------------------------------------
     LT  20160114  initial
  ******************************************************************************/
   delete_str   VARCHAR2(5000);
  spl_str      VARCHAR2(10000);
  spl_strs     VARCHAR2(10000);
  COLUMN_NAMES VARCHAR2(4000);
  spl_str2     VARCHAR2(20000);
  spl_str3     VARCHAR2(30000);
  spl_str4     VARCHAR2(30000);
  spl_str6  VARCHAR2(5000);
  FLAG         NUMBER;
  --项目名ID 和名字游标
  CURSOR CUS_ITEM IS
    SELECT MAX(ASMT.ITEM_NO) ITEM_NO,
           MAX(ASMT.ITEM_NAME) ITEM_NAME,
           MAX(ASMT.ITEM_ID) ITEM_ID
      FROM AR_SUMMARY_MANAGE_TSTO ASMT
     WHERE ASMT.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     GROUP BY ASMT.ITEM_NO, ASMT.ITEM_NAME, ASMT.ITEM_ID;

  --所有人的 
  CURSOR CUS_PERSON IS
    SELECT MAX(ASMT.PERSON_ID) PERSON_ID
      FROM AR_SUMMARY_MANAGE_TSTO ASMT
     WHERE ASMT.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
     GROUP BY ASMT.PERSON_ID;

begin
--删除操作人生成的数据

DELETE  PA_AR_SUMMARY_SEARCH 
WHERE CREATED_BY=IN_CREATED_BY;
COMMIT;




----删除除某些表之外的表字段 
   SELECT wm_concat(COLUMN_NAME ) into  delete_str FROM USER_TAB_COLUMNS
                    WHERE TABLE_NAME = 'PA_AR_SUMMARY_SEARCH'||''
                      AND COLUMN_NAME NOT IN (
                      'PERSON_ID','CREATED_BY',
                      'PAY_SCHEDULE_NO','FIRST_FLAG'
                       );
IF delete_str is not null THEN
delete_str:='alter table PA_AR_SUMMARY_SEARCH drop ('||delete_str||')';
 EXECUTE IMMEDIATE delete_str;
  COMMIT;
END IF;


  FLAG := 0;
  --先动态添加字段
  FOR PA_ROW IN CUS_ITEM LOOP
    --   如果表没该字段则添加该字段
    SELECT CASE
             WHEN (SELECT COLUMN_NAME
                     FROM USER_TAB_COLUMNS
                    WHERE TABLE_NAME = 'PA_AR_SUMMARY_SEARCH'
                         
                      AND COLUMN_NAME = PA_ROW.ITEM_ID) IS NULL THEN
              '1'
             ELSE
              '2'
           END
      INTO COLUMN_NAMES
    
      FROM DUAL;
  
    IF COLUMN_NAMES = '1' THEN
    
      spl_strs := spl_strs || ' ' || PA_ROW.ITEM_ID || ' varchar2(50),';
      FLAG     := 1;
    END IF;
    COLUMN_NAMES := '';
  END LOOP;
  --把最后一个逗号去掉
  select substr(spl_strs, '0', INSTR(spl_strs, ',', -1) - 1)
    into spl_strs
    from dual;
  -- spl_str:=  'insert into PA_AR_SUMMARY_SEARCH (person_id,CREATED_BY,PAY_SCHEDULE_NO) values('||spl_strs||',''''1'''',''''1'''')';
  IF FLAG = 1 THEN
    spl_str := 'alter table PA_AR_SUMMARY_SEARCH add (' || spl_strs || ')';
    EXECUTE IMMEDIATE spl_str;
    COMMIT;
  END IF;
  
  
  
  
  ------添加表头

 FOR PA_ROW IN CUS_ITEM LOOP
    spl_str2 := spl_str2 || '' || PA_ROW.Item_Id || ','; --字段
  
    spl_str3 := spl_str3 || ''''||PA_ROW.ITEM_NAME||''','; --字段对应的值  ;
  
  END LOOP;


  spl_str4 := 'insert into PA_AR_SUMMARY_SEARCH  ('||spl_str2||'FIRST_FLAG,CREATED_BY)
          VALUES('||spl_str3||'''1'','''||IN_CREATED_BY||''')';
          

  EXECUTE IMMEDIATE spl_str4;
  COMMIT;
spl_str2:='';
spl_str3:='';
spl_str4:='';
 
-------

  FOR PA_ROW IN CUS_ITEM LOOP
    spl_str2 := spl_str2 || '' || PA_ROW.Item_Id || ','; --字段
  
    spl_str3 := spl_str3 || 'DECODE(ITEM_ID,''' || PA_ROW.Item_Id ||
                ''', C_VALUE) '|| PA_ROW.Item_Id ||' ,'; --字段对应的值  ;
  
     spl_str6 :=spl_str6 || 'MAX(' || PA_ROW.Item_Id ||'),';
  END LOOP;
  

  --把最后一个逗号去掉
  /* select substr(spl_str2, '0', INSTR(spl_str2, ',', -1) - 1)
  into spl_str2
  from dual;
 */

  spl_str4 := 'insert into PA_AR_SUMMARY_SEARCH  ('||spl_str2||'PERSON_ID,CREATED_BY)
  SELECT '||spl_str6||'  PERSON_ID,MAX(CREATED_BY) FROM (
  SELECT  '||spl_str3||' PERSON_ID ,'''||IN_CREATED_BY||''' CREATED_BY  FROM (SELECT ASMT.ITEM_ID,  ASMT.PERSON_ID, NVL(DECODE(MAX(ASMT.CAL_VALUE),
                          ''0'',
                          MAX(ASMT.FINAL_VALUE),
                          MAX(ASMT.CAL_VALUE)),
                   ''0'') C_VALUE  FROM AR_SUMMARY_MANAGE_TSTO ASMT
          WHERE ASMT.PAY_SCHEDULE_NO='''||IN_PAY_SCHEDULE_NO||'''
          GROUP BY ASMT.PERSON_ID, ASMT.ITEM_ID  ) )GROUP BY  PERSON_ID';

  EXECUTE IMMEDIATE spl_str4;
  COMMIT;
/*
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('操作异常');
for i in 1..80 loop
    DBMS_OUTPUT.PUT_LINE(substr(spl_str4,190*(i-1)+1,190)); 
    end loop;*/
end PA_AR_SEARCH_VIEW;
/

