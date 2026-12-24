CREATE OR REPLACE FUNCTION PA_SUMMARY_FORMULAR_HAE_F (IN_PAY_SCHEDULE_NO  IN NUMBER, --工资支付计划No
                                             IN_PERSON_ID    IN VARCHAR2,
                                             IN_ITEM_NO       IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************
     NAME:       PA_SUMMARY_FORMULAR_HAE_F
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

  IF IN_ITEM_NO = '700138'THEN--餐费补助
    SELECT
      CASE
        WHEN S_FOOD_SUBSIDY <> -0.01 THEN '例外值:'||S_FOOD_SUBSIDY ||'#N'
        ELSE '( 餐补天数:'||MEAL_ALLOWANCE_DAYS|| ' + 额外加班餐补次数:' ||EXTRA_OT_EATSUB_CNT|| ') * 15#N'
          END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '80132'THEN--夜班津贴
    SELECT
      CASE
        WHEN S_NIGHT_SHIFT_ALLOWANCE <> -0.01 THEN '例外值:'||S_NIGHT_SHIFT_ALLOWANCE ||'#N'
        WHEN WAGE_TYPE  = '物流'
          THEN '夜班次数:'||NIGHT_SHIFT_DAYS|| ' * 20#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700142'THEN--平日加班
    SELECT
      CASE
        WHEN S_WORK_OT_FEE <> -0.01 THEN '例外值:'||S_WORK_OT_FEE ||'#N'
        WHEN WEEKDAY_OT_TOTAL > 0
          THEN '小时工资:'||OT_HOUR_SALARY|| ' *  ' ||WEEKDAY_OT_TOTAL|| '小时  * 1.5#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700143'THEN--公休加班
    SELECT
      CASE
        WHEN S_WEEKEND_OT_FEE <> -0.01 THEN '例外值:'||S_WEEKEND_OT_FEE ||'#N'
        WHEN WEEKEND_OT_TOTAL > 0
          THEN '小时工资:'||OT_HOUR_SALARY|| ' *  ' ||WEEKEND_OT_TOTAL|| '小时  * 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700144'THEN--节日加班
    SELECT
      CASE
        WHEN S_HOLIDY_OT_FEE <> -0.01 THEN '例外值:'||S_HOLIDY_OT_FEE ||'#N'
        WHEN HOLIDAY_OT_TOTAL > 0
          THEN '小时工资:'||OT_HOUR_SALARY|| ' *  ' ||HOLIDAY_OT_TOTAL|| '小时  * 3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700149'THEN--事假扣除
    SELECT
      CASE
        WHEN S_PERSONAL_LEAVE_DEDUCT <> -0.01  THEN '例外值:'||S_PERSONAL_LEAVE_DEDUCT||'#N'
        WHEN MONTH_PERSONAL_LEAVE > 0
          THEN '工资总额:'||SALARY_TOTAL || ' + 津贴合计:' || SUBSIDY_TOTAL ||'#N'
        WHEN SHORT_PERSONAL_LEAVE > 0
          THEN '工资总额:'||SALARY_TOTAL||'/ 21.75 / 8 * 短事假时数:'||SHORT_PERSONAL_LEAVE ||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700150'THEN--病假扣除
    SELECT
      CASE
        WHEN S_SICK_DEDUCT <> -0.01  THEN '例外值:'||S_SICK_DEDUCT||'#N'
        WHEN MONTH_SICK_LEAVE > 0
          THEN '工资总额:'||SALARY_TOTAL || ' + 津贴合计:' || SUBSIDY_TOTAL ||'#N'
        WHEN LONG_SICK_LEAVE > 0
          THEN '基本工资:'||BASE_SALARY||' / 21.75 * 长病假天数:'||LONG_SICK_LEAVE ||'* 0.5#N'
        WHEN SHORT_SICK_LEAVE > 0
          THEN '基本工资:'||BASE_SALARY||' / 21.75 * 短病假天数:'||SHORT_SICK_LEAVE ||'* 0.3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700151'THEN--产假扣除
    SELECT
      CASE
        WHEN S_MATERNITY_LEAVE_DEDUCT  <> -0.01  THEN '例外值:'||S_MATERNITY_LEAVE_DEDUCT||'#N'
        WHEN MONTH_MATERNITY_LEAVE > 0
          THEN '工资总额:'||SALARY_TOTAL || ' + 津贴合计:' || SUBSIDY_TOTAL ||'#N'
        WHEN LONG_MATERNITY_LEAVE > 0
          THEN '基本工资:'||BASE_SALARY||' / 21.75 * 长产假天数:'||LONG_MATERNITY_LEAVE ||'* 0.5#N'
        WHEN SHORT_MATERNITY_LEAVE > 0
          THEN '基本工资:'||BASE_SALARY||' / 21.75 * 短产假天数:'||SHORT_MATERNITY_LEAVE ||'* 0.3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700152'THEN--旷工扣除
    SELECT
      CASE
        WHEN S_ABSENT_DEDUCT <> -0.01  THEN '例外值:'||S_ABSENT_DEDUCT||'#N'
        WHEN ABSENTEEISM_DAYS_TOTAL > 0
          THEN  '工资总额:' || SALARY_TOTAL||'/ 21.75 * 旷工天数:'||ABSENTEEISM_DAYS_TOTAL ||'* 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700153'THEN--未勤扣除
    SELECT
      CASE
        WHEN S_NOTWORK_DEDUCT <> -0.01  THEN '例外值:'||S_NOTWORK_DEDUCT||'#N'
        WHEN NOT_WORK_DAYS > 0 AND ( STATUS_NAME = '试用' OR TO_CHAR( END_PROBATION_DATE , 'YYYY/MM/DD' ) > SUBSTR( HR_START_DATE ,0,7 ) || '/20' )
          THEN  '工资总额:' || SALARY_TOTAL||'/ 21.75 * 未勤天数:'||NOT_WORK_DAYS ||'* 试用期比例:'||P_PROB_PROP||'#N'
        WHEN NOT_WORK_DAYS > 0
          THEN  '工资总额:' || SALARY_TOTAL||'/ 21.75 * 未勤天数:'||NOT_WORK_DAYS ||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700156'THEN--养老保险（个人）
    SELECT
      CASE
        WHEN S_ENDOWMENT_PER <> -0.01  THEN '例外值:'||S_ENDOWMENT_PER||'#N'
        ELSE '养老基数:'||P_ENDOWMENT_BASE||' * 养老比例(个人): 0'||P_ENDOW_PROP_PER
            ||' + 养老(个人)补缴:'||P_ENDOW_ADD_PER||' - 养老(个人)补扣:'||P_ENDOW_MINUS_PER||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700157'THEN--医疗保险（个人）
    SELECT
      CASE
        WHEN S_MEDICARE_PER <> -0.01  THEN '例外值:'||S_MEDICARE_PER||'#N'
        WHEN P_MEDICARE_BASE > 0 OR ( P_MEDIC_ADD_PER + P_MEDIC_MINUS_PER ) > 0
          THEN '医疗基数:'||P_MEDICARE_BASE||' * 医疗比例(个人): 0'||P_MEDIC_PROP_PER
            ||' + 医疗(个人)补缴:'||P_MEDIC_ADD_PER||' - 医疗(个人)补扣:'||P_MEDIC_MINUS_PER
            ||' + 大额医疗(个人):'||P_TJ_LARGE_MEDICARE||' + 大额医疗救助(个人):'||P_LARGE_MEDICARE_PER ||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700158'THEN--失业保险（个人）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_PER <> -0.01  THEN '例外值:'||S_UNEMPLOYMENT_PER||'#N'
        ELSE '失业基数:'||P_UNEMPLOYMENT_BASE||' * 失业比例(个人): 0'||P_UNEMP_PROP_PER
            ||' + 失业(个人)补缴:'||P_UNEMP_ADD_PER||' - 失业(个人)补扣:'||P_UNEMP_MINUS_PER||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700159'THEN--公积金（个人）
    SELECT
      CASE
        WHEN S_CPF_PER <> -0.01 THEN '例外值:'||S_CPF_PER||'#N'
        ELSE '公积金基数:'||P_CPF_BASE||' * 公积金比例(个人): 0'||P_CPF_PROP_PER
            ||' + 公积金(个人)补缴:'||P_CPF_ADD_PER||' - 公积金(个人)补扣:'||P_CPF_MINUS_PER||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700161'THEN--养老保险（公司）
    SELECT
      CASE
        WHEN S_ENDOWMENT_COR <> -0.01 THEN '例外值:'||S_ENDOWMENT_COR||'#N'
        ELSE '养老基数:'||P_ENDOWMENT_BASE||' * 养老比例(公司): 0'||P_ENDOW_PROP_COR
            ||' + 养老(公司)补缴:'||P_ENDOW_ADD_COR||' - 养老(公司)补扣:'||P_ENDOW_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700162'THEN--医疗保险（公司）
    SELECT
      CASE
        WHEN S_MEDICARE_COR <> -0.01 THEN '例外值:'||S_MEDICARE_COR||'#N'
        ELSE '医疗基数:'||P_MEDICARE_BASE||' * 医疗比例(公司): 0'||P_MEDIC_PROP_COR
            ||' + 医疗(公司)补缴:'||P_MEDIC_ADD_COR||' - 医疗(公司)补扣:'||P_MEDIC_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700163'THEN--失业保险（公司）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_COR <> -0.01 THEN '例外值:'||S_UNEMPLOYMENT_COR||'#N'
        ELSE '失业基数:'||P_ENDOWMENT_BASE||' * 失业比例(公司): 0'||P_UNEMP_PROP_COR
            ||' + 失业(公司)补缴:'||P_UNEMP_ADD_COR||' - 失业(公司)补扣:'||P_UNEMP_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700164'THEN--工伤保险（公司）
    SELECT
      CASE
        WHEN S_ACCIDENT_COR <> -0.01 THEN '例外值:'||S_ACCIDENT_COR||'#N'
        ELSE '工伤基数:'||P_ACCIDENT_BASE||' * 工伤比例(公司): 0'||P_ACCID_PROP_COR
            ||' + 工伤(公司)补缴:'||P_ACCID_ADD_COR||' - 工伤(公司)补扣:'||P_ACCID_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700165'THEN--生育保险（公司）
    SELECT
      CASE
        WHEN S_MATERNITY_COR <> -0.01 THEN '例外值:'||S_MATERNITY_COR||'#N'
        ELSE '生育基数:'||P_METERNITY_BASE||' * 生育比例(公司): 0'||P_METER_PROP_COR
            ||' + 生育(公司)补缴:'||P_METER_ADD_COR||' - 生育(公司)补扣:'||P_METER_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700166'THEN--公积金（公司）
    SELECT
      CASE
        WHEN S_CPF_COR <> -0.01 THEN '例外值:'||S_CPF_COR||'#N'
        ELSE '公积金基数:'||P_CPF_BASE||' * 公积金比例(公司): 0'||P_CPF_PROP_COR
            ||' + 公积金(公司)补缴:'||P_CPF_ADD_COR||' - 公积金(公司)补扣:'||P_CPF_MINUS_COR||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700169'THEN--个人所得税
    SELECT
      CASE
        WHEN S_PERSONAL_INCOME_TAX <> -0.01 THEN '例外值:'||S_PERSONAL_INCOME_TAX||'#N'
        WHEN TAXABLE_INCOME <= 0 THEN '0#N'
        ELSE '应纳税额:'||TAXABLE_INCOME|| ' * 税率: 0' ||TAX_RATE|| ' - 速算扣除数:' ||REDUCE_NUM||'#N'END
      INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '700176'THEN--年终奖扣税
    SELECT
      CASE
        WHEN S_YB_TAX <> -0.01 THEN '例外值:'||S_YB_TAX||'#N'
        WHEN YB_TAXABLE_INCOME <= 0 THEN '0#N'
        ELSE '应纳税额:'||YB_TAXABLE_INCOME|| ' * 税率: 0' ||YB_TAX_RATE|| ' - 速算扣除数:' ||YB_REDUCE_NUM||'#N'END
      INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HAE PST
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

