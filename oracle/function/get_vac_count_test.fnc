CREATE OR REPLACE FUNCTION "GET_VAC_COUNT_TEST" (IN_PERSON_ID VARCHAR2,IN_CPNY_ID VARCHAR2,IN_START_YYYYMM VARCHAR2
,IN_END_YYYYMM VARCHAR2)

 RETURN NUMBER IS

  V_LENGHT NUMBER;
VAR_STAT_NO  VARCHAR2(30);
V_START_DATE DATE;
V_END_DATE   DATE;
V_SQL        VARCHAR2(1000);
V_START_DATE_CHRAR VARCHAR2(20);
V_END_DATE_CHAR    VARCHAR2(20);
V_DETAIL  NUMBER;

BEGIN

     /**
        获取年假总数，用来更新移年年假
        by:wang qiang

        credate date:2015-01-26

     **/



    VAR_STAT_NO  := GET_AR_STATNO(IN_PERSON_ID,IN_CPNY_ID);

    --考勤结束日期
    V_END_DATE := GET_AR_END_DATE(IN_END_YYYYMM,
                  IN_CPNY_ID,
                  VAR_STAT_NO);

   --考勤开始日期
   V_START_DATE := get_ar_start_date(IN_START_YYYYMM,
                  IN_CPNY_ID,
                  VAR_STAT_NO);
    V_START_DATE_CHRAR := TO_CHAR(V_START_DATE,'YYYY/MM/DD');
    V_END_DATE_CHAR :=  TO_CHAR(V_END_DATE,'YYYY/MM/DD');


    BEGIN

      SELECT SUM(NVL(D.QUANTITY, 0)) into V_DETAIL
          FROM V_AR_DETAIL_TOTAL   D, ar_item_param A
         WHERE A.ITEM_NO = D.ITEM_NO(+)
           AND TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD') BETWEEN TO_DATE(V_START_DATE_CHRAR,'YYYY/MM/DD') AND  TO_DATE(V_END_DATE_CHAR
          ,'YYYY/MM/DD')  AND A.CPNY_ID = IN_CPNY_ID
           AND D.PERSON_ID = IN_PERSON_ID
            AND A.APPLY_TYPE IN ('141473','26') ;


  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL := 0;

  END;
    BEGIN
                    SELECT NVL(SUM(HOUR), 0)
                      INTO V_LENGHT

                      FROM (SELECT nvl(E.Apply_Length, 0) HOUR, E.PERSON_ID
                              FROM Ess_Leave_Apply_Tb E
                             WHERE 1 = 1
                               AND E.BATCH_APPLY_NO IS NULL
                               AND e.leave_type_code in ('141473', '26')
                               AND E.AFFIRM_FLAG IN ('0', '4')

                               AND E.apply_time BETWEEN V_START_DATE AND V_END_DATE
                            UNION ALL

                            select nvl(E.Apply_Length, 0) HOUR, E.PERSON_ID
                              from Ess_Leave_Apply_Tb_Batch E, Ess_Leave_Apply_Tb OT
                             where OT.AFFIRM_FLAG IN ('0', '4')
                               AND OT.APPLY_NO = E.APPLY_NO
                               AND e.leave_type_code in ('141473', '26')
                               AND ot.batch_apply_no IS NOT NULL

                               AND e.apply_date BETWEEN V_START_DATE AND V_END_DATE) A
                     WHERE 1 = 1

                       AND PERSON_ID = IN_PERSON_ID
                     GROUP BY PERSON_ID;

            EXCEPTION
            WHEN NO_DATA_FOUND THEN
           --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
                V_LENGHT :=0;

            END;


         V_LENGHT :=NVL(V_LENGHT,0) + NVL(V_DETAIL,0) ;

   RETURN      V_LENGHT;
END;
/

