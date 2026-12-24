create or replace procedure hr_startpoint is
   v_user_no  VARCHAR2(30);
   v_role_group_no  VARCHAR2(30);
   quanxian_count number:=0;
   manaEmpid  VARCHAR2(30);
   prepManaEmpid  VARCHAR2(30);
   v_a number:=0;
   rel_qx_count number:=0;
begin
  --定义导入数据游标
  declare
    CURSOR LIST_EXPERIENCE IS
      select hei.exp_inside_no,
       hei.trans_code,
       hei.person_id,
       hei.start_date,
       hei.end_date,
       hei.remark,
       hei.activity,
       hei.deptno,
       hei.create_date,
       hei.created_by,
       hei.update_date,
       hei.updated_by,
       hei.created_ip,
       hei.updated_ip,
       hei.emp_type_code,
       hei.emp_common_type_code,
       hei.main_business,
       hei.standard_position,
       hei.post_grade_no,
       hei.s_band,
       hei.level_grade,
       hei.work_area,
       hei.position_no,
       hei.direct_indirect_distinction,
       hei.cost_center,
       hei.emp_office,
       hei.trans_reason,
       hei.head_department,
       hei.shift_no,
       hei.product_type,
       hei.experience_date,
       hei.test_not,
       hei.probation_termination_date,
       hei.contract_start_date,
       hei.contract_end_date,
       hei.restoration_date,
       hei.pre_order,
       hei.penalty_date,
       hei.personnel_card_inquiry,
       hei.penalty_score,
       hei.promote_use,
       hei.penalty,
       hei.paycut_start_date,
       hei.paycut_end_date,
       hei.bonus_penalty_office,
       hei.penalty_reason,
       hei.act_department,
       hei.paycut_rate,
       hei.post_family,
       hei.flag,
       hei.date_left,
       hei.left_office_diff,
       hei.left_office_reason,
       hei.part_department,
       hei.part_department_name,
       hei.promotion_day,
       (select h.cpny_id from hr_employee h where h.person_id=hei.person_id) cpny_id,
       hei.link_exp_inside_no
  from hr_experience_inside hei
        WHERE hei.activity='2' 
        and sysdate-1<hei.start_date 
        and hei.start_date<=sysdate
        order by hei.create_date;
    BEGIN
      FOR EXP_INSIDE_ROW IN LIST_EXPERIENCE LOOP
        --查出user_no
        select user_no into v_user_no from sy_user
        where person_id=EXP_INSIDE_ROW.person_id 
        and cpny_id=EXP_INSIDE_ROW.cpny_id
        and activity='1';
        --查出ROLE_GROUP_NO
        SELECT SRG.ROLE_GROUP_NO into v_role_group_no
        FROM SY_ROLE_GROUP SRG
        WHERE SRG.CPNY_ID = EXP_INSIDE_ROW.cpny_id
        AND SRG.ROLE_GROUP_ID = '00004';
        IF EXP_INSIDE_ROW.cpny_id = 'TSTO' THEN
        --试用期结束/职群变更
        IF EXP_INSIDE_ROW.TRANS_CODE in ('14013960','14013979') THEN
        update hr_employee h set 
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --主动离职/被动离职
        ELSIF EXP_INSIDE_ROW.TRANS_CODE in ('14013966','14013965') THEN
        update hr_employee h set 
        h.emp_office='15120',
        h.date_left=EXP_INSIDE_ROW.START_DATE,
        h.RETIRE=EXP_INSIDE_ROW.trans_code,
        h.RETIREMENT_REASONS=EXP_INSIDE_ROW.TRANS_REASON,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --(所有的兼职解除)
        update hr_department 
        set manager_emp_id='',
        is_part_time='0',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
          and cpny_id=EXP_INSIDE_ROW.cpny_id
          and is_part_time='1';  
        --(调用考勤的存储过程)
        AR_CREATE_ARDETAIL_TSTO_P;
        --(取消所有权限)
        delete from sy_user_relation 
        where user_no=v_user_no
        and ROLE_GROUP_NO=v_role_group_no;
        --(将部门长的字段替换成预备部门长的字段,无论预备部门长是空还是有值)
        update hr_department 
        set manager_emp_id=prep_manager_emp_id,
        UPDATE_DATE = SYSDATE,
        UPDATED_BY = EXP_INSIDE_ROW.created_by,
        UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
         --当发生离职时，及时更新org_emplyee中在职状态
        UPDATE ORG_EMPLOYEE H SET 
	      H.EMP_OFFICE='15120'
	      WHERE H.PERSON_ID=EXP_INSIDE_ROW.PERSON_ID
	      AND H.CPNY_ID=EXP_INSIDE_ROW.cpny_id;
        --休职
        ELSIF EXP_INSIDE_ROW.TRANS_CODE = '14013968' THEN
        update hr_employee h set 
        h.RESTORATION_DATE=EXP_INSIDE_ROW.RESTORATION_DATE,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --公司内调转/组织改编/外包聘用
        ELSIF EXP_INSIDE_ROW.TRANS_CODE in ('14013969','14013970','14013962') THEN
        update hr_employee h set 
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --(修改考勤ar_detail_tsto_apply)
         update ar_detail_tsto_apply a 
         set a.dept_no=EXP_INSIDE_ROW.deptno,
             a.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO
         where a.person_id=EXP_INSIDE_ROW.PERSON_ID
         and to_date(a.AR_DATE_STR,'yyyy-mm-dd')>=EXP_INSIDE_ROW.START_DATE;
         IF EXP_INSIDE_ROW.TRANS_CODE = '14013969' THEN
          --(所有的兼职解除)
          update hr_department 
          set manager_emp_id='',
          is_part_time='0',
          UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
          where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
            and cpny_id=EXP_INSIDE_ROW.cpny_id
            and is_part_time='1';
          --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
          select count(1) INTO quanxian_count from hr_department 
        where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF quanxian_count=0 THEN
          delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
           END IF;  
       END IF;
       --工作地移动
       ELSIF EXP_INSIDE_ROW.TRANS_CODE = '14013971' THEN 
       update hr_employee h set 
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --员工区分变更
        ELSIF EXP_INSIDE_ROW.TRANS_CODE ='14013972' THEN
        update hr_employee h set 
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --晋升/破格晋升
        ELSIF EXP_INSIDE_ROW.TRANS_CODE in ('14013973','14013974') THEN
        update hr_employee h set 
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.promotion_day=EXP_INSIDE_ROW.promotion_day,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --晋升时修改ORG_EMPLYEE中的职级
        UPDATE ORG_EMPLOYEE H SET 
	      H.EMP_OFFICE=EXP_INSIDE_ROW.POST_GRADE_NO
	      WHERE H.PERSON_ID=EXP_INSIDE_ROW.PERSON_ID
	        AND H.CPNY_ID=EXP_INSIDE_ROW.cpny_id;
        --职责变更
        ELSIF EXP_INSIDE_ROW.TRANS_CODE = '14013980' THEN
        update hr_employee h set 
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        --任职
       ELSIF EXP_INSIDE_ROW.TRANS_CODE = '14013981' THEN 
        --(最先查询此部门是否有预备部门长)
        select prep_manager_emp_id into prepManaEmpid from hr_department 
        where  deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        --(再查询此部门是否有现任部门长)
        select manager_emp_id into manaEmpid from hr_department 
         where  deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF prepManaEmpid is not null  and manaEmpid is not null THEN
          select count(1) into v_a from hr_employee where person_id='0';
        ELSE
          IF manaEmpid is not null THEN
            --(有现任部门长,修改预备部门长)
            update hr_department set 
            PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID,
            UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
            where deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
              and cpny_id=EXP_INSIDE_ROW.cpny_id;
          ELSE
            --(没有现任部门长,修改部门长)
            update hr_department set 
            MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID,
            UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
            where deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
              and cpny_id=EXP_INSIDE_ROW.cpny_id;
              END IF;
          END IF;
          --(修改hr_employee对应的改变)
          update hr_employee h set 
            h.deptno=EXP_INSIDE_ROW.deptno,
            h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
            h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
            h.update_date=sysdate,
            h.updated_by=EXP_INSIDE_ROW.created_by,
            h.updated_ip=EXP_INSIDE_ROW.created_ip
            where h.person_id=EXP_INSIDE_ROW.PERSON_ID
            and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
            --(查询sy_user_relation是否存在这个权限)
            select count(1) into rel_qx_count from sy_user_relation 
            where user_no=v_user_no
            and role_group_no=v_role_group_no;
            IF rel_qx_count=0 THEN
            --如果没有,插入此人的权限
              insert into sy_user_relation
                (user_no,
                 role_group_no,
                 create_date,
                 created_by,
                 orderno,
                 activity)
              values
                (v_user_no,
                v_role_group_no,
                sysdate,
                EXP_INSIDE_ROW.created_by,
                '1',
                '1');
              END IF;
       --(修改考勤ar_detail_tsto_apply)
         update ar_detail_tsto_apply a 
         set a.dept_no=EXP_INSIDE_ROW.deptno,
             a.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO
         where a.person_id=EXP_INSIDE_ROW.PERSON_ID
         and to_date(a.AR_DATE_STR,'yyyy-mm-dd')>=EXP_INSIDE_ROW.START_DATE;
       --任职解除
      ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013983' THEN 
       --(将部门长的字段替换成预备部门长的字段,无论预备部门长是空还是有值)
       update hr_department 
      set manager_emp_id=prep_manager_emp_id,
      UPDATE_DATE = SYSDATE,
        UPDATED_BY = EXP_INSIDE_ROW.created_by,
        UPDATED_IP = EXP_INSIDE_ROW.created_ip
      where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
          select count(1) INTO quanxian_count from hr_department 
        where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF quanxian_count=0 THEN
          delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
           END IF; 
      --兼职
      ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013982' THEN
       --(先查询此部门是否有现任部门长)
       select manager_emp_id into manaEmpid from hr_department 
        where  deptno=EXP_INSIDE_ROW.PART_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       IF manaEmpid is not null THEN
       select count(1) into v_a from hr_employee where person_id='0';
       ELSE
         --(没有现任部门长,修改部门长,is_part_time变1)
        update hr_department 
        set manager_emp_id=EXP_INSIDE_ROW.PERSON_ID,
        is_part_time='1',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where deptno=EXP_INSIDE_ROW.PART_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       END IF;
       --(查询sy_user_relation是否存在这个权限)
            select count(1) into rel_qx_count from sy_user_relation 
            where user_no=v_user_no
            and role_group_no=v_role_group_no;
            IF rel_qx_count=0 THEN
            --如果没有,插入此人的权限
              insert into sy_user_relation
                (user_no,
                 role_group_no,
                 create_date,
                 created_by,
                 orderno,
                 activity)
              values
                (v_user_no,
                v_role_group_no,
                sysdate,
                EXP_INSIDE_ROW.created_by,
                '1',
                '1');
              END IF;
      
      --兼职解除
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013984' THEN 
        update hr_department 
        set manager_emp_id='',
        is_part_time='0',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
          and deptno=EXP_INSIDE_ROW.part_department
          and cpny_id=EXP_INSIDE_ROW.cpny_id
          and is_part_time='1';
      --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
        select count(1) INTO quanxian_count from hr_department 
        where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF quanxian_count=0 THEN
        delete from sy_user_relation 
        where user_no=v_user_no
        and ROLE_GROUP_NO=v_role_group_no;
         END IF;
      --职级体系变更
        ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14014285' THEN 
        update hr_employee h set 
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        
        ELSIF EXP_INSIDE_ROW.cpny_id = 'SST'  THEN
        --试用期结束/组织改编/工作地移动/晋升/破格晋升/职群变更/职务体系变更
        IF EXP_INSIDE_ROW.TRANS_CODE in ('14013960','14013970','14013971','14013973','14013974','14013979','14013980','14015201','14015478') THEN
        update hr_employee h set 
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
       --试用期延长
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013961' THEN 
        update hr_employee h set 
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.EXPERIENCE_DATE=EXP_INSIDE_ROW.EXPERIENCE_DATE,
        h.TEST_NOT=EXP_INSIDE_ROW.TEST_NOT,
        h.END_PROBATION_DATE=EXP_INSIDE_ROW.PROBATION_TERMINATION_DATE,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
       --实习生转正
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14015306' THEN
       update hr_employee h set
        h.emp_type_code=EXP_INSIDE_ROW.emp_type_code,
	      h.EXPERIENCE_DATE=EXP_INSIDE_ROW.EXPERIENCE_DATE,
	      h.TEST_NOT=EXP_INSIDE_ROW.TEST_NOT,
	      h.END_PROBATION_DATE=EXP_INSIDE_ROW.PROBATION_TERMINATION_DATE,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id; 
       
       --被动退职/主动离职
       ELSIF EXP_INSIDE_ROW.TRANS_CODE in ('14013965','14013966') THEN 
        update hr_employee h set 
        h.emp_office='15120',
        h.date_left=EXP_INSIDE_ROW.START_DATE,
        h.RETIRE=EXP_INSIDE_ROW.trans_code,
        h.RETIREMENT_REASONS=EXP_INSIDE_ROW.TRANS_REASON,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        update hr_employee h set 
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
         --(所有的兼职解除)
        update hr_department 
        set manager_emp_id='',
        is_part_time='0',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
          and cpny_id=EXP_INSIDE_ROW.cpny_id
          and is_part_time='1';
         --(解除考勤)
         AR_CREATE_ARDETAIL_TSTO_P;
         --(解除此人权限)
         delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
         --(将部门长的字段替换成预备部门长的字段,无论预备部门长是空还是有值)
         update hr_department 
        set manager_emp_id=prep_manager_emp_id,
        UPDATE_DATE = SYSDATE,
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
          and cpny_id=EXP_INSIDE_ROW.cpny_id;  
         --休职
         ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013968' THEN 
          update hr_employee h set 
          h.deptno=EXP_INSIDE_ROW.deptno,
          h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
          h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
          h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
          h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
          h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
          h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
          h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
          h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
          h.RESTORATION_DATE=EXP_INSIDE_ROW.RESTORATION_DATE,
          h.PRE_ORDER=EXP_INSIDE_ROW.PRE_ORDER,
          h.EMP_OFFICE='123450',
          h.SUSPENSION_START_DATE=EXP_INSIDE_ROW.START_DATE,
          h.SUSPENSION_TYPE=EXP_INSIDE_ROW.TRANS_REASON,
          h.update_date=sysdate,
          h.updated_by=EXP_INSIDE_ROW.created_by,
          h.updated_ip=EXP_INSIDE_ROW.created_ip
          where h.person_id=EXP_INSIDE_ROW.PERSON_ID
           and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
        
         --公司内转调
         ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013969' THEN 
          update hr_employee h set 
          h.deptno=EXP_INSIDE_ROW.deptno,
          h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
          h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
          h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
          h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
          h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
          h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
          h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
          h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
          h.update_date=sysdate,
          h.updated_by=EXP_INSIDE_ROW.created_by,
          h.updated_ip=EXP_INSIDE_ROW.created_ip
          where h.person_id=EXP_INSIDE_ROW.PERSON_ID
           and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
           IF EXP_INSIDE_ROW.trans_reason='14014024' THEN
           --(所有的兼职解除)
          update hr_department 
          set manager_emp_id='',
          is_part_time='0',
          UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
          where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
            and cpny_id=EXP_INSIDE_ROW.cpny_id
            and is_part_time='1';
          --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
          select count(1) INTO quanxian_count from hr_department 
          where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
          OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
          and cpny_id=EXP_INSIDE_ROW.cpny_id;
          IF quanxian_count=0 THEN
          delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
           END IF;
            END IF;
         --员工区分变更
         ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013972' THEN
          update hr_employee h set 
          h.deptno=EXP_INSIDE_ROW.deptno,
          h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
          h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
          h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
          h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
          h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
          h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
          h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
          h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
          h.update_date=sysdate,
          h.updated_by=EXP_INSIDE_ROW.created_by,
          h.updated_ip=EXP_INSIDE_ROW.created_ip
          where h.person_id=EXP_INSIDE_ROW.PERSON_ID
           and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
         --(所有的兼职解除)
          update hr_department 
          set manager_emp_id='',
          is_part_time='0',
          UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
          where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
            and cpny_id=EXP_INSIDE_ROW.cpny_id
            and is_part_time='1';
          --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
          select count(1) INTO quanxian_count from hr_department 
          where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
          OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
          and cpny_id=EXP_INSIDE_ROW.cpny_id;
          IF quanxian_count=0 THEN
          delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
           END IF;
       --任职
       ELSIF EXP_INSIDE_ROW.TRANS_CODE = '14013981' THEN 
        --(最先查询此部门是否有预备部门长)
        select prep_manager_emp_id into prepManaEmpid from hr_department 
        where  deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        --(再查询此部门是否有现任部门长)
        select manager_emp_id into manaEmpid from hr_department 
         where  deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF prepManaEmpid is not null  and manaEmpid is not null THEN
          select count(1) into v_a from hr_employee where person_id='0';
        ELSE
          IF manaEmpid is not null THEN
            --(有现任部门长,修改预备部门长)
            update hr_department set 
            PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID,
            UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
            where deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
              and cpny_id=EXP_INSIDE_ROW.cpny_id;
          ELSE
            --(没有现任部门长,修改部门长)
            update hr_department set 
            MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID,
            UPDATE_DATE = SYSDATE, 
            UPDATED_BY = EXP_INSIDE_ROW.created_by,
            UPDATED_IP = EXP_INSIDE_ROW.created_ip
            where deptno=EXP_INSIDE_ROW.ACT_DEPARTMENT
              and cpny_id=EXP_INSIDE_ROW.cpny_id;
              END IF;
          END IF;
          --(修改hr_employee对应的改变)
          update hr_employee h set 
            h.deptno=EXP_INSIDE_ROW.deptno,
            h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
            h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
            h.update_date=sysdate,
            h.updated_by=EXP_INSIDE_ROW.created_by,
            h.updated_ip=EXP_INSIDE_ROW.created_ip
            where h.person_id=EXP_INSIDE_ROW.PERSON_ID
            and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
            --(查询sy_user_relation是否存在这个权限)
            select count(1) into rel_qx_count from sy_user_relation 
            where user_no=v_user_no
            and role_group_no=v_role_group_no;
            IF rel_qx_count=0 THEN
            --如果没有,插入此人的权限
              insert into sy_user_relation
                (user_no,
                 role_group_no,
                 create_date,
                 created_by,
                 orderno,
                 activity)
              values
                (v_user_no,
                v_role_group_no,
                sysdate,
                EXP_INSIDE_ROW.created_by,
                '1',
                '1');
              END IF;
       --(修改考勤ar_detail_tsto_apply)
         update ar_detail_tsto_apply a 
         set a.dept_no=EXP_INSIDE_ROW.deptno,
             a.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO
         where a.person_id=EXP_INSIDE_ROW.PERSON_ID
         and to_date(a.AR_DATE_STR,'yyyy-mm-dd')>=EXP_INSIDE_ROW.START_DATE;
       --任职解除
      ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013983' THEN 
       --(将部门长的字段替换成预备部门长的字段,无论预备部门长是空还是有值)
       update hr_department 
      set manager_emp_id=prep_manager_emp_id,
      UPDATE_DATE = SYSDATE,
        UPDATED_BY = EXP_INSIDE_ROW.created_by,
        UPDATED_IP = EXP_INSIDE_ROW.created_ip
      where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
          select count(1) INTO quanxian_count from hr_department 
        where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF quanxian_count=0 THEN
          delete from sy_user_relation 
          where user_no=v_user_no
          and ROLE_GROUP_NO=v_role_group_no;
           END IF; 
      --兼职
      ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013982' THEN
       --(先查询此部门是否有现任部门长)
       select manager_emp_id into manaEmpid from hr_department 
        where  deptno=EXP_INSIDE_ROW.PART_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       IF manaEmpid is not null THEN
       select count(1) into v_a from hr_employee where person_id='0';
       ELSE
         --(没有现任部门长,修改部门长,is_part_time变1)
        update hr_department 
        set manager_emp_id=EXP_INSIDE_ROW.PERSON_ID,
        is_part_time='1',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where deptno=EXP_INSIDE_ROW.PART_DEPARTMENT
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
       END IF;
       --(查询sy_user_relation是否存在这个权限)
            select count(1) into rel_qx_count from sy_user_relation 
            where user_no=v_user_no
            and role_group_no=v_role_group_no;
            IF rel_qx_count=0 THEN
            --如果没有,插入此人的权限
              insert into sy_user_relation
                (user_no,
                 role_group_no,
                 create_date,
                 created_by,
                 orderno,
                 activity)
              values
                (v_user_no,
                v_role_group_no,
                sysdate,
                EXP_INSIDE_ROW.created_by,
                '1',
                '1');
              END IF;
      
      --兼职解除
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013984' THEN 
        update hr_department 
        set manager_emp_id='',
        is_part_time='0',
        UPDATE_DATE = SYSDATE, 
          UPDATED_BY = EXP_INSIDE_ROW.created_by,
          UPDATED_IP = EXP_INSIDE_ROW.created_ip
        where manager_emp_id=EXP_INSIDE_ROW.PERSON_ID
          and deptno=EXP_INSIDE_ROW.part_department
          and cpny_id=EXP_INSIDE_ROW.cpny_id
          and is_part_time='1';
      --(先判断此人是否还有部门长,预备部门长,兼职部门长的职务来决定是否去掉权限,如果没有,去掉此人的权限)
        select count(1) INTO quanxian_count from hr_department 
        where MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        OR PREP_MANAGER_EMP_ID=EXP_INSIDE_ROW.PERSON_ID
        and cpny_id=EXP_INSIDE_ROW.cpny_id;
        IF quanxian_count=0 THEN
        delete from sy_user_relation 
        where user_no=v_user_no
        and ROLE_GROUP_NO=v_role_group_no;
         END IF;      
      --现场管理者任命/现场管理者免职  
        ELSIF EXP_INSIDE_ROW.TRANS_CODE in ('14015198','14015199') THEN   
        update hr_employee h set 
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
      --职级体系变更
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14015200' THEN 
       update hr_employee h set 
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
       
       
       --复职
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013967' THEN
        update hr_employee h set
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.RESTORATION_DATE=EXP_INSIDE_ROW.START_DATE,
        h.PRE_ORDER='',
        h.EMP_OFFICE='15119',
        h.SUSPENSION_START_DATE=to_date('','yyyy-mm-dd'),
        h.SUSPENSION_TYPE='',
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
         and  h.cpny_id=EXP_INSIDE_ROW.cpny_id; 
       --再聘
       ELSIF  EXP_INSIDE_ROW.TRANS_CODE = '14013959' THEN
        update hr_employee h set 
        h.deptno=EXP_INSIDE_ROW.deptno,
        h.main_business=EXP_INSIDE_ROW.MAIN_BUSINESS,
        h.post_family=EXP_INSIDE_ROW.POST_FAMILY,
        h.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
        h.RANK_STATISTICS=EXP_INSIDE_ROW.LEVEL_GRADE,
        h.WORK_AREA=EXP_INSIDE_ROW.WORK_AREA,
        h.POSITION_NO=EXP_INSIDE_ROW.POSITION_NO,
        h.DIRECT_INDIRECT_DISTINCTION=EXP_INSIDE_ROW.DIRECT_INDIRECT_DISTINCTION,
        h.cost_center=EXP_INSIDE_ROW.COST_CENTER,
        h.EXPERIENCE_DATE=EXP_INSIDE_ROW.EXPERIENCE_DATE,
        h.TEST_NOT=EXP_INSIDE_ROW.TEST_NOT,
        h.END_PROBATION_DATE=EXP_INSIDE_ROW.PROBATION_TERMINATION_DATE,
        h.emp_office=EXP_INSIDE_ROW.EMP_OFFICE,
        h.date_left='',
        h.RETIRE='',
        h.RETIREMENT_REASONS='',
        h.update_date=sysdate,
        h.updated_by=EXP_INSIDE_ROW.created_by,
        h.updated_ip=EXP_INSIDE_ROW.created_ip
        where h.person_id=EXP_INSIDE_ROW.PERSON_ID
        and  h.cpny_id=EXP_INSIDE_ROW.cpny_id;
       --修改考勤ar_detail_sst_apply
        IF EXP_INSIDE_ROW.TRANS_CODE is not null and EXP_INSIDE_ROW.TRANS_CODE in ('14013981','14013982','14013983','14013984','14015198','14015199','14015200') THEN
          update ar_detail_sst_apply a 
         set a.dept_no=EXP_INSIDE_ROW.deptno,
             a.post_grade_no=EXP_INSIDE_ROW.POST_GRADE_NO,
             a.update_date=sysdate,
             a.updated_ip=EXP_INSIDE_ROW.created_by,
             a.updated_by=EXP_INSIDE_ROW.created_ip
         where a.person_id=EXP_INSIDE_ROW.PERSON_ID
         and to_date(a.AR_DATE_STR,'yyyy-mm-dd')>=EXP_INSIDE_ROW.START_DATE;
         
         END IF;
         END IF;
          END IF;
  END IF;
      update hr_experience_inside hh set hh.activity='1' 
      where hh.exp_inside_no=EXP_INSIDE_ROW.exp_inside_no
      and hh.activity='2'
      and sysdate-1<hh.start_date 
      and hh.start_date<sysdate;
       END LOOP;               
      EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;

      END;
      --在职的删除离职日期，解决删除离职令的bug
      UPDATE HR_EMPLOYEE SET DATE_LEFT = NULL WHERE EMP_OFFICE <> '15120';
      --统一发令生效处理
      PKG_RECRUIT_MANAGE.PR_EXPERIENCE_EXECUTE;
end hr_startpoint;
/

