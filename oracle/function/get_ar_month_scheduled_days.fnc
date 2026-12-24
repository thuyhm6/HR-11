CREATE OR REPLACE FUNCTION "GET_AR_MONTH_SCHEDULED_DAYS" (
        IN_START_DATE       VARCHAR2,
        IN_END_DATE         VARCHAR2,
        IN_CPNY_ID          VARCHAR2
                                                       )
  RETURN NUMBER IS
  RESULT NUMBER;

/******************************************************************************
   NAME    :    -- GET_AR_MONTH_SCHEDULED_DAYS
   PURPOSE :    -- 依据法人参数,得到开始日期到结束日期间的上班天数
   IMPUT   :    -- IN_START_DATE 开始日期, IN_END_DATE 结束日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
	 Author  :    -- system
	 CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/


BEGIN
  SELECT COUNT(*)
    INTO RESULT
    FROM AR_CALENDER
   WHERE DDATE BETWEEN IN_START_DATE AND IN_END_DATE
     AND TYPEID IN (1, 3)
     AND CPNY_ID = IN_CPNY_ID ;

  RETURN RESULT;
END GET_AR_MONTH_SCHEDULED_DAYS;
/

