CREATE OR REPLACE FUNCTION "GET_NIGHT_WORK_CNT" (IN_PERSON_ID   VARCHAR2,
                                     IN_CPNY_ID     VARCHAR2,
                                     IN_AR_MONTHSTR VARCHAR2)
/*******************************
             获取夜班次数
  ********************************/
 RETURN NUMBER IS
  VAR_NUMBER NUMBER := 0;

BEGIN
  --先取剩余的加班调休
  IF IN_CPNY_ID = 'PROB' THEN
      SELECT CAST((SELECT NVL(SUM(AR_GET_NIGHT_WORK_HOURS( IN_PERSON_ID , AR.AR_DATE_STR , GET_AR_SHIFTNO(IN_PERSON_ID, AR.AR_DATE_STR, 'HTSV') , 'HTSV' ) ),0) 
                FROM AR_DETAIL_HTSV AR 
                WHERE AR.PERSON_ID = IN_PERSON_ID 
                AND AR.ITEM_NO = '141439'
                AND AR.STATUS_CODE IN ('10420','10416')
                AND AR.AR_DATE_STR BETWEEN TO_CHAR(TO_DATE(IN_AR_MONTHSTR || '/25', 'YYYY/MM/DD'), 'YYYY/MM/DD') 
                          AND TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_MONTHSTR || '/25', 'YYYY/MM/DD'),1)-1,'YYYY/MM/DD')) / 60  AS NUMBER (7, 3)) INTO VAR_NUMBER
        FROM DUAL;
   END IF;
   
   IF IN_CPNY_ID = 'REG' THEN
      SELECT CAST((SELECT NVL(SUM(AR_GET_NIGHT_WORK_HOURS( IN_PERSON_ID , AR.AR_DATE_STR , GET_AR_SHIFTNO(IN_PERSON_ID, AR.AR_DATE_STR, 'HTSV') , 'HTSV' ) ),0) 
                FROM AR_DETAIL_HTSV AR 
                WHERE AR.PERSON_ID = IN_PERSON_ID 
                AND AR.ITEM_NO = '141439'
                AND AR.STATUS_CODE = '10414'
                AND AR.AR_DATE_STR BETWEEN TO_CHAR(TO_DATE(IN_AR_MONTHSTR || '/25', 'YYYY/MM/DD'), 'YYYY/MM/DD') 
                          AND TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_MONTHSTR || '/25', 'YYYY/MM/DD'),1)-1,'YYYY/MM/DD')) / 60  AS NUMBER (7, 3)) INTO VAR_NUMBER
        FROM DUAL;
   END IF;

   --IF IN_CPNY_ID = 'LGEHZ' THEN
      /*SELECT COUNT(1)
             INTO VAR_NUMBER
        FROM (SELECT AR_DATE_STR, SHIFT_NO, SUM(AR.QUANTITY) NUM
                FROM AR_DETAIL_LGEKS AR
               WHERE PERSON_ID = IN_PERSON_ID
                 AND ITEM_NO IN (141439,
                                 141445,
                                 141446,
                                 141450,
                                 141451,
                                 141452,
                                 141453,
                                 278598,
                                 278599)
                 AND AR_MONTH_STR = IN_AR_MONTHSTR
               GROUP BY AR_DATE_STR, SHIFT_NO)
        WHERE SHIFT_NO IN (218291,218278,218279,219629,14013555,14013553)
     /*HZ警卫C3班*//*HZ夜班*//*HZ警卫A3班*//*HZ警卫休息C班*//*HZ警卫休息A班*/
        -- AND NUM >= 4; 
   --END IF;
   -- EXCEPTION
    --WHEN OTHERS THEN
      --RETURN 0;
      
       RETURN VAR_NUMBER;

END GET_NIGHT_WORK_CNT;
/

