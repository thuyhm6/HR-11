CREATE OR REPLACE PROCEDURE "AR_MONTH_KAOQIN_CONFIRM" (V_PA_MONTH_STR   VARCHAR2,
                                         V_CPNY_ID        VARCHAR2,
                                          V_SUPERVISOR_NO  VARCHAR2,
                                         V_STAT_NO        VARCHAR2,
                                         IN_DEPTNO        VARCHAR2, --部门/大区
                                         V_OUTPUT_STR     OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  ---考勤确认页面调用的存储
  /**

  by:wang qiang
  **/
 TYPE ref_cursor_type IS REF CURSOR;  --定义一个动态游标
  str1                  NUMBER;
  str2                 NUMBER;
  str3                 VARCHAR2(3000);
 str4                  VARCHAR2(3000);
 str5                  VARCHAR2(3000);
 str6                  VARCHAR2(3000);
   STR                 VARCHAR2(3000);
   usrs ref_cursor_type;
  VAR_DEPT_NO            VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');






 /*
 cursor mycur is --声明游标

 SELECT b.content
   FROM hr_department a, hr_department_name b
  WHERE a.deptno = b.deptno
    and cpny_id = V_CPNY_ID
    AND b.language = 'zh'
    AND a.deptno in (''''||VAR_DEPT_NO||''''); */


BEGIN


        IF V_CPNY_ID='LGECH' THEN



        IF  V_SUPERVISOR_NO = '1' THEN


     --select substr(str6,0,instr(str6,',',-1,1)) into str7 from dual ;
   /* OPEN p_cur FOR  STR

   FOR AR_ROW IN p_cur LOOP
    str4 := AR_ROW.content||','|| str4  ;


  END LOOP; */

  DBMS_OUTPUT.ENABLE(5000000);




BEGIN
--查询是否已经申请确认
  STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
         V_PA_MONTH_STR || ''' and ATT_MO_LOCK_FLAG = 2 and cpny_id=''' ||
         V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

  EXECUTE IMMEDIATE STR
    INTO str4;


     STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
         V_PA_MONTH_STR || ''' and ATT_MO_LOCK_FLAG = 1 and cpny_id=''' ||
         V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

  EXECUTE IMMEDIATE STR
    INTO str5;

 ---获取大区名称
    BEGIN
       STR := 'select get_dept_name(''' || VAR_DEPT_NO ||
             ''',''zh'') from dual';

      EXECUTE IMMEDIATE STR
        INTO str3;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        str3 := '';
    END;

        --已经申请的直接更新
  IF str4 = 1 and  str5 = 0 THEN

    STR := ' update pa_progress  set ATT_MO_LOCK_FLAG = 1,update_date=sysdate  where pa_month_str =''' ||
           V_PA_MONTH_STR || '''and ATT_MO_LOCK_FLAG = 2 and cpny_id=''' ||
           V_CPNY_ID || '''  and  stat_no = ''' || V_STAT_NO ||
           '''and ar_dept_no in (' || VAR_DEPT_NO || ')';

    EXECUTE IMMEDIATE STR;


    V_OUTPUT_STR := str3 || '考勤确认成功完成';

    ELSIF str5 = 1 THEN

       V_OUTPUT_STR := str3 ||'已经确认; ';

    ELSE


       V_OUTPUT_STR := str3 ||'确认失败,还未申请确认; ';


  END IF;


EXCEPTION
  WHEN NO_DATA_FOUND THEN
    str3 := 0;
END;

  ELSE  --若是取消确认


        --查询是否已经确认
       STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 1 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

                 EXECUTE IMMEDIATE STR INTO str4;


                   --查询是否已经确认
       STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 2 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

                 EXECUTE IMMEDIATE STR INTO str5;

   ---获取大区名称
    BEGIN
       STR := 'select get_dept_name(''' || VAR_DEPT_NO ||
             ''',''zh'') from dual';

      EXECUTE IMMEDIATE STR
        INTO str3;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        str3 := '';
    END;


     IF  str4= 1 or str5 = 1 THEN

        STR:= ' update pa_progress  set ATT_MO_LOCK_FLAG = 0,update_date=sysdate  where pa_month_str = '''|| V_PA_MONTH_STR
                     ||'''   and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||''' and ar_dept_no in ('||VAR_DEPT_NO||')';

                       EXECUTE IMMEDIATE STR ;


                              V_OUTPUT_STR := str3||'取消确认完成。';
    /* ELSIF  str5 = 1 THEN

         V_OUTPUT_STR := str3||'申请了,但还未进行确认，无需取消。';
*/
     ELSE
      V_OUTPUT_STR := str3||'取消确认失败,还未申请确认。';

     end if;





  END IF;
 commit;


ELSE                 ---------------------------非LGE法人-----


   IF  V_SUPERVISOR_NO = '1' THEN



                        STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 2 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';

                          EXECUTE IMMEDIATE STR INTO str4;


                        STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 1 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';

                          EXECUTE IMMEDIATE STR INTO str5;


                       IF  str4= 1 OR str5 =1 THEN

                        STR:= ' update pa_progress  set ATT_MO_LOCK_FLAG = 1,update_date=sysdate  where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 2 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';
                           EXECUTE IMMEDIATE STR;
                             V_OUTPUT_STR := '考勤确认成功完成';

                      else
                        V_OUTPUT_STR := V_PA_MONTH_STR||'月份,还未申请确认。';

                      end if;


   ELSE


                        STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 1 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';

                          EXECUTE IMMEDIATE STR INTO str4;

                             STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                     ||''' and ATT_MO_LOCK_FLAG = 2 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';

                          EXECUTE IMMEDIATE STR INTO str5;


                       IF  str4= 1 or str5 = 1 THEN

                        STR:= ' update pa_progress  set ATT_MO_LOCK_FLAG = 0,update_date=sysdate  where pa_month_str = '''|| V_PA_MONTH_STR
                     ||'''  and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||'''';

                             EXECUTE IMMEDIATE STR ;


                              V_OUTPUT_STR := V_PA_MONTH_STR||'月份,取消确认完成。';


                       ELSE

                        V_OUTPUT_STR := V_PA_MONTH_STR||'月份,还未申请确认。';

                       END IF;



  END IF;
 commit;
END IF;


END;
/

