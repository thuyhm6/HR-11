CREATE OR REPLACE FUNCTION "GET_EVS_GRADE_F" ( IN_PAYDATE   VARCHAR2,
                                                                                        IN_PERSONID VARCHAR2)
  RETURN VARCHAR IS
  VAR_EVS_GRADE           VARCHAR(2) ;
  VAR_PAMONTH             VARCHAR(6);
  VAR_CODENO             VARCHAR(10);
  /******************************************************************************
     NAME:       GET_EVS_GRADE_F
     PURPOSE:    获取评价等级

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/1/15   Esprince       1. Created this procedure.

  ******************************************************************************/
BEGIN
  SELECT TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAYDATE,'YYYY/MM/DD'),-1),'YYYYMM') INTO VAR_PAMONTH FROM DUAL;

  SELECT SC.CODE_NO INTO VAR_CODENO
  FROM SY_CODE SC
  WHERE SC.PARENT_CODE_NO = '14015039'
  AND SC.DESCRIPTION = SUBSTR(VAR_PAMONTH,5,2);

  BEGIN
       SELECT EVS.FINAL_GRADE INTO VAR_EVS_GRADE
          FROM EVS_OBJECT EVS
         WHERE ACTIVITY = '14015361'
            AND EVS_TYPE = 'performance'
            AND EVS.EVS_CYCLE = '14015039'
            AND EVS.PERSON_ID = IN_PERSONID
            AND EVS.EVS_YEAR = SUBSTR(VAR_PAMONTH,0,4)
            AND EVS.EVS_MONTH = VAR_CODENO;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_EVS_GRADE := '';
  END;

  RETURN VAR_EVS_GRADE;
END GET_EVS_GRADE_F;
/

