CREATE OR REPLACE FUNCTION "AR_GET_DAILY_STATUS"
(
  IN_PERSONID       VARCHAR2,
  IN_AR_DATE_STR VARCHAR2,
  IN_CPNY_ID     VARCHAR2
) RETURN VARCHAR2 IS
  VAR_STATUS          VARCHAR2(50);
  VAR_COUNT             NUMBER;
  /******************************************************************************
     NAME:       AR_GET_DAILY_STATUS
     PURPOSE:    根据日期，员工号 取得日状态，正式、试用、实习、离职等

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        07/25/2016   chenchao       1. Created this function.

     NOTES:

     Automatically available Auto Replace Keywords:
        Object Name:     AR_GET_DATETYPE
        Sysdate:         02/17/2006
        Date and Time:   02/17/2006, 02:22:49, and 02/17/2006 02:22:49
        Username:        Pennix (set in TOAD Options, Procedure Editor)
        Table Name:       (set in the "New PL/SQL Object" dialog)

  ******************************************************************************/
BEGIN
    /*获取当天员工状态信息*/
  BEGIN
    SELECT G.CONTENT
      INTO VAR_STATUS
      FROM HR_EMP_HISTORY_STATUS T,SY_GLOBAL_NAME G
     WHERE PERSON_ID = IN_PERSONID
       AND DATE_STR = IN_AR_DATE_STR
       AND T.CPNY_ID=IN_CPNY_ID
       AND T.EMP_TYPE_CODE = G.NO
       and g.language='zh'
       ;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_STATUS := NULL;
  END;

  RETURN VAR_STATUS;
END AR_GET_DAILY_STATUS;
/

