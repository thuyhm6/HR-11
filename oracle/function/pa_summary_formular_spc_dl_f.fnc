CREATE OR REPLACE FUNCTION PA_SUMMARY_FORMULAR_SPC_DL_F (IN_PAY_SCHEDULE_NO  IN NUMBER, --工资支付计划No
                                             IN_PERSON_ID    IN VARCHAR2,
                                             IN_ITEM_NO       IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************
     NAME:       PA_SUMMARY_FORMULAR_SPC_DL_F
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

  IF IN_ITEM_NO = '80029'THEN--试用期工资
    SELECT
      CASE
        WHEN S_PROBATION_PERIOD <> -0.01 THEN '例外值:'||S_PROBATION_PERIOD ||'#N'
        WHEN NOT_WORK_DAYS > 0 AND WORK_HOUR_TYPE = '标准工时'
          THEN '工资总额:'||SALARY_TOTAL||'/ 21.75 * 试用应出勤天数:'||PROBATION_SCHEDUAL_HOUR   || ' * 试用期比例:'||P_PROB_PROP||'#N'
        WHEN ( PROBATION_SCHEDUAL_HOUR  > 0 AND PROBATION_SCHEDUAL_HOUR  > 0 ) OR NOT_WORK_DAYS > 0 
          THEN '工资总额:'||SALARY_TOTAL||'/ 应出勤天数:'||SCHEDULE_WORK_DAYS||' * 试用应出勤天数:'||PROBATION_SCHEDUAL_HOUR   || ' * 试用期比例:'||P_PROB_PROP||'#N'
        WHEN PROBATION_SCHEDUAL_HOUR  > 0 AND PROBATION_SCHEDUAL_HOUR  = 0
          THEN  '工资总额:'||SALARY_TOTAL|| ' * 试用期比例:'||P_PROB_PROP||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '80030'THEN--转正工资
    SELECT
      CASE
        WHEN S_REGULAR_FEE <> -0.01 THEN '例外值:'||S_REGULAR_FEE ||'#N'
        WHEN NOT_WORK_DAYS > 0 AND WORK_HOUR_TYPE = '标准工时'
          THEN '工资总额:'||SALARY_TOTAL||'/ 21.75 * 正式应出勤天数:'|| PERMANENT_SCHEDUAL_HOUR     || '#N'
        WHEN ( PROBATION_SCHEDUAL_HOUR  > 0 AND PERMANENT_SCHEDUAL_HOUR   > 0 ) OR NOT_WORK_DAYS > 0 
          THEN '工资总额:'||SALARY_TOTAL||'/ 应出勤天数:'||SCHEDULE_WORK_DAYS||' * 正式应出勤天数:'|| PERMANENT_SCHEDUAL_HOUR     || '#N'
        WHEN PROBATION_SCHEDUAL_HOUR  = 0 AND PERMANENT_SCHEDUAL_HOUR   > 0
          THEN  '工资总额:'||SALARY_TOTAL||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '80032'THEN--午餐补助
    SELECT
      CASE
        WHEN S_FOOD_SUBSIDY <> -0.01 THEN '例外值:'||S_FOOD_SUBSIDY ||'#N'
        WHEN MEAL_ALLOWANCE_DAYS > 0
          THEN '餐补天数:'||MEAL_ALLOWANCE_DAYS||' * 12#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700142'THEN--平日加班
    SELECT
      CASE
        WHEN S_WORK_OT_FEE <> -0.01 THEN '例外值:'||S_WORK_OT_FEE ||'#N'
        WHEN WEEKDAY_OT_TOTAL > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * ' ||WEEKDAY_OT_TOTAL|| '小时  * 1.5#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700143'THEN--公休加班
    SELECT
      CASE
        WHEN S_WEEKEND_OT_FEE <> -0.01 THEN '例外值:'||S_WEEKEND_OT_FEE ||'#N'
        WHEN WEEKEND_OT_TOTAL > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * ' ||WEEKEND_OT_TOTAL|| '小时  * 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700144'THEN--节日加班
    SELECT
      CASE
        WHEN S_HOLIDY_OT_FEE <> -0.01 THEN '例外值:'||S_HOLIDY_OT_FEE ||'#N'
        WHEN HOLIDAY_OT_TOTAL > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * '  ||HOLIDAY_OT_TOTAL|| '小时  * 3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '80033'THEN--加班补助
    SELECT
      CASE
        WHEN S_ATT_OT_FEE <> -0.01 THEN '例外值:'||S_ATT_OT_FEE ||'#N'
        WHEN WORKINGDAY_OT_ALL + WEEKEND_OT_ALL + LEGAL_OT_ALL > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * (平时:'  ||WORKINGDAY_OT_ALL|| '小时  * 1.5 + 周末:'
            ||WEEKEND_OT_ALL||'小时 * 2 + 法定:'||LEGAL_OT_ALL||'小时 * 3)#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700149'THEN--事假扣除
    SELECT
      CASE
        WHEN S_PERSONAL_LEAVE_DEDUCT <> -0.01  THEN '例外值:'||S_PERSONAL_LEAVE_DEDUCT||'#N'
        WHEN TOTAL_PERSONAL_LEAVE > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * '||TOTAL_PERSONAL_LEAVE|| '小时#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700150'THEN--病假扣除
    SELECT
      CASE
        WHEN S_SICK_DEDUCT <> -0.01  THEN '例外值:'||S_SICK_DEDUCT||'#N'
        WHEN ( SHORT_SICK_LEAVE + LONG_SICK_LEAVE ) > 0
          THEN '基本工资:'||BASE_SALARY||' / 174 * ('||SHORT_SICK_LEAVE||'小时 * 0.3 + '||LONG_SICK_LEAVE||'小时  * 0.5)#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700151'THEN--产假扣除
    SELECT
      CASE
        WHEN S_MATERNITY_LEAVE_DEDUCT  <> -0.01  THEN '例外值:'||S_MATERNITY_LEAVE_DEDUCT||'#N'
        WHEN WORK_HOUR_TYPE = '标准工时' AND TOTAL_MATERNITY_LEAVE > 0
          THEN '取两个数中最小的一个( 工资总额:'||SALARY_TOTAL||' / 应出勤天数:'||DECODE(( PERMANENT_SCHEDUAL_HOUR + PROBATION_SCHEDUAL_HOUR  ),0，1，( PERMANENT_SCHEDUAL_HOUR + PROBATION_SCHEDUAL_HOUR  )) ||' * 产假总天数:'
            ||TOTAL_MATERNITY_LEAVE||' , 工资总额:'||SALARY_TOTAL||' )#N'
        WHEN WORK_HOUR_TYPE = '综合工时' AND TOTAL_MATERNITY_LEAVE > 0
          THEN '取两个数中最小的一个( 工资总额:'||SALARY_TOTAL||' / 应出勤天数:'||DECODE(( PERMANENT_SCHEDUAL_HOUR + PROBATION_SCHEDUAL_HOUR  ),0，1，( PERMANENT_SCHEDUAL_HOUR + PROBATION_SCHEDUAL_HOUR  )) ||' * 产假总天数:'
            ||TOTAL_MATERNITY_LEAVE||' , 工资总额:'||SALARY_TOTAL||' )#N'
            
            
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700152'THEN--旷工扣除
    SELECT
      CASE
        WHEN S_ABSENT_DEDUCT <> -0.01  THEN '例外值:'||S_ABSENT_DEDUCT||'#N'
        WHEN ABSENTEEISM_DAYS_TOTAL > 0
          THEN '取两个数中最小的一个( 工资总额:'||SALARY_TOTAL||' / 21.75 * 旷工天数:'
            ||ABSENTEEISM_DAYS_TOTAL||' * 3  , 工资总额:'||SALARY_TOTAL||' )#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  /*ELSIF IN_ITEM_NO = '210727'THEN--应发工资
    SELECT
      CASE
        WHEN EMP_TYPE_NAME = '小时工'
          THEN '小时工实际工作时数:'||HOURLY_WORK_ACTUAL_HOUR||' * 小时工时薪:'||P_TIMEWORKER_HOUR_PAY||'#N'
        WHEN EMP_TYPE_NAME = '残疾人'
          THEN '最低工资:'||P_LOW_SALARY_STD || ' / 应出勤天数:' || SCHEDULE_WORK_DAYS ||
             ' * ( 正式实际出勤天数:' || PERMAMENT_ACTAL_HOUR || ' + 试用实际出勤天数:' || PROBATION_ACTAL_HOUR||' )#N'
        ELSE '试用期工资:'||PROBATION_SALARY || ' + 转正工资:' || REGULAR_PAY
           || ' + 满勤补助:' || FULL_ATTENDANCE_ALLOWANCE || ' + 午餐补助:' || LUNCH_ALLOWANCE
            || ' + 目标完成奖:' || P_GOAL_AWARD_PAY || ' + 税前加项:' || P_BEFORE_TAX_ADD
             || ' + 奖金:' || P_BONUS || ' + 加班费合计:' || OT_FEE_TOTAL
             || ' - 考勤扣除合计:' || ATT_DEDUCT_TOTAL || ' - 税前减项:' || P_BEFORE_TAX_DEDUCT
             || ' - 过失扣款:' || P_FAULT_DEDUCTION ||'#N'
          END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;*/
  ELSIF IN_ITEM_NO = '700156'THEN--养老保险（个人）
    SELECT
      CASE
        WHEN S_ENDOWMENT_PER <> -0.01  THEN '例外值:'||S_ENDOWMENT_PER||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.08 + 养老(个人)补缴:'||P_ENDOW_ADD_PER||' - 养老(个人)补扣:'||P_ENDOW_MINUS_PER||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700157'THEN--医疗保险（个人）
    SELECT
      CASE
        WHEN S_MEDICARE_PER <> -0.01  THEN '例外值:'||S_MEDICARE_PER||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.02 + 医疗(个人)补缴:'||P_MEDIC_ADD_PER||' - 医疗(个人)补扣:'||P_MEDIC_MINUS_PER ||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700158'THEN--失业保险（个人）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_PER <> -0.01  THEN '例外值:'||S_UNEMPLOYMENT_PER||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.005 + 失业(个人)补缴:'||P_UNEMP_ADD_PER||' - 失业(个人)补扣:'||P_UNEMP_MINUS_PER||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700159'THEN--公积金（个人）
    SELECT
      CASE
        WHEN S_CPF_PER <> -0.01 THEN '例外值:'||S_CPF_PER||'#N'
        WHEN EMP_TYPE_NAME  in ('正式','实习生') and SALARY_TOTAL < P_LOW_SALARY_STD and 1 = 2
          THEN '最低工资:'||P_LOW_SALARY_STD||' * 0.1 + 公积金(个人)补缴:'||P_CPF_ADD_PER||' - 公积金(个人)补扣:'||P_CPF_MINUS_PER||'#N'
        WHEN EMP_TYPE_NAME  in ('正式','实习生')
          THEN '工资总额:'||SALARY_TOTAL||' * 0.1 + 公积金(个人)补缴:'||P_CPF_ADD_PER||' - 公积金(个人)补扣:'||P_CPF_MINUS_PER||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700161'THEN--养老保险（公司）
    SELECT
      CASE
        WHEN S_ENDOWMENT_COR <> -0.01 THEN '例外值:'||S_ENDOWMENT_COR||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.18 + 养老(公司)补缴:'||P_ENDOW_ADD_COR||' - 养老(公司)补扣:'||P_ENDOW_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700162'THEN--医疗保险（公司）
    SELECT
      CASE
        WHEN S_MEDICARE_COR <> -0.01 THEN '例外值:'||S_MEDICARE_COR||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.08 + 医疗(公司)补缴:'||P_MEDIC_ADD_COR||' - 医疗(公司)补扣:'||P_MEDIC_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700163'THEN--失业保险（公司）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_COR <> -0.01 THEN '例外值:'||S_UNEMPLOYMENT_COR||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.005 + 失业(公司)补缴:'||P_UNEMP_ADD_COR||' - 失业(公司)补扣:'||P_UNEMP_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700164'THEN--工伤保险（公司）
    SELECT
      CASE
        WHEN S_ACCIDENT_COR <> -0.01 THEN '例外值:'||S_ACCIDENT_COR||'#N'
        WHEN EMP_TYPE_NAME in  ('劳务派遣','劳务外包') 
          THEN '五险基数:'||P_ALLKIND_BASE||' * 0.006 + 工伤(公司)补缴:'||P_ACCID_ADD_COR||' - 工伤(公司)补扣:'||P_ACCID_MINUS_COR||'#N'
        WHEN EMP_TYPE_NAME in ('正式','实习生') 
          THEN '五险基数:'||P_ALLKIND_BASE||' * 0.006 + 工伤(公司)补缴:'||P_ACCID_ADD_COR||' - 工伤(公司)补扣:'||P_ACCID_MINUS_COR||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700165'THEN--生育保险（公司）
    SELECT
      CASE
        WHEN S_MATERNITY_COR <> -0.01 THEN '例外值:'||S_MATERNITY_COR||'#N'
        ELSE '五险基数:'||P_ALLKIND_BASE||' * 0.012 + 生育(公司)补缴:'||P_METER_ADD_COR||' - 生育(公司)补扣:'||P_METER_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700166'THEN--公积金（公司）
    SELECT
      CASE
        WHEN S_CPF_COR <> -0.01 THEN '例外值:'||S_CPF_COR||'#N'
        WHEN  EMP_TYPE_NAME ='正式' and SALARY_TOTAL < P_LOW_SALARY_STD and 1 = 2
          THEN '最低工资:'||P_LOW_SALARY_STD||' * 0.1 + 公积金(公司)补缴:'||P_CPF_ADD_COR||' - 公积金(公司)补扣:'||P_CPF_MINUS_COR||'#N'
        WHEN  EMP_TYPE_NAME ='正式'
          THEN '工资总额:'||SALARY_TOTAL ||' * 0.1 + 公积金(公司)补缴:'||P_CPF_ADD_COR||' - 公积金(公司)补扣:'||P_CPF_MINUS_COR||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '19938'THEN--劳务管理费
    SELECT
      CASE
        WHEN S_MANAGEMENT_FEE  <> -0.01 THEN '例外值:'||S_MANAGEMENT_FEE ||'#N'
        WHEN EMP_TYPE_NAME IN ( '劳务派遣','小时工' ) AND WAGES_PAID > 0
          THEN '应发工资:'||WAGES_PAID||'* 0.033#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700169'THEN--个人所得税
    SELECT
      CASE
        WHEN S_PERSONAL_INCOME_TAX <> -0.01 THEN '例外值:'||S_PERSONAL_INCOME_TAX||'#N'
        WHEN TAXABLE_INCOME <= 0 THEN '0#N'
        ELSE '应纳税额:'||TAXABLE_INCOME|| ' * 税率: 0' ||TAX_RATE|| ' - 速算扣除数:' ||REDUCE_NUM||'#N'END
      INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_SPC_DL PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN_VAL := '0#N';
    WHEN OTHERS THEN
      VAR_RETURN_VAL := '0#N';
  END;

  RETURN VAR_RETURN_VAL ;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

