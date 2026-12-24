CREATE OR REPLACE PROCEDURE "SY_SYNC_EMP_SHIFT_INFO"
                               IS

V_RET INT := 0;
OUT_STR VARCHAR2(50);

begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
         INTO V_RET
         FROM XGINF_SHIFT_IF
         WHERE NVL(TRANSFER_FLAG, 'N') = 'N'
         AND START_DATE <SYSDATE;

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
  END IF;

  UPDATE XGINF_SHIFT_IF
     SET TRANSFER_FLAG = '0'
   WHERE NVL(TRANSFER_FLAG, 'N') = 'N'
     AND START_DATE < SYSDATE;

	/* 部分临时职人员不需要更新 */
	UPDATE XGINF_SHIFT_IF A
     SET TRANSFER_FLAG = 'Y',
		     TRANSFER_DATE = SYSDATE
   WHERE TRANSFER_FLAG = '0'
	   AND EXISTS
		     (SELECT 'X'
				    FROM TEMP_EMP_EXTRA
					 WHERE CPNY_ID = A.SUBSIDIARY_CODE
					   AND EMPID = A.EMPLOYEE_NUMBER);

  BEGIN
  /* 修改人员基本信息 */
  UPDATE HR_EMPLOYEE A SET
            ( SHIFT_NO  ) =
              (SELECT SUBSTR(MAX(TO_CHAR(START_DATE, 'YYYYMMDD') ||
                                SHIFT_NUMBER),
                            9)
               FROM XGINF_SHIFT_IF B
               WHERE A.EMPID = B.EMPLOYEE_NUMBER
               AND A.CPNY_ID = B.SUBSIDIARY_CODE
               AND B.START_DATE <SYSDATE),
             A.UPDATE_DATE = SYSDATE,
             A.UPDATED_BY = 'SYSTEM'
       WHERE (A.EMPID, A.CPNY_ID) IN (
             SELECT EMPLOYEE_NUMBER , SUBSIDIARY_CODE
                    FROM XGINF_SHIFT_IF
                    WHERE HEADER IN ( 'U' , 'I')
                    AND TRANSFER_FLAG = '0'
                    );
  EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
  END;

  BEGIN
    INSERT INTO AR_SHIFT_CHANGE
        (NO, PERSON_ID, CPNY_ID, DATE_STR, ACTIVITY, CREATE_DATE, END_DATE_STR,CHANGE_TYPE)
        (SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
         B.PERSON_ID,
         B.CPNY_ID,
         CASE WHEN A.START_DATE < ADD_MONTHS(SYSDATE ,-2) THEN
             TO_CHAR(ADD_MONTHS(SYSDATE ,-2),'YYYY/MM/DD')
           ELSE
             TO_CHAR(A.START_DATE,'YYYY/MM/DD')
         END,
         0,
         SYSDATE,
         TO_CHAR(SYSDATE - 1,'YYYY/MM/DD'),
         'GHRS班次变更'
         FROM XGINF_SHIFT_IF A,
              HR_EMPLOYEE B
        WHERE A.SUBSIDIARY_CODE = B.CPNY_ID
          AND A.EMPLOYEE_NUMBER = B.EMPID
          AND A.TRANSFER_FLAG = '0'
          AND A.START_DATE < TO_DATE(TO_CHAR(SYSDATE,'YYYY/MM/DD'),'YYYY/MM/DD') );
  EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
  END;
    IF OUT_STR = '操作成功' THEN
      UPDATE XGINF_SHIFT_IF SET TRANSFER_FLAG = 'Y',
       TRANSFER_DATE = SYSDATE WHERE TRANSFER_FLAG = '0';
      COMMIT;
    END IF;
end SY_SYNC_EMP_SHIFT_INFO;
/

