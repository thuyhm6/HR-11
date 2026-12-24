create or replace procedure PA_PERSONAL_ITEM_VIEW(IN_CREATED_BY      IN VARCHAR2,
                                                  IN_PERSON_ID       IN VARCHAR2,
                                                  IN_CPNY_ID         IN VARCHAR2,
                                                  IN_PAY_SCHEDULE_NO IN VARCHAR2) is
  /******************************************************************************
       NAME    :    -- HR_PERSONNEL_DAILY
       PURPOSE :    -- 工资详细明细  工资条  月工资明细 调用者每次查询之前先清理自己生成的临时表,然后生成被查询者的调用明细表
       OUTPUT  :     null
       Author
      
       
       (select FORMULAR_VALUE from PA_CAL_FORMULAR_'||IN_CPNY_ID ||' PCF WHERE PCF.ITEM_ID=' || PA_ROW.ITEM_ID || '
  
  AND PCF.PAY_SCHEDULE_NO=' || IN_PAY_SCHEDULE_NO ||' AND ROWNUM=1),(select IS_CAL_BY_DAY
   from PA_CAL_FORMULAR_'|| IN_CPNY_ID ||' PCF WHERE PCF.ITEM_ID=' || PA_ROW.ITEM_ID || '
  
  AND PCF.PAY_SCHEDULE_NO=' || IN_PAY_SCHEDULE_NO || '
  AND ROWNUM=1
  )
  
       -----------------------------------------------------------------------
       LT  2015-12-4   initial
    ******************************************************************************/
  YEAR_PAY_SCHEDULE_NO VARCHAR2(200); --全年的拼接在一起
  PAY_YEAR             VARCHAR2(200); --年份

  spl_str VARCHAR2(20000);
  --项目名ID 和名字游标
  CURSOR CUS_ITEM IS
    SELECT PII.ITEM_NAME,
           PII.ITEM_ID,
           PII.ORDERNO,
           PII.INPUT_NO,
           PII.ITEM_TYPE
      FROM Pa_Item_Input PII
     WHERE PII.IS_USE = 3
       AND PII.ACTIVITY = 1
       AND PII.CPNY_ID = IN_CPNY_ID
    
     ORDER BY PII.ITEM_TYPE, PII.ORDERNO;

begin
  --  得到支付年份
  SELECT TO_CHAR(PPS.PAY_DATE, 'YYYY')
    into PAY_YEAR
    FROM PA_PAY_SCHEDULE PPS
   WHERE PPS.ACTIVITY = 1
   and PPS.PAY_SCHEDULE_NO=IN_PAY_SCHEDULE_NO
   ;

  --得到符合条件的全年的    PAY_SCHEDULE_NO  计算全年数据用
  SELECT wm_concat(PPSS.PAY_SCHEDULE_NO)
    INTO YEAR_PAY_SCHEDULE_NO
    FROM PA_PAY_SCHEDULE PPSS
   WHERE PPSS.activity = 1
     AND PPSS.SALARY_DISTIN_NO =
         (SELECT PPS.SALARY_DISTIN_NO
            FROM PA_PAY_SCHEDULE PPS
           WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
             AND PPS.activity = 1)
     AND PPSS.PAY_DATE BETWEEN
        
         (SELECT max(trunc(PPS.PAY_DATE, 'yyyy'))
            FROM PA_PAY_SCHEDULE PPS
           WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
             AND PPS.activity = 1)
     AND (SELECT max(add_months(trunc(PPS.PAY_DATE, 'yyyy'), 12) - 1)
            FROM PA_PAY_SCHEDULE PPS
           WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
             AND PPS.activity = 1);

  --先删除之前的报表

  delete from PA_PERSONAL_ITEM_TEMP PPIT
   WHERE PPIT.CREATED_BY = IN_CREATED_BY;
  COMMIT;

  --对支付日期进行判断 如果是2016年以前    就直接从PA_CAL_FORMULAR_TSTO或者SST 表里面取 

  IF PAY_YEAR >= '2016' THEN
  
    --拼接sql
  
    FOR PA_ROW IN CUS_ITEM LOOP
      spl_str := 'INSERT INTO PA_PERSONAL_ITEM_TEMP PPIT
  (PPIT.PERSON_ID,PPIT.CREATED_BY, PPIT.ITEM_ID, PPIT.ITEM_NAME, PPIT.ITEM_TYPE, PPIT.MONTH_ALL, PPIT.YEAR_ALL,PPIT.FORMULAR_VALUE,PPIT.IS_CAL_BY_DAY,PPIT.REMARK)
SELECT ''' || IN_PERSON_ID || ''',''' || IN_CREATED_BY ||
                 ''',''' || PA_ROW.ITEM_ID || ''',''' || PA_ROW.ITEM_NAME ||
                 ''',''' || PA_ROW.ITEM_TYPE || ''' ,' || PA_ROW.ITEM_ID || ',

(SELECT SUM(' || PA_ROW.ITEM_ID || ') FROM  PA_SUMMARY_' ||
                 IN_CPNY_ID || ' PST

WHERE PST.PAY_SCHEDULE_NO IN (' || YEAR_PAY_SCHEDULE_NO || ')
AND PST.PERSON_ID =''' || IN_PERSON_ID || '''
 ),(select FORMULAR_VALUE from PA_CAL_FORMULAR_' ||
                 IN_CPNY_ID || ' PCF WHERE PCF.ITEM_ID=''' ||
                 PA_ROW.ITEM_ID || '''
AND PCF.PERSON_ID=''' || IN_PERSON_ID || '''
AND PCF.PAY_SCHEDULE_NO=''' || IN_PAY_SCHEDULE_NO ||
                 ''' AND ROWNUM=1),
(select IS_CAL_BY_DAY
 from PA_CAL_FORMULAR_' || IN_CPNY_ID ||
                 ' PCF WHERE PCF.ITEM_ID=''' || PA_ROW.ITEM_ID || ''' 
AND PCF.PAY_SCHEDULE_NO=''' || IN_PAY_SCHEDULE_NO || '''
AND PCF.PERSON_ID=''' || IN_PERSON_ID || '''
AND ROWNUM=1
),
(SELECT PPD.REMARK FROM PA_PARAM_DATA PPD where PPD.PARAM_NO =
(SELECT PPIP.PARAM_NO FROM PA_PARAM_ITEM_PARAM PPIP
WHERE PPIP.PARAM_ITEM_NO = (SELECT PPI.PARAM_ITEM_NO FROM  PA_PARAM_ITEM  PPI
WHERE PPI.PARAM_ITEM_ID=''' || PA_ROW.ITEM_ID ||
                 ''' AND ROWNUM=1 
)
AND ROWNUM=1
)
AND ROWNUM=1)
 


 FROM PA_SUMMARY_' || IN_CPNY_ID ||
                 ' PS WHERE PS.PERSON_ID=' || IN_PERSON_ID ||
                 ' AND PS.PAY_SCHEDULE_NO=' || IN_PAY_SCHEDULE_NO;
    
      EXECUTE IMMEDIATE spl_str;
      COMMIT;
    END LOOP;
  
    COMMIT;
    --对支付日期进行判断 如果是2016年以前    就直接从PA_CAL_FORMULAR_TSTO或者SST 表里面取 
  ELSE
     --TSTO
       INSERT INTO PA_PERSONAL_ITEM_TEMP PPIT
  (PPIT.PERSON_ID,
   PPIT.CREATED_BY,
   PPIT.ITEM_ID,
   PPIT.ITEM_NAME,
   PPIT.ITEM_TYPE,
   PPIT.MONTH_ALL,
   PPIT.YEAR_ALL,
   PPIT.FORMULAR_VALUE,
   PPIT.IS_CAL_BY_DAY,
   PPIT.REMARK)

  select pcf.person_id,
         IN_CREATED_BY,
         pcf.item_id,
         pcf.item_name,
         decode(pcf.item_type,'津贴','1','扣除','2','保险','3'),
         pcf.cal_value,
         (SELECT SUM(pcft.cal_value)
            FROM PA_CAL_FORMULAR_HTSV pcft
           WHERE pcft.PAY_SCHEDULE_NO IN (YEAR_PAY_SCHEDULE_NO)
             AND pcft.PERSON_ID = pcf.person_id),
         pcf.formular_value,
         pcf.is_cal_by_day,
         (select ppd.remark
            from pa_param_data       ppd,
                 pa_param_item_param ppip,
                 pa_param_item       ppi
           where ppd.PARAM_NO = ppip.param_no
             and PPIP.PARAM_ITEM_NO = PPI.PARAM_ITEM_NO
             and PPI.PARAM_ITEM_ID = pcf.item_id
             and ppd.person_id =pcf.person_id
             and rownum = 1)
  
    from PA_CAL_FORMULAR_HTSV pcf
   where pcf.pay_schedule_no = IN_PAY_SCHEDULE_NO
     and pcf.person_id =  IN_PERSON_ID
     and pcf.item_name  not in ('公积金基数','保险基数','保险合计','正式工时薪参考');
     
     --SST
     
     
     
       INSERT INTO PA_PERSONAL_ITEM_TEMP PPIT
  (PPIT.PERSON_ID,
   PPIT.CREATED_BY,
   PPIT.ITEM_ID,
   PPIT.ITEM_NAME,
   PPIT.ITEM_TYPE,
   PPIT.MONTH_ALL,
   PPIT.YEAR_ALL,
   PPIT.FORMULAR_VALUE,
   PPIT.IS_CAL_BY_DAY,
   PPIT.REMARK)

  select pcf.person_id,
         IN_CREATED_BY,
         pcf.item_id,
         pcf.item_name,
         decode(pcf.item_type,'津贴','1','扣除','2','保险','3'),
         pcf.cal_value,
         (SELECT SUM(pcft.cal_value)
            FROM PA_CAL_FORMULAR_SST pcft
           WHERE pcft.PAY_SCHEDULE_NO IN (YEAR_PAY_SCHEDULE_NO)
             AND pcft.PERSON_ID = pcf.person_id),
         pcf.formular_value,
         pcf.is_cal_by_day,
         (select ppd.remark
            from pa_param_data       ppd,
                 pa_param_item_param ppip,
                 pa_param_item       ppi
           where ppd.PARAM_NO = ppip.param_no
             and PPIP.PARAM_ITEM_NO = PPI.PARAM_ITEM_NO
             and PPI.PARAM_ITEM_ID = pcf.item_id
             and ppd.person_id =pcf.person_id
             and rownum = 1)
  
    from PA_CAL_FORMULAR_SST pcf
   where pcf.pay_schedule_no = IN_PAY_SCHEDULE_NO
     and pcf.person_id =  IN_PERSON_ID 
       and pcf.item_name not in ('公积金基数','保险基数','保险合计','正式工时薪参考');
     
     
       commit; 
         --把 个人保险放到 扣除中去
       UPDATE PA_PERSONAL_ITEM_TEMP PPIT SET PPIT.ITEM_TYPE='2'
       WHERE  PPIT.ITEM_ID IN (
        SELECT PII.ITEM_ID
      FROM Pa_Item_Input PII
     WHERE PII.IS_USE = 3
       AND PII.ACTIVITY = 1
       AND PII.CPNY_ID = IN_CPNY_ID
       AND PII.ITEM_TYPE=2
         );
       
       
      END IF;
  
  
  

end PA_PERSONAL_ITEM_VIEW;
/

