CREATE OR REPLACE FUNCTION "GET_AR_SHIFT_LENGTH" (IN_SHIFT_NO VARCHAR2)

  RETURN NUMBER IS
  V_RESULT NUMBER := 0;

  /******************************************************************************

     NAME    :    -- GET_AR_SHIFT_LENGTH
     PURPOSE :    -- 取得班次时数
     IMPUT   :    -- IN_SHIFT_NO
     OUTPUT  :    -- V_LENGTH
     Author  :    -- HJ
     CreateDate : -- 2012-12-14 14:57:33

  ******************************************************************************/
BEGIN

SELECT SUM(SHIFT_LENGTH_TEMP) SHIFT_LENGTH
  INTO V_RESULT
  FROM (SELECT SHIFT_NO,
               GET_GLOBAL_NAME(SHIFT_NO, 'zh') SHIFT_NAME,

               ((TO_TIME + END_DAY_OFFSET) - (FROM_TIME + BEGIN_DAY_OFFSET)) * 24 SHIFT_LENGTH_TEMP,

               ITEM_NO,
               GET_GLOBAL_NAME(ITEM_NO, 'zh') ITEM_NAME
          FROM AR_SHIFT020
         WHERE SHIFT_NO = IN_SHIFT_NO);


  RETURN V_RESULT;
END GET_AR_SHIFT_LENGTH;
/

