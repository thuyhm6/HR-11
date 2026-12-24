CREATE OR REPLACE FUNCTION "GET_ORG_LEVEL_GROUP" (IN_DEPT    IN VARCHAR2,
                                           IN_CPNY_ID   IN VARCHAR2,
                                          IN_RESUME_NO   IN VARCHAR2)
  RETURN VARCHAR2 IS
  v_dept VARCHAR2(1000);

  /******************************************************************************
     NAME    :    -- GET_ORG_LEVEL_GROUP
     PURPOSE :    -- 根据指定部门和子部门，获取一个组织的level为2的父部门  及group  ORteam
     IMPUT   :    --  RESUME_NO  组织编号
     OUTPUT  :    -- none
     Author  :    -- LT
     CreateDate : -- 2016-03-25
  ******************************************************************************/


BEGIN

       SELECT  WM_CONCAT( HD2.DEPTNO) INTO v_dept
                  FROM
                 ( SELECT * FROM ORG_INFO

                 WHERE RESUME_NO=IN_RESUME_NO
                 AND  ACTIVITY=1
                 AND   CPNY_ID=IN_CPNY_ID)  HD2

                 WHERE   HD2.DEPT_LEVEL = '2'
                 AND ROWNUM=1

                 START WITH HD2.DEPTNO = IN_DEPT
                CONNECT BY PRIOR HD2.PARENT_DEPT_NO = HD2.DEPTNO;



  RETURN v_dept;
END GET_ORG_LEVEL_GROUP;
/

