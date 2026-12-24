CREATE OR REPLACE FUNCTION "AR_GET_SSTLEAVE_FLAG"(IN_MAIN_BUSINESS1  VARCHAR2,
                                                    IN_MAIN_BUSINESS2  VARCHAR2,
                                                    IN_MAIN_BUSINESS3  VARCHAR2,
                                                    IN_MAIN_BUSINESS4  VARCHAR2,
                                                    IN_MAIN_BUSINESS5  VARCHAR2,
                                                  IN_DATE_LEFT  VARCHAR2)

  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN

  BEGIN
        SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
          FROM HR_EMPLOYEE HRE
         WHERE HRE.CPNY_ID = 'SST'
           AND HRE.ACTIVITY = '1'
           AND HRE.MAIN_BUSINESS IN (IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5)
           AND TO_CHAR(HRE.DATE_LEFT,'YYYYMM') = IN_DATE_LEFT;
  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_SSTLEAVE_FLAG;
/

