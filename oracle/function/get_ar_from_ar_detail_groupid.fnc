CREATE OR REPLACE FUNCTION "GET_AR_FROM_AR_DETAIL_GROUPID" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
   VAR_GROUP_ID   NUMBER;
   VAR_GROUP_ID_NEW   NUMBER;
/******************************************************************************
   NAME    :    -- GET_AR_FROM_AR_DETAIL_GROUPID
******************************************************************************/
BEGIN
   --获取班次
   SELECT HR.SHIFT_NO  INTO VAR_GROUP_ID_NEW  FROM HR_EMPLOYEE HR WHERE HR.PERSON_ID=in_person_id AND HR.CPNY_ID=in_cpny_id;
   IF in_cpny_id = 'TSTO'
   THEN
      BEGIN
       -- 获取TSTO的班组
         SELECT A.GROUP_ID  INTO VAR_GROUP_ID
           FROM AR_DETAIL_TSTO_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            VAR_GROUP_ID := VAR_GROUP_ID_NEW;
      END;
   END IF;
   IF in_cpny_id ='SST'
   THEN
      BEGIN
       -- ar_detail_sst_apply 中的班组
         SELECT A.GROUP_ID  INTO VAR_GROUP_ID
           FROM AR_DETAIL_SST_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            VAR_GROUP_ID := VAR_GROUP_ID_NEW;
      END;
   END IF;

   RETURN VAR_GROUP_ID;
END ;
/

