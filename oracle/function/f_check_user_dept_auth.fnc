CREATE OR REPLACE FUNCTION "F_CHECK_USER_DEPT_AUTH" ( V_DEPT_ID IN VARCHAR2
                                                  ,V_USER_NO IN VARCHAR2
                                                  ,V_AUTH_TYPE IN VARCHAR2
                                                 )
RETURN INTEGER
IS
/*
 * 判断是否有大区/支社 的权限
 * hr-人事 pa-工资
*/
  ret INTEGER := 0 ;
BEGIN
  IF v_dept_id IS NULL OR v_user_no IS NULL THEN
    RETURN 0;
  ELSE
    IF V_AUTH_TYPE = 'hr' THEN
      BEGIN
        SELECT count(0)
        INTO   ret
        FROM   sy_user_dept
        WHERE  user_no = v_user_no
        AND    deptno  = v_dept_id
        AND    ROWNUM  = 1;

      EXCEPTION
        WHEN Others THEN
          RETURN 0;
      END;
    ELSE
      IF V_AUTH_TYPE = 'pa' THEN
      BEGIN
         SELECT count(0)
         INTO   ret
         FROM PA_SUPERVISOR_INFO
         WHERE  PERSON_ID = (SELECT PERSON_ID
                               FROM SY_USER
                              WHERE USER_NO=V_USER_NO
                               AND    ROWNUM  = 1
                              )
         AND    deptno  = v_dept_id
         AND    ROWNUM  = 1;
      EXCEPTION
        WHEN Others THEN
          RETURN 0;
      END;
      END IF;
    END IF;
    RETURN ret;
  END IF;

END F_CHECK_USER_DEPT_AUTH;
/

