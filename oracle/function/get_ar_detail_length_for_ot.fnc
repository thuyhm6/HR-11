CREATE OR REPLACE FUNCTION "GET_AR_DETAIL_LENGTH_FOR_OT" (
   in_mac_personid      VARCHAR2,
   in_ar_date_str       VARCHAR2
)
   RETURN VARCHAR
IS
   var_length   VARCHAR(20);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
  从ar_detail获取考勤状态

******************************************************************************/
BEGIN




      BEGIN
         SELECT    CASE WHEN NVL(AR.Quantity,0) < 8 THEN
           NVL(AR.Quantity,0) || '小时'
       ELSE
                   AR.Quantity/8 || '天'
       END INTO var_length
          FROM AR_DETAIL_TSTO_APPLY AR, HR_EMPLOYEE HE
         WHERE AR.PERSON_ID = HE.PERSON_ID(+)
           AND HE.CPNY_ID(+) = 'TSTO'
           AND AR.PERSON_ID = in_mac_personid
           AND AR.ITEM_NO NOT IN ('141444', '141445', '141446')
           AND AR.DELETE_FLAG='1'
           AND AR.NULL_FLAG='1'
           AND ROWNUM =1
           AND AR.AR_DATE_STR =
               TO_CHAR(TO_DATE(in_ar_date_str, 'YYYY-MM-DD'), 'YYYY/MM/DD');
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_length := '0';
      END;


   RETURN var_length;

END ;
/

