create or replace function GET_DEMISSION_RATE_DEPT_SPC_SH(IN_DATE_STR  VARCHAR2,
                                                          IN_PERSON_ID VARCHAR2,
                                                          IN_DEPTNO    VARCHAR2,
                                                          IN_NUMBER    VARCHAR2,
                                                          IN_CLUDE     VARCHAR2)
  return VARCHAR IS
  VAR_TOTAL VARCHAR(255);
begin
  begin
    IF IN_CLUDE = 'Y' THEN
      IF IN_NUMBER = '0' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_STARTED, 'YYYY.MM') <=
               TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR, 'YYYY.MM'), -1),
                       'YYYY.MM')
           AND (TO_CHAR(HR.DATE_LEFT, 'YYYY.MM') >
               TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR, 'YYYY.MM'), -1),
                        'YYYY.MM') OR HR.DATE_LEFT IS NULL);
      ELSIF IN_NUMBER = '1' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_STARTED, 'YYYY.MM') = IN_DATE_STR;
      ELSIF IN_NUMBER = '2' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_LEFT, 'YYYY.MM') = IN_DATE_STR;
      ELSIF IN_NUMBER = '3' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_STARTED, 'YYYY.MM') <= IN_DATE_STR
           AND (TO_CHAR(HR.DATE_LEFT, 'YYYY.MM') > IN_DATE_STR OR
               HR.DATE_LEFT IS NULL);
      END IF;
    ELSE
      IF IN_NUMBER = '0' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_STARTED, 'YYYY.MM') <=
               TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR, 'YYYY.MM'), -1),
                       'YYYY.MM')
           AND (TO_CHAR(HR.DATE_LEFT, 'YYYY.MM') >
               TO_CHAR(ADD_MONTHS(TO_DATE(IN_DATE_STR, 'YYYY.MM'), -1),
                        'YYYY.MM') OR HR.DATE_LEFT IS NULL);
      ELSIF IN_NUMBER = '1' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_STARTED, 'YYYY.MM') = IN_DATE_STR;
      ELSIF IN_NUMBER = '2' THEN
        SELECT 1
          INTO VAR_TOTAL
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = IN_PERSON_ID
           AND HR.DEPTNO = IN_DEPTNO
           AND TO_CHAR(HR.DATE_LEFT, 'YYYY.MM') = IN_DATE_STR
           AND (MONTHS_BETWEEN(NVL(HR.DATE_LEFT, TO_DATE('9999.12.31', 'YYYY.MM.DD')), HR.DATE_STARTED) >= 2 OR SUBSTR(IN_DATE_STR, 0，7) <>TO_CHAR(HR.DATE_LEFT, 'YYYY.MM'));
      ELSIF IN_NUMBER = '3' THEN
        SELECT NVL(GET_DEMISSION_RATE_DEPT_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO, '0','N'),0) +
               NVL(GET_DEMISSION_RATE_DEPT_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO, '1','N'),0)-
               NVL(GET_DEMISSION_RATE_DEPT_SPC_SH(IN_DATE_STR,IN_PERSON_ID,IN_DEPTNO, '2','N'),0)
          INTO VAR_TOTAL
          FROM DUAL;
      END IF;
    END IF;
  END;
  RETURN NVL(VAR_TOTAL, 0);
end GET_DEMISSION_RATE_DEPT_SPC_SH;
/

