create or replace procedure edu_teacherManager is
begin
   --每过一个月,业务担当时间就会自动加1

  update edu_teacher_manager set BUSINESS_ACT_TIME=BUSINESS_ACT_TIME+1 where activity='1';
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
end edu_teacherManager;
/

