CREATE OR REPLACE FUNCTION "GET_AR_ITEN_NO" (
   in_mac_personid      VARCHAR2,
   in_ar_date_str       VARCHAR2
)
   RETURN VARCHAR
IS
   var_ITEN_NO   VARCHAR(20);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
  从ar_detail获取考勤状态

******************************************************************************/
BEGIN




      BEGIN
         SELECT AR.ITEM_NO INTO var_ITEN_NO
          FROM AR_DETAIL_TSTO_APPLY AR, HR_EMPLOYEE HE
         WHERE AR.PERSON_ID = HE.PERSON_ID(+)
           AND HE.CPNY_ID(+) = 'TSTO'
           AND AR.PERSON_ID = in_mac_personid
           AND AR.ITEM_NO NOT IN ('141444', '141445', '141446','141452')
           AND AR.DELETE_FLAG='1'
           AND AR.NULL_FLAG='1'
           AND AR.ACTIVITY = 1
            AND ROWNUM =1
           AND AR.AR_DATE_STR =
               TO_CHAR(TO_DATE(in_ar_date_str, 'YYYY-MM-DD'), 'YYYY/MM/DD');
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_ITEN_NO := '141439';
      END;
      

   RETURN var_ITEN_NO;
   
END ;
/

