create or replace force view ar_shift_v as
select a1.cpny_id,
       a2.item_no,
       get_global_name(a2.item_no, 'zh') item_name,
       a1.shift_id,
       a1.shift_no,
       get_global_name(a1.shift_no, 'zh') shift_name,
       a1.datatype,
       a1.dept_distinguish_no,
       get_global_name(a1.dept_distinguish_no, 'zh') dept_distinguish_name,
       a1.deduct_time,
       a2.begin_day_offset,
       to_char(a2.from_time+a2.begin_day_offset,'yyyy-mm-dd') || ' ' || to_char(a2.from_time,'HH24:MI:SS') from_time,
       to_char(a2.from_time,'yyyy-mm-dd') from_date,
       to_char(a2.from_time,'HH24:MI:SS') from_date_time,
       a2.end_day_offset,
       to_char(a2.to_time+a2.end_day_offset,'yyyy-mm-dd') || ' ' || to_char(a2.to_time,'HH24:MI:SS') to_time,
       to_char(a2.to_time,'yyyy-mm-dd') to_date,
       to_char(a2.to_time,'HH24:MI:SS') to_date_time,
       a1.activity activity1,
       a2.activity activity2
  from ar_shift010 a1, ar_shift020 a2
 where a1.shift_no = a2.shift_no
 order by a1.cpny_id, a1.shift_no;

