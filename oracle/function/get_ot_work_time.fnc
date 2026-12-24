CREATE OR REPLACE FUNCTION "GET_OT_WORK_TIME" (IN_PERSON_ID VARCHAR2,
                                                 IN_APPLY_OT_DATE VARCHAR2,
                                                 IN_CPNY_ID       VARCHAR2,
                                                  IN_TESHU         VARCHAR2,
                                                 IN_FLAG          VARCHAR2
                                                  ) RETURN VARCHAR IS


 V_RETURN_TIME   VARCHAR2(30);
   V_SHIFT_NO   NUMBER;

     /******************************************************************************
     NAME:       GET_OT_WORK_TIME
     PURPOSE:   获取班次对应的开始结束时间

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        1/26/2015   zhaozhiyong       1. Created this PROCEDURE.

  ******************************************************************************/


BEGIN
     select GET_AR_SHIFTNO(IN_PERSON_ID, IN_APPLY_OT_DATE, IN_CPNY_ID) INTO V_SHIFT_NO FROM DUAL ;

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
                    IF IN_FLAG = 'A' THEN

                          SELECT  MAX(TO_CHAR( FROM_TIME, 'HH24:MI'))  INTO  V_RETURN_TIME
                            FROM AR_SHIFT020 A
                           WHERE A.SHIFT_NO = V_SHIFT_NO;
                    ELSE
                              SELECT  MIN(TO_CHAR( TO_TIME, 'HH24:MI'))  INTO  V_RETURN_TIME
                                        FROM AR_SHIFT020 A
                                              WHERE A.SHIFT_NO = V_SHIFT_NO;
                    END IF;

       END IF;
     RETURN V_RETURN_TIME;
END;
/

