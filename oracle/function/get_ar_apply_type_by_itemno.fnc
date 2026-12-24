CREATE OR REPLACE FUNCTION "GET_AR_APPLY_TYPE_BY_ITEMNO" (
   IN_ITEM_NO      VARCHAR2,
   IN_CPNY_ID       VARCHAR2
)
   RETURN VARCHAR
IS
   var_apply_no   VARCHAR(20);
/******************************************************************************

  IN_ITEM_NO   考勤状态的ITEM_NO
   IN_CPNY_ID   法人
  从ar_detail获取考勤状态

******************************************************************************/
BEGIN




      BEGIN
          SELECT
             T.APPLY_TYPE into var_apply_no
        FROM AR_ITEM_PARAM    T
       WHERE  T.Item_No = IN_ITEM_NO
         AND T.CPNY_ID = IN_CPNY_ID
         AND T.ACTIVITY=1 AND ROWNUM = 1;
      END;

   RETURN var_apply_no;
END ;
/

