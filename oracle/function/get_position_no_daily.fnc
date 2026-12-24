CREATE OR REPLACE FUNCTION "GET_POSITION_NO_DAILY" (in_date_str VARCHAR2,
                                               in_person_id VARCHAR2,in_cpny_id VARCHAR2)
   RETURN VARCHAR2
IS
   v_position_no_code         VARCHAR2(30);
/******************************************************************************
   NAME    :    -- GET_POSITION_NO_DAILY
   PURPOSE :    -- 依据法人参数,和考勤日  取得 员工当天的职责
   IMPUT   :    -- in_date_str 考勤日,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- roby
   CreateDate : -- 2014-12-10
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN

   --首先在 HR_EMP_HISTORY_STATUS 查询状态
   BEGIN

    SELECT T.DUTY_NO  INTO v_position_no_code
        FROM HR_EMP_HISTORY_STATUS T
       WHERE T.PERSON_ID =in_person_id
         and t.cpny_id= in_cpny_id
         AND T.DATE_STR = in_date_str;
   EXCEPTION
      WHEN NO_DATA_FOUND then
         SELECT POSITION_NO INTO v_position_no_code
       FROM HR_EMPLOYEE
      WHERE PERSON_ID = in_person_id;
    END;
    --dbms_output.put_line(v_position_no_code);
 RETURN v_position_no_code;
END GET_POSITION_NO_DAILY;
/

