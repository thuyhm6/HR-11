CREATE OR REPLACE FUNCTION "GET_OT_COUNT_LGECH" (IN_PERSON_ID VARCHAR2,IN_CPNY_ID VARCHAR2,IN_AR_DATE_STR VARCHAR2)

 RETURN NUMBER IS

  V_LENGHT NUMBER;
VAR_STAT_NO  VARCHAR2(30);
V_START_DATE DATE;
V_END_DATE   DATE;
V_SQL        VARCHAR2(1000);
V_START_DATE_CHRAR VARCHAR2(20);
V_END_DATE_CHAR    VARCHAR2(20);
V_DETAIL  NUMBER;
V_TABLE_NAME  VARCHAR2(40);

/**
      获取当月加班时长  LGECH法人专用
      by:wang qiang


**/
BEGIN
     V_TABLE_NAME := 'AR_DETAIL_'||IN_CPNY_ID;
    VAR_STAT_NO  := GET_AR_STATNO(IN_PERSON_ID,IN_CPNY_ID);

    V_END_DATE := GET_AR_END_DATE(GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),
                                   IN_CPNY_ID,
                                   VAR_STAT_NO),
                  IN_CPNY_ID,
                  VAR_STAT_NO);


   V_START_DATE := get_ar_start_date(GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),
                                   IN_CPNY_ID,
                                   VAR_STAT_NO),
                  IN_CPNY_ID,
                  VAR_STAT_NO);
    V_START_DATE_CHRAR := TO_CHAR(V_START_DATE,'YYYY/MM/DD');
    V_END_DATE_CHAR :=  TO_CHAR(V_END_DATE,'YYYY/MM/DD');











             BEGIN
                   SELECT NVL(SUM(HOUR),0)  INTO V_LENGHT

	FROM (SELECT  DECODE(E.OT_TIME_TYPE,'P',E.OT_APPLY_HOUR,nvl(E.OT_APPLY_HOUR, 0)+nvl(E.OT_APPLY_MINUTE, 0)/60) HOUR,E.PERSON_ID
			  FROM ESS_APPLY_OT E WHERE 1=1  AND    E.BATCH_APPLY_NO IS NULL
        AND E.AFFIRM_FLAG  IN    (1,0,4)
        and e.ot_type_code <> '141471'
        and e.ot_type_code   in ( select code_no from sy_code s,sy_global_name g where s.code_no=g.no and g.language='zh' and s.parent_code_no='31'
            )

        AND E.APPLY_OT_DATE BETWEEN   V_START_DATE  AND   V_END_DATE
        UNION ALL

        select      DECODE(E.OT_TIME_TYPE,'P',E.OT_APPLY_HOUR,nvl(E.OT_APPLY_HOUR, 0)+nvl(E.OT_APPLY_MINUTE, 0)/60)  HOUR,E.PERSON_ID  from Ess_Apply_Ot_Batch   E,ESS_APPLY_OT OT  where
           OT.AFFIRM_FLAG  IN      (1,0,4)
                       AND OT.APPLY_NO=E.APPLY_NO
                       AND OT.BATCH_APPLY_NO IS NOT NULL
                         and e.ot_type_code<>'141471'
                       and e.ot_type_code   in ( select code_no from sy_code s,sy_global_name g where s.code_no=g.no and g.language='zh' and

                        s.parent_code_no='31' )
                          AND E.APPLY_OT_DATE BETWEEN   V_START_DATE  AND   V_END_DATE
                       )    A WHERE 1=1

                       AND PERSON_ID=IN_PERSON_ID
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

