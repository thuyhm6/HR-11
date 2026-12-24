create or replace function GET_PA_REMIND_STR(IN_PERSON_ID VARCHAR2,
                                             IN_WAGE_TYPE VARCHAR2,
                                             IN_CPNY_ID VARCHAR2
                                             ) return VARCHAR2 is
  VAR_STR VARCHAR2(200) := NULL;
  VAR_NUMBER NUMBER := 0;
  /*******************************************************************************************
      14644	驻在员 14645	管理职 14646	司机 14015823	厨师/保洁
      14015824	安全保卫 14015825	物流 14015826	前厅教育 14015827	后厨教育
      14015829	北京营业 14015831	北京生产 14015828	生产（工厂）
  *********************************************************************************************/
begin
  --驻在员
   IF IN_WAGE_TYPE = '14644' THEN 
     SELECT COUNT(1) INTO VAR_NUMBER
     FROM PA_PARAM_DATA
     WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
     AND PERSON_ID = IN_PERSON_ID
     AND PARAM_NO = '11';
     
     IF VAR_NUMBER = 0 THEN 
       VAR_STR := ' [实发工资（韩）未导入] ';
     END IF;
   END IF;
  --管理职 
   IF IN_WAGE_TYPE IN ('14645','14646','14015823','14015824','14015825','14015826','14015827','14015829','14015831','14015828') THEN 
     SELECT COUNT(1) INTO VAR_NUMBER
     FROM PA_PARAM_DATA
     WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
     AND PERSON_ID = IN_PERSON_ID
     AND PARAM_NO = '1';
     
     IF VAR_NUMBER = 0 THEN 
       VAR_STR := ' [基本工资标准未导入] ';
     END IF;
     
   IF IN_WAGE_TYPE IN ('14645','14015823','14015825','14015828') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '2';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [基本津贴标准未导入] ';
       END IF;
    END IF ;
    
   IF IN_WAGE_TYPE IN ('14645','14015826','14015827') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '4';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [职级津贴标准未导入] ';
       END IF;
    END IF;
     
    IF IN_WAGE_TYPE IN ('14645') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '8';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [通讯费标准未导入] ';
       END IF;     
       
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '5';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [翻译津贴标准未导入] ';
       END IF;     
     END IF; 
     
     IF IN_WAGE_TYPE IN ('14645','14015825','14015826','14015827','14015829','14015831') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '7';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [住房津贴标准未导入] ';
       END IF;   
     END IF;  
     
     IF IN_WAGE_TYPE IN ('14015823','14015824','14015825','14015826','14015827','14015829','14015831','14015828') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '3';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [延时加班费标准未导入] ';
       END IF;   
     END IF; 
     
     IF IN_WAGE_TYPE IN ('14015826','14015827','14015829','14015831') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '21';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [职称津贴标准未导入] ';
       END IF;   
     END IF; 
     
     IF IN_WAGE_TYPE IN ('14015824') THEN
       SELECT COUNT(1) INTO VAR_NUMBER
       FROM PA_PARAM_DATA
       WHERE TO_CHAR(SYSDATE,'YYYYMM') BETWEEN START_MONTH AND END_MONTH
       AND PERSON_ID = IN_PERSON_ID
       AND PARAM_NO = '6';
       
       IF VAR_NUMBER = 0 THEN 
         VAR_STR := VAR_STR || ' [岗位津贴标准未导入] ';
       END IF;   
     END IF;   
   END IF;
  return(VAR_STR);
end GET_PA_REMIND_STR;
/

