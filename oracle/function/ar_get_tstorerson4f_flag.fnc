CREATE OR REPLACE FUNCTION "AR_GET_TSTORERSON4F_FLAG"(IN_DEPTNO1      VARCHAR2,
                                                     IN_DEPTNO2      VARCHAR2,
                                                     IN_DEPTNO3      VARCHAR2,
                                                     IN_DEPTNO4      VARCHAR2,
                                                     IN_DEPTNO5      VARCHAR2,
                                                     IN_DEPTNO6     VARCHAR2,
                                                     IN_DEPTNO7      VARCHAR2,
                                                     IN_DEPTNO8      VARCHAR2,
                                                     IN_DEPTNO9      VARCHAR2)

  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN

  BEGIN
           SELECT COUNT(DISTINCT HRE.EMPID) NUMS
             INTO EMP_CNT
             FROM HR_EMPLOYEE HRE
            WHERE HRE.CPNY_ID = 'TSTO'
              AND HRE.EMP_OFFICE = '15119'
              AND HRE.ACTIVITY = '1'
              AND HRE.EMP_TYPE_CODE NOT IN('10420','10418')
              AND HRE.DEPTNO IN(IN_DEPTNO1,IN_DEPTNO2,IN_DEPTNO3,IN_DEPTNO4,IN_DEPTNO5,IN_DEPTNO6,IN_DEPTNO7,IN_DEPTNO8,IN_DEPTNO9);

     EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_TSTORERSON4F_FLAG;
/

