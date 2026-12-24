CREATE OR REPLACE FUNCTION "GET_AR_OT_TOTAIL_FOR_OTLIMIT" (IN_AR_DATE_STR VARCHAR2,
                                               IN_CPNY_ID  VARCHAR2,
                                               IN_PERSON_ID  VARCHAR2)
   RETURN NUMBER
IS

   v_ovet_time                            NUMBER :=0;

/******************************************************************************
 获取加班合计，为加班上限用
******************************************************************************/

BEGIN

         BEGIN
         SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
                FROM V_AR_DETAIL_TOTAL  T
               WHERE T.PERSON_ID = IN_PERSON_ID
                 AND T.ITEM_NO IN ('141444','141445','141446')
                 AND T.AFFIRM_FLAG NOT IN('14014306','14014309','14014310')
                 AND T.AR_MONTH_STR = TO_CHAR(ADD_MONTHS(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'),1),'YYYYMM')
                 AND T.DELETE_FLAG = 1
                 AND T.NULL_FLAG = 1
                 AND T.CPNY_ID=IN_CPNY_ID;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;

        end;
   RETURN v_ovet_time;
END GET_AR_OT_TOTAIL_FOR_OTLIMIT;
/

