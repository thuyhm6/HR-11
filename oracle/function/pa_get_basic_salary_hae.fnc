CREATE OR REPLACE FUNCTION PA_GET_BASIC_SALARY_HAE (
                                             IN_PAY_DATE VARCHAR2,
                                             IN_POST_GRADE_NO VARCHAR2,
                                             IN_PAY_STEP_NO    VARCHAR2,
                                              IN_CPNY_ID   VARCHAR2 )
   RETURN NUMBER
IS
   VAR_BASE_PAY NUMBER:=0;

/******************************************************************************
   NAME:       PA_GET_BASIC_SALARY_HAE
   PURPOSE:

   REVISIONS:
   VER        DATE        AUTHOR           DESCRIPTION
   ---------  ----------  ---------------  ------------------------------------
   1.0        12/01/2018  CHENCHAO       1. CREATED THIS FUNCTION.

   NOTES:
******************************************************************************/
BEGIN



   BEGIN

              SELECT AC.BASE_PAY
              INTO  VAR_BASE_PAY
              FROM PA_GRADE_HAOFENG AC
              WHERE AC.CPNY_ID=IN_CPNY_ID
              AND AC.POST_GRADE_NO=IN_POST_GRADE_NO
              AND AC.PAY_STEP=IN_PAY_STEP_NO
              AND TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY-MM-DD'),'YYYYMM') BETWEEN AC.START_MONTH
                AND NVL(AC.END_MONTH,'299912') ;
      EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         VAR_BASE_PAY:=0;
   END;

    RETURN VAR_BASE_PAY ;

END PA_GET_BASIC_SALARY_HAE ;
/

