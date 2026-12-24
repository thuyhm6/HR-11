CREATE OR REPLACE FUNCTION "GET_STATUS_CODE_DAILY" (in_date_str VARCHAR2,
                                               in_person_id VARCHAR2)
   RETURN NUMBER
IS
   v_status_code         VARCHAR2(30);
   v_date_str            VARCHAR2(10);
/******************************************************************************
   NAME    :    -- GET_DAILY_STATUS
   PURPOSE :    -- 依据法人参数,得到考勤月的日考勤锁定状态
   IMPUT   :    -- in_date_str 考勤日,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
   --获取员工试用期结束日期
   SELECT TO_CHAR(NVL(HR_EMPLOYEE.END_PROBATION_DATE,HR_EMPLOYEE.DATE_STARTED),'YYYY/MM/DD')
     INTO v_date_str
     FROM HR_EMPLOYEE
    WHERE PERSON_ID = in_person_id;
   --如果大于试用期结束日则是在职状态否则是试用
   IF in_date_str > v_date_str THEN
     v_status_code := '14891' ;
   ELSE
     v_status_code := '1374' ;
   END IF;

   RETURN v_status_code;
END GET_STATUS_CODE_DAILY;
/

