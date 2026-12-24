CREATE OR REPLACE FUNCTION "GET_MID_OTHER_BONUS_TSTO" (IN_TIME_STARTED DATE)
  /******************************************************************************
     NAME:       GET_MID_OTHER_BONUS_TSTO
     PURPOSE:    获取中秋金例外奖金基准

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_RETURN          NUMBER;

BEGIN
  BEGIN
         SELECT MAX(PPDO.RETURN_VALUE) INTO VAR_RETURN
            FROM PA_PARAM_DATA_OTHER PPDO
           WHERE PPDO.PARAM_NO = 200
              AND PPDO.FIELD1_VALUE = 'TSTO'
              AND PPDO.END_MONTH = TO_CHAR(IN_TIME_STARTED,'YYYYMM');

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_RETURN := 0;
      WHEN OTHERS THEN
        VAR_RETURN := 0;
    END;

  RETURN VAR_RETURN;
END ;
/

