CREATE OR REPLACE FUNCTION PA_SUMMARY_FORMULAR_SPC_HZ_F(IN_PAY_SCHEDULE_NO IN NUMBER, --工资支付计划No
                                                        IN_PERSON_ID       IN VARCHAR2,
                                                        IN_ITEM_NO         IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************
     NAME:       PA_SUMMARY_FORMULAR_SPC_HZ_F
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
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '基本工资标准:' || P_BASE_PAY_STD || ' *  试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 --
                THEN
                'ROUND(基本工资标准:' || P_BASE_PAY_STD || ' / 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' || '+基本工资标准:' ||
                P_BASE_PAY_STD || '*试用期比例:' || P_PROB_PROP || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '*试用应出勤天数:' || PROBATION_SCHEDUAL_HOUR ||
                ',2) #N'
               WHEN NUMBER_OF_PART_TIME_HOURS > 0 THEN
                '兼职工资标准:' || P_PARTTIME_WAGE_STD || ' * 兼职时数 :' ||
                NUMBER_OF_PART_TIME_HOURS || '#N'
               ELSE
                '基本工资标准:' || P_BASE_PAY_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700130' THEN
      --基本津贴
      SELECT CASE
               WHEN S_BASE_SUBSIDY <> -0.01 THEN
                '例外值:' || S_BASE_SUBSIDY || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '基本津贴标准:' || P_BASE_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(基本津贴标准:' || P_BASE_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+基本津贴标准:' || P_BASE_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '基本津贴标准:' || P_BASE_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700132' THEN
      --职级津贴
      SELECT CASE
             /*WHEN S_GRADE_SUB_STD  <> -0.01 THEN
                                                                                                                                                                                                                                             '例外值:' || S_GRADE_SUB_STD   || '#N'*/
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '职级津贴标准:' || P_POSTGRADE_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(职级津贴标准:' || P_POSTGRADE_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+职级津贴标准:' || P_POSTGRADE_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '职级津贴标准:' || P_POSTGRADE_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '80128' THEN
      --营业津贴
      SELECT CASE
               WHEN S_PERATING_ALLOWANCE <> -0.01 THEN
                '例外值:' || S_PERATING_ALLOWANCE || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || '*试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+营业津贴标准:' ||
                P_BUSINESS_ALLOWANCE_STD || '*试用期比例:' || P_PROB_PROP ||
                '/ 公司应出勤天数:' || ATTENDANCE_COMPANY || '* 试用应出勤天数' ||
                PROBATION_SCHEDUAL_HOUR || ',2)#N'
               ELSE
                '营业津贴标准:' || P_BUSINESS_ALLOWANCE_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700133' THEN
      --翻译津贴
      SELECT CASE
               WHEN S_TRANS_SUBSIDY <> -0.01 THEN
                '例外值:' || S_TRANS_SUBSIDY || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '翻译津贴标准:' || P_TRANS_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(翻译津贴标准:' || P_TRANS_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+翻译津贴标准:' || P_TRANS_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '翻译津贴标准:' || P_TRANS_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '80129' THEN
      --其他津贴
      SELECT CASE
               WHEN S_TRANS_SUBSIDY <> -0.01 THEN
                '例外值:' || S_OTHER_ALLOWANCE || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '其他津贴标准:' || P_OTHER_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(其他津贴标准:' || P_OTHER_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+其他津贴标准:' || P_OTHER_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '其他津贴标准:' || P_OTHER_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700135' THEN
      --住房津贴
      SELECT CASE
               WHEN S_HOUSE_SUBSIDY <> -0.01 THEN
                '例外值:' || S_HOUSE_SUBSIDY || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '住房津贴标准:' || P_HOUSE_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(住房津贴标准:' || P_HOUSE_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+住房津贴标准:' || P_HOUSE_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '住房津贴标准:' || P_HOUSE_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700136' THEN
      --通讯费
      SELECT CASE
               WHEN S_COMMUNICATION_FEE <> -0.01 THEN
                '例外值:' || S_COMMUNICATION_FEE || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || '*试用期比例:' ||
                P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(通讯费标准:' || P_COMMUNICATION_FEE_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+通讯费标准:' ||
                P_COMMUNICATION_FEE_STD || '*试用期比例:' || P_PROB_PROP ||
                '/ 公司应出勤天数:' || ATTENDANCE_COMPANY || '* 试用应出勤天数' ||
                PROBATION_SCHEDUAL_HOUR || ',2)#N'
               ELSE
                '通讯费标准:' || P_COMMUNICATION_FEE_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700134' THEN
      --岗位津贴
      SELECT CASE
               WHEN S_DUTY_SUBSIDY <> -0.01 THEN
                '例外值:' || S_DUTY_SUBSIDY || '#N'
               WHEN CALENDER_DAYS = TOTAL_MATERNITY_LEAVE THEN
                '0#N'
               WHEN PROBATION_SCHEDUAL_HOUR > 0 AND PERMAMENT_ACTAL_HOUR = 0 THEN
                '岗位津贴标准:' || P_DUTY_SUB_STD || '*试用期比例:' || P_PROB_PROP || '#N'
               WHEN PERMANENT_SCHEDUAL_HOUR > 0 AND
                    PROBATION_SCHEDUAL_HOUR > 0 THEN
                'ROUND(岗位津贴标准:' || P_DUTY_SUB_STD || '/公司应出勤天数:' ||
                ATTENDANCE_COMPANY || ' * 正式应出勤天数:' ||
                PERMANENT_SCHEDUAL_HOUR || '+岗位津贴标准:' || P_DUTY_SUB_STD ||
                '*试用期比例:' || P_PROB_PROP || '/ 公司应出勤天数:' ||
                ATTENDANCE_COMPANY || '* 试用应出勤天数' || PROBATION_SCHEDUAL_HOUR ||
                ',2)#N'
               ELSE
                '岗位津贴标准:' || P_DUTY_SUB_STD || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '80135' THEN
      --满勤奖
      SELECT CASE
               WHEN S_FULL_ATTENDENCE_AWARD <> -0.01 THEN
                '例外值:' || S_FULL_ATTENDENCE_AWARD || '#N'
               WHEN POST_GRADE_GROUP <> '管理职' AND ACTUAL_WORK_HOURS >= 167 AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                '100#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '80131' THEN
      --工龄工资
      SELECT CASE
               WHEN S_SENIORITY_WAGE <> -0.01 THEN
                '例外值:' || S_SENIORITY_WAGE || '#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 12 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 24) AND LENGTH_OF_SERVICE_WAGE_MARK = 1 THEN
                '100#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 24 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 36) AND LENGTH_OF_SERVICE_WAGE_MARK = 1 THEN
                '200#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 36 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 48) AND LENGTH_OF_SERVICE_WAGE_MARK = 1 THEN
                '300#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 48 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 60) AND LENGTH_OF_SERVICE_WAGE_MARK = 1 THEN
                '400#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 60) AND LENGTH_OF_SERVICE_WAGE_MARK = 1 THEN
                '500#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 12 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 24) AND LENGTH_OF_SERVICE_WAGE_MARK = 2 THEN
                '100#N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 24) AND LENGTH_OF_SERVICE_WAGE_MARK = 2 THEN
                '200#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700138' THEN
      --餐费补助
      SELECT CASE
               WHEN S_FOOD_SUBSIDY <> -0.01 THEN
                '例外值:' || S_FOOD_SUBSIDY || '#N'
               WHEN POST_GRADE_GROUP = '管理职' AND DUTY_NAME NOT IN ('SV') AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                '餐补天数:' || MEAL_ALLOWANCE_DAYS || ' * 18#N'
               WHEN POST_GRADE_GROUP <> '管理职' AND DUTY_NAME NOT IN ('SV') AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                '餐补天数:' || MEAL_ALLOWANCE_DAYS || ' * 15#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700142' THEN
      --平日加班
      SELECT CASE
               WHEN S_WORK_OT_FEE <> -0.01 THEN
                '例外值:' || S_WORK_OT_FEE || '#N'
               WHEN PERMANENT_WEEKDAY_OT + PROBATION_WEEKDAY_OT > 0 AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                'ROUND(基本工资标准:' || P_BASE_PAY_STD || '/21.75/8*正式平日加班小时数:' ||
                PERMANENT_WEEKDAY_OT || '*1.5 + 基本工资标准:' || P_BASE_PAY_STD ||
                '试用期比例:' || P_PROB_PROP || '/21.75/8*试用平日加班小时数:' ||
                PROBATION_WEEKDAY_OT || '*1.5,2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700143' THEN
      --公休加班
      SELECT CASE
               WHEN S_WEEKEND_OT_FEE <> -0.01 THEN
                '例外值:' || S_WEEKEND_OT_FEE || '#N'
               WHEN PERMANENT_WEEKEND_OT + PROBAITON_WEEKEND_OT > 0 AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                'ROUND(基本工资标准:' || P_BASE_PAY_STD || '/21.75/8*正式周末加班小时数:' ||
                PERMANENT_WEEKEND_OT || '*2 + 基本工资标准:' || P_BASE_PAY_STD ||
                '试用期比例:' || P_PROB_PROP || '/21.75/8*试用周末加班小时数:' ||
                PROBAITON_WEEKEND_OT || '*2,2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700144' THEN
      --节日加班
      SELECT CASE
               WHEN S_HOLIDY_OT_FEE <> -0.01 THEN
                '例外值:' || S_HOLIDY_OT_FEE || '#N'
               WHEN PERMANENT_HOLIDAY_OT + PROBATION_HOLIDAY_OT > 0 AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                'ROUND(基本工资标准:' || P_BASE_PAY_STD ||
                '/21.75/8*正式法定节假日加班小时数:' || PERMANENT_HOLIDAY_OT ||
                '*3 + 基本工资标准:' || P_BASE_PAY_STD || '试用期比例:' || P_PROB_PROP ||
                '/21.75/8* 试用法定节假日加班小时数:' || PROBATION_HOLIDAY_OT ||
                '*3,2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '80140' THEN
      --迟到早退扣除
      SELECT CASE
               WHEN S_TARDINESS_DEDUCTION <> -0.01 THEN
                '例外值:' || S_TARDINESS_DEDUCTION || '#N'
               WHEN (PERMANENT_LATE_TIMES + PROBATION_LATE_TIMES) = 1 THEN
                '10#N'
               WHEN (PERMANENT_LATE_TIMES + PROBATION_LATE_TIMES) = 2 THEN
                '40#N'
               WHEN (PERMANENT_LATE_TIMES + PROBATION_LATE_TIMES) >= 3 THEN
                '90 + (' || '试用迟到次数:' || PROBATION_LATE_TIMES ||
                '- 3 ) * 100#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700149' THEN
      --事假扣除
      SELECT CASE
               WHEN S_PERSONAL_LEAVE_DEDUCT <> -0.01 THEN
                '例外值:' || S_PERSONAL_LEAVE_DEDUCT || '#N'
               WHEN PROBATION_PERSONAL_LEAVE + PERMANENT_PERSONAL_LEAVE > 0 THEN
                'ROUND(试用全额工资:' || TRY_FULL_SALARY || '*试用事假时数:' ||
                PROBATION_PERSONAL_LEAVE || '/174+全额工资:' || FULL_SALARY ||
                '*正式事假时数:' || PERMANENT_PERSONAL_LEAVE || '/174,2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
      /*ELSIF IN_ITEM_NO = '80132' THEN
      --夜班津贴
      SELECT CASE
               WHEN S_NIGHT_SHIFT_ALLOWANCE <> -0.01 THEN
                '例外值:' || S_NIGHT_SHIFT_ALLOWANCE || '#N'
               WHEN POST_GRADE_GROUP <> '管理职' THEN
                '夜班5:' || NIGHT_WORK_5 || '* 5 + ' || '夜班8:' || NIGHT_WORK_8 ||
                '* 8 #N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;*/
    
    ELSIF IN_ITEM_NO = '700150' THEN
      --病假扣除
      SELECT CASE
               WHEN S_SICK_DEDUCT <> -0.01 THEN
                '例外值:' || S_SICK_DEDUCT || '#N'
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                         DATE_STARTED),
                          0) < 24 AND
                    PROBATION_SICK_LEAVE + PERMANENT_SICK_LEAVE > 0 THEN
                'ROUND(试用全额工资:' || TRY_FULL_SALARY || '*0.7/174*0.4*' ||
                '试用病假时数:' || PROBATION_SICK_LEAVE || '+全额工资:' ||
                TRY_FULL_SALARY || '*0.7/174*0.4*正式病假时数:' ||
                PERMANENT_SICK_LEAVE || ',2) #N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 24 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 48) AND PERMANENT_SICK_LEAVE > 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '*0.7/174*0.3*' || '病假时数:' ||
                PERMANENT_SICK_LEAVE || ',2) #N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 48 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 72) AND PERMANENT_SICK_LEAVE > 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '*0.7/174*0.2*' || '病假时数:' ||
                PERMANENT_SICK_LEAVE || ',2) #N'
               WHEN ((ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) >= 72 AND
                    (ROUND(MONTHS_BETWEEN(TO_DATE(HR_END_DATE, 'YYYY/MM/DD'),
                                           DATE_STARTED),
                            0)) < 96) AND PERMANENT_SICK_LEAVE > 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '*0.7/174*0.1*' || '病假时数:' ||
                PERMANENT_SICK_LEAVE || ',2) #N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
      /* ELSIF IN_ITEM_NO = '700151'THEN--产假扣除
      SELECT
        CASE
          WHEN S_MATERNITY_LEAVE_DEDUCT  <> -0.01  THEN '例外值:'||S_MATERNITY_LEAVE_DEDUCT||'#N'
          ELSE '0#N' END INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
        WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
           AND PST.PERSON_ID = IN_PERSON_ID;*/
    ELSIF IN_ITEM_NO = '700152' THEN
      --旷工扣除
      SELECT CASE
               WHEN S_ABSENT_DEDUCT <> -0.01 THEN
                '例外值:' || S_ABSENT_DEDUCT || '#N'
               WHEN PERMANENT_TOTAL_ABSENT_MIN + PROBATION_TOTAL_ABSENT_MIN > 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '* 正式旷工总分钟数:' ||
                PERMANENT_TOTAL_ABSENT_MIN || '/174*2 + 试用全额工资:' ||
                TRY_FULL_SALARY || '*试用旷工总分钟数:' ||
                PROBATION_TOTAL_ABSENT_MIN || '/174*2,2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    
    ELSIF IN_ITEM_NO = '700153' THEN
      --未勤扣除
      SELECT CASE
               WHEN S_NOTWORK_DEDUCT <> -0.01 THEN
                '例外值:' || S_NOTWORK_DEDUCT || '#N'
               WHEN POST_GRADE_GROUP <> '管理职' AND NOT_WORK_DAYS > 0 AND
                    NUMBER_OF_PART_TIME_HOURS = 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '* (174 - 实际出勤小时数 : ' ||
                ACTUAL_WORK_HOURS || ') / 21.75 / 8' || ',2)#N'
               WHEN NUMBER_OF_PART_TIME_HOURS = 0 THEN
                'ROUND(全额工资:' || FULL_SALARY || '* 未勤天数:' || NOT_WORK_DAYS ||
                '/ 21.75  ' || ',2)#N'
               ELSE
                '0#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700157' THEN
      --医疗保险（个人）
      SELECT CASE
               WHEN S_MEDICARE_PER <> -0.01 THEN
                '例外值:' || S_MEDICARE_PER || '#N'
               WHEN SAFE_ADDRESS_NAME = '杭州' AND P_MEDICARE_BASE > 0 THEN
                '医疗基数:' || P_MEDICARE_BASE || ' * 医疗比例(个人): 0' ||
                P_MEDIC_PROP_PER || ' + 医疗(个人)补缴:' || P_MEDIC_ADD_PER ||
                ' - 医疗(个人)补扣:' || P_MEDIC_MINUS_PER || '+ 4 #N'
               ELSE
                '医疗基数:' || P_MEDICARE_BASE || ' * 医疗比例(个人): 0' ||
                P_MEDIC_PROP_PER || ' + 医疗(个人)补缴:' || P_MEDIC_ADD_PER ||
                ' - 医疗(个人)补扣:' || P_MEDIC_MINUS_PER || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700159' THEN
      --公积金（个人）
      SELECT CASE
               WHEN S_CPF_PER <> -0.01 THEN
                '例外值:' || S_CPF_PER || '#N'
               ELSE
                ' 公积金基数:' || P_CPF_BASE || ' * 公积金比例(个人): 0' ||
                P_CPF_PROP_PER || ' + 公积金(个人)补缴:' || P_CPF_ADD_PER ||
                ' - 公积金(个人)补扣:' || P_CPF_MINUS_PER || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '700165' THEN
      --生育保险（公司）
      SELECT CASE
               WHEN S_MATERNITY_COR <> -0.01 THEN
                '例外值:' || S_MATERNITY_COR || '#N'
               ELSE
                '生育基数:' || P_METERNITY_BASE || ' * 生育比例(公司): 0' ||
                P_METER_PROP_COR || ' + 生育(公司)补缴:' || P_METER_ADD_COR ||
                ' - 生育(公司)补扣:' || P_METER_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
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
                ' - 公积金(公司)补扣:' || P_CPF_MINUS_COR || '#N'
             END
        INTO VAR_RETURN_VAL
        FROM PA_SUMMARY_SPC_HZ PST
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
        FROM PA_SUMMARY_SPC_HZ PST
       WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
    ELSIF IN_ITEM_NO = '4002' THEN
      --年终奖扣税
      SELECT CASE
             /*WHEN S_YB_TAX <> -0.01 THEN '例外值:'||S_YB_TAX||'#N'*/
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
        FROM PA_SUMMARY_SPC_HZ PST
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

