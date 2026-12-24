CREATE OR REPLACE PROCEDURE "DATA_CHECK_ATT_DAILY_TEMP_1" (P_SUBSD_CD  IN VARCHAR2
                                                       ,P_FROM_DATE IN VARCHAR2
                                                       ,P_TO_DATE   IN VARCHAR2) IS
/********************************************************************************************
  REVISIONS:
  Ver        Date            Author               Description
  ---------  ----------  ---------------  ------------------------------------
  1.0        2014-10-24     FanYL        1. Check calculated data of ATT DAILY with CHRS 1
 ********************************************************************************************/
SQL_STR      VARCHAR2(2000);
V_TABLE_NAME VARCHAR2(100);
V_CNT        NUMBER := 0;

BEGIN

   DELETE FROM DATA_CHECK_ATT_TEMP_2
   WHERE  SUBSD_CD = P_SUBSD_CD
     AND AR_DATE_STR BETWEEN P_FROM_DATE AND P_TO_DATE;

   SELECT 'AR_DETAIL_LGE'||SUBSTR(P_SUBSD_CD,-2)
     INTO V_TABLE_NAME
     FROM DUAL;

   SQL_STR := 'INSERT INTO DATA_CHECK_ATT_TEMP_2'||' '||
      'select '''||P_SUBSD_CD||''','||' '||
             'ar_date_str,'||' '||
             'hre.empid,'||' '||
             'hre.local_name,'||' '||
             'get_global_name(hre.emp_type_code, ''zh'') ,'||' '||
             'get_dept_name(hre.deptno,  ''zh'') ,'||' '||
             'get_global_name(t.shift_no, ''zh'') O,'||' '||
             'get_global_name(t.item_no, ''zh'') ,'||' '||
             't.from_time,'||' '||
             't.to_time,'||' '||
             't.quantity ,'||' '||
             't.lock_yn,'||' '||
             'get_global_name(t.date_type,  ''zh'') '||' '||
        'from '||V_TABLE_NAME ||' t'||' '||
           ', hr_employee hre'||' '||
       'where t.person_id = hre.person_id'||' '||
         'and hre.empid not like ''11111%'''||' '||
         '--and hre.emp_type_code not in (210920, 210921, 210922, 210919, 210711, 211804)'||' '||
         'and t.ar_date_str between '||P_FROM_DATE||' and '||P_TO_DATE||' '||
       'order by hre.empid, t.ar_date_str';

       --DBMS_OUTPUT.PUT_LINE('SQLSTR:'||SQL_STR);
   EXECUTE IMMEDIATE SQL_STR;

  DELETE FROM data_check_att_temp_result
   WHERE subsd_cd = P_SUBSD_CD
     AND ATT_DATE between to_char(to_date(P_FROM_DATE,'rrrr/mm/dd'),'rrrrmmdd')
                      and to_char(to_date(P_TO_DATE,'rrrr/mm/dd'),'rrrrmmdd');

/*  以新系统为主核对 */
  insert into data_check_att_temp_result
  select subsd_cd ,
         emp_no   ,
         emp_name ,
         old_job_tp,
         old_job_name ,
         new_job_name ,
         old_dept_id  ,
         old_dept_name ,
         new_dept_name ,
         att_date  ,
         new_shift_name,
         new_date_type,
         old_att_cd,
         old_att_status,
         new_att_status,
         att_status_check,
         old_length,
         new_length,
         att_length_check,
         old_att_in_time,
         old_att_out_time,
         new_att_in_time,
         new_att_out_time,
         final_check,
         idcard_yn
    from (
  select subsd_cd ,
         emp_no   ,
         emp_name ,
         old_job_tp,
         old_job_name ,
         new_job_name ,
         old_dept_id  ,
         old_dept_name ,
         new_dept_name ,
         att_date  ,
         new_shift_name,
         new_date_type,
         old_att_cd,
         old_att_status,
         new_att_status,
         att_status_check,
         old_length,
         new_length,
         att_length_check,
         old_att_in_time,
         old_att_out_time,
         new_att_in_time,
         new_att_out_time,
         case when att_status_check = 'Y' and att_length_check = 'Y' then 'Y' else 'N' end as final_check,
         idcard_yn
    from (
      select b.subsd_cd  ,
             b.empid       as emp_no,
             b.local_name  as emp_name,
             a.emp_tp_cd   as old_job_tp,
             a.emp_tp_name as old_job_name,
             b.job_name    as new_job_name,
             a.dept_id     as old_dept_id,
             a.dept_name   as old_dept_name,
             b.dept_name   as new_dept_name,
             to_char(to_date(b.ar_date_str,'rrrr/mm/dd'),'rrrrmmdd') as att_date  ,
             b.shift_no as new_shift_name,
             b.date_type as new_date_type,
             a.att_cd      as old_att_cd,
             a.att_status  as old_att_status,
             b.att_name    as new_att_status,
             case when a.att_status = b.att_name then 'Y' else 'N' end as att_status_check,
             a.att_sum     as old_length,
             b.att_sum     as new_length,
             case when a.att_sum = b.att_sum then 'Y' else 'N' end as att_length_check,
             to_date(a.att_start_date||a.att_start_time,'rrrr/mm/dd hh24:mi:ss') as old_att_in_time,
             to_date(nvl(a.att_end_date,'99991231')||a.att_end_time,'rrrr/mm/dd hh24:mi:ss') as old_att_out_time,
             b.from_time as new_att_in_time,
             b.to_time as new_att_out_time,
             a.idcard_yn
       from data_check_att_temp_1 a,
            data_check_att_temp_2 b
      where a.subsd_cd(+) = b.subsd_cd
        and a.emp_no(+) = b.empid
        and a.att_status(+) = b.att_name
        and a.att_date(+) = to_char(to_date(b.ar_date_str,'rrrr/mm/dd'),'rrrrmmdd')
        and b.subsd_cd = P_SUBSD_CD
        and b.ar_date_str between P_FROM_DATE and P_TO_DATE
       )
  union
/*  以老系统为主核对 */
  select subsd_cd ,
         emp_no   ,
         emp_name ,
         old_job_tp,
         old_job_name ,
         new_job_name ,
         old_dept_id  ,
         old_dept_name ,
         new_dept_name ,
         att_date  ,
         new_shift_name,
         new_date_type,
         old_att_cd,
         old_att_status,
         new_att_status,
         att_status_check,
         old_length,
         new_length,
         att_length_check,
         old_att_in_time,
         old_att_out_time,
         new_att_in_time,
         new_att_out_time,
         case when att_status_check = 'Y' and att_length_check = 'Y' then 'Y' else 'N' end as final_check,
         idcard_yn
    from (
      select a.subsd_cd  ,
             a.emp_no    ,
             a.emp_name  ,
             a.emp_tp_cd   as old_job_tp,
             a.emp_tp_name as old_job_name,
             b.job_name    as new_job_name,
             a.dept_id     as old_dept_id,
             a.dept_name   as old_dept_name,
             b.dept_name   as new_dept_name,
             a.att_date  ,
             b.shift_no    as new_shift_name,
             b.date_type   as new_date_type,
             a.att_cd      as old_att_cd,
             a.att_status  as old_att_status,
             b.att_name    as new_att_status,
             case when a.att_status = b.att_name then 'Y' else 'N' end as att_status_check,
             a.att_sum     as old_length,
             b.att_sum     as new_length,
             case when a.att_sum = b.att_sum then 'Y' else 'N' end as att_length_check,
             to_date(a.att_start_date||a.att_start_time,'rrrr/mm/dd hh24:mi:ss') as old_att_in_time,
             to_date(nvl(a.att_end_date,'99991231')||a.att_end_time,'rrrr/mm/dd hh24:mi:ss') as old_att_out_time,
             b.from_time as new_att_in_time,
             b.to_time as new_att_out_time,
             a.idcard_yn
       from data_check_att_temp_1 a,
            data_check_att_temp_2 b
      where a.subsd_cd = b.subsd_cd(+)
        and a.emp_no = b.empid(+)
        and a.att_status = b.att_name(+)
        and a.att_date = to_char(to_date(b.ar_date_str(+),'rrrr/mm/dd'),'rrrrmmdd')
        and a.subsd_cd = P_SUBSD_CD
        and a.att_date between to_char(to_date(P_FROM_DATE,'rrrr/mm/dd'),'rrrrmmdd')
                           and to_char(to_date(P_TO_DATE,'rrrr/mm/dd'),'rrrrmmdd')
       )
       ) ;

  COMMIT;

  SELECT COUNT(*)
    INTO V_CNT
    FROM data_check_att_temp_result
   WHERE subsd_cd = P_SUBSD_CD
     AND ATT_DATE between to_char(to_date(P_FROM_DATE,'rrrr/mm/dd'),'rrrrmmdd')
                      and to_char(to_date(P_TO_DATE,'rrrr/mm/dd'),'rrrrmmdd');

  DBMS_OUTPUT.PUT_LINE(V_CNT ||' Rows |' ||TO_CHAR(SQLCODE) || ' | ' || SQLERRM);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Data Not Found');
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(TO_CHAR(SQLCODE) || ' | ' || SQLERRM);
    ROLLBACK;

END;
/

