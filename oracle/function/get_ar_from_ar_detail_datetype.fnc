CREATE OR REPLACE FUNCTION "GET_AR_FROM_AR_DETAIL_DATETYPE" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
   VAR_DATA_TYPE   NUMBER;
   VAR_DATA_TYPE_NEW   NUMBER;
/******************************************************************************
   NAME    :    -- GET_AR_FROM_AR_DETAIL_DATETYPE
******************************************************************************/
BEGIN
   --获取班次对应的dateTYPE
   select t.Datatype into  VAR_DATA_TYPE_NEW from AR_SHIFT010 t where t.shift_no =get_ar_from_ar_detail_shiftno(in_person_id,in_ar_date_str,in_cpny_id);
   IF in_cpny_id = 'TSTO'
   THEN
      BEGIN
       -- 获取TSTO的日期类型
         SELECT A.Date_Type  INTO VAR_DATA_TYPE
           FROM AR_DETAIL_TSTO_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            VAR_DATA_TYPE := VAR_DATA_TYPE_NEW;
      END;
   END IF;
   IF in_cpny_id ='SST'
   THEN
      BEGIN
       -- ar_detail_sst_apply 中的日期类型
         SELECT A.Date_Type  INTO VAR_DATA_TYPE
           FROM AR_DETAIL_SST_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            VAR_DATA_TYPE := VAR_DATA_TYPE_NEW;
      END;
   END IF;

   RETURN VAR_DATA_TYPE;
END ;
/

