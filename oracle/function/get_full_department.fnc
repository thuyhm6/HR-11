CREATE OR REPLACE FUNCTION "GET_FULL_DEPARTMENT" (IN_PERSON_ID VARCHAR2,
                                                IN_CPNY_ID      VARCHAR2,
                                                IN_LEVEL    NUMBER,
                                                IN_LANGUAGE        VARCHAR2)
  RETURN VARCHAR2 IS
  V_COUNT       NUMBER := 0;
  V_PARENT_DEPTNO VARCHAR2(20) := '';
  V_DEPT_LEVEL VARCHAR2(20) := '';
  V_TEMP_NAME VARCHAR2(100) := '';
  V_FULL_NAME VARCHAR2(100);

  /******************************************************************************

     NAME    :    -- GET_FULL_DEPARTMENT
     PURPOSE :    -- 取部门名称 用-相连
     IMPUT   :    -- IN_PERSON_ID 工号,  IN_CPNY_ID 公司ID, IN_LEVEL 级数, IN_LANGUAGE 语言
     OUTPUT  :    -- none
     Author  :    -- jiahc
     CreateDate : -- 2012-6-11 17:30:00
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN

  BEGIN

     SELECT HD.DEPT_LEVEL, HDN.CONTENT INTO V_DEPT_LEVEL, V_FULL_NAME
              FROM HR_DEPARTMENT HD,
                   HR_DEPARTMENT_NAME HDN
              WHERE HD.DEPTNO = HDN.DEPTNO(+)
                AND HDN.LANGUAGE(+) = IN_LANGUAGE
                AND HD.CPNY_ID = IN_CPNY_ID
                AND HD.DEPTNO IN
                    (SELECT DEPTNO FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID);

     IF V_DEPT_LEVEL <> '1'
     THEN

        WHILE V_COUNT <= IN_LEVEL
        LOOP
             IF V_COUNT = 0
             THEN
                SELECT HDN.CONTENT, HD.PARENT_DEPT_NO INTO V_FULL_NAME, V_PARENT_DEPTNO
                FROM HR_DEPARTMENT HD,
                     HR_DEPARTMENT_NAME HDN
                WHERE HD.DEPTNO = HDN.DEPTNO(+)
                  AND HDN.LANGUAGE(+) = IN_LANGUAGE
                  AND HD.CPNY_ID = IN_CPNY_ID
                  AND HD.DEPTNO IN
                      (SELECT DEPTNO FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID);

             ELSE
                SELECT HDN.CONTENT, HD.PARENT_DEPT_NO INTO V_TEMP_NAME, V_PARENT_DEPTNO
                FROM HR_DEPARTMENT HD,
                     HR_DEPARTMENT_NAME HDN
                WHERE HD.DEPTNO = HDN.DEPTNO(+)
                  AND HDN.LANGUAGE(+) = IN_LANGUAGE
                  AND HD.CPNY_ID = IN_CPNY_ID
                  AND HD.DEPTNO = V_PARENT_DEPTNO;

                V_FULL_NAME := V_TEMP_NAME || '-' || V_FULL_NAME;
             END IF;

             V_COUNT := V_COUNT + 1;
        END LOOP;
      END IF;

  EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_FULL_NAME := '';
      WHEN OTHERS THEN
        V_FULL_NAME := '';
  END;

  RETURN V_FULL_NAME;
END GET_FULL_DEPARTMENT;
/

