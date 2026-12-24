CREATE OR REPLACE FUNCTION "GET_AR_MAC_TIME_FOR_LATE" (
   in_mac_personid      VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_type_str           VARCHAR2
)
   RETURN VARCHAR
IS
   var_in_time   VARCHAR(20);
   var_out_time   VARCHAR(20);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
   in_type_str       出门类型(IN/OUT)
  获取打卡的开始结束

******************************************************************************/
BEGIN

IF in_type_str = 'IN' THEN
     BEGIN
        select
         NVL(min(TO_CHAR(R_TIME,'YYYY/MM/DD HH24:MI')),'NOCARD')
         INTO var_in_time
         FROM AR_MAC_RECORDS_TSTO
         WHERE PERSON_ID=in_mac_personid
         AND AR_DATE_STR=in_ar_date_str
         AND DOOR_TYPE='IN'  ;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_in_time := 'NOCARD';
      END;
   RETURN var_in_time;
   ELSE
      BEGIN
        select
         NVL(MAX(TO_CHAR(R_TIME,'YYYY/MM/DD HH24:MI')),'NOCARD')
         INTO var_out_time
         FROM AR_MAC_RECORDS_TSTO
         WHERE PERSON_ID=in_mac_personid
         AND AR_DATE_STR=in_ar_date_str
         AND DOOR_TYPE='OUT' ;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_out_time := 'NOCARD';
      END;
    RETURN var_out_time;
END IF;
END ;
/

