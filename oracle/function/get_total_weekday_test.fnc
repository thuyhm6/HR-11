CREATE OR REPLACE FUNCTION "GET_TOTAL_WEEKDAY_TEST" (IN_PERSON_ID   VARCHAR2,
																									IN_CPNY_ID     VARCHAR2,
																									IN_AR_DATE_STR VARCHAR2)

 RETURN NUMBER IS

  V_LENGHT     NUMBER;
  VAR_STAT_NO  VARCHAR2(30);
  V_START_DATE DATE;---考勤开始日期
  V_END_DATE   DATE; --考勤结束日期
  V_DETAIL     NUMBER;
  V_DETAIL_2     NUMBER;
  V_DETAIL_3     NUMBER;
  V_START_DATE_AR   VARCHAR2(40);---考勤开始日期
  V_END_DATE_AR    VARCHAR2(40);--考勤结束日期
  /***
   法人
  // 获取周末总时数
  明细时数+未决裁时数
  create_date:2014-12-15
  by:wangqiang
  */
BEGIN


  VAR_STAT_NO := GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID);

  V_END_DATE := GET_AR_END_DATE(GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR,
                                                         'YYYY/MM/DD'),
                                                 IN_CPNY_ID,
                                                 VAR_STAT_NO),
                                IN_CPNY_ID,
                                VAR_STAT_NO);

  V_START_DATE := GET_AR_START_DATE(GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR,
                                                             'YYYY/MM/DD'),
                                                     IN_CPNY_ID,
                                                     VAR_STAT_NO),
                                    IN_CPNY_ID,
                                    VAR_STAT_NO);

  V_END_DATE_AR := TO_CHAR(V_END_DATE,'YYYY/MM/DD');
  V_START_DATE_AR := TO_CHAR(V_START_DATE,'YYYY/MM/DD');


    BEGIN

       SELECT NVL(SUM(NVL(D.QUANTITY, 0)), 0)
         INTO V_DETAIL
         FROM V_AR_DETAIL_TOTAL D, AR_ITEM_PARAM A
        WHERE A.ITEM_NO = D.ITEM_NO(+)
          AND D.AR_DATE_STR BETWEEN V_START_DATE_AR AND V_END_DATE_AR
          AND A.CPNY_ID = IN_CPNY_ID
          AND D.CPNY_ID = IN_CPNY_ID
          AND D.DATE_TYPE = '1440'
          AND D.PERSON_ID = IN_PERSON_ID
          AND A.APPLY_TYPE IN
              (SELECT CODE_NO FROM SY_CODE S WHERE S.PARENT_CODE_NO = '31');


  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL := 0;

  END;


----已决裁过 但还没有计算到明细中
    BEGIN

     SELECT SUM(NVL(E.OT_APPLY_HOUR, 0))
       INTO V_DETAIL_2
       FROM ESS_APPLY_OT E
      WHERE E.OT_TIME_TYPE = 'P'
        AND E.BATCH_APPLY_NO IS NULL
        AND E.AFFIRM_FLAG = 1
        AND E.PERSON_ID = IN_PERSON_ID
        AND E.OT_TYPE_CODE <> '141471'
        AND E.OT_TYPE_CODE IN
            (SELECT CODE_NO
               FROM SY_CODE S, SY_GLOBAL_NAME G
              WHERE S.CODE_NO = G.NO
                AND G.LANGUAGE = 'zh'
                AND S.PARENT_CODE_NO = '31'
                AND G.CONTENT NOT LIKE '%周末%'
                AND G.CONTENT NOT LIKE '%法%')
        AND E.APPLY_OT_DATE BETWEEN TO_DATE(V_START_DATE_AR, 'YYYY/MM/DD') AND
            TO_DATE(V_END_DATE_AR, 'YYYY/MM/DD')
        AND (E.PERSON_ID, E.APPLY_OT_DATE, E.OT_TYPE_CODE) NOT IN
            (SELECT D.PERSON_ID,
                    TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD'),
                    A.APPLY_TYPE
               FROM V_AR_DETAIL_TOTAL D, AR_ITEM_PARAM A
              WHERE A.ITEM_NO = D.ITEM_NO(+)
                AND D.AR_DATE_STR BETWEEN V_START_DATE_AR AND V_END_DATE_AR
                AND A.APPLY_TYPE <> '141471'
                AND A.CPNY_ID = IN_CPNY_ID
                AND D.CPNY_ID = IN_CPNY_ID
                AND D.DATE_TYPE = '1440'
                AND D.PERSON_ID = IN_PERSON_ID
                AND A.APPLY_TYPE IN
                    (SELECT CODE_NO
                       FROM SY_CODE S
                      WHERE S.PARENT_CODE_NO = '31'));


  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL_2 := 0;

  END;


  ----已决裁过 批量的 但还没有计算到明细中
    BEGIN

     SELECT SUM(NVL(E.OT_APPLY_HOUR, 0))
       INTO V_DETAIL_3
       FROM ESS_APPLY_OT_BATCH E, ESS_APPLY_OT T
      WHERE E.APPLY_NO = T.APPLY_NO
        AND E.OT_TIME_TYPE = 'P'
        AND T.AFFIRM_FLAG = 1
        AND E.PERSON_ID = IN_PERSON_ID
        AND E.OT_TYPE_CODE <> '141471'
        AND E.OT_TYPE_CODE IN
            (SELECT CODE_NO
               FROM SY_CODE S, SY_GLOBAL_NAME G
              WHERE S.CODE_NO = G.NO
                AND G.LANGUAGE = 'zh'
                AND S.PARENT_CODE_NO = '31'
                AND G.CONTENT NOT LIKE '%周末%'
                AND G.CONTENT NOT LIKE '%法%')
        AND E.APPLY_OT_DATE BETWEEN TO_DATE(V_START_DATE_AR, 'YYYY/MM/DD') AND
            TO_DATE(V_END_DATE_AR, 'YYYY/MM/DD')
        AND (E.PERSON_ID, E.APPLY_OT_DATE, E.OT_TYPE_CODE) NOT IN
            (SELECT D.PERSON_ID,
                    TO_DATE(D.AR_DATE_STR, 'YYYY/MM/DD'),
                    A.APPLY_TYPE
               FROM V_AR_DETAIL_TOTAL D, AR_ITEM_PARAM A
              WHERE A.ITEM_NO = D.ITEM_NO(+)
                AND D.AR_DATE_STR BETWEEN V_START_DATE_AR AND V_END_DATE_AR
                AND A.APPLY_TYPE <> '141471'
                AND A.CPNY_ID = IN_CPNY_ID
                AND D.CPNY_ID = IN_CPNY_ID
                AND D.DATE_TYPE = '1440'
                AND D.PERSON_ID = IN_PERSON_ID
                AND A.APPLY_TYPE IN
                    (SELECT CODE_NO
                       FROM SY_CODE S
                      WHERE S.PARENT_CODE_NO = '31'));

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_DETAIL_3 := 0;

  END;

  BEGIN
    SELECT NVL(SUM(HOUR), 0)
      INTO V_LENGHT
      FROM (SELECT NVL(E.OT_APPLY_HOUR, 0) HOUR, E.PERSON_ID
              FROM ESS_APPLY_OT E
             WHERE E.OT_TIME_TYPE = 'P'
               AND E.BATCH_APPLY_NO IS NULL
               AND E.AFFIRM_FLAG IN ('0', '4')
               AND E.PERSON_ID = IN_PERSON_ID
               AND E.OT_TYPE_CODE IN
                   (SELECT CODE_NO
                      FROM SY_CODE S, SY_GLOBAL_NAME G
                     WHERE S.CODE_NO = G.NO
                       AND G.LANGUAGE = 'zh'
                       AND S.PARENT_CODE_NO = '31'
                       AND G.CONTENT NOT LIKE '%周末%'
                       AND G.CONTENT NOT LIKE '%法%')
               AND E.APPLY_OT_DATE BETWEEN V_START_DATE AND V_END_DATE
            UNION ALL
            SELECT NVL(E.OT_APPLY_HOUR, 0) HOUR, E.PERSON_ID
              FROM ESS_APPLY_OT_BATCH E, ESS_APPLY_OT T
             WHERE E.APPLY_NO = T.APPLY_NO
               AND E.OT_TIME_TYPE = 'P'
               AND T.AFFIRM_FLAG IN ('0', '4')
               AND E.PERSON_ID = IN_PERSON_ID
               AND E.OT_TYPE_CODE IN
                   (SELECT CODE_NO
                      FROM SY_CODE S, SY_GLOBAL_NAME G
                     WHERE S.CODE_NO = G.NO
                       AND G.LANGUAGE = 'zh'
                       AND S.PARENT_CODE_NO = '31'
                       AND G.CONTENT NOT LIKE '%周末%'
                       AND G.CONTENT NOT LIKE '%法%')
               AND E.APPLY_OT_DATE BETWEEN V_START_DATE AND V_END_DATE) A
     WHERE PERSON_ID = IN_PERSON_ID
     GROUP BY PERSON_ID;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      --  dbms_output.put_line(SQLCODE+'===='+SUBSTR(SQLERRM, 1, 2000));
      V_LENGHT := 0;

  END;

  V_LENGHT :=NVL(V_LENGHT,0) + NVL(V_DETAIL,0) +  NVL(V_DETAIL_2,0)+ NVL(V_DETAIL_3,0);

  RETURN V_LENGHT;
END;
/

