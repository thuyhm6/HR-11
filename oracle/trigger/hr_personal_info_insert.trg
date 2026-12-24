CREATE OR REPLACE TRIGGER "HR_PERSONAL_INFO_INSERT"
  BEFORE INSERT ON HR_PERSONAL_INFO  
  FOR EACH ROW
DECLARE
  V_CPNY_ID      VARCHAR2(10);
  V_EMPID        VARCHAR2(10);
  V_LOCAL_NAME   VARCHAR2(20);
  V_DEPTNO       VARCHAR2(30);
  V_DUTY_NO      VARCHAR2(30);
  V_DATE_STARTED VARCHAR2(20);
  V_CNT          NUMBER;
  -- LOCAL VARIABLES HERE
BEGIN

  SELECT CPNY_ID,
         EMPID,
         LOCAL_NAME,
         DEPTNO,
         GET_GLOBAL_NAME(DUTY_NO, 'zh'),
         TO_CHAR(DATE_STARTED, 'YYYY/MM/DD')
    INTO V_CPNY_ID,
         V_EMPID,
         V_LOCAL_NAME,
         V_DEPTNO,
         V_DUTY_NO,
         V_DATE_STARTED
    FROM HR_EMPLOYEE
   WHERE PERSON_ID = :NEW.PERSON_ID;

  IF V_CPNY_ID IN ('SPC_BJ', 'HAE') THEN
    SELECT COUNT(1)
      INTO V_CNT
      FROM INF_ZKNET_PSN
     WHERE PERSON_ID = :NEW.PERSON_ID;
     
    IF V_CNT > 0 THEN
      UPDATE INF_ZKNET_PSN INF
         SET (LOCAL_NAME,
              DATE_STARTED,
              DEPTNO,
              IDCARD_NO,
              DUTY_NO,
              CELLPHONE,
              EMP_OFFICE,
              UPDATE_DATE,
              TRANSFER_TYPE,
              TRANSFER_FLAG) =
             (SELECT HR.LOCAL_NAME,
                     TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD'),
                     HR.DEPTNO,
                     PKG_DECRYPT.DECRYPT_DES(:NEW.IDCARD_NO),
                     GET_GLOBAL_NAME(HR.DUTY_NO, 'zh'),
                     PKG_DECRYPT.DECRYPT_DES(:NEW.CELLPHONE),
                     HR.EMP_OFFICE,
                     SYSDATE,
                     '2',
                     '0'
                FROM HR_EMPLOYEE HR
               WHERE HR.PERSON_ID = :NEW.PERSON_ID)
       WHERE INF.PERSON_ID = :NEW.PERSON_ID;
    ELSE
      INSERT INTO INF_ZKNET_PSN
        (CPNY_ID,
         EMPID,
         LOCAL_NAME,
         DATE_STARTED,
         DEPTNO,
         IDCARD_NO,
         DUTY_NO,
         CELLPHONE,
         EMP_OFFICE,
         CREATE_DATE,
         TRANSFER_TYPE,
         TRANSFER_FLAG,
         PERSON_ID)
      VALUES
        (V_CPNY_ID,
         V_EMPID,
         V_LOCAL_NAME,
         V_DATE_STARTED,
         V_DEPTNO,
         PKG_DECRYPT.DECRYPT_DES(:NEW.IDCARD_NO),
         V_DUTY_NO,
         PKG_DECRYPT.DECRYPT_DES(:NEW.CELLPHONE),
         '15119',
         SYSDATE,
         '1',
         '0',
         :NEW.PERSON_ID);
    END IF;
  ELSIF V_CPNY_ID IN ('SPC_SH', 'SPC_NJ','SPC_HZ') THEN
    SELECT COUNT(1)
        INTO V_CNT
        FROM INF_ZKNET_PSN_SH
       WHERE PERSON_ID = :NEW.PERSON_ID;
       
      IF V_CNT > 0 THEN
        UPDATE INF_ZKNET_PSN_SH INF
           SET (LOCAL_NAME,
                DATE_STARTED,
                DEPTNO,
                IDCARD_NO,
                DUTY_NO,
                CELLPHONE,
                EMP_OFFICE,
                UPDATE_DATE,
                TRANSFER_TYPE,
                TRANSFER_FLAG) =
               (SELECT HR.LOCAL_NAME,
                       TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD'),
                       GET_ATT_AREA(HR.DEPTNO),
                       PKG_DECRYPT.DECRYPT_DES(:NEW.IDCARD_NO),
                       GET_GLOBAL_NAME(HR.DUTY_NO, 'zh'),
                       PKG_DECRYPT.DECRYPT_DES(:NEW.CELLPHONE),
                       HR.EMP_OFFICE,
                       SYSDATE,
                       '2',
                       '0'
                  FROM HR_EMPLOYEE HR
                 WHERE HR.PERSON_ID = :NEW.PERSON_ID)
         WHERE INF.PERSON_ID = :NEW.PERSON_ID;
      ELSE
        INSERT INTO INF_ZKNET_PSN_SH
          (CPNY_ID,
           EMPID,
           LOCAL_NAME,
           DATE_STARTED,
           DEPTNO,
           IDCARD_NO,
           DUTY_NO,
           CELLPHONE,
           EMP_OFFICE,
           CREATE_DATE,
           TRANSFER_TYPE,
           TRANSFER_FLAG,
           PERSON_ID)
        VALUES
          (V_CPNY_ID,
           V_EMPID,
           V_LOCAL_NAME,
           V_DATE_STARTED,
           GET_ATT_AREA(V_DEPTNO),
           PKG_DECRYPT.DECRYPT_DES(:NEW.IDCARD_NO),
           V_DUTY_NO,
           PKG_DECRYPT.DECRYPT_DES(:NEW.CELLPHONE),
           '15119',
           SYSDATE,
           '1',
           '0',
           :NEW.PERSON_ID);
      END IF;
  END IF;

END HR_PERSONAL_INFO_INSERT;
/

