CREATE OR REPLACE FUNCTION "GET_LOUSHUAKA_REDUCE_LGEND" (IN_PERSON_ID     VARCHAR2,
                                                        IN_CPNY_ID       VARCHAR2,
                                                        IN_AR_MONTHSTR   VARCHAR2,
                                                        IN_STAT_NO       VARCHAR2,
                                                        IN_HOUR_SALARY   NUMBER,
                                                        IN_LOUSHUAKA_CNT NUMBER)
  RETURN NUMBER IS
  VAR_PS_REDUCE  NUMBER; --漏刷卡平时扣除数
  VAR_ZM_REDUCE  NUMBER; --漏刷卡周末扣除数
  VAR_FD_REDUCE  NUMBER; --漏刷卡法定扣除数
  VAR_START_STR  VARCHAR2(10); --考勤周期开始日期
  VAR_END_STR    VARCHAR2(10); --考勤周期结束日期
  VAR_FIRST_DATE DATE; --漏刷卡第一次的日期
BEGIN
  IF IN_LOUSHUAKA_CNT = 1 THEN
    RETURN 0 ;
  ELSE
    --获取当月考勤的开始和结束日期
    SELECT TO_CHAR(get_Ar_Start_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                   'YYYY/MM/DD'),
           TO_CHAR(get_Ar_End_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                   'YYYY/MM/DD')
      INTO VAR_START_STR, VAR_END_STR
      FROM DUAL;

    SELECT MIN(R_TIME)
      INTO VAR_FIRST_DATE
      FROM (SELECT R_TIME
              FROM AR_MAC_RECORDS_APPLY T
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
            UNION
            SELECT R_TIME
              FROM AR_MAC_RECORDS_APPLY_BATCH T
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR);

    SELECT NVL(SUM(CNT) * IN_HOUR_SALARY, 0)
      INTO VAR_PS_REDUCE
      FROM (SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') not like '%休息%'
               AND T.PERSON_ID=AR_DETAIL.PERSON_ID
            UNION ALL
            SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY_BATCH T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') not like '%休息%'
               AND T.PERSON_ID=AR_DETAIL.PERSON_ID);

    SELECT NVL(SUM(CNT) * IN_HOUR_SALARY * 2, 0)
      INTO VAR_ZM_REDUCE
      FROM (SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') like '%休息%'
               AND AR_DETAIL.ITEM_NO IN ('141445', '141450', '278598')
            UNION ALL
            SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY_BATCH T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') like '%休息%'
               AND AR_DETAIL.ITEM_NO IN ('141445', '141450', '278598'));
  DBMS_OUTPUT.PUT_LINE('VAR_ZM_REDUCE ' || VAR_ZM_REDUCE);
    SELECT NVL(SUM(CNT) * IN_HOUR_SALARY * 3, 0)
      INTO VAR_FD_REDUCE
      FROM (SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') like '%休息%'
               AND AR_DETAIL.ITEM_NO IN ('141446', '141451', '278599')
            UNION ALL
            SELECT COUNT(DISTINCT T.R_TIME) CNT
              FROM AR_MAC_RECORDS_APPLY_BATCH T, AR_DETAIL_LGEND AR_DETAIL
             WHERE T.ACTIVITY = '1'
               AND T.CPNY_ID = IN_CPNY_ID
               AND T.PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') BETWEEN VAR_START_STR AND
                   VAR_END_STR
               AND T.R_TIME <> VAR_FIRST_DATE
               AND TO_CHAR(T.R_TIME, 'YYYY/MM/DD') = AR_DETAIL.AR_DATE_STR
               AND get_global_name(AR_DETAIL.SHIFT_NO, 'zh') like '%休息%'
               AND AR_DETAIL.ITEM_NO IN ('141446', '141451', '278599'));
  DBMS_OUTPUT.PUT_LINE('VAR_FD_REDUCE ' || VAR_FD_REDUCE);
    RETURN VAR_PS_REDUCE + VAR_ZM_REDUCE + VAR_FD_REDUCE;
  END IF;
END GET_LOUSHUAKA_REDUCE_LGEND;
/

