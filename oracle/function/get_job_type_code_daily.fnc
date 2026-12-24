CREATE OR REPLACE FUNCTION "GET_JOB_TYPE_CODE_DAILY" (in_date_str VARCHAR2,
                                               in_person_id VARCHAR2)
   RETURN NUMBER
IS
   v_job_type_code         VARCHAR2(30);
/******************************************************************************
   NAME    :    -- GET_JOB_TYPE_CODE_DAILY
   PURPOSE :    -- 依据法人参数,和考勤日  取得 员工当天的jobtype
   IMPUT   :    -- in_date_str 考勤日,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2014-6-20
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN

   --首先在 HR_EMP_JOB_TYPE 查询状态
   BEGIN

      SELECT JOB_TYPE INTO v_job_type_code
       FROM HR_EMP_JOB_TYPE T
        WHERE PERSON_ID = in_person_id
        AND to_date(in_date_str,'yyyy-mm-dd') BETWEEN STARTDATE
            AND nvl(ENDDATE,to_date('9999-12-31','yyyy-mm-dd'))
        AND ROWNUM = 1
       ORDER BY STARTDATE;
   EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         v_job_type_code := '';
      WHEN OTHERS
      THEN
         v_job_type_code := '';
   END;

   IF v_job_type_code IS NULL  or  v_job_type_code = ''THEN
      SELECT emp_type_code INTO v_job_type_code
       FROM HR_EMPLOYEE
      WHERE PERSON_ID = in_person_id;
   END IF;

   RETURN v_job_type_code;
END GET_JOB_TYPE_CODE_DAILY;
/

