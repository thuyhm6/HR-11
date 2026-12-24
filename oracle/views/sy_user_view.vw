create or replace force view sy_user_view as
select u.user_no,u.person_id,u.user_name,u.password,v.EMPID,v.CPNY_ID,v.LOCAL_NAME from sy_user u,hr_employee_v v where u.person_id=v.PERSON_ID;

