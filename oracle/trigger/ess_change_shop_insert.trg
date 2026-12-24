CREATE OR REPLACE TRIGGER "ESS_CHANGE_SHOP_INSERT"
  BEFORE INSERT ON ESS_CHANGE_SHOP  
  FOR EACH ROW
DECLARE
  V_CPNY_ID      VARCHAR2(10);
BEGIN
  SELECT CPNY_ID INTO  V_CPNY_ID FROM HR_EMPLOYEE WHERE PERSON_ID = :NEW.PERSON_ID;
IF V_CPNY_ID IN ('SPC_BJ','SPC_DL','SPC_TJ') THEN 
  IF :NEW.CHANGE_TYPE = 1 AND
     :NEW.CHANGE_DATE = TO_CHAR(SYSDATE, 'YYYY.MM.DD') THEN
    UPDATE INF_ZKNET_PSN INF
       SET (LOCAL_NAME,
            DATE_STARTED,
            DEPTNO,
            EMP_OFFICE,
            UPDATE_DATE,
            TRANSFER_TYPE,
            TRANSFER_FLAG) =
           (SELECT HR.LOCAL_NAME,
                   TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD'),
                   :NEW.DEPTNO,
                   HR.EMP_OFFICE,
                   SYSDATE,
                   '2',
                   '0'
              FROM HR_EMPLOYEE HR
             WHERE HR.PERSON_ID = :NEW.PERSON_ID)
     WHERE INF.PERSON_ID = :NEW.PERSON_ID;
  END IF;
ELSE 
    IF :NEW.CHANGE_TYPE = 1 AND
     :NEW.CHANGE_DATE = TO_CHAR(SYSDATE, 'YYYY.MM.DD') THEN
    UPDATE INF_ZKNET_PSN_SH INF
       SET (LOCAL_NAME,
            DATE_STARTED,
            DEPTNO,
            EMP_OFFICE,
            UPDATE_DATE,
            TRANSFER_TYPE,
            TRANSFER_FLAG) =
           (SELECT HR.LOCAL_NAME,
                   TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD'),
                   GET_ATT_AREA(:NEW.DEPTNO),
                   HR.EMP_OFFICE,
                   SYSDATE,
                   '2',
                   '0'
              FROM HR_EMPLOYEE HR
             WHERE HR.PERSON_ID = :NEW.PERSON_ID)
     WHERE INF.PERSON_ID = :NEW.PERSON_ID;
  END IF;
END IF; 

END HR_PERSONAL_INFO_INSERT;
/

