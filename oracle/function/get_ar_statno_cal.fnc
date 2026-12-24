CREATE OR REPLACE FUNCTION "GET_AR_STATNO_CAL" (IN_EMP_TYPE_CODE IN VARCHAR2,
                                             IN_CPNY_ID       VARCHAR2)
  RETURN VARCHAR2 IS
  v_stat_no VARCHAR2(100);

  /******************************************************************************
     NAME    :    -- GET_AR_STATNO
     PURPOSE :    -- 依据传入EMP_TYPE_CODE,cpny_id查找考勤区间
     IMPUT   :    -- IN_EMP_TYPE_CODE IN_CPNY_ID
     OUTPUT  :    -- STATNO
     Author  :    --
     CreateDate : -- 2014-10-30
  ******************************************************************************/

BEGIN

  SELECT STAT_NO
    INTO v_stat_no
    FROM ar_statistic_emptype ASE
   WHERE ASE.EMP_TYPE_CODE = IN_EMP_TYPE_CODE
     AND ASE.CPNY_ID = IN_CPNY_ID
     and rownum = 1;

  RETURN v_stat_no;
END GET_AR_STATNO_CAL;
/

