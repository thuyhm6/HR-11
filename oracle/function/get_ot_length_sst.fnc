CREATE OR REPLACE FUNCTION "GET_OT_LENGTH_SST"(IN_AR_DATE_STR VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_OT_TIME     VARCHAR2)
  RETURN NUMBER IS
  VAR_OT_LENGTH NUMBER;
  /******************************************************************************
     NAME:       GET_OT_LENGTH_SST
     PURPOSE:    计算sst加班时长

  ******************************************************************************/
BEGIN
  BEGIN

    IF IN_FROM_TIME > IN_OT_TIME THEN
      SELECT (TO_DATE(IN_AR_DATE_STR || ' ' || IN_OT_TIME,
                      'YYYY.MM.DD HH24:MI') + 1 -
             TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                      'YYYY.MM.DD HH24:MI')) * 24
        INTO VAR_OT_LENGTH
        FROM DUAL;
    ELSE
      IF (IN_FROM_TIME <= '12:00' OR IN_FROM_TIME <= '12:30') AND (IN_OT_TIME >= '12:30' OR IN_OT_TIME >= '13:00') THEN
        SELECT (TO_DATE(IN_AR_DATE_STR || ' ' || IN_OT_TIME,
                        'YYYY.MM.DD HH24:MI') -
               TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                        'YYYY.MM.DD HH24:MI')) * 24 - 1
          INTO VAR_OT_LENGTH
          FROM DUAL;
           IF VAR_OT_LENGTH < 0 THEN
            VAR_OT_LENGTH := 0;
            END IF;
       ELSE
          SELECT (TO_DATE(IN_AR_DATE_STR || ' ' || IN_OT_TIME,
                        'YYYY.MM.DD HH24:MI') -
               TO_DATE(IN_AR_DATE_STR || ' ' || IN_FROM_TIME,
                        'YYYY.MM.DD HH24:MI')) * 24
          INTO VAR_OT_LENGTH
          FROM DUAL;
    END IF;
END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_OT_LENGTH := 0;
  END;

  RETURN VAR_OT_LENGTH;
END;
/

