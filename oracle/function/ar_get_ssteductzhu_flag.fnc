CREATE OR REPLACE FUNCTION "AR_GET_SSTEDUCTZHU_FLAG"(IN_MAIN_BUSINESS1    VARCHAR2,
                                                        IN_MAIN_BUSINESS2    VARCHAR2,
                                                        IN_MAIN_BUSINESS3    VARCHAR2,
                                                        IN_MAIN_BUSINESS4    VARCHAR2,
                                                        IN_MAIN_BUSINESS5    VARCHAR2,
                                                        IN_DATE      VARCHAR2
                                                        )

  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN

  BEGIN
           SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10418'
               --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);

  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_SSTEDUCTZHU_FLAG;
/

