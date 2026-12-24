CREATE OR REPLACE FUNCTION "AR_GET_MAC_APPLY_CNT" (IN_PERSONID        VARCHAR2,
                                             IN_CPNY_ID      VARCHAR2,
                                             IN_APPLY_DATE   DATE)
/*******************************
           获取调休天数
********************************/
  RETURN NUMBER IS
  VAR_NUMBER NUMBER := 0;
  VAR_CPNY_ID VARCHAR2(20);
  VAR_CURRENT_AR_MONTH VARCHAR2(20);

BEGIN

  BEGIN
   --法人ID为空先获取法人id
   IF '' = IN_CPNY_ID OR IN_CPNY_ID IS NULL THEN
      SELECT CPNY_ID INTO VAR_CPNY_ID
      FROM HR_EMPLOYEE
      WHERE PERSON_ID = IN_PERSONID
        AND ROWNUM = 1;
   ELSE
      VAR_CPNY_ID := IN_CPNY_ID;
   END IF;

   SELECT GET_AR_MONTH_LGE(IN_APPLY_DATE,VAR_CPNY_ID,GET_AR_STATNO(IN_PERSONID, VAR_CPNY_ID))
            INTO VAR_CURRENT_AR_MONTH FROM DUAL;

   SELECT COUNT(1)
    INTO VAR_NUMBER
    FROM AR_MAC_RECORDS_APPLY
   WHERE PERSON_ID = IN_PERSONID
     AND APPLY_DATE BETWEEN TO_CHAR(GET_AR_START_DATE(VAR_CURRENT_AR_MONTH,
                                             VAR_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSONID, VAR_CPNY_ID)),'YYYY-MM-DD')
         AND TO_CHAR(GET_AR_END_DATE(VAR_CURRENT_AR_MONTH,
                                             VAR_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSONID, VAR_CPNY_ID)),'YYYY-MM-DD')
     AND BATCH_YN = 'N'
     AND AFFIRM_FLAG NOT IN (2,3);

  SELECT COUNT(1) + VAR_NUMBER
    INTO VAR_NUMBER
    FROM AR_MAC_RECORDS_APPLY A,
         AR_MAC_RECORDS_APPLY_BATCH B
   WHERE A.RECORD_NO = B.BATCH_RECORD_NO
     AND B.APPLY_DATE BETWEEN TO_CHAR(GET_AR_START_DATE(VAR_CURRENT_AR_MONTH,
                                             VAR_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSONID, VAR_CPNY_ID)),'YYYY-MM-DD')
         AND TO_CHAR(GET_AR_END_DATE(VAR_CURRENT_AR_MONTH,
                                             VAR_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSONID, VAR_CPNY_ID)),'YYYY-MM-DD')
     AND A.BATCH_YN = 'Y'
     AND B.PERSON_ID = IN_PERSONID
     AND A.AFFIRM_FLAG NOT IN (2,3)
     AND A.ACTIVITY <> 3;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_NUMBER := 0;
  END;
  RETURN VAR_NUMBER;
END AR_GET_MAC_APPLY_CNT;
/

