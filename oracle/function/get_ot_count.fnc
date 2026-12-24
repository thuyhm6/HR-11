CREATE OR REPLACE FUNCTION "GET_OT_COUNT" (IN_PERSON_ID VARCHAR2,IN_CPNY_ID VARCHAR2,IN_AR_DATE_STR VARCHAR2)

 RETURN NUMBER IS

  V_LENGHT NUMBER;
VAR_STAT_NO  VARCHAR2(30);
V_START_DATE DATE;
V_END_DATE   DATE;
V_SQL        VARCHAR2(1000);
V_START_DATE_CHRAR VARCHAR2(20);
V_END_DATE_CHAR    VARCHAR2(20);
   V_START_DATE_AR   VARCHAR2(40);---考勤开始日期
  V_END_DATE_AR    VARCHAR2(40);--考勤结束日期
V_DETAIL  NUMBER;
V_DETAIL_2  NUMBER;
V_DETAIL_3  NUMBER;
STR VARCHAR2(5000);
STR2 VARCHAR2(5000);

BEGIN
     /**

        获取当月加班时长
        by:wangqiang

     **/


     IF  IN_CPNY_ID = 'LGECH' THEN

     V_LENGHT := get_ot_count_lgech(IN_PERSON_ID,IN_CPNY_ID,IN_AR_DATE_STR);

     RETURN V_LENGHT;

     END IF;
--下面的sql不走LGECH法人，ot_time_type是P代表生产法人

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

V_END_DATE_AR :=TO_CHAR(V_END_DATE,'YYYY/MM/DD');
V_START_DATE_AR :=TO_CHAR(V_START_DATE,'YYYY/MM/DD');





         BEGIN

           SELECT SUM(NVL(D.QUANTITY, 0))
             INTO V_DETAIL
             FROM V_AR_DETAIL_TOTAL D, ar_item_param A
            WHERE A.ITEM_NO = D.ITEM_NO(+)
              AND TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD') BETWEEN
                  TO_DATE(V_START_DATE_CHRAR, 'YYYY/MM/DD') AND
                  TO_DATE(V_END_DATE_CHAR, 'YYYY/MM/DD')
              AND A.CPNY_ID = IN_CPNY_ID
              AND D.PERSON_ID = IN_PERSON_ID
              AND A.APPLY_TYPE <> '141471'
              AND A.APPLY_TYPE IN
                  (select code_no
                     from sy_code s, sy_global_name g
                    where s.code_no = g.no
                      and g.language = 'zh'
                      and s.parent_code_no = '31');

         EXCEPTION
           WHEN NO_DATA_FOUND THEN
             --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
             V_DETAIL := 0;

         END;




----已决裁过 但还没有计算到明细中
    BEGIN
    SELECT SUM(NVL(E.OT_APPLY_HOUR, 0)) INTO V_DETAIL_2
  FROM ESS_APPLY_OT E
 WHERE 1 = 1
  AND E.ot_time_type = 'P'
   AND E.BATCH_APPLY_NO IS NULL
   and e.affirm_flag = 1
   AND E.PERSON_ID =   IN_PERSON_ID
   AND E.OT_TYPE_CODE <> '141471'
   and e.ot_type_code in (select code_no
                            from sy_code s, sy_global_name g
                           where s.code_no = g.no
                             and g.language = 'zh'
                             and s.parent_code_no = '31')

   AND E.APPLY_OT_DATE BETWEEN TO_DATE( V_START_DATE_AR, 'YYYY/MM/DD') AND
       TO_DATE(V_END_DATE_AR, 'YYYY/MM/DD')

   AND (E.PERSON_ID, E.APPLY_OT_DATE, E.OT_TYPE_CODE) NOT IN

       (SELECT D.PERSON_ID,
               TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD'),
               A.APPLY_TYPE
          FROM V_AR_DETAIL_TOTAL D, ar_item_param A
         WHERE A.ITEM_NO = D.ITEM_NO(+)
           AND D.AR_DATE_STR BETWEEN V_START_DATE_AR AND V_END_DATE_AR
           AND A.APPLY_TYPE <> '141471'
           AND A.CPNY_ID = IN_CPNY_ID
           AND 1 = 1
           AND D.PERSON_ID = IN_PERSON_ID
           AND A.APPLY_TYPE IN
               (select code_no
                  from sy_code s, sy_global_name g
                 where s.code_no = g.no
                   and g.language = 'zh'
                   and s.parent_code_no = '31'));





  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL_2 := 0;

  END;




  ----已决裁过 批量的 但还没有计算到明细中
    BEGIN
             SELECT SUM(NVL(E.OT_APPLY_HOUR, 0))  INTO V_DETAIL_3
          from Ess_Apply_Ot_Batch E, ess_apply_ot t
         where e.apply_no = t.apply_no
          and E.ot_time_type = 'P'
           and t.affirm_flag in (1)
           AND E.BATCH_APPLY_NO IS NOT NULL
           AND E.PERSON_ID = IN_PERSON_ID
           AND E.OT_TYPE_CODE <> '141471'

           and e.ot_type_code in (select code_no
                                    from sy_code s, sy_global_name g
                                   where s.code_no = g.no
                                     and g.language = 'zh'
                                     and s.parent_code_no = '31')

           AND E.APPLY_OT_DATE BETWEEN TO_DATE(V_START_DATE_AR, 'YYYY/MM/DD') AND
               TO_DATE(V_END_DATE_AR, 'YYYY/MM/DD')

           AND (E.PERSON_ID, E.APPLY_OT_DATE, E.OT_TYPE_CODE) NOT IN

               (SELECT D.PERSON_ID,
                       TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD'),
                       A.APPLY_TYPE
                  FROM V_AR_DETAIL_TOTAL D, ar_item_param A
                 WHERE A.ITEM_NO = D.ITEM_NO(+)
                   AND D.AR_DATE_STR BETWEEN V_START_DATE_AR AND V_END_DATE_AR
                   AND A.APPLY_TYPE <> '141471'
                   AND A.CPNY_ID = IN_CPNY_ID
                   AND 1 = 1

                   AND D.PERSON_ID = IN_PERSON_ID
                   AND A.APPLY_TYPE IN
                       (select code_no
                          from sy_code s, sy_global_name g
                         where s.code_no = g.no
                           and g.language = 'zh'
                           and s.parent_code_no = '31'));




  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL_3 := 0;

  END;





             BEGIN
  SELECT NVL(SUM(HOUR), 0)
    INTO V_LENGHT

    FROM (SELECT DECODE(E.OT_TIME_TYPE,
                        'P',
                        E.OT_APPLY_HOUR,
                        nvl(E.OT_APPLY_HOUR, 0) +
                        nvl(E.OT_APPLY_MINUTE, 0) / 60) HOUR,
                 E.PERSON_ID
            FROM ESS_APPLY_OT E
           WHERE 1 = 1
             AND E.BATCH_APPLY_NO IS NULL
             AND E.OT_TYPE_CODE <> '141471'
             AND E.AFFIRM_FLAG IN ('0', '4')
             and e.ot_type_code in
                 (select code_no
                    from sy_code s, sy_global_name g
                   where s.code_no = g.no
                     and g.language = 'zh'
                     and s.parent_code_no = '31')

             AND E.APPLY_OT_DATE BETWEEN V_START_DATE AND V_END_DATE
          UNION ALL

          select DECODE(E.OT_TIME_TYPE,
                        'P',
                        E.OT_APPLY_HOUR,
                        nvl(E.OT_APPLY_HOUR, 0) +
                        nvl(E.OT_APPLY_MINUTE, 0) / 60) HOUR,
                 E.PERSON_ID
            from Ess_Apply_Ot_Batch E, ESS_APPLY_OT OT
           where OT.AFFIRM_FLAG IN ('0', '4')
             AND OT.APPLY_NO = E.APPLY_NO
             AND E.OT_TYPE_CODE <> '141471'
             AND OT.BATCH_APPLY_NO IS NOT NULL
             and e.ot_type_code in
                 (select code_no
                    from sy_code s, sy_global_name g
                   where s.code_no = g.no
                     and g.language = 'zh'
                     and

                         s.parent_code_no = '31')
             AND E.APPLY_OT_DATE BETWEEN V_START_DATE AND V_END_DATE) A
   WHERE 1 = 1

     AND PERSON_ID = IN_PERSON_ID
   GROUP BY PERSON_ID;

            EXCEPTION
            WHEN NO_DATA_FOUND THEN
           --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
                V_LENGHT :=0;

            END;


         V_LENGHT :=NVL(V_LENGHT,0) + NVL(V_DETAIL,0) + NVL(V_DETAIL_2,0) + NVL(V_DETAIL_3,0) ;

   RETURN      V_LENGHT;
END;
/

