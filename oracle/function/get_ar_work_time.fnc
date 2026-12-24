CREATE OR REPLACE FUNCTION "GET_AR_WORK_TIME" (
   in_shift_no      VARCHAR2
)
   RETURN VARCHAR
IS
   var_work_time   VARCHAR(20);
/******************************************************************************

  in_mac_personid   PERSONID
   in_ar_date_str   考勤日期
  从ar_detail获取考勤状态

******************************************************************************/
BEGIN




      BEGIN

         SELECT A.SHIFT_SHORTNAME INTO  var_work_time FROM AR_SHIFT010 A where A.CPNY_ID = 'TSTO' AND A.SHIFT_NO=in_shift_no;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_work_time := '';
      END;


   RETURN var_work_time;

END ;
/

