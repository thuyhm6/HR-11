CREATE OR REPLACE FUNCTION "GET_AR_SHIFTNO_MAC" (
   in_person_id         VARCHAR2,
   in_ar_date_str       VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN NUMBER
IS
   var_shiftno   NUMBER;
   VAR_COUNT     NUMBER;
/******************************************************************************
   NAME    :    -- GET_AR_SHIFTNO
   PURPOSE :    -- 得到此员工的班次号
   IMPUT   :    -- in_person_id 员工号, in_ar_date_str 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- GET_AR_SHIFTNOsystem
   CreateDate : -- 2011-12-29 16:07:52
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN

   BEGIN
     
      IF in_cpny_id = 'TSTO' THEN
         Select MIN(SHIFT_NO) INTO var_shiftno From AR_DETAIL_TSTO_APPLY Where PERSON_ID=in_person_id AND AR_DATE_STR = replace(in_ar_date_str,'-','/');
      ELSE
        Select MIN(SHIFT_NO) INTO var_shiftno From AR_DETAIL_SST_APPLY Where PERSON_ID=in_person_id AND AR_DATE_STR = replace(in_ar_date_str,'-','/');
      END IF;

   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         var_shiftno := NULL;
   END;

   RETURN var_shiftno;
END ;
/

