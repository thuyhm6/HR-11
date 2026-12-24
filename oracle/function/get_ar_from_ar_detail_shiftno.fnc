CREATE OR REPLACE FUNCTION "GET_AR_FROM_AR_DETAIL_SHIFTNO" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
   var_shiftno   NUMBER;
   VAR_SHIFTNO_NEW   NUMBER;
/******************************************************************************
   NAME    :    -- GET_AR_FROM_AR_DETAIL_SHIFTNO
******************************************************************************/
BEGIN
   --获取班次
   SELECT  GET_AR_SHIFTNO(in_person_id,in_ar_date_str,in_cpny_id) INTO VAR_SHIFTNO_NEW  FROM DUAL;
   IF in_cpny_id = 'TSTO'
   THEN
      BEGIN
       -- 获取TSTO的班次
         SELECT A.SHIFT_NO  INTO var_shiftno
           FROM AR_DETAIL_TSTO_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_shiftno := VAR_SHIFTNO_NEW;
      END;
   END IF;
   IF in_cpny_id ='SST'
   THEN
      BEGIN
       -- 取公司日历表中班次信息
         SELECT A.SHIFT_NO  INTO var_shiftno
           FROM AR_DETAIL_SST_APPLY A
          WHERE A.ITEM_NO   IN ('141444','141445','141446','141452')
          AND   A.AR_DATE_STR=in_ar_date_str
          AND   A.PERSON_ID=in_person_id
          AND   A.DELETE_FLAG=1
          AND   A.NULL_FLAG=1 AND ROWNUM=1;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            var_shiftno := VAR_SHIFTNO_NEW;
      END;
   END IF;

   RETURN var_shiftno;
END ;
/

