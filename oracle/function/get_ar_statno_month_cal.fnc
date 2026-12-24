CREATE OR REPLACE FUNCTION "GET_AR_STATNO_MONTH_CAL" (IN_PERSON_ID IN VARCHAR2,IN_CPNY_ID VARCHAR2)
   RETURN VARCHAR2
IS
   v_emp_type_code         VARCHAR2(20);
   v_stat_no               VARCHAR2 (100);

/******************************************************************************
   NAME    :    -- GET_AR_STATNO  当月历史
   PURPOSE :    -- 依据传入person_id,cpny_id查找考勤区间
   IMPUT   :    -- IN_PERSON_ID IN_CPNY_ID
   OUTPUT  :    -- IN_CPNY_ID
   Author  :    --
   CreateDate : -- 2013-11-19
******************************************************************************/

BEGIN

   SELECT STAT_NO
             INTO v_stat_no
             FROM ar_statistic_emptype ASE,Hr_Employee_For_Cal HRE
            WHERE ASE.EMP_TYPE_CODE = HRE.EMP_TYPE_CODE
            AND HRE.PERSON_ID = IN_PERSON_ID
              AND ASE.CPNY_ID = IN_CPNY_ID
              and rownum=1;



   RETURN v_stat_no;
END GET_AR_STATNO_MONTH_CAL;
/

