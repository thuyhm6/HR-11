CREATE OR REPLACE FUNCTION "AR_LASTMONTH_YN" (IN_PERSONID   VARCHAR2,
                                                IN_CPNY_ID    VARCHAR2,
                                                IN_APPLY_DATE CHAR --申请日期
                                                )
/*******************************
      验证考勤申请追溯，0：系统错误
                        1：正常
                        2：考勤申请日期不能早于yyyy-mm-dd
                        3: 追溯休假只能在yyyy-mm-dd之后申请
  ********************************/
 RETURN VARCHAR2 IS

  VAR_CURRENT_AR_START_DATE      DATE;


BEGIN

  VAR_CURRENT_AR_START_DATE := GET_CURRENT_AR_DATE(IN_CPNY_ID,
                                                   IN_PERSONID,
                                                   'S');

  IF TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') < VAR_CURRENT_AR_START_DATE THEN
    RETURN 'Y';
  END IF;

  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    RETURN 'N';
END;
/

