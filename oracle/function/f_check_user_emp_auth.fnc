CREATE OR REPLACE FUNCTION "F_CHECK_USER_EMP_AUTH" ( V_EMP_TYPE_CODE IN VARCHAR2
                                                  ,V_USER_NO IN VARCHAR2
                                                  ,V_CPNY_ID IN VARCHAR2
                                                  ,V_AUTH_TYPE IN VARCHAR2
                                                 )
RETURN INTEGER
IS
/*
 * 判断是否有人员类型 权限
 * hr-人事 pa-工资
*/
  ret INTEGER := 0 ;
  V_PERSON_ID        VARCHAR2(50);
  V_USER_NAME        VARCHAR2(50);
  V_PASSWORD         VARCHAR2(50);
  V_PASSWORD_FIRST   VARCHAR2(50);
  V_PASSWORD_SECOND  VARCHAR2(50);
  V_PASSWORD_THIRD   VARCHAR2(50);
BEGIN
  IF V_AUTH_TYPE = 'CHECK_PASSWORD' THEN
    BEGIN
         SELECT PERSON_ID,   USER_NAME,   PASSWORD,   PASSWORD_FIRST,   PASSWORD_SECOND,   PASSWORD_THIRD
          INTO  V_PERSON_ID, V_USER_NAME, V_PASSWORD, V_PASSWORD_FIRST, V_PASSWORD_SECOND, V_PASSWORD_THIRD
         FROM SY_USER WHERE PERSON_ID = V_USER_NO;
         IF V_USER_NAME  = V_PASSWORD THEN
           ret := 2;
           END IF;
      EXCEPTION
        WHEN Others THEN
          RETURN 0;
      END;
    ELSE
  IF V_EMP_TYPE_CODE IS NULL OR v_user_no IS NULL THEN
    IF V_EMP_TYPE_CODE IS NULL THEN
       RETURN 1;
    ELSE
       RETURN 0;
    END IF;
  ELSE
    IF V_AUTH_TYPE = 'hr' THEN
      BEGIN
         SELECT count(0)
           INTO ret
           FROM HR_JOB_TYPE_SETUP P
          WHERE P.JOBTYPE_GROUP_NO IN
             (SELECT EMP_TYPE_CODE
                FROM SY_SUPERVISOR_EMPTYPE_INFO
               WHERE PERSON_ID =(SELECT PERSON_ID
                                   FROM SY_USER
                                  WHERE USER_NO=V_USER_NO)
              )
            AND JOBTYPE_NO = V_EMP_TYPE_CODE
            AND CPNY_ID    = V_CPNY_ID;
      EXCEPTION
        WHEN Others THEN
          RETURN 0;
      END;
    END IF;
    END IF;
  END IF;
    RETURN ret;

END F_CHECK_USER_EMP_AUTH;
/

