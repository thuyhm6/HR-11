CREATE OR REPLACE FUNCTION "GET_ARSHIFT_DATETYPE" ( IN_SHIFT_NO VARCHAR2,
                                           IN_CPNY_ID      VARCHAR2)
  RETURN NUMBER IS
  VAR_DATETYPE          NUMBER;
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据日期与员工号取出员工该天的日期类型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        02/17/2006   Pennix       1. Created this function.

     NOTES:

     Automatically available Auto Replace Keywords:
        Object Name:     AR_GET_DATETYPE
        Sysdate:         02/17/2006
        Date and Time:   02/17/2006, 02:22:49, and 02/17/2006 02:22:49
        Username:        Pennix (set in TOAD Options, Procedure Editor)
        Table Name:       (set in the "New PL/SQL Object" dialog)

  ******************************************************************************/
BEGIN


  BEGIN
    -- 取公司日历表中的数据类型
    SELECT T.DATATYPE INTO VAR_DATETYPE FROM AR_SHIFT010 T WHERE T.SHIFT_NO=IN_SHIFT_NO AND T.CPNY_ID=IN_CPNY_ID;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_DATETYPE := 1440;
  END;

  RETURN VAR_DATETYPE;
END ;
/

