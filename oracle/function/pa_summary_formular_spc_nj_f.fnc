CREATE OR REPLACE FUNCTION PA_SUMMARY_FORMULAR_SPC_NJ_F(IN_PAY_SCHEDULE_NO IN NUMBER, --工资支付计划No
                                                        IN_PERSON_ID       IN VARCHAR2,
                                                        IN_ITEM_NO         IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************
     NAME:       PA_SUMMARY_FORMULAR_SPC_NJ_F
     PURPOSE:    生成工资公式 和 根据公式判定是否是 日公式
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/31   Esprince       1. Created this procedure.
  
  ******************************************************************************/
  VAR_RETURN_VAL VARCHAR2(500) := '0#N';
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  BEGIN
  
    IF IN_ITEM_NO = '700129' THEN
      --基本工资
      SELECT CASE
               WHEN S_BASE_SALARY <> -0.01 THEN
                '例外值:' || S_BASE_SALARY || '#N'
               WHEN PST.BASE_SALARY = 0 THEN
                '0#N'
               WHEN ((TOTAL_MATERNITY_LEAVE > 0 AND
                    COMPANY_CAL_DAYS <> TOTAL_MATERNITY_LEAVE) OR
                    (PLAN_PARE_LEAVE_DAYS > 0 AND
                    PLAN_PARE_LEAVE_DAYS <> SCHEDULE_WORK_DAYS)) AND
                    NOT_WORK_DAYS = 0 AND
                    sign(21.75 - SCHEDULE_WORK_DAYS - PINGRICHANJIA_DAYS -
                         PLAN_PARE_LEAVE_DAYS) <> -0.01 THEN
                '基本工资标准:' || P_BASE_SAL_STD || '/ 21.75 *   (应出勤天数:' ||
                SCHEDULE_WORK_DAYS || ' - 平日产假天数:' || PINGRICHANJIA_DAYS ||
                ' - 计划生育假天数: ' || PLAN_PARE_LEAVE_DAYS || ' )#N'
               WHEN (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7)) OR
                    (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') AND NOT_WORK_DAYS = 0) and STATUS_NAME <>'在职' THEN
                '基本工资标准:' || P_BASE_SAL_STD || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) OR
                    ((months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd')))) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 and STATUS_NAME <>'在职' THEN
                '基本工资标准:' || P_BASE_SAL_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '基本工资标准:' || P_BASE_SAL_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || '#N'
               ELSE
                '基本工资标准:' || P_BASE_SAL_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700130' THEN
      --基本津贴
      SELECT CASE
               WHEN S_BASE_SUBSIDY <> -0.01 THEN
                '例外值:' || S_BASE_SUBSIDY || '#N'
               WHEN PST.BASE_SUBSIDY = 0 THEN
                '0#N'
               WHEN TOTAL_MATERNITY_LEAVE > 0 AND
                    COMPANY_CAL_DAYS <> TOTAL_MATERNITY_LEAVE AND
                    NOT_WORK_DAYS = 0 AND
                    sign(21.75 - SCHEDULE_WORK_DAYS - PINGRICHANJIA_DAYS -
                         PLAN_PARE_LEAVE_DAYS) <> -0.01 THEN
                '基本津贴标准:' || P_BASE_ALLOW_STD || '/ 21.75 *  (应出勤天数:' ||
                SCHEDULE_WORK_DAYS || ' - 平日产假天数:' || PINGRICHANJIA_DAYS ||
                ' - 计划生育假天数: ' || PLAN_PARE_LEAVE_DAYS || ' )#N'
               WHEN (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7)) OR
                    (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') AND NOT_WORK_DAYS = 0) and STATUS_NAME <>'在职' THEN
                '基本津贴标准:' || P_BASE_ALLOW_STD || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) OR
                    ((months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd')))) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 and STATUS_NAME <>'在职' THEN
                '基本津贴标准:' || P_BASE_ALLOW_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '基本津贴标准:' || P_BASE_ALLOW_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || '#N'
               ELSE
                '基本津贴标准:' || P_BASE_ALLOW_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '14016191' THEN
      --级别津贴
      SELECT CASE
               WHEN S_GRADE_SUB_STD <> -0.01 THEN
                '例外值:' || S_GRADE_SUB_STD || '#N'
               WHEN PST.GRADE_ALLOW = 0 THEN
                '0#N'
               WHEN (TOTAL_MATERNITY_LEAVE > 0 OR PLAN_PARE_LEAVE_DAYS > 0) AND
                    (COMPANY_CAL_DAYS <> TOTAL_MATERNITY_LEAVE OR
                    PLAN_PARE_LEAVE_DAYS <> SCHEDULE_WORK_DAYS) AND
                    NOT_WORK_DAYS = 0 AND
                    sign(21.75 - SCHEDULE_WORK_DAYS - PINGRICHANJIA_DAYS -
                         PLAN_PARE_LEAVE_DAYS) <> -0.01 THEN
                '级别津贴标准:' || P_GRADE_SUB_STD || '/ 21.75 *  (应出勤天数:' ||
                SCHEDULE_WORK_DAYS || ' - 平日产假天数:' || PINGRICHANJIA_DAYS ||
                ' - 计划生育假天数: ' || PLAN_PARE_LEAVE_DAYS || ') #N'
               WHEN (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7)) OR
                    (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') AND NOT_WORK_DAYS = 0) and STATUS_NAME <>'在职' THEN
                '级别津贴标准:' || P_GRADE_SUB_STD || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) OR
                    ((months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd')))) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 and STATUS_NAME <>'在职' THEN
                '级别津贴标准:' || P_GRADE_SUB_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '级别津贴标准:' || P_GRADE_SUB_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || '#N'
               ELSE
                '级别津贴标准:' || P_GRADE_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '80128' THEN
      --营业津贴
      SELECT CASE
               WHEN S_PERATING_ALLOWANCE <> -0.01 THEN
                '例外值:' || S_PERATING_ALLOWANCE || '#N'
               WHEN PST.OPERATING_ALLOWANCE = 0 THEN
                '0#N'
/*               WHEN SICK_LEAVE_OVER_HALF + PINGRICHANJIA_DAYS +
                    PLAN_PARE_LEAVE_DAYS = SCHEDULE_WORK_DAYS AND
                    (PINGRICHANJIA_DAYS > 0 OR PLAN_PARE_LEAVE_DAYS > 0) THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD ||
                ' *  0.8 / 21.75 * 病假天数:' || SHIJIAPINGRI || '#N'*/
               WHEN (TOTAL_MATERNITY_LEAVE > 0 OR PLAN_PARE_LEAVE_DAYS > 0) AND
                    (COMPANY_CAL_DAYS <> TOTAL_MATERNITY_LEAVE OR
                    PLAN_PARE_LEAVE_DAYS <> SCHEDULE_WORK_DAYS) AND
                    NOT_WORK_DAYS = 0 AND
                    sign(21.75 - SCHEDULE_WORK_DAYS - PINGRICHANJIA_DAYS -
                         PLAN_PARE_LEAVE_DAYS) <> -0.01 THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD ||
                '/ 21.75 *   (应出勤天数:' || SCHEDULE_WORK_DAYS || ' - 平日产假天数:' ||
                PINGRICHANJIA_DAYS || ' - 平日产假天数:' || PINGRICHANJIA_DAYS ||
                ' - 计划生育假天数: ' || PLAN_PARE_LEAVE_DAYS || ')#N'
/*               WHEN ACTUAL_WORK_DAYS = 0 AND
                    SCHEDULE_WORK_DAYS = SICK_LEAVE_OVER_HALF THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || ' * 0.8#N'*/
               WHEN (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7)) OR
                    (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') AND NOT_WORK_DAYS = 0) and STATUS_NAME <>'在职' THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) OR
                    ((months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd')))) and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 and STATUS_NAME <>'在职' THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD ||
                ' / 21.75 * 实际出勤天数:' || ACTUAL_WORK_DAYS || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD ||
                ' / 21.75 * 实际出勤天数:' || ACTUAL_WORK_DAYS || '#N'
               ELSE
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700133' THEN
      --翻译津贴
      SELECT CASE
               WHEN S_TRANS_SUBSIDY <> -0.01 THEN
                '例外值:' || S_TRANS_SUBSIDY || '#N'
               WHEN PST.TRANS_SUBSIDY = 0 THEN
                '0#N'
               WHEN NOT_WORK_DAYS > 0 and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '翻译津贴标准:' || P_TRANS_SUB_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || '#N'
               ELSE
                '翻译津贴标准:' || P_TRANS_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700135' THEN
      --住房津贴
      SELECT CASE
               WHEN S_HOUSE_SUBSIDY <> -0.01 THEN
                '例外值:' || S_HOUSE_SUBSIDY || '#N'
               WHEN PST.HOUSE_SUBSIDY = 0 THEN
                '0#N'
               WHEN NOT_WORK_DAYS > 0 or
                    (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) AND
                    to_char(DATE_STARTED, 'dd') <> '01') OR
                    TOTAL_MATERNITY_LEAVE > 0 THEN
                'ROUND ( 500 / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || ',2)#N'
               ELSE
                '500#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700136' THEN
      --通讯费
      SELECT CASE
               WHEN S_COMMUNICATION_FEE <> -0.01 THEN
                '例外值:' || S_COMMUNICATION_FEE || '#N'
               WHEN PST.COMMUNICATION_FEE = 0 THEN
                '0#N'
               WHEN NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME not in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || ' * 试用期比例:' || P_PROB_PROP || '#N'
               WHEN (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME not in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME not in ('总务', '直营店SV', '加盟店SV')) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') and
                    DUTY_NAME NOT in ('总务', '直营店SV', '加盟店SV')) and STATUS_NAME <>'在职' THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    DUTY_NAME NOT in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || ' / 21.75 * 实际出勤天数:' ||
                ACTUAL_WORK_DAYS || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    DUTY_NAME NOT in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1 THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || '#N'
               WHEN NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 and STATUS_NAME <>'在职' THEN
                '特殊岗位通讯费标准:' || P_SPECIAL_COMMU_FEE_STD ||
                ' / 21.75 * 实际出勤天数:' || ACTUAL_WORK_DAYS || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN (NOT_WORK_DAYS > 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    (NOT_WORK_DAYS = 0 and to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV')) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd') and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV')) and STATUS_NAME <>'在职' THEN
                '特殊岗位通讯费标准:' || P_SPECIAL_COMMU_FEE_STD || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN NOT_WORK_DAYS > 0 and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) <> -1 THEN
                '特殊岗位通讯费标准:' || P_SPECIAL_COMMU_FEE_STD ||
                ' / 21.75 * 实际出勤天数:' || ACTUAL_WORK_DAYS || '#N'
               WHEN (NOT_WORK_DAYS > 0 and
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV') and
                    sign(21.75 - SCHEDULE_WORK_DAYS) = -1) OR
                    DUTY_NAME in ('总务', '直营店SV', '加盟店SV') THEN
                '特殊岗位通讯费标准:' || P_SPECIAL_COMMU_FEE_STD || '#N'
               WHEN DUTY_NAME NOT in ('总务', '直营店SV', '加盟店SV') THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || '#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '14016192' THEN
      --满勤津贴
      SELECT CASE
               WHEN S_FULL_ATTEND_SUBSIDY <> -0.01 THEN
                '例外值:' || S_FULL_ATTEND_SUBSIDY || '#N'
               WHEN PST.P_FULL_ATTENDANCE_ALLOW = 0 THEN
                '0#N'
               WHEN (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7)) OR
                    (months_between(to_date(substr(ar_end_date, 0, 7),
                                            'yyyy/mm'),
                                    to_date(to_char(DATE_STARTED, 'yyyy/mm'),
                                            'yyyy/mm')) = 1 and
                    DATE_STARTED >
                    to_date(to_char(DATE_STARTED, 'yyyy/mm') || '/08',
                             'yyyy/mm/dd')) AND
                    (((EDING_HOUR - ACTUAL_WORK_HOURS - 8) < 0 AND
                    POST_GRADE_GROUP <> '管理职') OR POST_GRADE_GROUP = '管理职') and STATUS_NAME <>'在职' THEN
                '满勤津贴标准:' || P_FULL_ATTEND_ALLOW_STD || ' * 试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN (((EDING_HOUR - ACTUAL_WORK_HOURS - 8) < 0 AND
                    POST_GRADE_GROUP <> '管理职') OR POST_GRADE_GROUP = '管理职') THEN
                '满勤津贴标准:' || P_FULL_ATTEND_ALLOW_STD || '#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '80131' THEN
      --工龄工资
      SELECT CASE
               WHEN S_FULL_ATTEND_SUBSIDY <> -0.01 THEN
                '例外值:' || S_FULL_ATTEND_SUBSIDY || '#N'
               WHEN NOT_WORK_DAYS > 0 THEN
                '工龄工资标准:' || LENGTH_OF_SERVICE_WAGE_MARK ||
                '/ 21.75 * 实际出勤天数:' || ACTUAL_WORK_DAYS || '#N'
               ELSE
                '工龄工资标准:' || LENGTH_OF_SERVICE_WAGE_MARK || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '14016193' THEN
      --交通补助
      SELECT CASE
               WHEN S_TRAFIC_FEE <> -0.01 THEN
                '例外值:' || S_TRAFIC_FEE || '#N'
               WHEN PST.P_TRANS_ALLOW = 0 THEN
                '0#N'
               WHEN NOT_WORK_DAYS > 0 or
                    (to_char(DATE_STARTED, 'yyyy/mm') =
                    substr(AR_END_DATE, 0, 7) AND
                    to_char(DATE_STARTED, 'dd') <> '01') THEN
                'ROUND ( 200 / 21.75 * 交通补助天数:' ||
                ACTUAL_WORK_DAYS || ',2)#N'
               ELSE
                '200#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700138' THEN
      --餐费补助
      SELECT CASE
               WHEN S_FOOD_SUBSIDY <> -0.01 THEN
                '例外值:' || S_FOOD_SUBSIDY || '#N'
               WHEN MEAL_ALLOWANCE_DAYS > 0 THEN
                '餐补天数:' || MEAL_ALLOWANCE_DAYS || ' * 15#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700142' THEN
      --平日加班
      SELECT CASE
               WHEN S_WORK_OT_FEE <> -0.01 THEN
                '例外值:' || S_WORK_OT_FEE || '#N'
               WHEN SPECIAL_WEEKDAY_OT + WEEKDAY_OT > 0 THEN
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 /8 *  (特殊加班平日小时数:' ||
                SPECIAL_WEEKDAY_OT || ' + 平日加班小时数:' || WEEKDAY_OT ||
                ')  * 1.5#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700143' THEN
      --公休加班
      SELECT CASE
               WHEN S_WEEKEND_OT_FEE <> -0.01 THEN
                '例外值:' || S_WEEKEND_OT_FEE || '#N'
               WHEN SPECIAL_WEEKEND_OT + WEEKEND_OT > 0 THEN
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 /8  *  (特殊加班周末小时数:' ||
                SPECIAL_WEEKEND_OT || ' + 周末加班小时数:' || WEEKEND_OT ||
                ') * 2#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700144' THEN
      --节日加班
      SELECT CASE
               WHEN S_HOLIDY_OT_FEE <> -0.01 THEN
                '例外值:' || S_HOLIDY_OT_FEE || '#N'
               WHEN SPECIAL_HOLIDAY_OT + HOLIDAY_OT > 0 THEN
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 /8 *  (特殊加班节日小时数:' ||
                SPECIAL_HOLIDAY_OT || ' + 节日加班小时数:' || HOLIDAY_OT ||
                ') * 3#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '80140' THEN
      --迟到早退扣除
      SELECT CASE
               WHEN S_TARDINESS_DEDUCTION <> -0.01 THEN
                '例外值:' || S_TARDINESS_DEDUCTION || '#N'
               ELSE
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 /8 * ( 迟到扣款次数:' ||
                DEDUCT_LATE_TIMES || ' + 早退扣款次数:' || DEDUCT_L_EARLY_COUNTS ||
                ')#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700149' THEN
      --事假扣除
      SELECT CASE
               WHEN S_PERSONAL_LEAVE_DEDUCT <> -0.01 THEN
                '例外值:' || S_PERSONAL_LEAVE_DEDUCT || '#N'
               WHEN (TOTAL_PERSONAL_LEAVE + QUEQINZHUANSHI) > 0 AND
                    NOT_WORK_DAYS = 0 AND BASE_SALARY > 0 THEN
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 / 8 * ( 事假总时数: ' ||
                TOTAL_PERSONAL_LEAVE || ' +  缺勤转事假时数: ' || QUEQINZHUANSHI ||
                ') #N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700150' THEN
      --病假扣除
      SELECT CASE
               WHEN S_SICK_DEDUCT <> -0.01 THEN
                '例外值:' || S_SICK_DEDUCT || '#N'
               WHEN TOTAL_SICK_HOURS > 0 AND
                    BASE_SALARY > 0 THEN
                '最低工资:' || P_LOW_SALARY_STD || ' / 21.75 / 8 * ' ||
                TOTAL_SICK_HOURS || '小时 * 0.2#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700151' THEN
      --产假扣除
      SELECT CASE
               WHEN S_MATERNITY_LEAVE_DEDUCT <> -0.01 THEN
                '例外值:' || S_MATERNITY_LEAVE_DEDUCT || '#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700152' THEN
      --旷工扣除
      SELECT CASE
               WHEN S_ABSENT_DEDUCT <> -0.01 THEN
                '例外值:' || S_ABSENT_DEDUCT || '#N'
               WHEN ABSENTEEISM_HOURS_TOTAL > 0 THEN
                '适用工资:' || P_SHIYONG_SALARY || ' / 21.75 / 8 * ' ||
                ABSENTEEISM_HOURS_TOTAL || '小时 * 3#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '210727' THEN
      --应发工资
      SELECT CASE
               WHEN (ACTUAL_WORK_DAYS = 0 AND
                    (SCHEDULE_WORK_DAYS = TINGXINLIUZHI_DAYS OR
                    PLAN_PARE_LEAVE_DAYS = SCHEDULE_WORK_DAYS OR
                    PINGRICHANJIA_DAYS = SCHEDULE_WORK_DAYS)) OR
                    (EMP_TYPE_NAME = '残疾人' AND EMPID <> '0113026') THEN
                '个人保险公积金合计:' || INSURANCE_TOTAL_PER || '#N'
               WHEN ACTUAL_WORK_DAYS = 0 AND
                    TINGXINLIUZHI_DAYS + PINGRICHANJIA_DAYS =
                    SCHEDULE_WORK_DAYS THEN
                '个人保险公积金合计:' || INSURANCE_TOTAL_PER || '#N'
               WHEN ACTUAL_WORK_HOURS = 0 AND ACTUAL_WORK_DAYS = 0 AND
                    PERSONAL_LEAVE_OVER_HALF = SCHEDULE_WORK_DAYS THEN
                '个人保险公积金合计:' || INSURANCE_TOTAL_PER || '#N'
               ELSE
                '工资合计:' || TOTAL_SALARY || '+ 加班费合计:' || OT_FEE_TOTAL ||
                '- 考勤扣除合计:' || ATT_DEDUCT_TOTAL || '+  税前加项:' ||
                P_BEFORE_TAX_ADD || '+ 税前扣除:' || P_BEFORE_TAX_MINUS || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700156' THEN
      --养老保险（个人）
      SELECT CASE
               WHEN S_ENDOWMENT_PER <> -0.01 THEN
                '例外值:' || S_ENDOWMENT_PER || '#N'
               ELSE
                '养老基数:' || P_ENDOWMENT_BASE || ' * 养老比例(个人): 0' ||
                P_ENDOW_PROP_PER || ' + 养老(个人)补缴:' || P_ENDOW_ADD_PER ||
                ' - 养老(个人)补扣:' || P_ENDOW_MINUS_PER || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700157' THEN
      --医疗保险（个人）
      SELECT CASE
               WHEN S_MEDICARE_PER <> -0.01 THEN
                '例外值:' || S_MEDICARE_PER || '#N'
               ELSE
                '医疗基数:' || P_MEDICARE_BASE || ' * 医疗比例(个人): 0' ||
                P_MEDIC_PROP_PER || ' + 医疗(个人)补缴:' || P_MEDIC_ADD_PER ||
                ' - 医疗(个人)补扣:' || P_MEDIC_MINUS_PER || ' + 大病补缴:' ||
                P_LARGE_MEDICARE_ADD || ' - 大病补扣:' || P_LARGE_MEDICARE_MINUS || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700158' THEN
      --失业保险（个人）
      SELECT CASE
               WHEN S_UNEMPLOYMENT_PER <> -0.01 THEN
                '例外值:' || S_UNEMPLOYMENT_PER || '#N'
               ELSE
                '失业基数:' || P_UNEMPLOYMENT_BASE || ' * 失业比例(个人): 0' ||
                P_UNEMP_PROP_PER || ' + 失业(个人)补缴:' || P_UNEMP_ADD_PER ||
                ' - 失业(个人)补扣:' || P_UNEMP_MINUS_PER || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700159' THEN
      --公积金（个人）
      SELECT CASE
               WHEN S_CPF_PER <> -0.01 THEN
                '例外值:' || S_CPF_PER || '#N'
               ELSE
                'ROUND ( 公积金基数:' || P_CPF_BASE || ' * 公积金比例(个人): 0' ||
                P_CPF_PROP_PER || ' + 公积金(个人)补缴:' || P_CPF_ADD_PER ||
                ' - 公积金(个人)补扣:' || P_CPF_MINUS_PER || ',0)#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700161' THEN
      --养老保险（公司）
      SELECT CASE
               WHEN S_ENDOWMENT_COR <> -0.01 THEN
                '例外值:' || S_ENDOWMENT_COR || '#N'
               ELSE
                '养老基数:' || P_ENDOWMENT_BASE || ' * 养老比例(公司): 0' ||
                P_ENDOW_PROP_COR || ' + 养老(公司)补缴:' || P_ENDOW_ADD_COR ||
                ' - 养老(公司)补扣:' || P_ENDOW_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700162' THEN
      --医疗保险（公司）
      SELECT CASE
               WHEN S_MEDICARE_COR <> -0.01 THEN
                '例外值:' || S_MEDICARE_COR || '#N'
               ELSE
                '医疗基数:' || P_MEDICARE_BASE || ' * 医疗比例(公司): 0' ||
                P_MEDIC_PROP_COR || ' + 医疗(公司)补缴:' || P_MEDIC_ADD_COR ||
                ' - 医疗(公司)补扣:' || P_MEDIC_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700163' THEN
      --失业保险（公司）
      SELECT CASE
               WHEN S_UNEMPLOYMENT_COR <> -0.01 THEN
                '例外值:' || S_UNEMPLOYMENT_COR || '#N'
               ELSE
                '失业基数:' || P_ENDOWMENT_BASE || ' * 失业比例(公司): 0' ||
                P_UNEMP_PROP_COR || ' + 失业(公司)补缴:' || P_UNEMP_ADD_COR ||
                ' - 失业(公司)补扣:' || P_UNEMP_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700164' THEN
      --工伤保险（公司）
      SELECT CASE
               WHEN S_ACCIDENT_COR <> -0.01 THEN
                '例外值:' || S_ACCIDENT_COR || '#N'
               ELSE
                '工伤基数:' || P_ACCIDENT_BASE || ' * 工伤比例(公司): 0' ||
                P_ACCID_PROP_COR || ' + 工伤(公司)补缴:' || P_ACCID_ADD_COR ||
                ' - 工伤(公司)补扣:' || P_ACCID_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700165' THEN
      --生育保险（公司）
      SELECT CASE
               WHEN S_MATERNITY_COR <> -0.01 THEN
                '例外值:' || S_MATERNITY_COR || '#N'
               ELSE
                'ROUND (生育基数:' || P_METERNITY_BASE || ' * 生育比例(公司): 0' ||
                P_METER_PROP_COR || ' + 生育(公司)补缴:' || P_METER_ADD_COR ||
                ' - 生育(公司)补扣:' || P_METER_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700166' THEN
      --公积金（公司）
      SELECT CASE
               WHEN S_CPF_COR <> -0.01 THEN
                '例外值:' || S_CPF_COR || '#N'
               ELSE
                '公积金基数:' || P_CPF_BASE || ' * 公积金比例(公司): 0' ||
                P_CPF_PROP_COR || ' + 公积金(公司)补缴:' || P_CPF_ADD_COR ||
                ' - 公积金(公司)补扣:' || P_CPF_MINUS_COR || ',0) #N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700169' THEN
      --个人所得税
      SELECT CASE
               WHEN S_PERSONAL_INCOME_TAX <> -0.01 THEN
                '例外值:' || S_PERSONAL_INCOME_TAX || '#N'
               WHEN TAXABLE_INCOME > 0 AND TAXABLE_INCOME <= 1500 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.03' || '#N'
               WHEN TAXABLE_INCOME > 1500 AND TAXABLE_INCOME <= 4500 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.1 - 速算扣除数:105#N'
               WHEN TAXABLE_INCOME > 4500 AND TAXABLE_INCOME <= 9000 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.2 - 速算扣除数:555#N'
               WHEN TAXABLE_INCOME > 9000 AND TAXABLE_INCOME <= 35000 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.25 - 速算扣除数:1005#N'
               WHEN TAXABLE_INCOME > 35000 AND TAXABLE_INCOME <= 55000 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.3 - 速算扣除数:2755#N'
               WHEN TAXABLE_INCOME > 55000 AND TAXABLE_INCOME <= 80000 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.35 - 速算扣除数:5505#N'
               WHEN TAXABLE_INCOME > 80000 THEN
                '应纳税额:' || TAXABLE_INCOME || ' * 税率: 0.45 - 速算扣除数:13505#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700172' THEN
      --年终奖
      SELECT CASE
               WHEN S_PERSONAL_INCOME_TAX <> -0.01 THEN
                '例外值:' || S_PERSONAL_INCOME_TAX || '#N'
               WHEN FLAG_YEAR_BONUS = 1 AND
                    EMP_TYPE_NAME NOT IN ('非全日制用工', '残疾人') AND
                    MONTHS_between(to_date(AR_END_DATE, 'YYYY/MM/DD'),
                                   DATE_STARTED) >= 12 AND
                    PA_GET_AR_TOTAL_NJ(AR_START_DATE,
                                       AR_END_DATE,
                                       PAY_SCHEDULE_NO,
                                       EMPID,
                                       CPNY_ID) = 0 THEN
                '基本工资: ' || BASE_SALARY || ' + 基本津贴: ' || BASE_SUBSIDY || '#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700173' THEN
      --年终奖应纳税额
      SELECT CASE
               WHEN S_PERSONAL_INCOME_TAX <> -0.01 THEN
                '例外值:' || S_PERSONAL_INCOME_TAX || '#N'
               WHEN CURR_MONTH_SALARY < P_TAX_STD AND YEAR_BONUS > 0 THEN
                '年终奖: ' || YEAR_BONUS || ' - ( 扣税基准:' || P_TAX_STD ||
                ' - 本月工资收入:' || CURR_MONTH_SALARY || ') #N'
               WHEN YEAR_BONUS > 0 THEN
                '年终奖: ' || YEAR_BONUS || '#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700176' THEN
      --年终奖扣税
      SELECT CASE
               WHEN S_YB_TAX <> -0.01 THEN
                '例外值:' || S_YB_TAX || '#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 0 AND
                    (YB_TAXABLE_INCOME / 12) <= 1500 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.03' || '#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 1500 AND
                    (YB_TAXABLE_INCOME / 12) <= 4500 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.1 - 速算扣除数:105#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 4500 AND
                    (YB_TAXABLE_INCOME / 12) <= 9000 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.2 - 速算扣除数:555#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 9000 AND
                    (YB_TAXABLE_INCOME / 12) <= 35000 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.25 - 速算扣除数:1005#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 35000 AND
                    (YB_TAXABLE_INCOME / 12) <= 55000 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.3 - 速算扣除数:2755#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 55000 AND
                    (YB_TAXABLE_INCOME / 12) <= 80000 THEN
                '应纳税额:' || YB_TAXABLE_INCOME || ' * 税率: 0.35 - 速算扣除数:5505#N'
               WHEN (YB_TAXABLE_INCOME / 12) > 80000 THEN
                '应纳税额:' || YB_TAXABLE_INCOME ||
                ' * 税率: 0.45 - 速算扣除数:13505#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700178' THEN
      --实得工资
      SELECT CASE
               WHEN CURR_MONTH_SALARY < 0 THEN
                '实得年终奖:' || YB_NET_PAY || '#N'
               ELSE
                '本月工资收入:' || CURR_MONTH_SALARY || '+ 实得年终奖: ' || YB_NET_PAY || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_NJ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN_VAL := '0#N';
    WHEN OTHERS THEN
      VAR_RETURN_VAL := '0#N';
  END;

  RETURN VAR_RETURN_VAL;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

