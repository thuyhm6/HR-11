CREATE OR REPLACE FUNCTION "GET_AR_OT_LIMIT" (IN_MONTH_STR    VARCHAR2,
                                               IN_PERSON_ID  VARCHAR2)
   RETURN NUMBER
IS

   v_ovet_time_limit                            NUMBER :=0;

/******************************************************************************
获取加班上限
******************************************************************************/

BEGIN

         BEGIN
          SELECT CASE WHEN  OT_LI.REMOVE_ADJUST_TIME IS NOT NULL THEN OT_LI.REMOVE_ADJUST_TIME ELSE OT_LI.FINAL_ADJUST_TIME END
            INTO v_ovet_time_limit
            FROM ESS_OVERTIME_LIMIT_APPLY OT_LI
           WHERE OT_LI.PERSON_ID = IN_PERSON_ID
            AND  OT_LI.AR_MONTH_STR=IN_MONTH_STR;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time_limit := 0;

        END;

   RETURN v_ovet_time_limit;
END GET_AR_OT_LIMIT;
/

