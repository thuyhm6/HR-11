CREATE OR REPLACE PROCEDURE "AR_EMP_HISTORY_STATUS_CAL" (IN_CPNY_ID    VARCHAR2,
                                                        IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_AR_MONTH_STR VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_COUNT INT; --记数

  /******************************************************************************
     NAME    :    -- AR_EMP_HISTORY_STATUS_CAL
     PURPOSE :    -- 计算记录每人每天状态
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-7-29 15:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
  SELECT COUNT(T.EMPID)
    INTO VAR_COUNT
    FROM HR_EMP_HISTORY_STATUS T
   WHERE T.CPNY_ID = IN_CPNY_ID
	   AND T.PERSON_ID = IN_PERSON_ID
     AND DATE_STR = IN_AR_DATE_STR;

  IF VAR_COUNT = 0 THEN
    INSERT INTO HR_EMP_HISTORY_STATUS
      (EMPID,
       PERSON_ID,
       CPNY_ID,
       DATE_STR,
       AR_MONTH,
      -- PAY_AREA_CD,
       EMP_TYPE_CODE,
       DUTY_NO,
       DEPTNO,
       PAY_GRADE,
       PAY_STEP,
       STATUS_CODE
       )
      SELECT HR.EMPID,
             HR.PERSON_ID,
             HR.CPNY_ID,
             IN_AR_DATE_STR,
             IN_AR_MONTH_STR,
            -- HR.PAY_AREA_CD,
             HR.EMP_TYPE_CODE,
             HR.POSITION_NO,
             HR.DEPTNO,
             PA.PAY_GRADE,
             PA.PAY_STEP,
             GET_STATUS_CODE_DAILY(IN_AR_DATE_STR,HR.PERSON_ID)
        FROM HR_EMPLOYEE HR, HR_EMP_PA_INFO PA
       WHERE PA.PERSON_ID = HR.PERSON_ID
         AND HR.PERSON_ID = IN_PERSON_ID;

  END IF;


END;
/

