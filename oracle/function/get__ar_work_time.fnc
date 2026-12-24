CREATE OR REPLACE FUNCTION "GET__AR_WORK_TIME"(
 IN_SHIFT_NO VARCHAR2
)
RETURN VARCHAR
IS
VAR_WORK_TIME   VARCHAR(20);
/******************************************************************************

  根据班次获取对应的工作形态

******************************************************************************/
BEGIN
   BEGIN
     SELECT AR.SHIFT_SHORTNAME  INTO VAR_WORK_TIME FROM AR_SHIFT010 AR
     WHERE AR.CPNY_ID = 'TSTO'
       AND AR.ACTIVITY = 1
       AND AR.SHIFT_NO =  IN_SHIFT_NO;
     EXCEPTION
       WHEN NO_DATA_FOUND  THEN
         VAR_WORK_TIME := '0800-1700';
   END;
    RETURN  VAR_WORK_TIME ;
END;
/

