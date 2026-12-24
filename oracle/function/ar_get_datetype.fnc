CREATE OR REPLACE FUNCTION "AR_GET_DATETYPE"
(
  IN_EMPID       VARCHAR2,
  IN_AR_DATE_STR VARCHAR2
) RETURN NUMBER IS
  VAR_DATETYPE          NUMBER;
  VAR_COUNT             NUMBER;
  /******************************************************************************
     NAME:       AR_GET_DATETYPE
     PURPOSE:    根据日期？？工？取出？工？天的日期？型

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        02/17/2006   Pennix       1. Created this function.

     NOTES:

     Automatically available Auto Replace Keywords:
        Object Name:     AR_GET_DATETYPE
        Sysdate:         02/17/2006
        Date and Time:   02/17/2006, 02:22:49, and 02/17/2006 02:22:49
        Username:        Pennix (set in TOAD Options, Procedure Editor)
        Table Name:       (set in the "New PL/SQL Object" dialog)

  ******************************************************************************/
BEGIN
  SELECT COUNT(ar_emp_group.person_id) into VAR_COUNT  FROM  ar_emp_group WHERE  ar_emp_group.person_id = IN_EMPID and ar_emp_group.group_no=43;
  IF VAR_COUNT > 0 THEN
      -- 取公司日？表中的？据？型(法？)
      SELECT TYPEID
        INTO VAR_DATETYPE
        FROM AR_CALENDER
       WHERE DDATE = TO_DATE(IN_AR_DATE_STR, 'yyyy-mm-dd')
           AND AR_CALENDER.CPNY_ID = (SELECT hd.cpny_id
                        FROM HR_EMPLOYEE HR,hr_department hd
                         WHERE HR.EMPID = IN_EMPID and hd.deptno=hr.deptno);
   ELSE
      -- 取公司日？表中班次信息（非法？）
      SELECT TYPEID
      INTO VAR_DATETYPE
      FROM Ar_Calender_Group
     WHERE DDATE = TO_DATE(IN_AR_DATE_STR, 'YYYY-MM-DD')
       AND Ar_Calender_Group.CPNY_ID = (select get_cpnyid(IN_EMPID) from dual ) -- tunner
       and Ar_Calender_Group.Group_Id= (select GET_WORK_STATUS(IN_EMPID) from dual ) -- tunner
       and rownum < 2 ;
   END IF;

  RETURN VAR_DATETYPE;
END AR_GET_DATETYPE;
/

