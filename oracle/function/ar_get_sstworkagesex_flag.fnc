CREATE OR REPLACE FUNCTION "AR_GET_SSTWORKAGESEX_FLAG"(IN_MAIN_BUSINESS1      VARCHAR2,
                                               IN_MAIN_BUSINESS2      VARCHAR2,
                                               IN_MAIN_BUSINESS3      VARCHAR2,
                                               IN_MAIN_BUSINESS4      VARCHAR2,
                                               IN_MAIN_BUSINESS5      VARCHAR2,
                                               IN_TYPE      VARCHAR2,
                                                IN_DATE      VARCHAR2
                                               )

  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN

  BEGIN
   IF IN_TYPE IS NULL THEN
            SELECT COUNT(DISTINCT HRE.EMPID) NUMS
              INTO EMP_CNT
              FROM HR_EMPLOYEE HRE,HR_PERSONAL_INFO HRP
             WHERE HRE.CPNY_ID = 'SST'
               AND HRE.PERSON_ID = HRP.PERSON_ID
               AND HRP.SEXCODE = '1326'
               AND HRE.ACTIVITY = '1'
               AND HRP.ACTIVITY = '1'
               AND HRE.EMP_TYPE_CODE = '10420'
               AND HRE.EMP_OFFICE = '15119'
                  --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
               AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
   ELSIF IN_TYPE = '1' THEN
            SELECT COUNT(DISTINCT HRE.EMPID) NUMS
              INTO EMP_CNT
              FROM HR_EMPLOYEE HRE,HR_PERSONAL_INFO HRP
             WHERE HRE.CPNY_ID = 'SST'
               AND HRE.PERSON_ID = HRP.PERSON_ID
               AND HRP.SEXCODE = '1325'
               AND HRE.ACTIVITY = '1'
               AND HRP.ACTIVITY = '1'
               AND HRE.EMP_TYPE_CODE = '10420'
               AND HRE.EMP_OFFICE = '15119'
                  --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
               AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
 END IF;
  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_SSTWORKAGESEX_FLAG;
/

