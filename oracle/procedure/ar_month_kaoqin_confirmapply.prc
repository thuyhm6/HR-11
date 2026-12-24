CREATE OR REPLACE PROCEDURE "AR_MONTH_KAOQIN_CONFIRMAPPLY" (V_PA_MONTH_STR   VARCHAR2,
                                       V_CPNY_ID        VARCHAR2,
                                         V_SUPERVISOR_NO  VARCHAR2,
                                         V_STAT_NO        VARCHAR2,
                                         IN_DEPTNO        VARCHAR2, --部门/大区
                                         V_OUTPUT_STR     OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  ---汇总计算页面的 申请确认页面调用的按钮
 TYPE ref_cursor_type IS REF CURSOR;  --定义一个动态游标
  str1                 VARCHAR2(3000);
  str2                 NUMBER;
  str3                VARCHAR2(3000);
 str4                  VARCHAR2(3000);
 str5                  VARCHAR2(3000);
 str6                  VARCHAR2(3000);
  str7                  VARCHAR2(3000);
   str8                  VARCHAR2(3000);
   str9                      NUMBER;


   STR                 VARCHAR2(3000);
   usrs ref_cursor_type;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ''',''');



BEGIN

/*
 BEGIN

    STR:='SELECT COUNT(ar_month)  FROM AR_SUMMARY_'||V_CPNY_ID||' WHERE  STAT_NO='''||V_STAT_NO||''' AND ar_month='''||V_PA_MONTH_STR||''' AND CPNY_ID='''||V_CPNY_ID||''' AND DEPTNO IN ('''||VAR_DEPT_NO||''')';

   EXECUTE IMMEDIATE STR INTO str1;

 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     str1 := 0;
 END;*/


        ---CH法人有大区
        IF V_CPNY_ID =  'LGECH' THEN




 BEGIN
  STR  :='select att_apply_lock_flag from pa_progress ' ||
                               ' where pa_month_str =''' || V_PA_MONTH_STR ||
                               '''    and cpny_id=''' ||
                               V_CPNY_ID || ''' and stat_no = ''' || V_STAT_NO ||
                               ''' and ar_dept_no in (''' || VAR_DEPT_NO || ''')';


   EXECUTE IMMEDIATE STR INTO str9;

 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     str9 := 0;
 END;





   IF  str9 = 1 THEN






                    BEGIN

                       --存放为1已经申请并确认了的，存放为2的已经申请过了等待确认的,考勤未算完还不能申请确认的。

                               STR := 'SELECT b.content FROM hr_department a, hr_department_name b ' ||
                               'WHERE a.deptno = b.deptno AND b.language = ''zh''  AND CPNY_ID =''' ||
                               V_CPNY_ID || '''' ||
                               ' AND a.deptno  in (  select ar_dept_no from pa_progress ' ||
                               ' where pa_month_str =''' || V_PA_MONTH_STR ||
                               '''  and ATT_MO_LOCK_FLAG =1  ' || ' and cpny_id=''' ||
                               V_CPNY_ID || ''' and stat_no = ''' || V_STAT_NO ||
                               ''' and ar_dept_no in (' || VAR_DEPT_NO || '))';

                              open usrs for STR ;
                              loop
                                  fetch usrs into str5;
                                  IF   str5 IS NOT NULL THEN
                                    str6:=str6||','||str5;
                                  END IF;

                                  exit when usrs%notfound;

                              end loop;
                              close usrs;

                            IF   str6 IS NOT NULL THEN
                            str6:=',大区 '||substr(str6,2,instr(str6,',',-1,1)-1)||' , 已经申请过了等待确认 ';
                            end if;
                    EXCEPTION
                      WHEN NO_DATA_FOUND THEN
                              str6 := '';
                    END;





                              BEGIN

                                 --存放为2的已经申请过了等待确认的。

                                         STR := 'SELECT b.content FROM hr_department a, hr_department_name b ' ||
                                         'WHERE a.deptno = b.deptno AND b.language = ''zh''  AND CPNY_ID =''' ||
                                         V_CPNY_ID || '''' ||
                                         ' AND a.deptno  in (  select ar_dept_no from pa_progress ' ||
                                         ' where pa_month_str =''' || V_PA_MONTH_STR ||
                                         '''  and ATT_MO_LOCK_FLAG =2  ' || ' and cpny_id=''' ||
                                         V_CPNY_ID || ''' and stat_no = ''' || V_STAT_NO ||
                                         ''' and ar_dept_no in (' || VAR_DEPT_NO || '))';
                              open usrs for STR ;
                              loop


                                fetch usrs into str3;
                                  IF   str3 IS NOT NULL  THEN
                                   str4:=str4||','||str3;

                                  END IF;

                                  exit when usrs%notfound;

                              end loop;
                              close usrs;

                                 IF  str4 IS NOT NULL THEN
                                     str4:=' 大区 '||replace(substr(str4,2,instr(str4,',',-1,1)-1),',','')||' , 已经申请过了等待确认 。';
                                   END IF;

                              EXCEPTION
                                WHEN NO_DATA_FOUND THEN
                                  str4 := '';
                              END;




    STR := ' update pa_progress  set ATT_MO_LOCK_FLAG = 2,UPDATE_DATE=SYSDATE where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and ATT_MO_LOCK_FLAG NOT IN (2,1) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             ''' and ar_dept_no in   ('''||VAR_DEPT_NO||''')  ';

     EXECUTE IMMEDIATE STR;

   IF  (str8 = '' or str8 is null ) AND (str4 = '' or str4 is null ) AND (str6 = '' or str6 is null) THEN


     BEGIN

  STR  :='select get_dept_name('''||VAR_DEPT_NO||''',''zh'') from dual';



   EXECUTE IMMEDIATE STR INTO str1;

 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     str1 := VAR_DEPT_NO;
 END;
    V_OUTPUT_STR :=str1||'申请确认完成。';

    ELSE


  V_OUTPUT_STR :=str8||str4||str6;

 END IF;

  ELSE
   BEGIN

  STR  :='select get_dept_name('''||VAR_DEPT_NO||''',''zh'') from dual';



   EXECUTE IMMEDIATE STR INTO str1;

 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     str1 := VAR_DEPT_NO;
 END;
    V_OUTPUT_STR :=str1||'申请失败'||','||'本月考勤还未关闭; ';
  END IF;



ELSE
 ------------------生产法人
 BEGIN
  STR  :='select att_apply_lock_flag from pa_progress ' ||
                               ' where pa_month_str =''' || V_PA_MONTH_STR ||
                               '''    and cpny_id=''' ||
                               V_CPNY_ID||''' and stat_no = ''' || V_STAT_NO ||'''';


   EXECUTE IMMEDIATE STR INTO str9;

 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     str9 := 0;
 END;






   IF  str9 = 1 THEN






                    BEGIN

                       --存放为1已经申请并确认了的，存放为2的已经申请过了等待确认的,考勤未算完还不能申请确认的。

                               STR :=  ' select get_global_name('''||V_STAT_NO||''''||','||'''zh'') from pa_progress ' ||
                               ' where pa_month_str =''' || V_PA_MONTH_STR ||
                               '''  and ATT_MO_LOCK_FLAG =1  ' || ' and cpny_id=''' ||
                               V_CPNY_ID || ''' and stat_no = ''' || V_STAT_NO ||
                               '''';

                             EXECUTE IMMEDIATE STR INTO str6;


                            IF   str6 IS NOT NULL THEN
                            str6:= substr(str6,2,instr(str6,',',-1,1)-1)||' , 已经申请过了等待确认 ';
                            end if;
                    EXCEPTION
                      WHEN NO_DATA_FOUND THEN
                              str6 := '';
                    END;





                              BEGIN

                                 --存放为2的已经申请过了等待确认的。

                STR :=  ' select get_global_name('''||V_STAT_NO||''''||','||'''zh'') from pa_progress ' ||
                                         ' where pa_month_str =''' || V_PA_MONTH_STR ||
                                         '''  and ATT_MO_LOCK_FLAG =2  ' || ' and cpny_id=''' ||
                                         V_CPNY_ID || ''' and stat_no = ''' || V_STAT_NO ||
                                         '''';
                              open usrs for STR ;
                              loop


                                fetch usrs into str3;
                                  IF   str3 IS NOT NULL  THEN
                                   str4:=str4||','||str3;

                                  END IF;

                                  exit when usrs%notfound;

                              end loop;
                              close usrs;

                                 IF  str4 IS NOT NULL THEN
                                     str4:=substr(str4,2,instr(str4,',',-1,1)-1)||' , 已经申请过了等待确认 。';
                                   END IF;

                              EXCEPTION
                                WHEN NO_DATA_FOUND THEN
                                  str4 := '';
                              END;




    STR := ' update pa_progress  set ATT_MO_LOCK_FLAG = 2,UPDATE_DATE=SYSDATE where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and ATT_MO_LOCK_FLAG NOT IN (2,1) and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
             '''';

     EXECUTE IMMEDIATE STR;

  V_OUTPUT_STR :='申请确认结束 。'||str8||str4||str6;



  ELSE


        V_OUTPUT_STR :='本月考勤还未关闭，申请失败';


  END IF;


END IF;



COMMIT;


END;
/

