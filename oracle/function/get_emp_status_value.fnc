CREATE OR REPLACE FUNCTION "GET_EMP_STATUS_VALUE" (in_person_id in VARCHAR2,in_pa_month_str in VARCHAR2)
   RETURN NUMBER
IS
   v_cpny_id                   VARCHAR2(10);
   v_stat_no                    VARCHAR2(10);
   v_start_date                VARCHAR2(50);
   v_end_date                  VARCHAR2(50);
   v_date_started             DATE;
   v_date_left                   DATE;
   out_STATUS_VALUE     NUMBER ;
/******************************************************************************
   NAME    :    -- GET_EMP_STATUS_VALUE
   PURPOSE :    -- 依据员工序号,得到部门编号
   IMPUT   :    -- in_person_id 员工号
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2011-12-29 14:57:33
	 UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/
BEGIN
   BEGIN
      SELECT CPNY_ID,
             STAT_NO,
             DATE_STARTED,
             DATE_LEFT
        INTO v_cpny_id,
             v_stat_no,
             v_date_started,
             v_date_left
        FROM PA_HR_V
       WHERE PERSON_ID = in_person_id;

       SELECT TO_CHAR(get_ar_start_date(in_pa_month_str,
                                        v_cpny_id,
                                        v_stat_no),
                      'YYYY-MM-DD') AS START_DATE,
              TO_CHAR(get_ar_end_date(in_pa_month_str,
                                      v_cpny_id,
                                      v_stat_no),
                      'YYYY-MM-DD') AS END_DATE
         INTO v_start_date, v_end_date
         FROM DUAL;
EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         out_STATUS_VALUE := 2;
   END;

     IF v_date_left IS NULL
       AND  (v_date_started > to_date(v_start_date,'YYYY-MM-DD')
                 AND v_date_started <= to_date(v_end_date,'YYYY-MM-DD') )
     THEN
       out_STATUS_VALUE := 1 ;
     ELSIF v_date_left IS NOT NULL AND  (
          (v_date_started > to_date(v_start_date,'YYYY-MM-DD')
                         AND v_date_started <= to_date(v_end_date,'YYYY-MM-DD'))
          OR v_date_left BETWEEN to_date(v_start_date,'YYYY-MM-DD')
                         AND  to_date(v_end_date,'YYYY-MM-DD'))
     THEN
         out_STATUS_VALUE := 1;
     ELSE
         out_STATUS_VALUE := 0;
     END IF;

/**
     IF in_person_id IN ('30050558','30050553','30050552','30051795','30051796','30050472',
                         '30051841','30051804','30051803','30051802','30051797','30050233',
                         '30050470','30050290' ,'30050402','30050289','30050418','30050355') THEN
         out_STATUS_VALUE := 1;
     END IF;
**/


   RETURN out_STATUS_VALUE;
END GET_EMP_STATUS_VALUE;
/

