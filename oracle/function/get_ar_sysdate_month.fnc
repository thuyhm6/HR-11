CREATE OR REPLACE FUNCTION "GET_AR_SYSDATE_MONTH"
   RETURN VARCHAR
IS

   v_month                            VARCHAR(20);

/******************************************************************************
  获取当前时间上个月有几个月
******************************************************************************/
BEGIN

         BEGIN
           IF to_number( TO_CHAR(SYSDATE,'MM')) -1 != 0 THEN
              SELECT  to_number( TO_CHAR(SYSDATE,'MM')) -1 into v_month FROM DUAL;
           ELSE
             v_month := 1;
           END IF;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_month := 1;

        end;

   RETURN v_month;
END GET_AR_SYSDATE_MONTH;
/

