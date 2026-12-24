CREATE OR REPLACE PROCEDURE "SY_SYNC_EDUCATION_INFO" IS

  V_RET   INT := 0;
  OUT_STR VARCHAR2(50);

begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
    INTO V_RET
    FROM XXGIFH_SCHOOL_EMP_IF
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
    RETURN;
  END IF;

  BEGIN
  UPDATE XXGIFH_SCHOOL_EMP_IF
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N';

	/* 部分临时职人员不需要更新 */
	UPDATE XXGIFH_SCHOOL_EMP_IF A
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
    /*修改学习经历*/
    UPDATE HR_EDUCATION HRE
       SET (SUBJECT,
            DEGREE_CODE,
            INSTITUTION_NAME,
            START_DATE,
            END_DATE,
            UPDATE_DATE,
            UPDATED_BY,
            SUBJECT_SECOND,
            SUBJECT_CLASSIFY,
            SUBJECT_CLASSIFY_TWO,
            SITE_PROVINCE,
            FINAL_DEGREE_WHETHER,
            SCHOOL_TYPE,
            DEGREES_NAME,
            GRADUATION_TYPE,
            EDU_DEG_NUM,
            OTHER_SCHOOL_NAME,
            GPA) =
           (SELECT XX.MAJOR_DETAIL,
                   XX.EDU_DEGREE,
                   XX.SCHOOL_NAME,
                   XX.START_DATE,
                   XX.END_DATE,
                   SYSDATE,
                   'INTERFACE',
                   XX.MINOR_DETAIL,
                   XX.MAJOR,
                   XX.MINOR,
                   XX.LOCATION,
                   XX.AFTER_HIRE_FLAG,
                   XX.SCHOOL_TYPE,
                   XX.DEGREES_NAME,
                   XX.GRADUATION_TYPE,
                   XX.EDU_DEG_NUM,
                   XX.OTHER_SCHOOL_NAME,
                   XX.GPA
                    FROM (SELECT XX.SUBSIDIARY_CODE,
                                 XX.EMPLOYEE_NUMBER,
                                 HR.PERSON_ID,
                                 XX.MAJOR_DETAIL,
                                 XX.EDU_DEGREE,
                                 XX.SCHOOL_NAME,
                                 XX.START_DATE,
                                 XX.END_DATE,
                                 SYSDATE,
                                 'INTERFACE',
                                 XX.MINOR_DETAIL,
                                 XX.MAJOR,
                                 XX.MINOR,
                                 XX.LOCATION,
                                 XX.AFTER_HIRE_FLAG,
                                 XX.SCHOOL_TYPE,
                                 XX.DEGREES_NAME,
                                 XX.GRADUATION_TYPE,
                                 XX.EDU_DEG_NUM,
                                 XX.OTHER_SCHOOL_NAME,
                                 XX.GPA,
                                 ROW_NUMBER() OVER(PARTITION BY SUBSIDIARY_CODE,EMPLOYEE_NUMBER,SCHOOL_NAME ORDER BY SYS_DATE DESC) CN
                         FROM XXGIFH_SCHOOL_EMP_IF XX, HR_EMPLOYEE HR
                         WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
                           AND XX.EMPLOYEE_NUMBER = HR.EMPID
                           ) XX
                    WHERE CN = 1
                      AND XX.PERSON_ID = HRE.PERSON_ID
                      AND XX.SCHOOL_NAME = HRE.INSTITUTION_NAME)
           WHERE (HRE.PERSON_ID, HRE.INSTITUTION_NAME) IN (
           SELECT HR.PERSON_ID, XX.SCHOOL_NAME
           FROM XXGIFH_SCHOOL_EMP_IF XX, HR_EMPLOYEE HR
       WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
         AND XX.EMPLOYEE_NUMBER = HR.EMPID
               AND XX.TRANSFER_FLAG = '0'
               AND XX.HEADER = 'U');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('UPDATE HR_EDUCATION失败!');
  END;

  BEGIN
    /*新增学习经历*/
    INSERT INTO HR_EDUCATION
      (EDUC_NO,
       PERSON_ID,
       SUBJECT,
       DEGREE_CODE,
       INSTITUTION_NAME,
       START_DATE,
       END_DATE,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY,
       SUBJECT_SECOND,
       SUBJECT_CLASSIFY,
       SUBJECT_CLASSIFY_TWO,
       SITE_PROVINCE,
       FINAL_DEGREE_WHETHER,
       SCHOOL_TYPE,
       DEGREES_NAME,
       GRADUATION_TYPE,
       EDU_DEG_NUM,
       OTHER_SCHOOL_NAME,
       GPA)
       SELECT HR_EDU_SEQ.NEXTVAL,
              XX.PERSON_ID,
             XX.MAJOR_DETAIL,
             XX.EDU_DEGREE,
             XX.SCHOOL_NAME,
             XX.START_DATE,
             XX.END_DATE,
             SYSDATE,
             'INTERFACE',
             1,
             XX.MINOR_DETAIL,
             XX.MAJOR,
             XX.MINOR,
             XX.LOCATION,
             XX.AFTER_HIRE_FLAG,
             XX.SCHOOL_TYPE,
             XX.DEGREES_NAME,
             XX.GRADUATION_TYPE,
             XX.EDU_DEG_NUM,
             XX.OTHER_SCHOOL_NAME,
             XX.GPA
      FROM ( SELECT
             HR.PERSON_ID,
             XX.MAJOR_DETAIL,
             XX.EDU_DEGREE,
             XX.SCHOOL_NAME,
             XX.START_DATE,
             XX.END_DATE,
             SYSDATE,
             'INTERFACE',
             1,
             XX.MINOR_DETAIL,
             XX.MAJOR,
             XX.MINOR,
             XX.LOCATION,
             XX.AFTER_HIRE_FLAG,
             XX.SCHOOL_TYPE,
             XX.DEGREES_NAME,
             XX.GRADUATION_TYPE,
             XX.EDU_DEG_NUM,
             XX.OTHER_SCHOOL_NAME,
             XX.GPA,
             ROW_NUMBER() OVER(PARTITION BY SUBSIDIARY_CODE,EMPLOYEE_NUMBER,SCHOOL_NAME ORDER BY SYS_DATE DESC) CN
        FROM XXGIFH_SCHOOL_EMP_IF XX, HR_EMPLOYEE HR
       WHERE XX.SUBSIDIARY_CODE = HR.CPNY_ID
         AND XX.EMPLOYEE_NUMBER = HR.EMPID
         AND XX.TRANSFER_FLAG = '0'
         AND XX.HEADER IN ('I', 'U')
         AND (XX.SUBSIDIARY_CODE, XX.EMPLOYEE_NUMBER, XX.SCHOOL_NAME) NOT IN
             (SELECT HRE2.CPNY_ID, HRE2.EMPID, HRE.INSTITUTION_NAME
                FROM HR_EDUCATION HRE, HR_EMPLOYEE HRE2
               WHERE HRE.PERSON_ID = HRE2.PERSON_ID)) XX
         WHERE XX.CN = 1;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '操作失败';
      DBMS_OUTPUT.PUT_LINE('INSERT HR_EDUCATION失败!');
  END;

  /* 删除学习经历 */
  BEGIN
    UPDATE HR_EDUCATION A
       SET ACTIVITY = 0,
       A.UPDATE_DATE = SYSDATE,
       A.UPDATED_BY = 'SYSTEM'
     WHERE A.PERSON_ID IN (SELECT HR.PERSON_ID
                             FROM XXGIFH_SCHOOL_EMP_IF XX, HR_EMPLOYEE HR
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
    UPDATE XXGIFH_SCHOOL_EMP_IF
       SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE
     WHERE TRANSFER_FLAG = '0';
    COMMIT;
  END IF;
end SY_SYNC_EDUCATION_INFO;
/

