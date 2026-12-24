CREATE OR REPLACE FUNCTION "GET_PA_LASTMONTH_VALUE2" (IN_PERSON_ID   VARCHAR2,
                                           IN_PAY_SCHEDULE_NO VARCHAR2,
                                           IN_CPNY_ID   VARCHAR2,
                                           IN_FILED VARCHAR2,
                                           IN_DEFAULT_VALUE VARCHAR2)
  /******************************************************************************
     NAME:       GET_PA_LASTMONTH_VALUE
     PURPOSE:    获取上月工资的某个值   IN_PERSON_ID,IN_PA_SCHEDULE_NO,IN_CPNY_ID,IN_FILED

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_RETURN          NUMBER;
  VAR_STR             VARCHAR2(1000);
  VAR_SALARY_DISTIN_NO NUMBER;
  VAR_PAY_SCHEDULE_NO NUMBER;

BEGIN
  BEGIN
    /*--根据IN_PAY_SCHEDULE_NO获取工资区分
    SELECT PPST.SALARY_DISTIN_NO
      INTO VAR_SALARY_DISTIN_NO
      FROM PA_PAY_SCHEDULE PPST
     WHERE PPST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO;
    --根据工资区分获取同样的工资区分下的上一次工资的支付计划No
    SELECT PAY_SCHEDULE_NO INTO VAR_PAY_SCHEDULE_NO FROM(
          SELECT PPS.PAY_SCHEDULE_NO FROM PA_PAY_SCHEDULE PPS
          WHERE PPS.PAY_SCHEDULE_NO NOT IN(
          SELECT PPST.PAY_SCHEDULE_NO
          FROM PA_PAY_SCHEDULE PPST
          WHERE PPST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO)
          AND PPS.SALARY_DISTIN_NO = VAR_SALARY_DISTIN_NO
          ORDER BY PPS.PAY_DATE DESC)A
          WHERE ROWNUM = 1;*/


       VAR_STR :='SELECT ' || IN_FILED ||' FROM PA_SUMMARY_' || IN_CPNY_ID || ' T  WHERE T.PERSON_ID =  '''|| IN_PERSON_ID || '''' ||
                  ' AND T.PAY_SCHEDULE_NO = '|| IN_PAY_SCHEDULE_NO;
           -- DBMS_OUTPUT.put_line (VAR_STR);
     EXECUTE IMMEDIATE
           VAR_STR
         INTO VAR_RETURN;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN := IN_DEFAULT_VALUE;
    WHEN OTHERS THEN
      VAR_RETURN := IN_DEFAULT_VALUE;
  END;

  RETURN VAR_RETURN;
END ;
/

