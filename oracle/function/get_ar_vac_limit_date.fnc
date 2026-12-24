CREATE OR REPLACE FUNCTION "GET_AR_VAC_LIMIT_DATE" (IN_PERSON_ID   VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2,
                                           IN_FLAG         VARCHAR2)
  RETURN VARCHAR2 IS
  VAR_AR_DATE_STR  	      VARCHAR2(15);
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据员工号取出员工该年年假的截止日期

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        12/29/2014   WEIZHENGCHEN       1. Created this function.

  ******************************************************************************/
BEGIN
  BEGIN
    --CH按自然年限制
    IF IN_CPNY_ID = 'LGECH' THEN
      IF IN_FLAG = 'E' THEN
        VAR_AR_DATE_STR := TO_CHAR(TO_DATE(TO_CHAR(SYSDATE,'YYYY') || '-12-31','YYYY-MM-DD') + 1 ,'YYYY-MM-DD');
      ELSE
        VAR_AR_DATE_STR := TO_CHAR(SYSDATE,'YYYY') || '-01-01';
      END IF;
    ELSE
      --生产法人按考勤年做限制
      IF IN_FLAG = 'E' THEN
        VAR_AR_DATE_STR := TO_CHAR(get_ar_end_date(GET_AR_CURRENT_YEAR(IN_PERSON_ID, IN_CPNY_ID) || '12',
                                             IN_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID)) + 1,'YYYY-MM-DD');
      ELSE
          VAR_AR_DATE_STR := TO_CHAR(get_ar_start_date(GET_AR_CURRENT_YEAR(IN_PERSON_ID, IN_CPNY_ID) || '01',
                                             IN_CPNY_ID,
                                            GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID)),'YYYY-MM-DD');
      END IF;
    END IF;
  EXCEPTION
     WHEN OTHERS
      THEN
      IF IN_FLAG = 'E' THEN
        VAR_AR_DATE_STR := TO_CHAR(SYSDATE,'YYYY') || '-12-31';
      ELSE
        VAR_AR_DATE_STR := TO_CHAR(SYSDATE,'YYYY') || '-01-01';
      END IF;
  END;
  RETURN VAR_AR_DATE_STR;
END ;
/

