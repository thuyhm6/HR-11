create or replace procedure PA_MONTH_DIF_ITEM_VIEW(
       IN_CREATED_BY IN VARCHAR2, --创建者
       IN_CPNY_ID IN VARCHAR2,     --法人
       IN_PAY_DATE IN VARCHAR2,    --支付日期
       IN_SALARY_DISTIN_NO IN VARCHAR2,  --支付类型
       IN_ITEM_TYPE VARCHAR2 ,  --支付类型ID
       IN_PAGE_TYPE VARCHAR2   --一个标识 如果变动先项目核对就用1  如果是结果核对那两个页面就是2
      ) is
        /******************************************************************************
     NAME    :    -- HR_PERSONNEL_DAILY
     PURPOSE :    -- 工资变动  调用者每次查询之前先清理自己生成的临时表,然后生成被查询者的调用明细表
     OUTPUT  :     null
     Author
     -----------------------------------------------------------------------
     LT  2015-12-4   initial
  ******************************************************************************/
   spl_str VARCHAR2(20000);
   --项目名ID 和名字游标
   CURSOR CUS_ITEM IS
  /*
SELECT PPI.DESCR,PPI.PARAM_ITEM_ID,PPI.PARAM_ITEM_NO FROM PA_PARAM_ITEM PPI,PA_PARAM_ITEM_PARAM PPIP
WHERE PPIP.PARAM_ITEM_NO=PPI.PARAM_ITEM_NO
 AND PPIP.DISTINCT_FIELD ='PERSON_ID'
 AND PPIP.CPNY_ID=IN_CPNY_ID
 AND PPI.PARAM_ITEM_NO <> '60051';*/ 
 SELECT PII.ITEM_NO, PII.ITEM_NAME, PII.ITEM_ID, PII.ORDERNO,PII.INPUT_NO,PII.ITEM_TYPE
      FROM Pa_Item_Input PII
     WHERE PII.IS_USE=4
     AND PII.ACTIVITY=1
     AND PII.ITEM_TYPE=IN_ITEM_TYPE
     AND PII.CPNY_ID=IN_CPNY_ID 
     --AND PII.ITEM_ID NOT IN ('WORK_OT_FEE','WEEKEND_OT_FEE','HOLIDAYS_OT_FEE')  --lipeng 2017/12/07
     ORDER BY PII.ITEM_TYPE, PII.ORDERNO; 
begin 
    --先删除之前的表 
   delete from PA_MONTH_DIF_ITEM_TEMP PPIT WHERE 
   PPIT.CREATED_BY=IN_CREATED_BY
   AND PPIT.ITEM_TYPE=IN_ITEM_TYPE
   AND PPIT.PAGE_TYPE=IN_PAGE_TYPE ;
   COMMIT; 
    --拼接sql 
   FOR PA_ROW IN CUS_ITEM LOOP
    spl_str:=
   ' INSERT INTO PA_MONTH_DIF_ITEM_TEMP PPIT
  ( PPIT.CREATED_BY, PPIT.ITEM_ID, PPIT.ITEM_NO, PPIT.ITEM_NAME, PPIT.ITEM_TYPE,PPIT.PAGE_TYPE, PPIT.MONTH_DIF,PPIT.PERSON_ID,PPIT.MONTH_NOW,PPIT.MONTH_PRO,PPIT.FORMULAR_VALUE)
  SELECT '''||IN_CREATED_BY||''','''||PA_ROW.ITEM_ID||''','''||PA_ROW.ITEM_NO||''','''||PA_ROW.ITEM_NAME||''','''||IN_ITEM_TYPE||''','''||IN_PAGE_TYPE||''',TT.*
  FROM (SELECT CASE
                 WHEN SUM(MONTH_NOW) <> 0 AND SUM(MONTH_PRO) = 0 THEN
                  1
                 WHEN SUM(MONTH_NOW) = 0 AND SUM(MONTH_PRO) <> 0 THEN
                  2
                 WHEN SUM(MONTH_NOW) <> SUM(MONTH_PRO)  THEN 
                  4
                 WHEN SUM(MONTH_NOW) = SUM(MONTH_PRO) and SUM(MONTH_NOW) <> 0 AND
                      SUM(MONTH_PRO) <> 0 THEN
                  3
               END
               MONTH_DIF,
               PERSON_ID,
               SUM(MONTH_NOW) MONTH_NOW,
               SUM(MONTH_PRO) MONTH_PRO,
               MAX(FORMULAR_VALUE) 
          FROM (SELECT CASE          WHEN '||PA_ROW.ITEM_ID||' = -0.01 THEN 0 ELSE '||PA_ROW.ITEM_ID||' end MONTH_NOW,
                       0             MONTH_PRO,
                       PST.PERSON_ID,
                    (select FORMULAR_VALUE from PA_CAL_FORMULAR_'||IN_CPNY_ID||' PCF WHERE PCF.ITEM_ID='''||PA_ROW.ITEM_ID ||'''
AND PCF.PERSON_ID=PST.PERSON_ID
AND PCF.PAY_SCHEDULE_NO= PST.PAY_SCHEDULE_NO
AND ROWNUM=1
) FORMULAR_VALUE
                       
                  FROM PA_SUMMARY_'||IN_CPNY_ID||' PST
                 WHERE PST.PAY_SCHEDULE_NO =
                       (SELECT PPS.PAY_SCHEDULE_NO
                          FROM PA_PAY_SCHEDULE PPS
                         WHERE TO_CHAR(PPS.PAY_DATE, ''yyyy-mm-dd'') =
                               '''||IN_PAY_DATE||'''
                           and pps.salary_distin_no = '''||IN_SALARY_DISTIN_NO||'''
                           AND PPS.activity = 1
                           and pps.CPNY_ID = '''||IN_CPNY_ID||'''
                           )
                UNION ALL
                SELECT 0,
                       CASE WHEN '||PA_ROW.ITEM_ID||' = -0.01 THEN 0 ELSE '||PA_ROW.ITEM_ID||'  end MONTH_PRO,
                       PST.PERSON_ID,
                       ''''
                       
                  FROM PA_SUMMARY_'||IN_CPNY_ID||' PST
                 WHERE PST.PAY_SCHEDULE_NO =
                       (SELECT *
                          FROM (SELECT PPS.PAY_SCHEDULE_NO
                                  FROM PA_PAY_SCHEDULE PPS
                                 WHERE TO_CHAR(PPS.PAY_DATE, ''yyyy-mm-dd'') <
                                       '''||IN_PAY_DATE||'''
                                   and pps.SALARY_DISTIN_NO = '''||IN_SALARY_DISTIN_NO||'''
                                   AND PPS.activity = 1
                           and pps.CPNY_ID = '''||IN_CPNY_ID||'''
                                 ORDER BY PPS.PAY_DATE DESC)
                         WHERE ROWNUM = 1)) T
         GROUP BY PERSON_ID) TT
 WHERE MONTH_DIF IS NOT NULL';

 EXECUTE IMMEDIATE spl_str ;
 COMMIT;
 END LOOP; 
 COMMIT; 
 spl_str:='';
 -----把新增对象从添加项目中提出来
 
 spl_str:=
 
 'UPDATE  PA_MONTH_DIF_ITEM_TEMP
SET MONTH_DIF=''0''
 WHERE CREATED_BY = '''||IN_CREATED_BY||'''
 AND ITEM_TYPE='''||IN_ITEM_TYPE||'''
   AND PAGE_TYPE = '''||IN_PAGE_TYPE||'''
   AND PERSON_ID NOT IN
       (SELECT PST.PERSON_ID
          FROM PA_SUMMARY_'||IN_CPNY_ID||' PST
         WHERE PST.PAY_SCHEDULE_NO =
               (SELECT *
                          FROM (SELECT PPS.PAY_SCHEDULE_NO
                                  FROM PA_PAY_SCHEDULE PPS
                                 WHERE TO_CHAR(PPS.PAY_DATE, ''yyyy-mm-dd'') <
                                       '''||IN_PAY_DATE||'''
                                   and pps.SALARY_DISTIN_NO = '''||IN_SALARY_DISTIN_NO||'''
                                   AND PPS.activity = 1
                           and pps.CPNY_ID = '''||IN_CPNY_ID||'''
                                 ORDER BY PPS.PAY_DATE DESC)
                         WHERE ROWNUM = 1) )';
  EXECUTE IMMEDIATE spl_str ;
 COMMIT;
 
 
 
 
end PA_MONTH_DIF_ITEM_VIEW;
/

