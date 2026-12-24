CREATE OR REPLACE FUNCTION "GET_DEDUCT_FLAG" (CPNY_ID VARCHAR2,
                                              APPLY_TYPE_CODE VARCHAR2)
   RETURN VARCHAR2
IS
   DEDUCT_FLAG VARCHAR2(2) := 'Y';
/******************************************************************************
   NAME:       GET_DEDUCT_FLAG
   PURPOSE:    获取休假类型是否扣除 周休 节假日

   REVISIONS:
   Ver        Date        Author           Description
   ---------  ----------  ---------------  ------------------------------------
   1.0        12/27/2014   weizhengchen       1. Created this function.

******************************************************************************/
BEGIN
   BEGIN
      IF CPNY_ID = 'TSTO' THEN
        IF APPLY_TYPE_CODE  IN (25,15501,14013812,27,14013818,14013813,4084)  THEN
          DEDUCT_FLAG := 'N';
        END IF;
      ELSE
        IF APPLY_TYPE_CODE IN (22,23,27,14015208,14015209,14015204)  THEN
          DEDUCT_FLAG := 'N';
        END IF;
      END IF;
   END;

   RETURN DEDUCT_FLAG;
END GET_DEDUCT_FLAG;
/

