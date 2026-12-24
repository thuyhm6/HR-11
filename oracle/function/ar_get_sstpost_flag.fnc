CREATE OR REPLACE FUNCTION "AR_GET_SSTPOST_FLAG"(IN_MAIN_BUSINESS1      VARCHAR2,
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
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('M1(Ⅰ)','M1(Ⅱ)','E1(Ⅰ)','E1(Ⅱ)','R1(Ⅰ)','R1(Ⅱ)','G1(Ⅰ)','G1(Ⅱ)') 
               AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '1' THEN
            SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('M2(Ⅰ)','M2(Ⅱ)','E2(Ⅰ)','E2(Ⅱ)','R2(Ⅰ)','R2(Ⅱ)','G2(Ⅰ)','G2(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '2' THEN
             SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('M3(Ⅰ)','M3(Ⅱ)','E3(Ⅰ)','E3(Ⅱ)','R3(Ⅰ)','R3(Ⅱ)','G3(Ⅰ)','G3(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '3' THEN
            SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('MA(Ⅰ)','MA(Ⅱ)','EA(Ⅰ)','EA(Ⅱ)','RA(Ⅰ)','RA(Ⅱ)','GA(Ⅰ)','GA(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '4' THEN
           SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('MS(Ⅰ)','MS(Ⅱ)','ES(Ⅰ)','ES(Ⅱ)','RS(Ⅰ)','RS(Ⅱ)','GS(Ⅰ)','GS(Ⅱ)') 
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '5' THEN
           SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('MM(Ⅰ)','MM(Ⅱ)','EM(Ⅰ)','EM(Ⅱ)','RM(Ⅰ)','RM(Ⅱ)','GM(Ⅰ)','GM(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
  ELSIF IN_TYPE = '6' THEN
           SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('MG(Ⅰ)','MG(Ⅱ)','EG(Ⅰ)','EG(Ⅱ)','RG(Ⅰ)','RG(Ⅱ)','GG(Ⅰ)','GG(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);
   ELSIF IN_TYPE = '7' THEN
            SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'SST'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE = '10420'
              --日期条件限制
            AND TO_CHAR(HRE.DATE_STARTED, 'YYYY/MM/DD') <=
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD')
           AND (HRE.DATE_LEFT IS NULL OR
               TO_CHAR(HRE.DATE_LEFT, 'YYYY/MM/DD') >
               TO_CHAR(TO_DATE(IN_DATE, 'YYYY/MM/DD'), 'YYYY/MM/DD'))
           AND HRE.EMPID NOT LIKE '111111%'
              AND get_global_name(HRE.POST_GRADE_NO,'zh') || '(' || get_global_name(HRE.RANK_STATISTICS,'zh') || ')'
                   IN('MVP(Ⅰ)','MVP(Ⅱ)','EVP(Ⅰ)','EVP(Ⅱ)','RVP(Ⅰ)','RVP(Ⅱ)','GVP(Ⅰ)','GVP(Ⅱ)')
              AND HRE.MAIN_BUSINESS IN(IN_MAIN_BUSINESS1,IN_MAIN_BUSINESS2,IN_MAIN_BUSINESS3,IN_MAIN_BUSINESS4,IN_MAIN_BUSINESS5);           
 END IF;
  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_SSTPOST_FLAG;
/

