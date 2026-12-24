CREATE OR REPLACE FUNCTION "GET_FINAL_DATE" (IN_PERSON_ID IN VARCHAR2,IN_MONTHS VARCHAR2)
   RETURN VARCHAR2
IS
   VAR_FINAL_DATE   VARCHAR2 (30);
   VAR_AR_MONTH      VARCHAR2 (30);
   VAR_NOFOUND_FINAL_DATE   VARCHAR2 (30);
/******************************************************************************
   NAME    :    -- GET_FINAL_DATE
   获取每个月的倒休截止日期
******************************************************************************/

BEGIN
   VAR_AR_MONTH := IN_MONTHS;
   VAR_NOFOUND_FINAL_DATE := TO_CHAR(LAST_DAY(TO_DATE(VAR_AR_MONTH,'YYYYMM')),'YYYY/MM/DD');
   BEGIN
     SELECT AA.FINAL_DATE
      INTO VAR_FINAL_DATE
      FROM (
      SELECT a.FINAL_DATE
        FROM AR_DETAIL_TSTO_APPLY a
       WHERE a.person_id=IN_PERSON_ID
         AND a.ar_month_str =VAR_AR_MONTH
         AND a.null_flag=1
         AND a.delete_flag=1
         AND a.item_no ='141452'
         ORDER BY a.final_date desc) AA where rownum=1;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         VAR_FINAL_DATE := VAR_NOFOUND_FINAL_DATE;
      WHEN OTHERS
      THEN
         RAISE;
   END;

   RETURN VAR_FINAL_DATE;
END GET_FINAL_DATE;
/

