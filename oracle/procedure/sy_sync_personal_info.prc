CREATE OR REPLACE PROCEDURE "SY_SYNC_PERSONAL_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(50);

begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM XGINF_PERSON_INFO_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
    RETURN;
  END IF;

  BEGIN
  UPDATE XGINF_PERSON_INFO_IF
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';
   EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*修改id_card_no*/
    UPDATE HR_EMPLOYEE HR
       SET (ID_CARD_NO,
            UPDATE_DATE,
            UPDATED_BY) =
           (SELECT IDCARD_NUMBER,
                   SYSDATE,
                   'GERP'
              FROM XGINF_PERSON_INFO_IF XX
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID)
           WHERE (HR.CPNY_ID, HR.EMPID) IN (
           SELECT SUBSIDIARY_CODE, EMPLOYEE_NUMBER
           FROM XGINF_PERSON_INFO_IF
           WHERE TRANSFER_FLAG = '0'
               AND HEADER IN ('U','I'));

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  BEGIN
    /*修改员工基本信息*/
    UPDATE HR_PERSONAL_INFO HRE
       SET (DOB,
             RELIGION_CODE,
            NATIONALITY_CODE,
            --BORNPLACE_CODE,
            --POLITY_CODE,
            WEDD_DATE,
            IDCARD_NO,
            REG_TYPE_CODE,
            REG_PLACE,
            HOME_ADDRESS,
            POSTALCODE,
            HOME_PHONE,
            OFFICE_PHONE,
            CELLPHONE,
            FINAL_DEGREE_CODE,
            UPDATE_DATE,
            UPDATED_BY
            ) =
           (SELECT BIRTHDAY,
                   RELIGION,
                   get_codeno_by_ifcodeno(NATIONALITY,'IF_NATIONALITY',SUBSIDIARY_CODE),
                   WEDDINGDATE,
                   SOCIAL_SECURITY_ID,
                   HUKOU,
                   BORN_ADDRESS_LINE ,
                   CURRENT_ADDRESS_LINE,
                   CURRENT_ADDRESS_POSTAL,
                   HOME_TEL,
                   OFFICE_TEL,
                   MOBILE_NUMBER,
                   ATTRIBUTE1,
                   SYSDATE,
                   'GERP'
              FROM XGINF_PERSON_INFO_IF XX, HR_EMPLOYEE HR
             WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
               AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND HR.PERSON_ID = HRE.PERSON_ID)
           WHERE (HRE.PERSON_ID) IN (
           SELECT HR.PERSON_ID
           FROM XGINF_PERSON_INFO_IF XX, HR_EMPLOYEE HR
       WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
         AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND XX.TRANSFER_FLAG = '0'
               AND XX.HEADER IN ('U', 'I') );

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
  END;

  IF OUT_STR = '操作成功' THEN
    UPDATE XGINF_PERSON_INFO_IF
       SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
    COMMIT;
  END IF;
end SY_SYNC_PERSONAL_INFO;
/

