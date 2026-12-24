CREATE OR REPLACE FUNCTION "AR_GET_PRE_COUNT_NEW"(
                                                            IN_DIV_GP_TYPE  VARCHAR2,
                                                            IN_AR_DATE_STR  VARCHAR2)

  RETURN NUMBER IS
  EMP_CNT NUMBER := 0;

BEGIN

  BEGIN
        SELECT COUNT(DISTINCT AA.EMPID) NUMS
          INTO EMP_CNT
           FROM (
           SELECT CASE
                  WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'P' THEN 'P'
                  WHEN SUBSTR(SC.DESCRIPTION, 0, 1) = 'G' THEN 'G'
                 ELSE ''
                 END GPDIFF,
                 HR.*
          FROM
          HR_EMPLOYEE HR,SY_CODE SC
          WHERE HR.POST_GRADE_NO = SC.CODE_NO(+)
          AND   HR.EMPID  NOT LIKE '11111%'
          AND   HR.CPNY_ID = 'TSTO'
          AND   HR.ACTIVITY = '1'
          AND   TO_CHAR(HR.DATE_STARTED,'YYYYMMDD') <= IN_AR_DATE_STR
          AND  (HR.DATE_LEFT IS NULL OR TO_CHAR(HR.DATE_LEFT,'YYYYMMDD') >= IN_AR_DATE_STR)
           ) AA WHERE AA.GPDIFF = IN_DIV_GP_TYPE;
  EXCEPTION
    WHEN OTHERS THEN
      EMP_CNT := 0;
  END;
  RETURN EMP_CNT;
END AR_GET_PRE_COUNT_NEW;
/

