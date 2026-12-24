CREATE OR REPLACE FUNCTION "AR_GET_TSTOLEAVE_FLAG2"(IN_DATE  VARCHAR2,
                                                            IN_POST_FAMILY  VARCHAR2,
                                                              IN_TYPE  VARCHAR2)

  RETURN VARCHAR2 IS
  EMP_CNT NUMBER := 0;
  hr_sql VARCHAR2(2000);

BEGIN
    BEGIN 
   IF IN_TYPE IS NULL  THEN 

     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
            and  HRE.DATE_LEFT -hre.date_started<31   
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
            
            
   ELSIF  IN_TYPE='1' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
          and  HRE.DATE_LEFT -hre.date_started between 32 and  92

            
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
      ELSIF  IN_TYPE='2' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
            
       ELSIF  IN_TYPE='3' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
             and  HRE.DATE_LEFT -hre.date_started between 93 and  184
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
            
              ELSIF  IN_TYPE='4' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
             and  HRE.DATE_LEFT -hre.date_started between 185 and  365
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
            
              ELSIF  IN_TYPE='5' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
             and  HRE.DATE_LEFT -hre.date_started between 366 and  830
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
            
              ELSIF  IN_TYPE='6' THEN    
     SELECT COUNT(DISTINCT HRE.EMPID) NUMS
          INTO EMP_CNT
           FROM HR_EMPLOYEE HRE
          WHERE HRE.CPNY_ID = 'TSTO'
            AND HRE.ACTIVITY = '1'
             and  HRE.DATE_LEFT -hre.date_started> 830
            AND HRE.Post_Grade_No IN(select COLUMN_VALUE    from table(hr_splitstr(IN_POST_FAMILY,',')))
            AND TO_CHAR(HRE.DATE_LEFT,'YYYY.MM.DD') < IN_DATE  AND HRE.DATE_LEFT IS NOT NULL;
         END IF;                
            
  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_TSTOLEAVE_FLAG2;
/

