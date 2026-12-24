CREATE OR REPLACE FUNCTION "GET_AR_ITEN_NO_FOR_PK_NO_SST" (
   in_mac_personid      VARCHAR2,
   in_ar_date_str       VARCHAR2
)
   RETURN VARCHAR
IS
   var_PK_NO   VARCHAR(20);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
  从ar_detail获取考勤状态

******************************************************************************/
BEGIN




      BEGIN
         SELECT AR.Pk_No INTO var_PK_NO
          FROM AR_DETAIL_SST_APPLY AR, HR_EMPLOYEE HE
         WHERE AR.PERSON_ID = HE.PERSON_ID(+)
           AND HE.CPNY_ID(+) = 'SST'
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
            var_PK_NO := '';
      END;


   RETURN var_PK_NO;

END ;
/

