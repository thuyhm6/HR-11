CREATE OR REPLACE FUNCTION "GET_RECODE_DATETIME_OUT" (INAPPLYDATE VARCHAR2,INPERSON_ID VARCHAR2)
   RETURN DATE
IS
   var_startday   DATE;
/******************************************************************************
   NAME:       GET_RECODE_DATETIME_OUT
   PURPOSE:    根据加班申请的时间查找打卡数据  目前只用于CH

   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        09/01/2015   Wendi       1. Created this function.

******************************************************************************/
BEGIN
   BEGIN
      SELECT MAX(T.R_TIME) INTO var_startday FROM AR_MAC_RECORDS_LGECH T
      WHERE T.PERSON_ID = INPERSON_ID AND TO_CHAR(T.R_TIME,'YYYYMMDD') = INAPPLYDATE
        AND T.DOOR_TYPE = 'OUT';
   EXCEPTION
      WHEN OTHERS
      THEN
       var_startday := null;
   END;
   RETURN var_startday;
END GET_RECODE_DATETIME_OUT;
/

