CREATE OR REPLACE FUNCTION "AR_LASTMONTH_YN_OT" (IN_PERSONID   VARCHAR2,
                                                IN_CPNY_ID    VARCHAR2,
                                                IN_APPLY_DATE CHAR --申请日期
                                                )
/*******************************
      验证考勤申请追溯，0：系统错误
                        1：正常
                        2：考勤申请日期不能早于yyyy-mm-dd
                        3: 获取加班是否追溯的判断
  ********************************/
 RETURN VARCHAR2 IS

  VAR_CURRENT_AR_START_DATE      DATE;
  VAR_LASTMONTH_START_DATE       DATE;
  VAR_LASTMONTH_APPLY_START_DATE DATE;

  VAR_SYS_DATE DATE;

BEGIN


  VAR_CURRENT_AR_START_DATE := GET_CURRENT_AR_DATE(IN_CPNY_ID,
                                                   IN_PERSONID,
                                                   'S');

  VAR_LASTMONTH_START_DATE := ADD_MONTHS(VAR_CURRENT_AR_START_DATE,
                                                 -1);

  IF VAR_LASTMONTH_START_DATE <= TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') AND
     TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') < VAR_CURRENT_AR_START_DATE THEN
    RETURN 'Y';
  END IF;

  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    RETURN 'N';
END;
/

