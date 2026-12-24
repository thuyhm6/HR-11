CREATE OR REPLACE FUNCTION "GET_DEPT_NAME"(in_deptno   IN VARCHAR2,
                                           in_language VARCHAR2)
  RETURN VARCHAR2 IS
  out_department VARCHAR2(200);

  /******************************************************************************
     NAME    :    -- GET_DEPT_NAME
     PURPOSE :    -- 依据法人参数,得到此部门编号的部门名称
     IMPUT   :    -- in_deptno 部门名称,  IN_CPNY_ID 公司ID
     OUTPUT  :    -- none
     Author  :    -- system
     CreateDate : -- 2011-12-29 14:57:33
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
  ******************************************************************************/

BEGIN
  BEGIN
    IF in_language = 'zh' then
      SELECT a.org_name_local
        INTO out_department
        FROM hr_department a
       WHERE a.deptno = in_deptno
         and rownum = 1;
    ELSIF in_language = 'en' then
      SELECT a.org_name_eng
        INTO out_department
        FROM hr_department a
       WHERE a.deptno = in_deptno
         and rownum = 1;
    ELSIF in_language = 'vi' then
        SELECT a.org_name_vi
          INTO out_department
          FROM hr_department a
         WHERE a.deptno = in_deptno
           and rownum = 1;
    else
      SELECT a.org_name_ko
        INTO out_department
        FROM hr_department a
       WHERE a.deptno = in_deptno
         and rownum = 1;
    end if;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      out_department := '0';
  END;

  IF out_department = '0' THEN
    BEGIN
      IF in_language = 'zh' then
        SELECT a.org_name_local
          INTO out_department
          FROM org_info a
         WHERE a.deptno = in_deptno
           and a.activity = 1
           and rownum = 1;
      ELSIF in_language = 'en' then
        SELECT a.org_name_eng
          INTO out_department
          FROM org_info a
         WHERE a.deptno = in_deptno
           and a.activity = 1
           and rownum = 1;
      ELSIF in_language = 'vi' then
        SELECT a.org_name_vi
          INTO out_department
          FROM org_info a
         WHERE a.deptno = in_deptno
           and a.activity = 1
           and rownum = 1;
      ELSE
        SELECT a.org_name_ko
          INTO out_department
          FROM org_info a
         WHERE a.deptno = in_deptno
           and a.activity = 1
           and rownum = 1;
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        out_department := '';
    END;
  END IF;
  RETURN out_department;
END get_dept_name;
/

