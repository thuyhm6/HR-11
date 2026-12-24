CREATE OR REPLACE FUNCTION "F_GET_APPLY_OT_DEPTNAME" (P_APPLY_NO IN VARCHAR2,
                                                P_LANGUAGE IN VARCHAR2,
                                                p_APPLY_TYPE IN VARCHAR2)
  RETURN VARCHAR2 IS

  -- Person      Date    Comments
  -- ---------   ------  -------------------------------------------
  -- jiahch  20140823   取决策线部门--申请部门

  RETURN_DEPTNAME VARCHAR2(100) := '';
BEGIN

  IF p_APPLY_TYPE = 'BATCH'
  THEN
     BEGIN
        SELECT C.ORG_NAME_LOCAL
          INTO RETURN_DEPTNAME
          FROM ESS_APPLY_OT_BATCH A, HR_EMPLOYEE B, HR_DEPARTMENT C
         WHERE A.PERSON_ID = B.PERSON_ID
           AND B.DEPTNO = C.DEPTNO(+)
           AND A.APPLY_NO = P_APPLY_NO
           AND ROWNUM = 1;

     EXCEPTION
           WHEN NO_DATA_FOUND THEN
              RETURN_DEPTNAME := '';
            WHEN OTHERS THEN
              RETURN_DEPTNAME:= '';
      END;
  ELSIF p_APPLY_TYPE = 'PERSON'
  THEN
    BEGIN
       SELECT C.ORG_NAME_LOCAL
        INTO RETURN_DEPTNAME
        FROM ESS_APPLY_OT A, HR_EMPLOYEE B, HR_DEPARTMENT C
       WHERE A.PERSON_ID = B.PERSON_ID
         AND B.DEPTNO = C.DEPTNO(+)
         AND A.APPLY_NO = P_APPLY_NO
         AND ROWNUM = 1;

    EXCEPTION
         WHEN NO_DATA_FOUND THEN
          RETURN_DEPTNAME := '';
        WHEN OTHERS THEN
          RETURN_DEPTNAME:= '';
     END;
  ELSE
      RETURN_DEPTNAME:= '';
  END IF;
  RETURN RETURN_DEPTNAME;
END;
/

