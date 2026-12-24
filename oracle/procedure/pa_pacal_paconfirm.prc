CREATE OR REPLACE PROCEDURE "PA_PACAL_PACONFIRM" (V_PA_MONTH_STR  VARCHAR2,
                                               V_SUPERVISOR_NO VARCHAR2,
                                               V_CPNY_ID       VARCHAR2,
                                               V_STAT_NO       VARCHAR2,
                                               IN_DEPTNO       VARCHAR2, --部门/大区
                                               V_OUTPUT_STR    OUT VARCHAR2)
  AUTHID CURRENT_USER IS
  ---工资确认页面调用的存储
  ---by:wangqiang
  TYPE ref_cursor_type IS REF CURSOR; --定义一个动态游标

  str3        VARCHAR2(3000);
  str4        VARCHAR2(3000);
  str5        VARCHAR2(3000);
  str6        VARCHAR2(3000);
  STR         VARCHAR2(3000);
  usrs        ref_cursor_type;
  VAR_DEPT_NO VARCHAR2(100) := REPLACE(IN_DEPTNO, '!', ',');

  /*
  cursor mycur is --声明游标

  SELECT b.content
    FROM hr_department a, hr_department_name b
   WHERE a.deptno = b.deptno
     and cpny_id = V_CPNY_ID
     AND b.language = 'zh'
     AND a.deptno in (''''||VAR_DEPT_NO||''''); */

BEGIN

  IF V_CPNY_ID = 'LGECH' THEN

    IF V_SUPERVISOR_NO = '1' THEN

      --select substr(str6,0,instr(str6,',',-1,1)) into str7 from dual ;
      /* OPEN p_cur FOR  STR

       FOR AR_ROW IN p_cur LOOP
        str4 := AR_ROW.content||','|| str4  ;


      END LOOP; */

      DBMS_OUTPUT.ENABLE(5000000);

      BEGIN
        --查询是否已经申请确认
        STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
               V_PA_MONTH_STR || ''' and pa_lock_flag = 2 and cpny_id=''' ||
               V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
               ''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

        EXECUTE IMMEDIATE STR
          INTO str4;

        STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
               V_PA_MONTH_STR || ''' and pa_lock_flag = 1 and cpny_id=''' ||
               V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO ||
               ''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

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
        IF str4 = 1 and str5 = 0 THEN

          STR := ' update pa_progress  set pa_lock_flag = 1  where pa_month_str =''' ||
                 V_PA_MONTH_STR || '''and pa_lock_flag = 2 and cpny_id=''' ||
                 V_CPNY_ID || '''  and  stat_no = ''' || V_STAT_NO ||
                 '''and ar_dept_no in (' || VAR_DEPT_NO || ')';

          EXECUTE IMMEDIATE STR;

          V_OUTPUT_STR := str3 || '工资确认成功; ';
          --自动生成下月保险对象
          DELETE FROM IS_CALC_OBJECT ICO
           WHERE ICO.PA_MONTH =
                 TO_CHAR(ADD_MONTHS(TO_DATE(V_PA_MONTH_STR, 'YYYY-MM'), 1),
                         'YYYYMM')
             AND ICO.PERSON_ID IN
                 (SELECT T.PERSON_ID
                    FROM IS_CALC_OBJECT T
                   WHERE T.PA_MONTH = V_PA_MONTH_STR);

          INSERT INTO IS_CALC_OBJECT
            SELECT TO_CHAR(ADD_MONTHS(TO_DATE(V_PA_MONTH_STR, 'YYYY-MM'), 1),
                           'YYYYMM'),
                   NULL,
                   ICO.PERSON_ID,
                   ICO.CALC_FLAG,
                   ICO.REMARK,
                   ICO.CPNY_ID,
                   SYSDATE,
                   'SYS',
                   NULL,
                   NULL,
                   ACTIVITY,
                   CALC_GJJ_FLAG
              FROM IS_CALC_OBJECT ICO
             WHERE ICO.PA_MONTH = V_PA_MONTH_STR;


            --自动备份HR_EMP_PA_INFO表里面的当前数据备份到HR_EMP_PA_INFO_HISTORY里面
          DELETE FROM HR_EMP_PA_INFO_HISTORY HPH
           WHERE HPH.PA_MONTH = V_PA_MONTH_STR
             AND HPH.CPNY_ID = V_CPNY_ID
             AND HPH.PERSON_ID IN
                 (SELECT T.PERSON_ID FROM HR_EMP_PA_INFO T);

       INSERT INTO HR_EMP_PA_INFO_HISTORY
            SELECT ss.person_id,
                   ss.bank_id,
                   V_CPNY_ID,
                   V_PA_MONTH_STR,
                   ss.card_no,
                   ss.card_name,
                   ss.calc_flag,
                   ss.is_calc_flag,
                   ss.orderno,
                   ss.bn_calc_flag,
                   ss.bank_branch_cd,
                   ss.ansal,
                   ss.base_pay,
                   ss.expns_bank_acct_no,
                   ss.expns_bank_brnch_nm,
                   ss.expns_bank_cd,
                   ss.pay_grade,
                   ss.pay_step,
                   ss.paymnt_term,
                   ss.paymnt_tp,
                   ss.varb_pay,
                   ss.prob_pay_rat,
                   ss.love_fund_payment_type,
                   ss.if_payment_love_fund,
                   ss.if_payment_rent,
                   ss.if_payment_medical,
                   ss.if_payment_education,
                   SYSDATE,
                   'SYS',
                   ss.update_date,
                   ss.updated_by,
                   ss.activity,
                   ss.c_prob_pay_rat,
                   ss.update_remark
              FROM HR_EMP_PA_INFO SS, HR_EMPLOYEE HE
             WHERE SS.PERSON_ID = HE.PERSON_ID
               AND SS.ACTIVITY = 1
               AND HE.CPNY_ID = V_CPNY_ID
               AND get_pay_area_cd_no(HE.DEPTNO) = VAR_DEPT_NO
               AND HE.EMP_TYPE_CODE IN (SELECT HP.EMP_TYPE_CODE FROM AR_STATISTIC_EMPTYPE HP WHERE HP.CPNY_ID = V_CPNY_ID AND HP.STAT_NO = V_STAT_NO)
               AND (TO_CHAR(HE.DATE_LEFT,'YYYYMMDD') >= TO_CHAR(GET_AR_START_DATE(V_PA_MONTH_STR, V_CPNY_ID, V_STAT_NO),'YYYYMMDD') OR HE.DATE_LEFT IS NULL);

        ELSIF str5 = 1 THEN

          V_OUTPUT_STR := str3 || '已经确认; ';


        ELSE

          V_OUTPUT_STR := str3 || '确认失败,还未申请确认; ';

        END IF;

      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          str3 := 0;
      END;

    ELSE
      --若是取消确认

      --查询是否已经确认
      STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
             V_PA_MONTH_STR ||
             ''' and pa_lock_flag in ( 1,2) and cpny_id=''' || V_CPNY_ID ||
             '''  and stat_no = ''' || V_STAT_NO ||
             ''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

      EXECUTE IMMEDIATE STR
        INTO str4;

      /*             --查询是否已经确认
      STR :='SELECT COUNT(*) FROM pa_progress where pa_month_str = '''|| V_PA_MONTH_STR
                    ||''' and pa_lock_flag = 1 and cpny_id='''||V_CPNY_ID ||'''  and stat_no = '''||V_STAT_NO ||''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

                EXECUTE IMMEDIATE STR INTO str5;*/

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

      IF str4 = 1 THEN

        STR := ' update pa_progress  set pa_lock_flag = 0  where pa_month_str = ''' ||
               V_PA_MONTH_STR || '''   and cpny_id=''' || V_CPNY_ID ||
               '''  and stat_no = ''' || V_STAT_NO ||
               ''' and ar_dept_no in (' || VAR_DEPT_NO || ')';

        EXECUTE IMMEDIATE STR;

        V_OUTPUT_STR := str3 || '取消确认完成。';
        /*     ELSIF  str6 = 1 THEN

        V_OUTPUT_STR := str3||'取消确认失。';*/

      ELSE
        V_OUTPUT_STR := str3 || '取消确认失败,还未申请确认。';

      end if;

    END IF;
    commit;

  ELSE
    ---------------------------非LGE法人-----

    IF V_SUPERVISOR_NO = '1' THEN

      STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and pa_lock_flag = 2 and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO || '''';

      EXECUTE IMMEDIATE STR
        INTO str4;

      STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and pa_lock_flag = 1 and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO || '''';

      EXECUTE IMMEDIATE STR
        INTO str5;

      IF str4 = 1 OR str5 = 1 THEN

        STR := ' update pa_progress  set pa_lock_flag = 1  where pa_month_str = ''' ||
               V_PA_MONTH_STR || ''' and pa_lock_flag = 2 and cpny_id=''' ||
               V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO || '''';
        EXECUTE IMMEDIATE STR;
        V_OUTPUT_STR := '工资确认成功完成';

          --自动备份HR_EMP_PA_INFO表里面的当前数据备份到HR_EMP_PA_INFO_HISTORY里面
          DELETE FROM HR_EMP_PA_INFO_HISTORY HPH
           WHERE HPH.PA_MONTH = V_PA_MONTH_STR
             AND HPH.CPNY_ID = V_CPNY_ID
             AND HPH.PERSON_ID IN
                 (SELECT T.PERSON_ID FROM HR_EMP_PA_INFO T);

       INSERT INTO HR_EMP_PA_INFO_HISTORY
            SELECT ss.person_id,
                   ss.bank_id,
                   V_CPNY_ID,
                   V_PA_MONTH_STR,
                   ss.card_no,
                   ss.card_name,
                   ss.calc_flag,
                   ss.is_calc_flag,
                   ss.orderno,
                   ss.bn_calc_flag,
                   ss.bank_branch_cd,
                   ss.ansal,
                   ss.base_pay,
                   ss.expns_bank_acct_no,
                   ss.expns_bank_brnch_nm,
                   ss.expns_bank_cd,
                   ss.pay_grade,
                   ss.pay_step,
                   ss.paymnt_term,
                   ss.paymnt_tp,
                   ss.varb_pay,
                   ss.prob_pay_rat,
                   ss.love_fund_payment_type,
                   ss.if_payment_love_fund,
                   ss.if_payment_rent,
                   ss.if_payment_medical,
                   ss.if_payment_education,
                   SYSDATE,
                   'SYS',
                   ss.update_date,
                   ss.updated_by,
                   ss.activity,
                   ss.c_prob_pay_rat,
                   ss.update_remark
              FROM HR_EMP_PA_INFO SS, HR_EMPLOYEE HE
             WHERE SS.PERSON_ID = HE.PERSON_ID
               AND SS.ACTIVITY = 1
               AND HE.CPNY_ID = V_CPNY_ID
               AND HE.EMP_TYPE_CODE IN (SELECT HP.EMP_TYPE_CODE FROM AR_STATISTIC_EMPTYPE HP WHERE HP.CPNY_ID = V_CPNY_ID AND HP.STAT_NO = V_STAT_NO)
               AND (TO_CHAR(HE.DATE_LEFT,'YYYYMMDD') >= TO_CHAR(GET_AR_START_DATE(V_PA_MONTH_STR, V_CPNY_ID, V_STAT_NO),'YYYYMMDD') OR HE.DATE_LEFT IS NULL);


      else
        V_OUTPUT_STR := V_PA_MONTH_STR || '月份,还未申请确认。';

      end if;

    ELSE

      STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and pa_lock_flag = 1 and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO || '''';

      EXECUTE IMMEDIATE STR
        INTO str4;

      STR := 'SELECT COUNT(*) FROM pa_progress where pa_month_str = ''' ||
             V_PA_MONTH_STR || ''' and pa_lock_flag = 2 and cpny_id=''' ||
             V_CPNY_ID || '''  and stat_no = ''' || V_STAT_NO || '''';

      EXECUTE IMMEDIATE STR
        INTO str5;

      IF str4 = 1 or str5 = 1 THEN

        STR := ' update pa_progress  set pa_lock_flag = 0 where pa_month_str = ''' ||
               V_PA_MONTH_STR || '''   and cpny_id=''' || V_CPNY_ID ||
               '''  and stat_no = ''' || V_STAT_NO || '''';

        EXECUTE IMMEDIATE STR;

        V_OUTPUT_STR := V_PA_MONTH_STR || '月份,取消确认完成。';

      ELSE

        V_OUTPUT_STR := V_PA_MONTH_STR || '月份,还未申请确认。';

      END IF;

    END IF;
    commit;
  END IF;

END;
/

