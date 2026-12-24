CREATE OR REPLACE TRIGGER "HR_EXPERIENCE_INSIDE_MODIFY"
  AFTER INSERT OR UPDATE ON HR_EXPERIENCE_INSIDE
  FOR EACH ROW
/******************************************************************************
     NAME:       HR_EXPERIENCE_INSIDE_MODIFY
     PURPOSE:

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2020-12-30      weizhengchen    1. Created this TRIGGER.
  ******************************************************************************/

DECLARE PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  CASE
    --?????
    WHEN INSERTING THEN
      INSERT INTO HR_EXPERIENCE_INSIDE_HISTORY
        (EXP_HISTORY_NO, EXP_INSIDE_NO,
          TRANS_CODE, PERSON_ID,
          START_DATE, DEPTNO,
          EMP_TYPE_CODE, EMPLOYEE_BELONG,
          EMP_OFFICE, END_PROBATION_DATE,
          POST_GRADE_NO, POST_FAMILY,
          JOB_TYPE, DUTY_NO,
          WORK_HOUR_TYPE, WAGE_TYPE,
          REMARK, ACTIVITY,
          CREATE_DATE, CREATED_BY,
          UPDATE_DATE, UPDATED_BY,
          CREATED_IP, UPDATED_IP,
          POSITION_NO, MAIN_BUSINESS,
          TRANS_RESOURCE, COST_CENTER,
          PAY_STEP_NO)
        (SELECT HR_EXP_INSID_HISTORY_SEQ.NEXTVAL,
                SEQ,
                TRANS_CODE, PERSON_ID,
                START_DATE, DEPTNO,
                EMP_TYPE_CODE, EMPLOYEE_BELONG,
                EMP_OFFICE, END_PROBATION_DATE,
                POST_GRADE_NO, POST_FAMILY,
                JOB_TYPE, DUTY_NO,
                WORK_HOUR_TYPE, WAGE_TYPE,
                REMARK, ACTIVITY,
                CREATE_DATE, CREATED_BY,
                UPDATE_DATE, UPDATED_BY,
                CREATED_IP, UPDATED_IP,
                POSITION_NO, MAIN_BUSINESS,
                TRANS_RESOURCE, COST_CENTER,
                PAY_STEP_NO
           FROM HR_EXPERIENCE_INSIDE
          WHERE SEQ = :NEW.SEQ);
    --?????
    WHEN UPDATING THEN
      INSERT INTO HR_EXPERIENCE_INSIDE_HISTORY
        (EXP_HISTORY_NO, EXP_INSIDE_NO,
          TRANS_CODE, PERSON_ID,
          START_DATE, DEPTNO,
          EMP_TYPE_CODE, EMPLOYEE_BELONG,
          EMP_OFFICE, END_PROBATION_DATE,
          POST_GRADE_NO, POST_FAMILY,
          JOB_TYPE, DUTY_NO,
          WORK_HOUR_TYPE, WAGE_TYPE,
          REMARK, ACTIVITY,
          CREATE_DATE, CREATED_BY,
          UPDATE_DATE, UPDATED_BY,
          CREATED_IP, UPDATED_IP,
          POSITION_NO, MAIN_BUSINESS,
          TRANS_RESOURCE, COST_CENTER,
          PAY_STEP_NO)
        (SELECT HR_EXP_INSID_HISTORY_SEQ.NEXTVAL,
                SEQ,
                TRANS_CODE, PERSON_ID,
                START_DATE, DEPTNO,
                EMP_TYPE_CODE, EMPLOYEE_BELONG,
                EMP_OFFICE, END_PROBATION_DATE,
                POST_GRADE_NO, POST_FAMILY,
                JOB_TYPE, DUTY_NO,
                WORK_HOUR_TYPE, WAGE_TYPE,
                REMARK, ACTIVITY,
                CREATE_DATE, CREATED_BY,
                UPDATE_DATE, UPDATED_BY,
                CREATED_IP, UPDATED_IP,
                POSITION_NO, MAIN_BUSINESS,
                TRANS_RESOURCE, COST_CENTER,
                PAY_STEP_NO
           FROM HR_EXPERIENCE_INSIDE
          WHERE PERSON_ID = :OLD.PERSON_ID
             AND ACTIVITY <> 0
             AND UPDATE_DATE = (SELECT MAX(UPDATE_DATE) FROM HR_EXPERIENCE_INSIDE WHERE PERSON_ID = :OLD.PERSON_ID));
  END CASE;
  COMMIT;
END;
/

