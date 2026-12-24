CREATE OR REPLACE TRIGGER "ORG_RESUME_INFO_DELETE"
  AFTER UPDATE OF ACTIVITY ON ORG_RESUME_INFO
  FOR EACH ROW
/******************************************************************************
     NAME:       ORG_RESUME_INFO_DELETE
     PURPOSE:    组织概要删除   情况状态表

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-11-25      weizhengchen    1. Created this TRIGGER.
******************************************************************************/
BEGIN
  CASE
  --删除状态数据
    WHEN UPDATING('ACTIVITY') THEN
      IF :NEW.ACTIVITY = '2' THEN
        DELETE FROM ORG_RESUME_PROCESS PRO
         WHERE PRO.NO = :NEW.NO
           AND PRO.CPNY_ID = :NEW.CPNY_ID;
      END IF;
  END CASE;
END;
/

