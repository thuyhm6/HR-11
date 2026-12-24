CREATE OR REPLACE FUNCTION "GET_AR_OT_TOTAL_TYPE" (IN_AR_FROM_DATE    VARCHAR2,
                                                  IN_AR_TO_DATE    VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  IN_PERSON_ID  VARCHAR2,
                                                  IN_ITEM_NO  VARCHAR2,
                                                  IN_TYPE    VARCHAR2)
   RETURN NUMBER
IS

   v_ovet_time                            NUMBER :=0;
   V_AR_DATE_STR                          VARCHAR2(20);
   V_AR_END_DATE_STR                      VARCHAR2(20);
   V_AR_DATE_MONTH_STR                    VARCHAR2(20);
   V_AR_END_DATE_MONTH_STR                VARCHAR2(20);
   V_AR_MONTH                             VARCHAR2(10);
   V_AR_MONTH_STR                         VARCHAR2(10);
/******************************************************************************
   NAME    :    -- GET_AR_OT_TOTAIL
   PURPOSE :    -- 获取加班合计/平日/周末/节假日
   IMPUT   :    -- in_ddate 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- LUFENG
   CreateDate : -- 2013-07-02 16:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN

   IF IN_TYPE = 'ACTUAL' THEN
         BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_OT_V T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.TO_TIME BETWEEN IN_AR_FROM_DATE AND IN_AR_TO_DATE
               AND T.ITEM_NO  = IN_ITEM_NO;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;

        end;

       --月加班
      ELSIF IN_TYPE = 'OVER' THEN
          BEGIN
          SELECT NVL(SUM(T.OVER_OT_YEAR),0) INTO v_ovet_time
              FROM AR_DETAIL_OT_V T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.TO_TIME BETWEEN IN_AR_FROM_DATE AND IN_AR_TO_DATE
               AND T.ITEM_NO  = IN_ITEM_NO;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;

   ELSIF IN_TYPE = '201' THEN
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(TO_DATE(T.AR_MONTH_STR,'YYYYMM'),'YYYY') = TO_CHAR(TO_DATE(V_AR_MONTH_STR,'YYYYMM'),'YYYY')
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
       END IF;

   RETURN v_ovet_time;
END GET_AR_OT_TOTAL_TYPE;
/

