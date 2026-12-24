CREATE OR REPLACE FUNCTION "GET_OT_START_ENDTIME" (IN_PERSON_ID VARCHAR2,
                                                 IN_APPLY_OT_DATE VARCHAR2,
                                                 IN_CPNY_ID       VARCHAR2,
                                                 IN_EMP_TYPE_CODE     VARCHAR2,
                                                 IN_TESHU         VARCHAR2,
                                                 IN_FLAG          VARCHAR2
                                                  ) RETURN VARCHAR IS


 V_RETURN_TIME   VARCHAR2(30);
   V_COUNT       NUMBER(10);
   V_FROM_TIME   DATE;
   V_TO_TIME     DATE;
   V_SHIFT_NO   NUMBER;

     /******************************************************************************
     NAME:       VALIDATE_OT_APPLY
     PURPOSE:   加班的取默认开始结束时间

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        1/26/2015   wangqiang       1. Created this PROCEDURE.

  ******************************************************************************/


BEGIN

     select GET_AR_SHIFTNO(IN_PERSON_ID, IN_APPLY_OT_DATE, IN_CPNY_ID) INTO V_SHIFT_NO FROM DUAL ;


      IF 'LGEQH' = IN_CPNY_ID AND IN_EMP_TYPE_CODE = '211794' AND IN_TESHU = '1440' THEN

                   IF IN_FLAG  = 'A' THEN
                        V_RETURN_TIME := '17:15';
                   ELSE
                       V_RETURN_TIME := '20:30';
                   END IF;
      ELSIF       'LGETA' = IN_CPNY_ID AND IN_EMP_TYPE_CODE = '211792' THEN

                   IF  IN_TESHU = '1440' THEN
                         IF IN_FLAG = 'A' THEN
                             V_RETURN_TIME := '17:30';
                         ELSE
                             V_RETURN_TIME := '20:30';
                         END IF;

                   ELSIF IN_TESHU = '1441' THEN
                         IF IN_FLAG = 'A' THEN
                             V_RETURN_TIME := '08:00';
                         ELSE
                             V_RETURN_TIME := '17:00';
                         END IF;

                   ELSIF IN_TESHU = '1442' THEN
                         IF IN_FLAG = 'A' THEN
                             V_RETURN_TIME := '08:00';
                         ELSE
                             V_RETURN_TIME := '17:00';
                         END IF;
                   END IF;
     ELSE

         IF  IN_TESHU = '1441' OR  IN_TESHU = '1442'  THEN
                    IF IN_FLAG = 'A' THEN

                          SELECT  MAX(TO_CHAR( FROM_TIME, 'HH24:MI'))  INTO  V_RETURN_TIME
                            FROM AR_SHIFT020 A
                           WHERE A.SHIFT_NO = V_SHIFT_NO;
                    ELSE
                              SELECT  MAX(TO_CHAR( TO_TIME, 'HH24:MI'))  INTO  V_RETURN_TIME
                                        FROM AR_SHIFT020 A
                                              WHERE A.SHIFT_NO = V_SHIFT_NO;
                    END IF;

         ELSE
           SELECT NVL(MAX(OT_TIME_START), '00:00')
            INTO V_RETURN_TIME
            FROM AR_SHIFT010 A
           WHERE A.SHIFT_NO = V_SHIFT_NO;

         END IF;



     END IF;



     RETURN V_RETURN_TIME;
END;
/

