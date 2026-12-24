CREATE OR REPLACE FUNCTION "GET_NEW_EMPID"(V_CPNY_ID IN VARCHAR) RETURN VARCHAR2 IS
  OUT_DEPTNO VARCHAR2(10);
  /******************************************************************************
     NAME    :    -- GET_NEW_EMPID
     PURPOSE :    -- 获取员工序号
     IMPUT   :    -- in_person_id 员工号
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2015-9-28 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/
BEGIN
  BEGIN
    /*SELECT '40' || TO_CHAR(SYSDATE,'YY') || TRIM(TO_CHAR(MAX(TO_NUMBER(SUBSTR(EMPID,length(EMPID) - 3,4)) + 1),'0000'))
    INTO OUT_DEPTNO
    FROM (SELECT EMPID
           FROM HR_EMPLOYEE
          UNION ALL
         SELECT EMPID
           FROM HR_EMPLOYEE_RECRUIT);*/
    SELECT DECODE(V_CPNY_ID,'TSTO','30','40') || TO_CHAR(SYSDATE, 'YY') ||
           TRIM(TO_CHAR(HR_EMPID_SEQ.NEXTVAL, '0000'))
      INTO OUT_DEPTNO
      FROM DUAL;
  
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      OUT_DEPTNO := 'have not found this department!';
  END;

  RETURN OUT_DEPTNO;
END GET_NEW_EMPID;
/

