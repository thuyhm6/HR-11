CREATE OR REPLACE PROCEDURE "PA_PACAL_PACONFIRMAPPLY" (V_PA_MONTH_STR   VARCHAR2,
                                         V_SUPERVISOR_NO  VARCHAR2,
                                         V_CPNY_ID        VARCHAR2,
                                         V_STAT_NO        VARCHAR2,
                                         IN_DEPTNO        VARCHAR2, --部门/大区
                                         V_OUTPUT_STR     OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  ---工资计算页面的 申请确认页面调用的按钮
   ---by:wangqiang
 TYPE ref_cursor_type IS REF CURSOR;  --定义一个动态游标
  str1                VARCHAR2(3000);
  str2                 VARCHAR2(3000);
  str3                VARCHAR2(3000);

    str9                 NUMBER;

   STR                 VARCHAR2(3000);
   usrs ref_cursor_type;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');



BEGIN

 IF V_CPNY_ID = 'LGECH'  THEN

     --查询是否有值
     STR := ' SELECT count(*) FROM PA_PROGRESS where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (0)  AND PA_APPLY_LOCK_FLAG = 1  and   cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             ''' and ar_dept_no in (' || VAR_DEPT_NO ||' )';

            BEGIN
              EXECUTE IMMEDIATE STR INTO str1;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str1 := '';
              END;


       STR := ' SELECT count(*)   FROM PA_PROGRESS where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (1,2) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             ''' and ar_dept_no in ('''|| VAR_DEPT_NO ||''' )';

            BEGIN
              EXECUTE IMMEDIATE STR INTO str3;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str3 := '';
              END;



       --获取大区名称
              BEGIN
       STR := 'select get_dept_name(''' || VAR_DEPT_NO ||
             ''',''zh'') from dual';

      EXECUTE IMMEDIATE STR
        INTO str2;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        str2 := '';
    END;

       IF  str1 = 1  THEN



    STR := ' update pa_progress  set PA_LOCK_FLAG = 2  where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (0) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             ''' and ar_dept_no in ('''|| VAR_DEPT_NO ||''' )';


              BEGIN
              EXECUTE IMMEDIATE STR;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str9 := 0;
              END;


        V_OUTPUT_STR :=str2||'申请确认结束. ';
       ELSIF str3 = 1 THEN

         V_OUTPUT_STR :=str2||'已经申请过了. ';

       ELSE
         V_OUTPUT_STR :=str2||'申请失败,工资未关闭. ';

       END IF;











  ELSE  ---生产法人

    --查询是否有值
     STR := ' SELECT count(*)  FROM PA_PROGRESS  where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (0)  AND PA_APPLY_LOCK_FLAG = 1 and   cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             '''';

            BEGIN
              EXECUTE IMMEDIATE STR INTO str1;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str1 := '';
              END;


       STR := ' SELECT count(*)  FROM PA_PROGRESS  where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (1,2) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             '''';

            BEGIN
              EXECUTE IMMEDIATE STR INTO str3;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str3 := '';
              END;



       --获取类型名称
              BEGIN
       STR := 'select get_global_name(''' || V_STAT_NO ||
             ''',''zh'') from dual';

      EXECUTE IMMEDIATE STR
        INTO str2;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        str2 := '';
    END;

       IF  str1 = 1  THEN



    STR := ' update pa_progress  set PA_LOCK_FLAG = 2  where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and PA_LOCK_FLAG  IN (0) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             '''';


              BEGIN
              EXECUTE IMMEDIATE STR;

             EXCEPTION
              WHEN NO_DATA_FOUND THEN
                  str9 := 0;
              END;


        V_OUTPUT_STR :=str2||'申请确认成功. ';
       ELSIF str3 = 1 THEN

         V_OUTPUT_STR :=str2||'已经申请过了. ';

       ELSE
         V_OUTPUT_STR :=str2||'申请失败,工资未关闭. ';

       END IF;











  END IF;



 commit;



END;
/

