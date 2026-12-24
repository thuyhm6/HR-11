CREATE OR REPLACE FUNCTION "GET_DEMISSION_RATE_SPC_SH"(IN_DATE_STR VARCHAR2,
                                                       IN_PERSON_ID VARCHAR2,
                                                       IN_DEPTNO VARCHAR2,
                                                       IN_POST_FAMILY    VARCHAR2,
                                                       IN_NUMBER     VARCHAR2,
                                                       IN_CLUDE VARCHAR2
                                                        )

  RETURN VARCHAR IS
  VAR_TOTAL VARCHAR(255);
  /**
   * SH离职率计算 
   * IN_NUMBER 0：期初 1：入社  2：离职 3：期末
   * IN_POST_FAMILY GLB:管理部 YYB:运营部 SCB：生产部 
   *              
   */
BEGIN
  BEGIN
    IF IN_CLUDE = 'Y' THEN 
       IF IN_NUMBER = '0' THEN 
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) ;
         END IF;
       ELSIF IN_NUMBER = '1' THEN
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
               AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                   AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
            SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
              AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR ;
         END IF;
       ELSIF IN_NUMBER = '2' THEN 
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR ;
         END IF;
       ELSIF IN_NUMBER = '3' THEN 
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= IN_DATE_STR
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > IN_DATE_STR OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= IN_DATE_STR
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > IN_DATE_STR OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= IN_DATE_STR
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > IN_DATE_STR OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= IN_DATE_STR
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > IN_DATE_STR OR HR.DATE_LEFT IS NULL) ;
         END IF;
       END IF;
   ELSE
       IF IN_NUMBER = '0' THEN 
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  --AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                 -- AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                 -- AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
             SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                 -- AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') <= TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM')
                  AND (TO_CHAR(HR.DATE_LEFT,'YYYY.MM') > TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR,'YYYY.MM'),-1),'YYYY.MM') OR HR.DATE_LEFT IS NULL) ;
         END IF;
       ELSIF IN_NUMBER = '1' THEN
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
            --AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
               AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                   AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
               --   AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
             SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                --  AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
            SELECT 1 INTO VAR_TOTAL--新入职
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
              --    AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
              AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_STARTED,'YYYY.MM') = IN_DATE_STR ;
         END IF;
       ELSIF IN_NUMBER = '2' THEN 
         IF IN_POST_FAMILY = '14015813' THEN
           IF IN_DEPTNO = 'GLB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH01','SH02','SH0403')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'YYB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH03','SH05','SH07')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           ELSIF IN_DEPTNO = 'SCB' THEN
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR 
                  AND EXISTS (SELECT *
                              FROM HR_DEPARTMENT B1
                             WHERE B1.DEPTNO = HR.DEPTNO
                             START WITH B1.DEPTNO IN ('SH04','SH06')
                           CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO) ;
           END IF;
         ELSE
              SELECT 1 INTO VAR_TOTAL
              FROM HR_EMPLOYEE HR
              WHERE HR.PERSON_ID = IN_PERSON_ID
                  AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT,TO_DATE('9999.12.31','YYYY.MM.DD')),HR.DATE_STARTED)>=2 OR SUBSTR(IN_DATE_STR,0，7) <> TO_CHAR(HR.DATE_LEFT,'YYYY.MM'))
                  AND HR.POST_FAMILY = IN_POST_FAMILY
                  AND TO_CHAR(HR.DATE_LEFT,'YYYY.MM') = IN_DATE_STR ;
         END IF;
       ELSIF IN_NUMBER = '3' THEN 
         SELECT  NVL(GET_DEMISSION_RATE_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO,IN_POST_FAMILY,'0','N'),0)+
                    NVL(GET_DEMISSION_RATE_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO,IN_POST_FAMILY,'1','N'),0)-
                     NVL(GET_DEMISSION_RATE_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO,IN_POST_FAMILY,'2','N'),0) INTO VAR_TOTAL
                FROM DUAL;
       END IF;     
     END IF;   
  END;
  RETURN NVL(VAR_TOTAL,0);
END GET_DEMISSION_RATE_SPC_SH;
/

