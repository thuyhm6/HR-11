CREATE OR REPLACE PROCEDURE "SY_SYNC_FAMILY_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(50);

BEGIN

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM XGINF_FAMILY_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
    RETURN;
  END IF;

  BEGIN
    UPDATE XGINF_FAMILY_IF
       SET TRANSFER_FLAG = '0'
     WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

		 /* 部分临时职人员不需要更新 */
	UPDATE XGINF_FAMILY_IF A
     SET TRANSFER_FLAG = 'Y',
		     TRANSFER_DATE = SYSDATE
   WHERE TRANSFER_FLAG = '0'
	   AND EXISTS
		     (SELECT 'X'
				    FROM TEMP_EMP_EXTRA
					 WHERE CPNY_ID = A.SUBSIDIARY_CODE
					   AND EMPID = A.EMPLOYEE_NUMBER);

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*修改家庭信息*/
    UPDATE HR_FAMILY HRE
       SET (FAM_TYPE_CODE,
            FAM_NAME,
            FAM_BORNDATE,
            FAM_PHONE,
            UPDATE_DATE,
            UPDATED_BY,
            ACTIVITY,
            FAM_ADDRESS,
            TAX_YN,
            GENDER,
            ADDRESS_POSTAL) =
           (SELECT RELATION_NAME,
                   LASTNAME_ENG || MIDDLENAME_ENG || FIRSTNAME_ENG,
                   BIRTHDAY,
                   TELEPHONE,
                   SYSDATE,
                   'INTERFACE',
                   1,
                   ADDRESS_COUNTRY || ADDRESS_CITY || ADDRESS_LINE,
                   TAX_YN,
                   GENDER,
                   ADDRESS_POSTAL
              FROM XGINF_FAMILY_IF XX, HR_EMPLOYEE HR
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND HR.PERSON_ID = HRE.PERSON_ID
               AND XX.CONTACT_PERSON_ID = HRE.FAM_PERSON_ID
               AND XX.TRANSFER_FLAG = '0'
               AND XX.HEADER = 'U')
     WHERE (HRE.PERSON_ID, HRE.FAM_PERSON_ID) IN
           (SELECT HR.PERSON_ID, XX.CONTACT_PERSON_ID
              FROM XGINF_FAMILY_IF XX, HR_EMPLOYEE HR
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND XX.TRANSFER_FLAG = '0'
               AND XX.HEADER = 'U');

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*新增家庭信息*/
    INSERT INTO HR_FAMILY
      (FAMILY_NO,
       PERSON_ID,
       FAM_TYPE_CODE,
       FAM_NAME,
       FAM_BORNDATE,
       FAM_PHONE,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY,
       FAM_PERSON_ID,
       FAM_ADDRESS,
       TAX_YN,
       GENDER,
       ADDRESS_POSTAL)
      SELECT HR_FAMILY_SEQ.NEXTVAL,
             HR.PERSON_ID,
             RELATION_NAME,
             LASTNAME_ENG || MIDDLENAME_ENG || FIRSTNAME_ENG,
             BIRTHDAY,
             TELEPHONE,
             SYSDATE,
             'INTERFACE',
             1,
             CONTACT_PERSON_ID,
             ADDRESS_COUNTRY || ADDRESS_CITY || ADDRESS_LINE,
             TAX_YN,
             GENDER,
             ADDRESS_POSTAL
        FROM XGINF_FAMILY_IF XX, HR_EMPLOYEE HR
       WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
         AND XX.EMPLOYEE_NUMBER = HR.EMPID
         AND XX.TRANSFER_FLAG = '0'
         AND XX.HEADER IN ('I', 'U')
         AND (XX.SUBSIDIARY_CODE, XX.EMPLOYEE_NUMBER, XX.CONTACT_PERSON_ID) NOT IN
             (SELECT HRE2.CPNY_ID, HRE2.EMPID, HRE.FAM_PERSON_ID
                FROM HR_FAMILY HRE, HR_EMPLOYEE HRE2
               WHERE HRE.PERSON_ID = HRE2.PERSON_ID);

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  /* 删除家庭信息 */
  BEGIN
    UPDATE HR_FAMILY A
       SET ACTIVITY = 0,
       A.UPDATE_DATE = SYSDATE,
       A.UPDATED_BY = 'SYSTEM'
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XGINF_FAMILY_IF XX, HR_EMPLOYEE HR
                            WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
                              AND XX.EMPLOYEE_NUMBER = HR.EMPID
                              AND XX.HEADER = 'D'
                              AND XX.TRANSFER_FLAG = '0');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  IF OUT_STR = '操作成功' THEN
    UPDATE XGINF_FAMILY_IF
       SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
    COMMIT;
  END IF;
END SY_SYNC_FAMILY_INFO;
/

