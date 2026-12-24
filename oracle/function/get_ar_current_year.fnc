CREATE OR REPLACE FUNCTION "GET_AR_CURRENT_YEAR" (IN_PERSON_ID   VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2)
  RETURN NUMBER IS
  VAR_AR_MONTH          VARCHAR2(10);
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据员工号取出员工该天属于哪个考勤年

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        12/23/2014   WEIZHENGCHEN       1. Created this function.

  ******************************************************************************/
BEGIN
  BEGIN
    IF IN_CPNY_ID = 'LGECH' THEN
      VAR_AR_MONTH := TO_CHAR(SYSDATE,'YYYY');
    ELSE
     --获取当前考勤月
     SELECT get_ar_month_lge(SYSDATE,IN_CPNY_ID,GET_AR_STATNO(IN_PERSON_ID, IN_CPNY_ID))
            INTO VAR_AR_MONTH FROM DUAL;
     IF VAR_AR_MONTH IS NULL THEN
       VAR_AR_MONTH := TO_CHAR(SYSDATE,'YYYY');
     ELSE
       VAR_AR_MONTH := SUBSTR(VAR_AR_MONTH ,1,4);
     END IF;
    END IF;
  EXCEPTION
     WHEN OTHERS
      THEN
       VAR_AR_MONTH := TO_CHAR(SYSDATE,'YYYY');
  END;
  RETURN VAR_AR_MONTH;
END ;
/

