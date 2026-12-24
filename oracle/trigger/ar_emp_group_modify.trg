CREATE OR REPLACE TRIGGER "AR_EMP_GROUP_MODIFY"
  BEFORE INSERT OR DELETE ON AR_EMP_GROUP
  FOR EACH ROW
/******************************************************************************
     NAME:       AR_EMP_GROUP_MODIFY
     PURPOSE:    动态组添加删除  添加到ar_shift_change表

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-1-23      weizhengchen    1. Created this TRIGGER.
  ******************************************************************************/

DECLARE PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  CASE
    --动态组新增
    WHEN INSERTING THEN
      INSERT INTO AR_SHIFT_CHANGE
        (NO,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         ACTIVITY,
         CREATE_DATE,
         END_DATE_STR,
         CHANGE_TYPE)
        (SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
                PERSON_ID,
                CPNY_ID,
                TO_CHAR(SYSDATE - 60, 'YYYY/MM/DD'),
                0,
                SYSDATE,
                TO_CHAR(SYSDATE - 1, 'YYYY/MM/DD'),
                '动态组新增'
           FROM HR_EMPLOYEE
          WHERE PERSON_ID = :NEW.PERSON_ID);
    --动态组删除
    WHEN DELETING THEN
      INSERT INTO AR_SHIFT_CHANGE
        (NO,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         ACTIVITY,
         CREATE_DATE,
         END_DATE_STR,
         CHANGE_TYPE)
        (SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
                PERSON_ID,
                CPNY_ID,
                TO_CHAR(SYSDATE - 60, 'YYYY/MM/DD'),
                0,
                SYSDATE,
                TO_CHAR(SYSDATE - 1, 'YYYY/MM/DD'),
                '动态组删除'
           FROM HR_EMPLOYEE
          WHERE PERSON_ID = :OLD.PERSON_ID);
  END CASE;
  COMMIT;
END;
/

