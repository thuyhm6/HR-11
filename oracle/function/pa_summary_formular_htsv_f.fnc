CREATE OR REPLACE FUNCTION PA_SUMMARY_FORMULAR_HTSV_F (IN_PAY_SCHEDULE_NO  IN NUMBER, --工资支付计划No
                                             IN_PERSON_ID    IN VARCHAR2,
                                             IN_ITEM_NO       IN VARCHAR2)
  RETURN VARCHAR2 IS
  /******************************************************************************
     NAME:       PA_SUMMARY_FORMULAR_HTSV_F
     PURPOSE:    生成工资公式 和 根据公式判定是否是 日公式

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/10/31   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_RETURN_VAL VARCHAR2(1000) := '0#N';
  VAL_EMP_TYPE_NAME VARCHAR2(500) := '';
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
 BEGIN

  IF IN_ITEM_NO = '570000'THEN--基本工资
    SELECT
      CASE
        WHEN S_BASIC_SALARY_SP <> -0.01 THEN 'ngoại lệ :'||S_BASIC_SALARY_SP ||'#N'
          --职群是生产职 AND 试用天数 > 0 AND 正式天数 > 0
          --试用期基本工资标准 / 应出勤天数 * 试用天数 + 基本工资标准 / 应出勤天数 * 正式天数
        WHEN POST_FAMILY_NO = '14015815' AND PROBATION_DAYS > 0 AND REGULAR_DAYS  > 0
          THEN 'Lương thử việc:'||P_PROB_BASIC_SALARY_STD || '/ 26'
            ||' * Thử việc:'||PROBATION_DAYS||' + Lương cơ bản:'||P_BASIC_SALARY_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
          --职群是办公职 AND 试用天数 > 0 AND 正式天数 > 0
          --基本工资标准 / 应出勤天数 * 试用天数 * 试用期比例 + 基本工资标准 / 应出勤天数 * 正式天数
        WHEN POST_FAMILY_NO = '14015813' AND PROBATION_DAYS > 0 AND REGULAR_DAYS  > 0
          THEN 'Lương cơ bản:'||P_BASIC_SALARY_STD || '/ 26'
            ||' * Thử việc:'||PROBATION_DAYS||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION
            ||' + Lương cơ bản:'||P_BASIC_SALARY_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
            --职群是生产职  AND 试用天数 > 0
            --试用期基本工资标准 / 应出勤天数 * 试用天数
        WHEN POST_FAMILY_NO = '14015815' AND PROBATION_DAYS > 0
          THEN 'Lương thử việc:'||P_PROB_BASIC_SALARY_STD || '/ 26'
            ||' * Thử việc:'||PROBATION_DAYS||'#N'
            --职群是办公职  AND 试用天数 > 0
            --基本工资标准 / 应出勤天数 * 试用天数 * 试用期比例
        WHEN POST_FAMILY_NO = '14015813' AND PROBATION_DAYS > 0
          THEN 'Lương cơ bản:'||P_BASIC_SALARY_STD
            ||' / 26 * Thử việc:'||PROBATION_DAYS
            ||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||'#N'
        WHEN TO_CHAR( DATE_LEFT ,'YYYY/MM/DD' ) BETWEEN HR_START_DATE AND HR_END_DATE
          THEN  'Lương cơ bản:'||P_BASIC_SALARY_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
        ELSE P_BASIC_SALARY_STD||'#N'
          END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
   ELSIF IN_ITEM_NO = '570001'THEN--职责津贴
    SELECT
      CASE
        WHEN S_POSITION_ALLOW_SP <> -0.01 THEN 'ngoại lệ :'||S_POSITION_ALLOW_SP  ||'#N'
          --职责津贴标准 / 26 * 正式天数
        WHEN P_POSITION_ALLOWANCE_STD > 0
             THEN 'Phụ cấp chức danh:'||P_POSITION_ALLOWANCE_STD ||'/ 26 * Chính thức:'||REGULAR_DAYS ||'#N'
        ELSE '0#N'END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
   ELSIF IN_ITEM_NO = '570003'THEN--交通补助
    SELECT
      CASE
        WHEN S_TRANSPORTATION_ALLOW_SP  <> -0.01 THEN 'ngoại lệ :'||S_TRANSPORTATION_ALLOW_SP  ||'#N'
          --试用天数 > 0 AND 正式天数 > 0 AND 交通补贴标准(试用) + 交通补贴标准 > 0
          --交通补贴标准(试用) / 应出勤天数 * 试用天数 + 交通补贴标准 / 应出勤天数 * 正式天数
        WHEN PROBATION_DAYS  > 0 AND REGULAR_DAYS > 0 AND P_TRANSP_ALLOW_PROB_STD + P_TRANSPORTATION_ALLOW_STD > 0
          THEN 'Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD || '/ 26'
            ||' * Thử việc:'||PROBATION_DAYS||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
          --交通补贴标准(试用) > 0 AND 试用天数 > 0
          --交通补贴标准(试用) / 应出勤天数 * 试用天数
        WHEN P_TRANSP_ALLOW_PROB_STD > 0 AND PROBATION_DAYS > 0
          THEN 'Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD || '/ 26'
            ||' * Thử việc:'||PROBATION_DAYS||'#N'
            --交通补贴标准 > 0
            --交通补贴标准 / 应出勤天数 * 正式天数
        WHEN TO_CHAR( DATE_LEFT ,'YYYY/MM/DD' ) BETWEEN HR_START_DATE AND HR_END_DATE
          THEN 'Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
        ELSE P_TRANSPORTATION_ALLOW_STD||'#N'END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
   ELSIF IN_ITEM_NO = '570004'THEN--工龄补助
    SELECT
      CASE
        WHEN S_LONG_ATTENDANCE_ALLOW_SP <> -0.01 THEN 'ngoại lệ :'||S_LONG_ATTENDANCE_ALLOW_SP ||'#N'
          --工龄补贴标准 > 0
          --工龄补贴标准 / 应出勤天数 * 正式天数
        WHEN TO_CHAR( DATE_LEFT ,'YYYY/MM/DD' ) BETWEEN HR_START_DATE AND HR_END_DATE
          THEN 'Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD
            ||' / 26 * Chính thức:'||REGULAR_DAYS||'#N'
        ELSE P_LONG_ATTENDANCE_ALLOW_STD||'#N'END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
   ELSIF IN_ITEM_NO = '570005'THEN--满勤奖
    SELECT
      CASE
        WHEN S_FULL_ATTENDANCE_ALLOW_SP <> -0.01 THEN 'ngoại lệ :'||S_FULL_ATTENDANCE_ALLOW_SP ||'#N'
        wHEN POST_FAMILY_NO = '14015813' OR UNPAIDLEAVE_DAYS > 0 OR TO_CHAR( DATE_LEFT ,'YYYY/MM/DD' ) <= HR_END_DATE
          THEN '0#N'
          --  TO_CHAR( 入职日期 , 'YYYY/MM/DD' ) BETWEEN HR_START_DATE AND HR_END_DATE
          --满勤奖标准 / 应出勤天数 * ( 试用天数 + 正式天数 )
        WHEN TO_CHAR( DATE_STARTED ,'YYYY/MM/DD' ) BETWEEN HR_START_DATE AND HR_END_DATE
          THEN 'Phụ cấp chuyên cần:'||P_FULL_ATTENDANCE_ALLOW_STD || '/ 26'
            ||' * ( Thử việc:'||PROBATION_DAYS||' + Chính thức:'||REGULAR_DAYS||')#N'
          --满勤奖标准 > 0
          --满勤奖标准
        WHEN P_FULL_ATTENDANCE_ALLOW_STD > 0
          THEN 'Phụ cấp chuyên cần:'||P_FULL_ATTENDANCE_ALLOW_STD || '#N'
        ELSE '0#N'END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
   ELSIF IN_ITEM_NO = '570006'THEN--夜班补助
    SELECT
      CASE
        WHEN S_NIGHTSHIFT_ALLOW_SP <> -0.01 THEN 'ngoại lệ :'||S_NIGHTSHIFT_ALLOW_SP ||'#N'
          --试用期夜班次数 > 0 AND 正式夜班次数 > 0
          --( 试用期基本工资标准 + 职责津贴计算用 * 试用期比例 )  * 0.26 / 应出勤天数 * 试用期夜班次数 
          --  + ( 基本工资标准 + 职责津贴计算用 + 工龄补贴标准 ) * 0.26 / 应出勤天数 * 正式夜班次数
        WHEN PROB_NIGHT_SHIFT_COUNT > 0 AND NIGHT_SHIFT_COUNT > 0
          THEN '( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION|| ' ) * 0.26 / 26'
            ||' * ( Làm đêm kỳ thử việc:'||PROB_NIGHT_SHIFT_COUNT
            ||' + ( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD|| ' ) * 0.26 / 26'
            ||' * Làm đêm khi chính thức:'||NIGHT_SHIFT_COUNT||')#N'
          --试用期夜班次数 > 0
          --( 试用期基本工资标准 + 职责津贴计算用 * 试用期比例 ) * 0.26 / 应出勤天数 * 试用期夜班次数
        WHEN PROB_NIGHT_SHIFT_COUNT  > 0
          THEN '( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION|| ' ) * 0.26 / 26'
            ||' * ( Làm đêm kỳ thử việc:'||PROB_NIGHT_SHIFT_COUNT|| '#N'
          --正式夜班次数 > 0
          --( 基本工资标准 + 职责津贴计算用 + 工龄补贴标准 ) * 0.26 / 应出勤天数 * 正式夜班次数
        WHEN NIGHT_SHIFT_COUNT > 0
          THEN '( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD|| ' ) * 0.26 / 26'
            ||' * Làm đêm khi chính thức:'||NIGHT_SHIFT_COUNT||')#N'
        ELSE '0#N'END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570082'THEN--试用平日加班费150%
    SELECT
      CASE
        WHEN S_WORKDAYOT150_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'|| S_WORKDAYOT150_PROB_FEE   ||'#N'
          --试用平日加班150%总时数 > 0   生产职
          --试用加班小时工资 * 试用平日加班150%总时数 * 1.5
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WORKDAYOT150_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 150%:' ||PROB_WORKDAYOT150_HOURS
            ||' * 1.5#N'
          --试用平日加班150%总时数 + 平日加班150%总时数 > 0   办公职
          --(试用加班小时工资 * 试用平日加班150%总时数 + 加班小时工资 * 平日加班150%总时数)*1.5
        WHEN PROB_WORKDAYOT150_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'  * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 150%:' ||PROB_WORKDAYOT150_HOURS
            ||'* 1.5#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570070'THEN--平日加班费150%
    SELECT
      CASE
        WHEN S_WORKDAYOT150_FEE  <> -0.01 THEN 'ngoại lệ :'|| S_WORKDAYOT150_FEE  ||'#N'
          --平日加班150%总时数 > 0   生产职
          --加班小时工资 * 平日加班150%总时数 * 1.5
        WHEN POST_FAMILY_NO = '14015815' AND WORKDAYOT150_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 150%:'||WORKDAYOT150_HOURS||'* 1.5#N'
          --平日加班150%总时数 > 0   办公职
          --加班小时工资 * 平日加班150%总时数 * 1.5
        WHEN WORKDAYOT150_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 150%:'||WORKDAYOT150_HOURS||'* 1.5#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570083'THEN--试用平日加班费200%
    SELECT
      CASE
        WHEN S_WORKDAYOT200_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_WORKDAYOT200_PROB_FEE   ||'#N'
          --试用平日加班200%总时数  > 0  生产职
          --试用加班小时工资 * 试用平日加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WORKDAYOT200_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 200%:' ||PROB_WORKDAYOT200_HOURS
            ||' * 2#N'
          --试用平日加班200%总时数 > 0  办公职
          --试用加班小时工资 * 试用平日加班200%总时数 * 2
        WHEN PROB_WORKDAYOT200_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 200%:' ||PROB_WORKDAYOT200_HOURS
            ||' * 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570071'THEN--平日加班费200%
    SELECT
      CASE
        WHEN S_WORKDAYOT200_FEE  <> -0.01 THEN 'ngoại lệ :'||S_WORKDAYOT200_FEE  ||'#N'
          --平日加班200%总时数 > 0  生产职
          --加班小时工资 * 平日加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND WORKDAYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 200%:'||WORKDAYOT200_HOURS||'* 2#N'
          --平日加班200%总时数 > 0  办公职
          --加班小时工资 * 平日加班200%总时数 * 2
        WHEN WORKDAYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 200%:'||WORKDAYOT200_HOURS||'* 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570084'THEN--试用平日加班费210%
    SELECT
      CASE
        WHEN S_WORKDAYOT210_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_WORKDAYOT210_PROB_FEE   ||'#N'
          --试用平日加班210%总时数 > 0   生产职
          --试用加班小时工资 * 试用平日加班210%总时数 * 2.1
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WORKDAYOT210_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 210%:' ||PROB_WORKDAYOT210_HOURS
            ||' * 2.1#N'
          --试用平日加班210%总时数 > 0   办公职
          --试用加班小时工资 * 试用平日加班210%总时数 * 2.1
        WHEN PROB_WORKDAYOT210_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 210%:' ||PROB_WORKDAYOT210_HOURS
            ||' * 2.1#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570072'THEN--平日加班费210%
    SELECT
      CASE
        WHEN S_WORKDAYOT210_FEE  <> -0.01 THEN 'ngoại lệ :'||S_WORKDAYOT210_FEE  ||'#N'
          --平日加班210%总时数 > 0   生产职
          --加班小时工资 * 平日加班210%总时数 * 2.1
        WHEN POST_FAMILY_NO = '14015815' AND WORKDAYOT210_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 210%:'||WORKDAYOT210_HOURS||'* 2.1#N'
          --平日加班210%总时数 > 0   办公职
          --加班小时工资 * 平日加班210%总时数 * 2.1
        WHEN WORKDAYOT210_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 210%:'||WORKDAYOT210_HOURS||'* 2.1#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570085'THEN--试用周六加班费200%
    SELECT
      CASE
        WHEN S_SATURDAYOT200_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_SATURDAYOT200_PROB_FEE   ||'#N'
          --试用周末加班200%总时数 > 0  生产职
          --试用加班小时工资 * 试用周六加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND PROB_SATURDAYOT200_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||'+ Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày nghỉ hưởng lương thử việc 200%' ||PROB_SATURDAYOT200_HOURS
            ||' * 2#N'
          --试用周末加班200%总时数 > 0   办公职
          --试用加班小时工资 * 试用周六加班200%总时数 * 2
        WHEN PROB_SATURDAYOT200_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày nghỉ hưởng lương thử việc 200%' ||PROB_SATURDAYOT200_HOURS
            ||' * 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570073'THEN--周六加班费200%
    SELECT
      CASE
        WHEN S_SATURDAYOT200_FEE  <> -0.01 THEN 'ngoại lệ :'||S_SATURDAYOT200_FEE  ||'#N'
          --周末加班200%总时数 > 0  生产职
          --加班小时工资 * 周六加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND SATURDAYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày nghỉ hưởng lương 200%'||SATURDAYOT200_HOURS||'* 2#N'
          --周末加班200%总时数 > 0   办公职
          --加班小时工资 * 周六加班200%总时数 * 2
        WHEN SATURDAYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày nghỉ hưởng lương 200%'||SATURDAYOT200_HOURS||'* 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570086'THEN--试用周六加班费270%
    SELECT
      CASE
        WHEN S_SATURDAYOT270_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_SATURDAYOT270_PROB_FEE   ||'#N'
          --试用周末加班270%总时数 > 0  生产职
          --试用加班小时工资 * 试用周六加班270%总时数 * 2.7
        WHEN POST_FAMILY_NO = '14015815' AND PROB_SATURDAYOT270_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày nghỉ hưởng lương thử việc 270%' ||PROB_SATURDAYOT270_HOURS
            ||' * 2.7#N'
          --试用周末加班200%总时数 > 0   办公职
          --试用加班小时工资 * 试用周六加班270%总时数 * 2.7
        WHEN PROB_SATURDAYOT270_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày nghỉ hưởng lương thử việc 270%' ||PROB_SATURDAYOT270_HOURS
            ||' * 2.7#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570074'THEN--周六加班费270%
    SELECT
      CASE
        WHEN S_SATURDAYOT270_FEE  <> -0.01 THEN 'ngoại lệ :'||S_SATURDAYOT270_FEE  ||'#N'
          --周末加班270%总时数 > 0  生产职
          --加班小时工资 * 周六加班270%总时数 * 2.7
        WHEN POST_FAMILY_NO = '14015815' AND SATURDAYOT270_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày nghỉ hưởng lương 270%'||SATURDAYOT270_HOURS||'* 2.7#N'
          --周末加班200%总时数 > 0   办公职
          --加班小时工资 * 周六加班270%总时数 * 2.7
        WHEN SATURDAYOT270_HOURS > 0
          THEN '(( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày nghỉ hưởng lương 270%'||SATURDAYOT270_HOURS||'* 2.7#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570087'THEN--试用周末加班费200%
    SELECT
      CASE
        WHEN S_WEEKLYOT200_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_WEEKLYOT200_PROB_FEE   ||'#N'
          --试用周末加班200%总时数 > 0  生产职
          --试用加班小时工资 * 试用周末加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WEEKLYOT200_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 200%:' ||PROB_WEEKLYOT200_HOURS
            ||'* 2#N'
          --试用周末加班200%总时数 > 0   办公职
          --试用加班小时工资 * 试用周末加班200%总时数 * 2
        WHEN PROB_WEEKLYOT200_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 200%:' ||PROB_WEEKLYOT200_HOURS
            ||' * 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570076'THEN--周末加班费200%
    SELECT
      CASE
        WHEN S_WEEKLYOT200_FEE  <> -0.01 THEN 'ngoại lệ :'||S_WEEKLYOT200_FEE  ||'#N'
          --周末加班200%总时数 > 0  生产职
          --加班小时工资 * 周末加班200%总时数 * 2
        WHEN POST_FAMILY_NO = '14015815' AND WEEKLYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 200%:'||WEEKLYOT200_HOURS||'* 2#N'
          --周末加班200%总时数 > 0   办公职
          --加班小时工资 * 周末加班200%总时数 * 2
        WHEN WEEKLYOT200_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 200%:'||WEEKLYOT200_HOURS||'* 2#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570088'THEN--试用周末加班费270%
    SELECT
      CASE
        WHEN S_WEEKLYOT270_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_WEEKLYOT270_PROB_FEE   ||'#N'
          --试用周末加班270%总时数 > 0  生产职
          --试用加班小时工资 * 试用周末加班270%总时数 * 2.7
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WEEKLYOT270_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 270%:' ||PROB_WEEKLYOT270_HOURS
            ||' * 2.7#N'
          --试用周末加班270%总时数 > 0   办公职
          --试用加班小时工资 * 试用周末加班270%总时数 * 2.7
        WHEN PROB_WEEKLYOT270_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 270%:' ||PROB_WEEKLYOT270_HOURS
            ||' * 2.7#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570077'THEN--周末加班费270%
    SELECT
      CASE
        WHEN S_WEEKLYOT270_FEE  <> -0.01 THEN 'ngoại lệ :'||S_WEEKLYOT270_FEE  ||'#N'
          --周末加班270%总时数 > 0  生产职
          --加班小时工资 * 周末加班270%总时数 * 2.7
        WHEN POST_FAMILY_NO = '14015815' AND WEEKLYOT270_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 270%:'||WEEKLYOT270_HOURS||'* 2.7#N'
          --周末加班270%总时数 > 0   办公职
          --加班小时工资 * 周末加班270%总时数 * 2.7
        WHEN WEEKLYOT270_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 270%:'||WEEKLYOT270_HOURS||'* 2.7#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570089'THEN--试用节日加班费300%
    SELECT
      CASE
        WHEN S_HOLIDAYOT300_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_HOLIDAYOT300_PROB_FEE   ||'#N'
          --试用节日加班300%总时数 > 0  生产职
          --试用加班小时工资 * 试用节日加班300%总时数 * 3
        WHEN POST_FAMILY_NO = '14015815' AND PROB_HOLIDAYOT300_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 300%:' ||PROB_HOLIDAYOT300_HOURS
            ||' * 3#N'
          --试用节日加班300%总时数 > 0    办公职
          --试用加班小时工资 * 试用节日加班300%总时数 * 3
        WHEN PROB_HOLIDAYOT300_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 300%:' ||PROB_HOLIDAYOT300_HOURS
            ||' * 3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570078'THEN--节日加班费300%
    SELECT
      CASE
        WHEN S_HOLIDAYOT300_FEE  <> -0.01 THEN 'ngoại lệ :'||S_HOLIDAYOT300_FEE  ||'#N'
          --节日加班300%总时数 > 0  生产职
          --加班小时工资 * 节日加班300%总时数 * 3
        WHEN POST_FAMILY_NO = '14015815' AND HOLIDAYOT300_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 300%:'||HOLIDAYOT300_HOURS||'* 3#N'
          --节日加班300%总时数 > 0    办公职
          --加班小时工资 * 节日加班300%总时数 * 3
        WHEN HOLIDAYOT300_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 300%:'||HOLIDAYOT300_HOURS||'* 3#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570090'THEN--试用节日加班费390%
    SELECT
      CASE
        WHEN S_HOLIDAYOT390_PROB_FEE   <> -0.01 THEN 'ngoại lệ :'||S_HOLIDAYOT390_PROB_FEE   ||'#N'
          --试用节日加班390%总时数 > 0 生产职
          --试用加班小时工资 * 试用节日加班390%总时数 * 3.9
        WHEN POST_FAMILY_NO = '14015815' AND PROB_HOLIDAYOT390_HOURS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 390%:' ||PROB_HOLIDAYOT390_HOURS
            ||' * 3.9#N'
          --试用节日加班390%总时数 > 0  办公职
          --试用加班小时工资 * 试用节日加班390%总时数 * 3.9
        WHEN PROB_HOLIDAYOT390_HOURS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 390%:' ||PROB_HOLIDAYOT390_HOURS
            ||' * 3.9#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570079'THEN--节日加班费390%
    SELECT
      CASE
        WHEN S_HOLIDAYOT390_FEE  <> -0.01 THEN 'ngoại lệ :'||S_HOLIDAYOT390_FEE  ||'#N'
          --节日加班390%总时数 > 0 生产职
          --加班小时工资 * 节日加班390%总时数 * 3.9
        WHEN POST_FAMILY_NO = '14015815' AND HOLIDAYOT390_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 390%:'||HOLIDAYOT390_HOURS||'* 3.9#N'
          --节日加班390%总时数 > 0  办公职
          --加班小时工资 * 节日加班390%总时数 * 3.9
        WHEN HOLIDAYOT390_HOURS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 390%:'||HOLIDAYOT390_HOURS||'* 3.9#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570080'THEN--加班免税项目
    SELECT
      CASE
        WHEN S_OT_SALARY_NOT_PIT  <> -0.01 THEN 'ngoại lệ :'||S_OT_SALARY_NOT_PIT  ||'#N'
          --加班小时工资 * 30 * 0.5
        WHEN PROB_WORKDAYOT150_HOURS + WORKDAYOT150_HOURS + PROB_WORKDAYOT200_HOURS + WORKDAYOT200_HOURS + PROB_WORKDAYOT210_HOURS + WORKDAYOT210_HOURS + PROB_WEEKLYOT200_HOURS + WEEKLYOT200_HOURS + PROB_WEEKLYOT270_HOURS + WEEKLYOT270_HOURS + PROB_HOLIDAYOT300_HOURS + HOLIDAYOT300_HOURS + PROB_HOLIDAYOT390_HOURS + HOLIDAYOT390_HOURS > 30
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * 30#N'
        WHEN POST_FAMILY_NO = '14015815' AND PROB_WORKDAYOT150_HOURS + WORKDAYOT150_HOURS + PROB_WORKDAYOT200_HOURS + WORKDAYOT200_HOURS + PROB_WORKDAYOT210_HOURS + WORKDAYOT210_HOURS + PROB_WEEKLYOT200_HOURS + WEEKLYOT200_HOURS + PROB_WEEKLYOT270_HOURS + WEEKLYOT270_HOURS + PROB_HOLIDAYOT300_HOURS + HOLIDAYOT300_HOURS + PROB_HOLIDAYOT390_HOURS + HOLIDAYOT390_HOURS BETWEEN 0.5 AND 30
          THEN 
            CASE WHEN PROB_WORKDAYOT150_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 150%:' ||PROB_WORKDAYOT150_HOURS
            ||' * 0.5 + ' END ||
            CASE WHEN PROB_WORKDAYOT200_HOURS + PROB_WEEKLYOT200_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' * ( OT ngày thường 200%:'||WORKDAYOT200_HOURS||' + OT cuối tuần kỳ thử việc 200%:' ||PROB_WEEKLYOT200_HOURS
            ||') + 'END ||
            CASE WHEN PROB_WORKDAYOT210_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 210%:' ||PROB_WORKDAYOT210_HOURS
            ||' * 1.1 + 'END ||
            CASE WHEN PROB_WEEKLYOT270_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 270%:' ||PROB_WEEKLYOT270_HOURS
            ||' * 1.7 + 'END ||
            CASE WHEN PROB_HOLIDAYOT300_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 300%:' ||PROB_HOLIDAYOT300_HOURS
            ||' * 2 + 'END ||
            CASE WHEN PROB_HOLIDAYOT390_HOURS > 0 THEN
              ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD||' ) / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 390%:' ||PROB_HOLIDAYOT390_HOURS
            ||' * 2.9 + 'END ||
            CASE WHEN WORKDAYOT150_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 150%:'||WORKDAYOT150_HOURS||' * 0.5 + 'END ||
            CASE WHEN WORKDAYOT200_HOURS + WEEKLYOT200_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * ( OT ngày thường 200%:'||WORKDAYOT200_HOURS||' + OT cuối tuần 200%:'||WEEKLYOT200_HOURS||') + 'END ||
            CASE WHEN WORKDAYOT210_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 210%:'||WORKDAYOT210_HOURS||' * 1.1 + 'END ||
            CASE WHEN WEEKLYOT270_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 270%:'||WEEKLYOT270_HOURS||' * 1.7 + 'END ||
            CASE WHEN HOLIDAYOT300_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 300%:'||HOLIDAYOT300_HOURS||' * 2 + 'END ||
            CASE WHEN HOLIDAYOT390_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
            ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 390%:'||HOLIDAYOT390_HOURS||' * 2.9 + ' 
            END || '#N'
        WHEN PROB_WORKDAYOT150_HOURS + WORKDAYOT150_HOURS + PROB_WORKDAYOT200_HOURS + WORKDAYOT200_HOURS + PROB_WORKDAYOT210_HOURS + WORKDAYOT210_HOURS + PROB_WEEKLYOT200_HOURS + WEEKLYOT200_HOURS + PROB_WEEKLYOT270_HOURS + WEEKLYOT270_HOURS + PROB_HOLIDAYOT300_HOURS + HOLIDAYOT300_HOURS + PROB_HOLIDAYOT390_HOURS + HOLIDAYOT390_HOURS BETWEEN 0.5 AND 30
          THEN 
            CASE WHEN PROB_WORKDAYOT150_HOURS > 0 THEN
             '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 150%:' ||PROB_WORKDAYOT150_HOURS
            ||' * 0.5 + 'END ||
            CASE WHEN PROB_WORKDAYOT200_HOURS + PROB_WEEKLYOT200_HOURS > 0 THEN
             '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' * ( OT ngày thường 200%:'||WORKDAYOT200_HOURS||' + OT cuối tuần kỳ thử việc 200%:' ||PROB_WEEKLYOT200_HOURS
            ||') + 'END ||
            CASE WHEN PROB_WORKDAYOT210_HOURS > 0 THEN
              '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày thường kỳ thử việc 210%:' ||PROB_WORKDAYOT210_HOURS
            ||' * 1.1 + 'END ||
            CASE WHEN PROB_WEEKLYOT270_HOURS > 0 THEN
              '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT cuối tuần kỳ thử việc 270%:' ||PROB_WEEKLYOT270_HOURS
            ||' * 1.7 + 'END ||
            CASE WHEN PROB_HOLIDAYOT300_HOURS > 0 THEN
              '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 300%:' ||PROB_HOLIDAYOT300_HOURS
            ||' * 2 + 'END ||
            CASE WHEN PROB_HOLIDAYOT390_HOURS > 0 THEN
              '( Lương cơ bản:'||P_BASIC_SALARY_STD||' * Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 / 8 )'
            ||'Lương OT kỳ thử việc:'||PROB_OT_HOUR_SALARY|| ' *  OT ngày lễ kỳ thử việc 390%:' ||PROB_HOLIDAYOT390_HOURS
            ||' * 2.9 + 'END ||
            CASE WHEN WORKDAYOT150_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 150%:'||WORKDAYOT150_HOURS||' * 0.5 + 'END ||
            CASE WHEN WORKDAYOT200_HOURS + WEEKLYOT200_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * ( OT ngày thường 200%:'||WORKDAYOT200_HOURS||' + OT cuối tuần 200%:'||WEEKLYOT200_HOURS||') + 'END ||
            CASE WHEN WORKDAYOT210_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày thường 210%:'||WORKDAYOT210_HOURS||' * 1.1 + 'END ||
            CASE WHEN WEEKLYOT270_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT cuối tuần 270%:'||WEEKLYOT270_HOURS||' * 1.7 + 'END ||
            CASE WHEN HOLIDAYOT300_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 300%:'||HOLIDAYOT300_HOURS||' * 2 + 'END ||
            CASE WHEN HOLIDAYOT390_HOURS > 0 THEN
             ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL||' ) / 26 / 8 )'
            || ' Lương OT:'||OT_HOUR_SALARY||' * OT ngày lễ 390%:'||HOLIDAYOT390_HOURS||' * 2.9 + ' 
            END  || '#N'
        ELSE '0#N'END
          INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570091'THEN--试用事假扣除
    SELECT
      CASE
        WHEN P_PERSONALLEAVE_DE_PROB_SP  <> -0.01  THEN 'ngoại lệ :'||P_PERSONALLEAVE_DE_PROB_SP ||'#N'
          --试用事假天数 > 0   生产职
          --试用扣款日工资 * 试用事假天数
        WHEN POST_FAMILY_NO = '14015815' AND PROB_PERSONALLEAVE_DAYS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD
          ||' ) / 26 ) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * Nghỉ việc riêng kỳ thử việc:'||PROB_PERSONALLEAVE_DAYS
          ||'#N'
        WHEN PROB_PERSONALLEAVE_DAYS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 ) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * Nghỉ việc riêng kỳ thử việc:'||PROB_PERSONALLEAVE_DAYS
          ||' #N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570043'THEN--事假扣除
    SELECT
      CASE
        WHEN P_PERSONALLEAVE_DEDUCT_SP <> -0.01  THEN 'ngoại lệ :'||P_PERSONALLEAVE_DEDUCT_SP||'#N'
          --事假天数 > 0   生产职
          --扣款日工资 * 事假天数
        WHEN POST_FAMILY_NO = '14015815' AND PERSONALLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
          ||' ) / 26 ) '
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ việc riêng:'||PERSONALLEAVE_DAYS||'#N'
        WHEN PERSONALLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' ) / 26) '
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ việc riêng:'||PERSONALLEAVE_DAYS||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570092'THEN--试用病假扣除
    SELECT
      CASE
        WHEN P_SICKLEAVE_DE_PROB_SP  <> -0.01  THEN 'ngoại lệ :'||P_SICKLEAVE_DE_PROB_SP ||'#N'
          --试用一般病假天数 + 试用孩子病假天数 + 试用长期病假天数 > 0
          --试用扣款日工资 * ( 试用一般病假天数 + 试用孩子病假天数 + 试用长期病假天数 )
        WHEN POST_FAMILY_NO = '14015815' AND PROB_SICKLEAVE_DAYS + PROB_CHILD_SICKLEAVE_DAYS + PROB_LONG_SICKLEAVE_DAYS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD
          ||' ) / 26) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * ( Nghỉ ốm thường kỳ thử việc:'||PROB_SICKLEAVE_DAYS
          ||' + Nghỉ con ốm kỳ thử việc:'||PROB_CHILD_SICKLEAVE_DAYS||' + Nghỉ ốm dài ngày kỳ thử việc:'||PROB_LONG_SICKLEAVE_DAYS
          ||' )#N'
        WHEN PROB_SICKLEAVE_DAYS + PROB_CHILD_SICKLEAVE_DAYS + PROB_LONG_SICKLEAVE_DAYS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 ) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * ( Nghỉ ốm thường kỳ thử việc:'||PROB_SICKLEAVE_DAYS
          ||' + Nghỉ con ốm kỳ thử việc:'||PROB_CHILD_SICKLEAVE_DAYS||' + Nghỉ ốm dài ngày kỳ thử việc:'||PROB_LONG_SICKLEAVE_DAYS
          ||' ) #N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570044'THEN--病假扣除
    SELECT
      CASE
        WHEN P_SICKLEAVE_DEDUCT_SP <> -0.01  THEN 'ngoại lệ :'||P_SICKLEAVE_DEDUCT_SP||'#N'
          --一般病假天数 + 孩子病假天数 + 长期病假天数 > 0
          --扣款日工资 * ( 一般病假天数 + 孩子病假天数 + 长期病假天数 )
        WHEN POST_FAMILY_NO = '14015815' AND SICKLEAVE_DAYS + CHILD_SICKLEAVE_DAYS + LONG_SICKLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
          ||' ) / 26 ) '
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * ( Nghỉ ốm thường:'||SICKLEAVE_DAYS
          ||' + Nghỉ con ốm:'||CHILD_SICKLEAVE_DAYS||' + Nghỉ ốm dài ngày:'||LONG_SICKLEAVE_DAYS
          ||')#N'
        WHEN SICKLEAVE_DAYS + CHILD_SICKLEAVE_DAYS + LONG_SICKLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' ) / 26 )'
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * ( Nghỉ ốm thường:'||SICKLEAVE_DAYS
          ||' + Nghỉ con ốm:'||CHILD_SICKLEAVE_DAYS||' + Nghỉ ốm dài ngày:'||LONG_SICKLEAVE_DAYS||')#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570045'THEN--产假扣除
    SELECT
      CASE
        WHEN P_MATERNITYLEAVE_DEDUCT_SP  <> -0.01  THEN 'ngoại lệ :'||P_MATERNITYLEAVE_DEDUCT_SP||'#N'
          --产假天数 > 0
          --扣款日工资 * 产假天数
        WHEN POST_FAMILY_NO = '14015815' AND MATERNITYLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
          ||' ) / 26 '
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ thai sản:'||MATERNITYLEAVE_DAYS||')#N'
        WHEN MATERNITYLEAVE_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' ) / 26 '
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ thai sản:'||MATERNITYLEAVE_DAYS||')#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570093'THEN--试用旷工扣除
    SELECT
      CASE
        WHEN P_ABSENT_DE_PROB_SP   <> -0.01  THEN 'ngoại lệ :'||P_ABSENT_DE_PROB_SP ||'#N'
          --  试用旷工天数 > 0
          --  试用扣款日工资 * 试用旷工天数
        WHEN POST_FAMILY_NO = '14015815' AND PROB_ABSENTEEISM_DAYS > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD
          ||' ) / 26 )'
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * Nghỉ không phép kỳ thử việc:'||PROB_ABSENTEEISM_DAYS
          ||' #N'
        WHEN PROB_ABSENTEEISM_DAYS > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 ) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||' * Nghỉ không phép kỳ thử việc:'||PROB_ABSENTEEISM_DAYS
          ||' #N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570046'THEN--旷工扣除
    SELECT
      CASE
        WHEN P_ABSENT_DEDUCT_SP  <> -0.01  THEN 'ngoại lệ :'||P_ABSENT_DEDUCT_SP||'#N'
          --  旷工天数 > 0
          --  扣款日工资 * 旷工天数
        WHEN POST_FAMILY_NO = '14015815' AND ABSENTEEISM_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
          ||' ) / 26 )'
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ không phép:'||ABSENTEEISM_DAYS||'#N'
        WHEN ABSENTEEISM_DAYS > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' ) / 26 )'
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||' * Nghỉ không phép:'||ABSENTEEISM_DAYS||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570094'THEN--试用迟到早退扣款
    SELECT
      CASE
        WHEN P_LATEEARLY_DE_PROB_SP  <> -0.01  THEN 'ngoại lệ :'||P_LATEEARLY_DE_PROB_SP ||'#N'
          --  试用迟到分钟数 + 试用早退分钟数 > 0
          --试用扣款日工资 / 8 / 60 * ( 试用迟到分钟数 + 试用早退分钟数 )
        WHEN POST_FAMILY_NO = '14015815' AND PROB_LATE_ARRIVE_MINUTES + PROB_EARLY_LEAVE_MINUTES > 0
          THEN ' (( Lương thử việc:'||P_PROB_BASIC_SALARY_STD||' + Hỗ trợ xăng xe (thử việc):'||P_TRANSP_ALLOW_PROB_STD
          ||' ) / 26 )'
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||'/ 8 / 60 * ( Đến muộn kỳ thử việc:'||PROB_LATE_ARRIVE_MINUTES ||' + Về sớm kỳ thử việc:'||PROB_EARLY_LEAVE_MINUTES
          ||' )#N'
        WHEN PROB_LATE_ARRIVE_MINUTES + PROB_EARLY_LEAVE_MINUTES > 0
          THEN ' ( Lương cơ bản:'||P_BASIC_SALARY_STD||'* Tỷ lệ kỳ thử việc:'||P_PROBATION_PROPORTION||' / 26 ) '
          ||' Prob_Leave_Days_Salary:'||PROB_LEAVE_DAYS_SALARY||'/8/60 * ( Đến muộn kỳ thử việc:'||PROB_LATE_ARRIVE_MINUTES||' + Về sớm kỳ thử việc:'||PROB_EARLY_LEAVE_MINUTES
          ||' )#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570047'THEN--迟到早退扣款
    SELECT
      CASE
        WHEN P_LATEEARLY_DEDUCT_SP <> -0.01  THEN 'ngoại lệ :'||P_LATEEARLY_DEDUCT_SP||'#N'
          --  迟到分钟数 + 早退分钟数 > 0
          --扣款日工资 / 8 / 60 * ( 迟到分钟数 + 早退分钟数 )
        WHEN POST_FAMILY_NO = '14015815' AND LATE_ARRIVE_MINUTES + EARLY_LEAVE_MINUTES > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' + Phụ cấp thâm niên:'||P_LONG_ATTENDANCE_ALLOW_STD||' + Hỗ trợ xăng xe:'||P_TRANSPORTATION_ALLOW_STD
          ||' ) / 26 )'
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||'/ 8 / 60 * ( Đến muộn:'||LATE_ARRIVE_MINUTES||' + Số phút về sớm:'||EARLY_LEAVE_MINUTES||')#N'
        WHEN LATE_ARRIVE_MINUTES + EARLY_LEAVE_MINUTES > 0
          THEN ' (( Lương cơ bản:'||P_BASIC_SALARY_STD||' + Tính phụ cấp chức danh:'||POSITIONALLOW_CAL
          ||' ) / 26 )'
          ||' Leave_Days_Salary:'||LEAVE_DAYS_SALARY||'/ 8 / 60 * ( Đến muộn:'||LATE_ARRIVE_MINUTES||' + Số phút về sớm:'||EARLY_LEAVE_MINUTES||')#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570057'THEN--社会保险（个人）
    SELECT
      CASE
        WHEN S_SOCIAL_INS_SPE_P <> -0.01  THEN 'ngoại lệ :'||S_SOCIAL_INS_SPE_P||'#N'
          --产假天数 < 14 and 社保基数 >= 社保基数上限
          --社保基数上限 * 社保比例（个人） + 社保（个人）补缴 - 社保（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE >= P_SOCIAL_INS_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHXH:'||P_SOCIAL_INS_BASEMAX
            ||' * Tỷ lệ trích đóng BHXH (cá nhân):0'||P_SOCIAL_INS_RP
            ||' + Truy thu BHXH (cá nhân):'||P_SOCIAL_INS_SP
            ||' - Social_Ins_Return_P:'||P_SOCIAL_INS_RTN_P||'#N'
          --产假天数 < 14 and 社保基数 < 社保基数上限
          --社保基数 * 社保比例（个人） + 社保（个人）补缴 - 社保（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE < P_SOCIAL_INS_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHXH (cá nhân):0'||P_SOCIAL_INS_RP
            ||' + Truy thu BHXH (cá nhân):'||P_SOCIAL_INS_SP
            ||' - Social_Ins_Return_P:'||P_SOCIAL_INS_RTN_P||'#N'
        ELSE '0#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570058'THEN--医疗保险（个人）
    SELECT
      CASE
        WHEN S_MEDICAL_INS_SPE_P <> -0.01  THEN 'ngoại lệ :'||S_MEDICAL_INS_SPE_P||'#N'
          --产假天数 < 14 and 社保基数 >= 医疗基数上限
          --医疗基数上限 * 医疗比例（个人） + 医疗（个人）补缴 - 医疗（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE >= P_MEDICAL_INS_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHYT:'||P_MEDICAL_INS_BASEMAX
            ||' * Tỷ lệ trích đóng BHYT (cá nhân):0'||P_MEDICAL_INS_RP
            ||' + Truy thu BHYT (cá nhân):'||P_MEDICAL_INS_SP
            ||' - Medical_Ins_Return_P:'||P_MEDICAL_INS_RTN_P||'#N'
          --产假天数 < 14 and 社保基数 < 医疗基数上限
          --社保基数 * 医疗比例（个人） + 医疗（个人）补缴 - 医疗（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE < P_MEDICAL_INS_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHYT (cá nhân):0'||P_MEDICAL_INS_RP
            ||' + Truy thu BHYT (cá nhân):'||P_MEDICAL_INS_SP
            ||' - Medical_Ins_Return_P:'||P_MEDICAL_INS_RTN_P||'#N'
        ELSE '0#N' END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570059'THEN--失业保险（个人）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_INS_SPE_P <> -0.01  THEN 'ngoại lệ :'||S_UNEMPLOYMENT_INS_SPE_P||'#N'
          --产假天数 < 14 AND 社保基数 >= 失业基数上限
          --失业基数上限 * 失业比例（个人） + 失业（个人）补缴 - 失业（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE >= P_UNEMPLOYMENT_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHTN:'||P_UNEMPLOYMENT_BASEMAX
            ||' * Tỷ lệ trích đóng BHTN (cá nhân):0'||P_UNEMPLOYMENT_INS_RP
            ||' + Truy thu BHTN (cá nhân):'||P_UNEMPLOYMENT_INS_SP
            ||' - Unemployment_Ins_Return_P:'||P_UNEMPLOYMENT_INS_RTN_P||'#N'
          --产假天数 < 14 AND 社保基数 < 失业基数上限
          --社保基数 * 失业比例（个人） + 失业（个人）补缴 - 失业（个人）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE < P_UNEMPLOYMENT_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHTN (cá nhân):0'||P_UNEMPLOYMENT_INS_RP
            ||' + Truy thu BHTN (cá nhân):'||P_UNEMPLOYMENT_INS_SP
            ||' - Unemployment_Ins_Return_P:'||P_UNEMPLOYMENT_INS_RTN_P||'#N'
        ELSE '0#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570061'THEN--社会保险（公司）
    SELECT
      CASE
        WHEN S_SOCIAL_INS_SPE_P <> -0.01  THEN 'ngoại lệ :'||S_SOCIAL_INS_SPE_P||'#N'
          --产假天数 < 14 and 社保基数 >= 社保基数上限
          --社保基数上限 * 社保比例（公司） + 社保（公司）补缴 - 社保（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE >= P_SOCIAL_INS_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHXH:'||P_SOCIAL_INS_BASEMAX
            ||' * Tỷ lệ trích đóng BHXH (công ty):0'||P_SOCIAL_INS_RC
            ||' + Truy thu BHXH (công ty):'||P_SOCIAL_INS_SC
            ||' - Social_Ins_Return_C:'||P_SOCIAL_INS_RTN_C||'#N'
          --产假天数 < 14 and 社保基数 < 社保基数上限
          --社保基数 * 社保比例（公司） + 社保（公司）补缴 - 社保（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE < P_SOCIAL_INS_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHXH (công ty):0'||P_SOCIAL_INS_RC
            ||' + Truy thu BHXH (công ty):'||P_SOCIAL_INS_SC
            ||' - Social_Ins_Return_C:'||P_SOCIAL_INS_RTN_C||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570081'THEN--行业病保险（公司）
    SELECT
      CASE
        WHEN S_SOCIAL_SICK_INS_SPE_C  <> -0.01  THEN 'ngoại lệ :'||S_SOCIAL_SICK_INS_SPE_C ||'#N'
          --产假天数 < 14 and 社保基数 >= 社保基数上限
          --社保基数上限 * 行业病比例（公司） + 行业病（公司）补缴 - 行业病（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE >= P_SOCIAL_INS_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHXH:'||P_SOCIAL_INS_BASEMAX
            ||' * Tỷ lệ trích đóng BH TNLĐ-BNN (công ty):0'||P_SOCIAL_SICK_INS_RC
            ||' + Truy thu BH TNLĐ-BNN (công ty):'||P_SOCIAL_SICK_INS_SC
            ||' - Social_Sick_Ins_Return_C:'||P_SOCIAL_SICK_INS_RTN_C||'#N'
          --产假天数 < 14 and 社保基数 < 社保基数上限
          --社保基数 * 行业病比例（公司） + 行业病（公司）补缴 - 行业病（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE < P_SOCIAL_INS_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BH TNLĐ-BNN (công ty):0'||P_SOCIAL_SICK_INS_RC
            ||' + Truy thu BH TNLĐ-BNN (công ty):'||P_SOCIAL_SICK_INS_SC
            ||' - Social_Sick_Ins_Return_C:'||P_SOCIAL_SICK_INS_RTN_C||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570062'THEN--医疗保险（公司）
    SELECT
      CASE
        WHEN S_MEDICAL_INS_SPE_C <> -0.01  THEN 'ngoại lệ :'||S_MEDICAL_INS_SPE_C||'#N'
          --产假天数 < 14 and 社保基数 >= 医疗基数上限
          --医疗基数上限 * 医疗比例（公司） + 医疗（公司）补缴 - 医疗（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE >= P_MEDICAL_INS_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHYT:'||P_MEDICAL_INS_BASEMAX
            ||' * Tỷ lệ trích đóng BHYT (công ty):0'||P_MEDICAL_INS_RC
            ||' + Truy thu BHYT (công ty):'||P_MEDICAL_INS_SC
            ||' - Medical_Ins_Return_C:'||P_MEDICAL_INS_RTN_C||'#N'
          --产假天数 < 14 and 社保基数 < 医疗基数上限
          --社保基数 * 医疗比例（公司） + 医疗（公司）补缴 - 医疗（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 and INSURANCE_BASE < P_MEDICAL_INS_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHYT (công ty):0'||P_MEDICAL_INS_RC
            ||' + Truy thu BHYT (công ty):'||P_MEDICAL_INS_SC
            ||' - Medical_Ins_Return_C:'||P_MEDICAL_INS_RTN_C||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570063'THEN--失业保险（公司）
    SELECT
      CASE
        WHEN S_UNEMPLOYMENT_INS_SPE_C <> -0.01  THEN 'ngoại lệ :'||S_UNEMPLOYMENT_INS_SPE_C||'#N'
          --产假天数 < 14 AND 社保基数 >= 失业基数上限
          --失业基数上限 * 失业比例（公司） + 失业（公司）补缴 - 失业（公司）补扣
          --P_UNEMPLOYMENT_BASEMAX * P_UNEMPLOYMENT_INS_RC + P_UNEMPLOYMENT_INS_SC - P_UNEMPLOYMENT_INS_RTN_C
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE >= P_UNEMPLOYMENT_BASEMAX
          THEN ' Mức lương cao nhất tham gia BHTN:'||P_UNEMPLOYMENT_BASEMAX
            ||' * Tỷ lệ trích đóng BHTN (công ty):0'||P_UNEMPLOYMENT_INS_RC
            ||' + Truy thu BHTN (công ty):'||P_UNEMPLOYMENT_INS_SC
            ||' - Unemployment_Ins_Return_C:'||P_UNEMPLOYMENT_INS_RTN_C||'#N'
          --产假天数 < 14 AND 社保基数 < 失业基数上限
          --社保基数 * 失业比例（公司） + 失业（公司）补缴 - 失业（公司）补扣
        WHEN MATERNITYLEAVE_DAYS < 14 AND INSURANCE_BASE < P_UNEMPLOYMENT_BASEMAX
          THEN ' Mức đóng BH:'||INSURANCE_BASE
            ||' * Tỷ lệ trích đóng BHTN (công ty):0'||P_UNEMPLOYMENT_INS_RC
            ||' + Truy thu BHTN (công ty):'||P_UNEMPLOYMENT_INS_SC
            ||' - Unemployment_Ins_Return_C:'||P_UNEMPLOYMENT_INS_RTN_C||'#N'
         END INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND PST.PERSON_ID = IN_PERSON_ID;
  ELSIF IN_ITEM_NO = '570051'THEN--个人所得税
    SELECT
      CASE
        WHEN P_PERSONAL_TAX_SP <> -0.01 THEN 'ngoại lệ :'||P_PERSONAL_TAX_SP||'#N'
          --应纳税所得额 > 0
          --应纳税所得额 * 个税税率 - 速算扣除数
        WHEN TAXABLE_INCOME > 0
          THEN ' Thu nhập tính thuế:'||TAXABLE_INCOME||' * Thuế suất:0'||PT_TAX_RATE||' - Số tiền trừ nhanh:'||QUICK_DEDUCTION_TAX||'#N'
        ELSE '0#N'END
      INTO VAR_RETURN_VAL
      FROM PA_SUMMARY_HTSV PST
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

