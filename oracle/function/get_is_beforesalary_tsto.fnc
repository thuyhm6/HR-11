CREATE OR REPLACE FUNCTION "GET_IS_BEFORESALARY_TSTO" (IN_PERSON_ID   VARCHAR2,
                                           IN_PAY_DATE VARCHAR2,
                                           IN_PAY_SCHEDULE_NO VARCHAR2)
  /******************************************************************************
     NAME:       GET_IS_BEFORESALARY_TSTO
     PURPOSE:    判断是否本月已经发放过工资

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_FLAG        NUMBER := 0;

BEGIN
  BEGIN
  
  SELECT COUNT(PST.PAY_SCHEDULE_NO)INTO VAR_FLAG
     FROM PA_SUMMARY_TSTO PST
    WHERE PST.PERSON_ID = IN_PERSON_ID
      AND PST.PAY_SCHEDULE_NO <> IN_PAY_SCHEDULE_NO
      AND TO_CHAR(TO_DATE(PST.PAY_DATE,'YYYY/MM/DD'),'YYYYMM') = TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY/MM/DD'),'YYYYMM')
      AND TO_CHAR(TO_DATE(PST.PAY_DATE,'YYYY/MM/DD'),'YYYY/MM/DD') < TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY/MM/DD'),'YYYY/MM/DD');
  
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_FLAG := 0;
    WHEN OTHERS THEN
      VAR_FLAG := 0;
  END;

  RETURN VAR_FLAG;
END ;
/

