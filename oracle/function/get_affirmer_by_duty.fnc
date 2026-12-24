CREATE OR REPLACE FUNCTION "GET_AFFIRMER_BY_DUTY"
(
  IN_PERSON_ID     VARCHAR2,
  IN_DUTY_NO       VARCHAR2,
  IN_APPLY_DEPT_NO VARCHAR2,
  IN_CPNY_ID       VARCHAR2
) RETURN VARCHAR2 IS
  V_AFFIRMER_PERSON_ID VARCHAR2(30);
  V_TEMP_DEPTNO      VARCHAR2(30);
  V_TEMP_DEPTNO_2    VARCHAR2(30);
  V_APP_EMP_DEPTNO   VARCHAR2(30);
  V_TEMP_DUTY_NO_NUM NUMBER;
  V_TEMP_STATUS_NO_NUM NUMBER;
BEGIN
  --如果申请者的部门为空(入职发令)，那么把入职部门赋给它。
  IF IN_APPLY_DEPT_NO IS NOT NULL THEN
    V_APP_EMP_DEPTNO := IN_APPLY_DEPT_NO;
  END IF;
  --判断体系内还是外
  SELECT COUNT(DUTY_NO) INTO V_TEMP_DUTY_NO_NUM FROM HR_DUTY HD WHERE HD.DUTY_NO = IN_DUTY_NO;
  --取得申请者自己的部门NO
  IF V_APP_EMP_DEPTNO IS NULL THEN
    BEGIN
      SELECT HE.DEPTNO
        INTO V_APP_EMP_DEPTNO
        FROM HR_EMPLOYEE   HE,
             HR_DEPARTMENT HD
       WHERE HE.DEPTNO = HD.DEPTNO
         AND HE.PERSON_ID = IN_PERSON_ID
         AND HE.CPNY_ID = IN_CPNY_ID;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_APP_EMP_DEPTNO := '';
      WHEN OTHERS THEN
        -- Consider logging the error and then re-raise
        RAISE;
    END;
  END IF;
  IF V_TEMP_DUTY_NO_NUM > 0 THEN
    -- 体系内
    --先取申请者本部门的，相应职责的人
    BEGIN
      SELECT HE.PERSON_ID
        INTO V_AFFIRMER_PERSON_ID
        FROM HR_EMPLOYEE HE
       WHERE HE.DEPTNO = V_APP_EMP_DEPTNO
         AND HE.DUTY_NO = IN_DUTY_NO
         AND HE.STATUS_CODE <> '1375'
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_AFFIRMER_PERSON_ID := '';
      WHEN OTHERS THEN
        -- Consider logging the error and then re-raise
        RAISE;
    END;
    --如果沒找到，那麼去申請者上一級部門去找，相應职责的人
    IF V_AFFIRMER_PERSON_ID IS NULL THEN
      V_TEMP_DEPTNO := V_APP_EMP_DEPTNO;
      WHILE (GET_PARENT_DEPTNO(V_TEMP_DEPTNO, IN_CPNY_ID) IS NOT NULL)
      LOOP
        V_TEMP_DEPTNO := GET_PARENT_DEPTNO(V_TEMP_DEPTNO, IN_CPNY_ID);
        BEGIN
          SELECT HE.PERSON_ID
            INTO V_AFFIRMER_PERSON_ID
            FROM HR_EMPLOYEE HE
           WHERE HE.DEPTNO = V_TEMP_DEPTNO
             AND HE.DUTY_NO = IN_DUTY_NO
             AND ROWNUM = 1
             AND HE.STATUS_CODE <> '1375';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            V_AFFIRMER_PERSON_ID := '';
          WHEN OTHERS THEN
            -- Consider logging the error and then re-raise
            RAISE;
        END;
        IF V_AFFIRMER_PERSON_ID IS NOT NULL THEN
          EXIT;
        END IF;
      END LOOP;
    END IF;
    IF V_AFFIRMER_PERSON_ID = IN_PERSON_ID THEN
      V_AFFIRMER_PERSON_ID := '';
    END IF;
  ELSE
    --体系外
    --先取申请者本部门的，相应职责的人
    --判断是否是按部门条件区分的
    SELECT DEPT_NO
      INTO V_TEMP_DEPTNO_2
      FROM SY_AFFIRMOR_LIST
     WHERE SY_AFFIRMOR_LIST.DUTY_NO = IN_DUTY_NO
       AND SY_AFFIRMOR_LIST.CPNY_ID = IN_CPNY_ID
       AND ROWNUM = 1;
    --无部门区分
    IF V_TEMP_DEPTNO_2 IS NULL THEN
      SELECT PERSON_ID
        INTO V_AFFIRMER_PERSON_ID
        FROM SY_AFFIRMOR_LIST
       WHERE SY_AFFIRMOR_LIST.DUTY_NO = IN_DUTY_NO
         AND SY_AFFIRMOR_LIST.CPNY_ID = IN_CPNY_ID
         AND ROWNUM = 1;
    ELSE
      --有部门区分
      BEGIN
         SELECT PERSON_ID
           INTO V_AFFIRMER_PERSON_ID
           FROM (SELECT SY.PERSON_ID
                   FROM HR_DEPARTMENT T, SY_AFFIRMOR_LIST SY
                  WHERE EXISTS (SELECT *
                           FROM HR_DEPARTMENT B1
                          WHERE B1.DEPTNO = T.DEPTNO
                          START WITH B1.DEPTNO = V_APP_EMP_DEPTNO
                         CONNECT BY PRIOR B1.PARENT_DEPT_NO = B1.DEPTNO)
                    AND T.DEPTNO = SY.DEPT_NO
                    AND SY.DUTY_NO = IN_DUTY_NO
                    AND T.DEPTNO IN
                        (SELECT S.DEPT_NO
                           FROM SY_AFFIRMOR_LIST S
                          WHERE S.DUTY_NO = IN_DUTY_NO
                            AND S.CPNY_ID = IN_CPNY_ID)
                  ORDER BY PERSON_ID DESC) TT
          WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_AFFIRMER_PERSON_ID := '';
        WHEN OTHERS THEN
          -- Consider logging the error and then re-raise
          RAISE;
      END;
    END IF;
    SELECT PERSON_ID INTO V_TEMP_STATUS_NO_NUM FROM HR_EMPLOYEE WHERE PERSON_ID = V_AFFIRMER_PERSON_ID;
    IF V_TEMP_STATUS_NO_NUM = 1375 THEN
      V_AFFIRMER_PERSON_ID := '';
    END IF;
    IF V_AFFIRMER_PERSON_ID = IN_PERSON_ID THEN
      V_AFFIRMER_PERSON_ID := '';
    END IF;
  END IF;
  RETURN V_AFFIRMER_PERSON_ID;
END;
/

