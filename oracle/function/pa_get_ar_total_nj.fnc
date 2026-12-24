CREATE OR REPLACE FUNCTION PA_GET_AR_TOTAL_NJ(in_ar_start_date VARCHAR2,
                                              in_ar_end_date   VARCHAR2,
                                              in_pay_no        VARCHAR2,
                                              in_empid         VARCHAR2,
                                              in_cpny_id       varchar2)
  RETURN NUMBER IS
  var_temp     NUMBER := 0;
  var_shij     NUMBER := 0;
  var_sick     NUMBER := 0;
  var_kuangg   NUMBER := 0;
  var_chengjie NUMBER := 0;
  var_chanjia  NUMBER := 0;

  /******************************************************************************
     NAME:       PA_GET_AR_TOTAL_NJ
     PURPOSE:    查员工一年内的事假累计是否超过15天，病假天数超过30天
  
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        11/11/2016  wl              1. Created this function.
  
     NOTES:
  ******************************************************************************/
BEGIN

  BEGIN
  
    SELECT SUM(TOTAL_PERSONAL_LEAVE)
      INTO var_shij
      FROM AR_SUMMARY_SPC_NJ
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD')
       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD');
  
    SELECT SUM(TOTAL_SICK_HOURS) + SUM(TINGXINLIUZHI_DAYS) * 8
      INTO var_sick
      FROM AR_SUMMARY_SPC_NJ
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD')
       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD');
  
    SELECT SUM(ABSENTEEISM_HOURS_TOTAL)
      INTO var_kuangg
      FROM AR_SUMMARY_SPC_NJ
     WHERE EMPID = in_empid
       AND TO_DATE(AR_START_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD')
       AND TO_DATE(AR_END_DATE, 'YYYY/MM/DD') BETWEEN
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '01/01', 'YYYY/MM/DD') AND
           TO_DATE(SUBSTR(AR_END_DATE, 0, 4) || '12/31', 'YYYY/MM/DD');
  
    SELECT COUNT(*)
      INTO var_chengjie
      FROM HR_EMPLOYEE HE, HR_PUNISHMENT HP
     WHERE HE.PERSON_ID = HP.PERSON_ID
       AND CPNY_ID = 'SPC_NJ'
       AND HE.EMPID = in_empid
       AND HP.PUNISH_DATE BETWEEN
           ADD_MONTHS(TO_DATE(in_ar_start_date, 'YYYY/MM/DD'), -6) AND
           TO_DATE(in_ar_end_date, 'YYYY/MM/DD');
  
    SELECT COUNT(*)
      INTO var_chanjia
      FROM HR_EMPLOYEE HE, ESS_LEAVE_APPLY_TB ELAT
     WHERE HE.CPNY_ID = 'SPC_NJ'
       AND HE.EMPID = in_empid
       AND HE.PERSON_ID = ELAT.PERSON_ID
       AND ELAT.LEAVE_TYPE_NO = '27'
       AND (SELECT PPS.PAY_DATE
              FROM PA_PAY_SCHEDULE PPS
             WHERE PPS.CPNY_ID = 'SPC_NJ'
               AND PPS.PAY_SCHEDULE_NO = in_pay_no) BETWEEN
           ELAT.LEAVE_FROM_TIME AND ELAT.LEAVE_TO_TIME;
  
  EXCEPTION
    WHEN no_data_found THEN
      var_shij     := 0;
      var_sick     := 0;
      var_kuangg   := 0;
      var_chengjie := 0;
      var_chanjia  := 0;
  END;

  IF var_shij > 120 THEN
    var_temp := 1;
  END IF;
  IF var_sick > 240 THEN
    var_temp := 1;
  END IF;
  IF var_kuangg > 24 THEN
    var_temp := 1;
  END IF;
  IF var_chengjie > 2 THEN
    var_temp := 1;
  END IF;
  IF var_chanjia > 0 THEN
    var_temp := 1;
  END IF;
  RETURN var_temp;
END PA_GET_AR_TOTAL_NJ;
/

