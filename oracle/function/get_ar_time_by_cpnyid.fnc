CREATE OR REPLACE FUNCTION "GET_AR_TIME_BY_CPNYID" (
   in_mac_personid      VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_type_str           VARCHAR2,
   IN_CPNY_ID          VARCHAR2
)
   RETURN VARCHAR
IS
   var_in_time   VARCHAR(20);
   var_out_time   VARCHAR(20);
     VAR_STR             VARCHAR2(1000);
     var_ar_date_str     VARCHAR2(1000);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
   in_type_str       出门类型(IN/OUT)
  获取打卡的开始结束

******************************************************************************/
BEGIN

IF in_type_str = 'IN' THEN
     BEGIN
       var_ar_date_str := REPLACE(in_ar_date_str,'-','/');
       VAR_STR :=' select 
         NVL(min(TO_CHAR(R_TIME,''HH24:mi'')),''**:**'')
         FROM AR_MAC_RECORDS_'||IN_CPNY_ID||'
         WHERE PERSON_ID='''||in_mac_personid ||'''
         AND AR_DATE_STR='''||var_ar_date_str ||'''
         AND DOOR_TYPE=''IN''';
      EXECUTE IMMEDIATE
           VAR_STR
         INTO var_in_time ;

      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_in_time := '**:**';
      END;  
   RETURN var_in_time;
   ELSE
      BEGIN
        var_ar_date_str := REPLACE(in_ar_date_str,'-','/');
       VAR_STR:=' select 
         NVL(MAX(TO_CHAR(R_TIME,''HH24:mi'')),''**:**'') 
         FROM AR_MAC_RECORDS_'||IN_CPNY_ID||'
         WHERE PERSON_ID='''||in_mac_personid ||'''
         AND AR_DATE_STR='''||var_ar_date_str ||'''
         AND (DOOR_TYPE<>''IN'' OR DOOR_TYPE IS NULL)';
         
         EXECUTE IMMEDIATE
           VAR_STR
         INTO var_out_time ;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_out_time := '**:**';
      END;
    RETURN var_out_time;
END IF;
END ;
/

