create or replace procedure PA_MONTH_Contrast(
       IN_DATE_PRO IN VARCHAR2,
       IN_DATE IN VARCHAR2, 
       IN_CPNY_ID IN VARCHAR2,
       IN_G_P IN VARCHAR2
      ) is
        /******************************************************************************
     NAME    :    -- HR_PERSONNEL_DAILY
     PURPOSE :    -- 工资差异报表
     OUTPUT  :     null
     Author
     -----------------------------------------------------------------------
     LT  2015-12-2   initial
  ******************************************************************************/
    js_str VARCHAR2(2000);
    ms_str VARCHAR2(2000);
     bf_str VARCHAR2(2000);
     cjjshb_str VARCHAR2(2000);
     dy_str VARCHAR2(2000);
     sy_str VARCHAR2(2000);
   spl_str VARCHAR2(20000);
   --项目名ID 和名字游标
   CURSOR CUS_ITEM IS
   SELECT PII.ITEM_NAME, PII.ITEM_ID, PII.ORDERNO,PII.INPUT_NO
      FROM Pa_Item_Input PII
     WHERE PII.IS_USE=2
     AND PII.ACTIVITY=1
     AND PII.CPNY_ID=IN_CPNY_ID

     ORDER BY PII.ITEM_TYPE, PII.ORDERNO;
     
     G_P VARCHAR2(200);
     

     G_P_INSERT VARCHAR2(200);
begin
  
--判断职群

  IF IN_G_P='GP' THEN

     G_P:='AND PST.POST_GRADE_GROUP IN (''G'',''P'') ';
      
     G_P_INSERT:='1';
       END IF;
   IF IN_G_P='P' THEN
      G_P:='AND PST.POST_GRADE_GROUP IN (''P'')';
     G_P_INSERT:='2'; 
         END IF;
   IF IN_G_P='G' THEN
    G_P:='AND PST.POST_GRADE_GROUP IN (''G'')';
     G_P_INSERT:='3'; 
         END IF;
  
    --先删除之前的报表

   delete from PA_MONTH_CONTRAST_REPORT PMCR WHERE
   PMCR.CPNY_ID=IN_CPNY_ID;
   COMMIT;

    --拼接sql


   FOR PA_ROW IN CUS_ITEM LOOP
    spl_str:=  'insert into pa_month_contrast_report
         PMCR
      (PMCR.MONTH_PERSON_NOW, PMCR.MONTH_PERSON_PRO, PMCR.MONTH_PERSON_PRO_PRO, PMCR.month_now, PMCR.month_pro, PMCR.month_pro_pro, PMCR.month_now_after,PMCR.MONTH_PERSON_NOW_AFTER,

      PMCR.month_dif, PMCR.MONTH_PROSON_DIF, PMCR.MONTH_NOW_AVG, PMCR.MONTH_PRO_AVG, PMCR.MONTH_PRO_PRO_AVG, PMCR.MONTH_DIF_AVG,PMCR.MONTH_NOW_AFTER_AVG,

       PMCR.ITEM_NAME,PMCR.CPNY_ID,PMCR.INPUT_NO,PMCR.ORDERNO,PMCR.P_OR_G
      )
      SELECT SUM(MONTH_PERSON_NOW) MONTH_PERSON_NOW,
       SUM(MONTH_PERSON_PRO) MONTH_PERSON_PRO,

       SUM(MONTH_PERSON_PRO_PRO) MONTH_PERSON_PRO_PRO,
       SUM(MONTH_NOW) MONTH_NOW,
       SUM(MONTH_PRO) MONTH_PRO,
      SUM(MONTH_PRO_PRO) MONTH_PRO_PRO,
       SUM(MONTH_NOW_AFTER) MONTH_NOW_AFTER,
       SUM(MONTH_PERSON_NOW_AFTER) MONTH_PERSON_NOW_AFTER,
       SUM(MONTH_NOW)-SUM(MONTH_PRO) MONTH_DIF,


       SUM(MONTH_PERSON_NOW)-SUM(MONTH_PERSON_PRO) MONTH_PROSON_DIF,


       ROUND(SUM(MONTH_NOW)/decode(SUM(MONTH_PERSON_NOW),0,1,SUM(MONTH_PERSON_NOW)) ,2) MONTH_NOW_AVG,


       ROUND(SUM(MONTH_PRO)/decode(SUM(MONTH_PERSON_PRO),0,1,SUM(MONTH_PERSON_PRO)),2)  MONTH_PRO_AVG,

      ROUND(SUM(MONTH_PRO_PRO)/decode(SUM(MONTH_PERSON_PRO_PRO),0,1,SUM(MONTH_PERSON_PRO_PRO)),2)  MONTH_PRO_PRO_AVG,

       ROUND(SUM(MONTH_NOW)/decode(SUM(MONTH_PERSON_NOW),0,1,SUM(MONTH_PERSON_NOW)),2)- ROUND(SUM(MONTH_PRO)/decode(SUM(MONTH_PERSON_PRO),0,1,SUM(MONTH_PERSON_PRO)),2)   MONTH_DIF_AVG, 
        ROUND(SUM( MONTH_NOW_AFTER )/decode(SUM(MONTH_PERSON_NOW_AFTER),0,1,SUM(MONTH_PERSON_NOW_AFTER)),2)  MONTH_NOW_AFTER_AVG,
         '''|| PA_ROW.ITEM_NAME ||''',
         '''||IN_CPNY_ID||''',
          '''||PA_ROW.INPUT_NO||''',
           '''||PA_ROW.ORDERNO||''',
           '''||G_P_INSERT||'''

 FROM (
   SELECT to_char(NVL(SUM('||PA_ROW.ITEM_ID||'),0)) MONTH_NOW,to_char(NVL(COUNT('||PA_ROW.ITEM_ID||'),0)) MONTH_PERSON_NOW,
          '''' MONTH_PRO,'''' MONTH_PERSON_PRO,'''' MONTH_PRO_PRO,''''MONTH_PERSON_PRO_PRO,
            '''' MONTH_NOW_AFTER,'''' MONTH_PERSON_NOW_AFTER
     FROM pa_summary_tsto  pst
    WHERE pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                   WHERE PPS.PAY_DATE = TO_DATE('''||IN_DATE||''', ''YYYY/MM/DD'')
                                     AND PPS.SALARY_DISTIN_NO = ''14013798''
                                     AND PPS.activity = 1
                                     AND ROWNUM = 1) '||G_P||'

   UNION ALL
   SELECT '''' MONTH_NOW,'''' MONTH_PERSON_NOW,
          to_char(NVL(SUM('||PA_ROW.ITEM_ID||'),0)) MONTH_PRO, to_char(NVL(COUNT('||PA_ROW.ITEM_ID||'),0)) MONTH_PERSON_PRO,
          '''' MONTH_PRO_PRO,'''' MONTH_PERSON_PRO_PRO,
            '''' MONTH_NOW_AFTER,'''' MONTH_PERSON_NOW_AFTER
     FROM pa_summary_tsto  pst
     WHERE    pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE('''||IN_DATE_PRO||''', ''YYYY/MM/DD'')
                                     AND PPS.SALARY_DISTIN_NO = ''14013798''
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  '||G_P||'


       UNION ALL
   SELECT '''' MONTH_NOW,'''' MONTH_PERSON_NOW,
          '''' MONTH_PRO, '''' MONTH_PERSON_PRO,
          to_char(NVL(SUM('||PA_ROW.ITEM_ID||'),0)) MONTH_PRO_PRO, to_char(NVL(COUNT('||PA_ROW.ITEM_ID||'),0)) MONTH_PERSON_PRO_PRO,
            '''' MONTH_NOW_AFTER,'''' MONTH_PERSON_NOW_AFTER
     FROM pa_summary_tsto  pst
    WHERE pst.pay_schedule_no IN (SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                   WHERE PPS.PAY_DATE >  TO_DATE(SUBSTR('''||IN_DATE_PRO||''',0,4)||''-01-01'', ''YYYY/MM/DD'')
                                   AND  PPS.PAY_DATE <= TO_DATE('''||IN_DATE_PRO||''', ''YYYY/MM/DD'')
                                     AND PPS.SALARY_DISTIN_NO = ''14013798''
                                     AND PPS.ACTIVITY=1
                                    )  '||G_P||'
        UNION ALL
   SELECT '''' MONTH_NOW,'''' MONTH_PERSON_NOW,
          '''' MONTH_PRO, '''' MONTH_PERSON_PRO,
         ''''  MONTH_PRO_PRO,  '''' MONTH_PERSON_PRO_PRO,
         to_char(NVL(SUM('||PA_ROW.ITEM_ID||'),0)) MONTH_NOW_AFTER,to_char(NVL(COUNT('||PA_ROW.ITEM_ID||'),0)) MONTH_PERSON_NOW_AFTER
        
     FROM pa_summary_tsto  pst
    WHERE pst.pay_schedule_no IN (SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                   WHERE PPS.PAY_DATE >  TO_DATE(SUBSTR('''||IN_DATE||''',0,4)||''-01-01'', ''YYYY/MM/DD'')
                                   AND  PPS.PAY_DATE <= TO_DATE('''||IN_DATE||''', ''YYYY/MM/DD'')
                                     AND PPS.SALARY_DISTIN_NO = ''14013798''
                                     AND PPS.ACTIVITY=1
                                    )  '||G_P||'                               

        ) TT ';

 EXECUTE IMMEDIATE spl_str ;
 COMMIT;
 END LOOP;

 COMMIT;
 
 ---b备注
 
  --其他计税 --冷暖费 --春节奖税后补 --当月 平均加班平均小时数  --上月加班小时平均数
      SELECT case when SUM(P_OTHER_TAX)='0' then '' else '计税：'||SUM(P_OTHER_TAX) end into js_str   FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1);
   
 SELECT  case when (SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0')))='0' then '' else  '冷暖：'||(SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0'))) end into bf_str   FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1);
                                     
                                     
 SELECT  case when SUM(SPRFEE_TAXAFTER_ADD)='0' then '' else   '退税：'||SUM(SPRFEE_TAXAFTER_ADD) end  into cjjshb_str  FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1);
                                         

    --其他免税
    SELECT case when SUM(P_OTHER_FREE_TAX)='0' then '' else '免税：'||SUM(P_OTHER_FREE_TAX) end INTO ms_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  ; 
                                     
     --   平均加班时间  
     SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO dy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  ; 
         SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO sy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE_PRO, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  ;                                 
    
     
                                        
                                     
                                     
    
       IF IN_G_P='P' THEN
      --其他计税
     SELECT case when SUM(P_OTHER_TAX)='0' then '' else '计税：'||SUM(P_OTHER_TAX) end into js_str  FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
            AND PST.POST_GRADE_GROUP IN ('P');  
            
             SELECT case when (SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0')))='0' then '' else '冷暖：'||(SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0'))) end into bf_str  FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
            AND PST.POST_GRADE_GROUP IN ('P');
            
             SELECT case when SUM(SPRFEE_TAXAFTER_ADD)='0' then '' else  '退税：'||SUM(SPRFEE_TAXAFTER_ADD) end into cjjshb_str FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
            AND PST.POST_GRADE_GROUP IN ('P'); 
                                     
                          
   


--其他免税
    SELECT  case when SUM(P_OTHER_FREE_TAX)='0' then '' else  '免税：'||SUM(P_OTHER_FREE_TAX) end  INTO ms_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
                       AND PST.POST_GRADE_GROUP IN ('P');    
                       
                       
       --   平均加班时间  
     SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO dy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  AND PST.POST_GRADE_GROUP IN ('P')  ; 
         SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO sy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE_PRO, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)   AND PST.POST_GRADE_GROUP IN ('P') ;                   
     
     
         END IF;
         
         
         
   IF IN_G_P='G' THEN
    
   --其他计税
     SELECT case when SUM(P_OTHER_TAX)='0' then '' else '计税：'||SUM(P_OTHER_TAX) end into js_str  FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
          AND PST.POST_GRADE_GROUP IN ('G');                            
                                      
     SELECT case when (SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0')))='0' then '' else '冷暖：'||(SUM(nvl(COOLHOT_FEE_TWO,'0')+nvl(COOLHOT_FEE,'0'))) end into bf_str  FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
          AND PST.POST_GRADE_GROUP IN ('G');     
          
            SELECT case when SUM(SPRFEE_TAXAFTER_ADD)='0' then '' else '退税：'||SUM(SPRFEE_TAXAFTER_ADD) end into cjjshb_str FROM PA_SUMMARY_TSTO PST
     WHERE  PST.PAY_SCHEDULE_NO =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
          AND PST.POST_GRADE_GROUP IN ('G');     


--其他免税
    SELECT case when SUM(P_OTHER_FREE_TAX)='0' then '' else '免税：'||SUM(P_OTHER_FREE_TAX) end INTO ms_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)
           AND PST.POST_GRADE_GROUP IN ('G');   
           
         --   平均加班时间  
     SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO dy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)  AND PST.POST_GRADE_GROUP IN ('G')  ; 
         SELECT SUBSTR(MAX(PAY_DATE),'6','2')||'月：'||ROUND(SUM(PST.OT_HOURS_TRIAL+PST.OT_HOURS+PST.BEYOND_OT_HOURS_TRIAL+PST.BEYOND_OT_HOURS+PST.WEEKEND_OT_HOURS_TRIAL+PST.WEEKEND_OT_HOURS++PST.HOLIDAY_OT_HOURS_TRIAL+PST.HOLIDAY_OT_HOURS)/count(1),1)||'Hr' INTO sy_str FROM pa_summary_TSTO PST
     where  pst.pay_schedule_no =(SELECT PPS.PAY_SCHEDULE_NO
                                    FROM PA_PAY_SCHEDULE PPS
                                  WHERE PPS.PAY_DATE = TO_DATE(IN_DATE_PRO, 'YYYY/MM/DD')
                                     AND PPS.SALARY_DISTIN_NO = '14013798'
                                     AND PPS.ACTIVITY=1
                                     AND ROWNUM = 1)   AND PST.POST_GRADE_GROUP IN ('G') ;                   
          
           
                                        
   
         END IF;
                                  
                                                             
                                     
                                     
   UPDATE  PA_MONTH_CONTRAST_REPORT PSR SET
   PSR.REMARK=js_str,
    PSR.REMARK2=ms_str
     WHERE    PSR.Item_Name LIKE '%个人所得税%'
     AND PSR.CPNY_ID='TSTO';
     
     commit;
     
    UPDATE  PA_MONTH_CONTRAST_REPORT PSR SET
     PSR.REMARK=bf_str,
      PSR.REMARK2=cjjshb_str
     WHERE    PSR.Item_Name LIKE '%补发费%'
     AND PSR.CPNY_ID='TSTO';
     
     commit;
     
       UPDATE  PA_MONTH_CONTRAST_REPORT PSR SET
     PSR.REMARK=dy_str,
      PSR.REMARK2=sy_str
     WHERE    PSR.Item_Name LIKE '%平日加班%'
     AND PSR.CPNY_ID='TSTO';
     
     commit;
 
 

 
 
 

END PA_MONTH_Contrast;
/

