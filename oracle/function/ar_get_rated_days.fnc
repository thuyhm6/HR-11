CREATE OR REPLACE FUNCTION AR_GET_RATED_DAYS(IN_AR_START_DATE VARCHAR2,
                                             IN_AR_END_DATE   VARCHAR2,
                                             IN_EMPID         VARCHAR2,
                                             IN_CPNYID        VARCHAR2)
  RETURN NUMBER IS
  VAR_WORK_DYAS NUMBER := 0;
  VAR_STARTDAY  DATE;
  VAR_ENDDAY    DATE;
  VAR_STARTDAY1 DATE;
  VAR_ENDDAY1   DATE;
  /******************************************************************************
     NAME:       AR_GET_RATED_DAYS
     PURPOSE:    取得公司日历天数,统计一个月额定工时
  
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        10/11/2016  wl               1. Created this function.
  
     NOTES:
  ******************************************************************************/
BEGIN

  -- var_startday := GET_AR_START_DATE(in_ar_month_str,in_cpny_id,'' ) ;
  --    var_endday   := GET_AR_END_DATE(in_ar_month_str,in_cpny_id,'' ) ;

  --spc没有考勤月了，改为 考勤开始日期和考勤结束日期了，20160804
  VAR_STARTDAY := to_date(in_ar_start_date, 'yyyy/mm/dd');
  VAR_ENDDAY   := to_date(in_ar_end_date, 'yyyy/mm/dd');

  BEGIN
    SELECT NVL(HE.DATE_STARTED, TO_DATE('9999/12/01', 'YYYY/MM/DD')),
           NVL(DECODE(IN_CPNYID, 'SPC_SH', HE.DATE_LEFT - 1, HE.DATE_LEFT),
               TO_DATE('9999/12/01', 'YYYY/MM/DD'))
      INTO VAR_STARTDAY1, VAR_ENDDAY1
      FROM HR_EMPLOYEE HE
     WHERE HE.CPNY_ID = IN_CPNYID
       AND EMPID = IN_EMPID;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_STARTDAY1 := SYSDATE;
      VAR_ENDDAY1   := SYSDATE;
  END;

  BEGIN
    SELECT COUNT(*) * 8
      INTO VAR_WORK_DYAS
      FROM AR_CALENDER
     WHERE CPNY_ID = IN_CPNYID
       AND TO_DATE(DDATE_STR, 'YYYY/MM/DD') BETWEEN
           greatest(VAR_STARTDAY, VAR_STARTDAY1) AND
           least(VAR_ENDDAY, VAR_ENDDAY1)
       AND TYPEID IN ('1440');
  EXCEPTION
    WHEN OTHERS THEN
      VAR_WORK_DYAS := 0;
  END;
  --VAR_WORK_DYAS := 0;
  RETURN VAR_WORK_DYAS;
END AR_GET_RATED_DAYS;
/

