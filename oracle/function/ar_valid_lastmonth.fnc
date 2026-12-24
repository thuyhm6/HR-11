CREATE OR REPLACE FUNCTION "AR_VALID_LASTMONTH" (IN_PERSONID   VARCHAR2,
                                                IN_CPNY_ID    VARCHAR2,
                                                IN_APPLY_DATE CHAR --申请日期
                                                )
/*******************************
      验证考勤申请追溯，OK：系统错误
                        1：正常
                        2：考勤申请日期不能早于yyyy-mm-dd
                        3: 追溯休假只能在yyyy-mm-dd之后申请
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

  IF IN_CPNY_ID = 'LGECH' THEN
    VAR_LASTMONTH_START_DATE       := ADD_MONTHS(VAR_CURRENT_AR_START_DATE,
                                                 -1);

    VAR_LASTMONTH_APPLY_START_DATE := TO_DATE(TO_CHAR(ADD_MONTHS(VAR_LASTMONTH_START_DATE,
                                                 2),'YYYYMM') || '01','YYYYMMDD');
  ELSE
    VAR_LASTMONTH_START_DATE := VAR_CURRENT_AR_START_DATE;
  END IF;

  IF VAR_LASTMONTH_START_DATE > TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') THEN
    --申请日期不能早于
    RETURN 'The date of application cannot be earlier than ' || TO_CHAR(VAR_LASTMONTH_START_DATE, 'YYYY-MM-DD');
  END IF;

  IF TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') >= VAR_LASTMONTH_START_DATE AND
     TO_DATE(IN_APPLY_DATE, 'YYYY-MM-DD') < VAR_CURRENT_AR_START_DATE AND
     SYSDATE < VAR_LASTMONTH_APPLY_START_DATE THEN
     --追溯申请只能在  之后申请
    RETURN 'The date of application can only be after' || TO_CHAR(VAR_LASTMONTH_APPLY_START_DATE,
                                'YYYY-MM-DD') ;
  END IF;

  RETURN 'OK';
EXCEPTION
  WHEN OTHERS THEN
    --系统异常
    RETURN 'system exception';
END;
/

