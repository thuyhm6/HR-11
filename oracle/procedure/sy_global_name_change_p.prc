CREATE OR REPLACE PROCEDURE "SY_GLOBAL_NAME_CHANGE_P" (IN_NO          IN VARCHAR2,
                                                    IN_LANGUAGE    IN VARCHAR2,
                                                    IN_CONTENT     IN VARCHAR2,
                                                    IN_OPERATOR_BY IN VARCHAR2,
                                                    OUT_RETURN_STR OUT VARCHAR2)
  AUTHID CURRENT_USER IS

  VAR_COUNT INT;
  VAR_C_STR VARCHAR2(10000);
  /******************************************************************************
     NAME:       SY_GLOBAL_NAME_CHANGE_P
     PURPOSE:    SY_GLOBAL_NAM 根据 no 和 language 改变 content，
                 如果language没有就Insert一条

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        01/31/2013   Yorio       1. init company.
  ******************************************************************************/
BEGIN
  BEGIN

    SELECT COUNT(NO)
      INTO VAR_COUNT
      FROM SY_GLOBAL_NAME T
     WHERE T.LANGUAGE = IN_LANGUAGE
       AND T.NO = IN_NO;

  EXCEPTION
    WHEN OTHERS THEN
      OUT_RETURN_STR := ' select SY_GLOBAL_NAME error ';
      RETURN;
  END;

  IF VAR_COUNT > 0 THEN
    --update

    BEGIN

      VAR_C_STR := 'UPDATE SY_GLOBAL_NAME T SET T.CONTENT = :1, T.UPDATE_DATE = SYSDATE, T.UPDATED_BY = :2 WHERE T.LANGUAGE = :3 AND T.NO = :4 ';

      EXECUTE IMMEDIATE VAR_C_STR
        USING IN_CONTENT, IN_OPERATOR_BY, IN_LANGUAGE, IN_NO;

      COMMIT;
      OUT_RETURN_STR := ' update SY_GLOBAL_NAME success ';
    EXCEPTION
      WHEN OTHERS THEN
        OUT_RETURN_STR := ' update SY_GLOBAL_NAME error ';
        RETURN;
    END;
  ELSE
    --insert

    BEGIN
      VAR_C_STR := ' INSERT INTO SY_GLOBAL_NAME (SEQ, NO, LANGUAGE, CONTENT, CREATED_BY, CREATE_DATE)' ||
                   ' VALUES (SY_GLOBAL_SEQ.NEXTVAL, :1, :2, :3, :4, SYSDATE)';
      EXECUTE IMMEDIATE VAR_C_STR
        USING IN_NO, IN_LANGUAGE, IN_CONTENT, IN_OPERATOR_BY;
      COMMIT;
      OUT_RETURN_STR := ' insert SY_GLOBAL_NAME success ';
    EXCEPTION
      WHEN OTHERS THEN
        OUT_RETURN_STR := ' insert SY_GLOBAL_NAME error ';
        RETURN;
    END;
  END IF;

END;
/

