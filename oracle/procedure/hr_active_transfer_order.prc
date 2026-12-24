CREATE OR REPLACE PROCEDURE "HR_ACTIVE_TRANSFER_ORDER" (
       IN_CREATED_BY IN VARCHAR2,
       IN_CPNY_ID IN VARCHAR2,
       IN_TRANS_CODE IN VARCHAR2,
       V_RET IN OUT VARCHAR2)
IS
/******************************************************************************
     NAME    :    -- HR_ACTIVE_TRANSFER_ORDER
     PURPOSE :    -- 对发令进行生效功能
     OUTPUT  :    -- 失败原因
     Author       UpdateDate    Desc
     -----------------------------------------------------------------------
     PengHaixia   2015-01-16    initial
  ******************************************************************************/
  V_AR_MONTH_END_DATE DATE;
  --发令游标
  CURSOR CUR_EMP_ASSIGNMENT IS
    SELECT *
       FROM HR_EXPERIENCE_INSIDE T
      WHERE T.ACTIVITY =0
        AND T.STATE = 0
        AND T.START_DATE <= SYSDATE
        AND T.CREATED_BY=IN_CREATED_BY
        AND T.TRANS_CODE=IN_TRANS_CODE
        AND T.CPNY_ID=IN_CPNY_ID
       ORDER BY CREATE_DATE;
BEGIN
  BEGIN
    FOR EMP IN CUR_EMP_ASSIGNMENT LOOP
      --用生效的发令信息修改人员信息表
      IF EMP.TRANS_CODE = '15861' THEN  --部门
        UPDATE HR_EMPLOYEE HR
           SET HR.DEPTNO = EMP.CUR_DEPTNO,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      ELSIF EMP.TRANS_CODE = '278720' THEN  -- 职责
        UPDATE HR_EMPLOYEE HR
           SET HR.POSITION_NO = EMP.CUR_POSITION_NO,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      ELSIF EMP.TRANS_CODE = '278706' THEN  -- 人员类型
        UPDATE HR_EMPLOYEE HR
           SET HR.EMP_TYPE_CODE = EMP.CUR_EMP_TYPE_CODE,
               HR.EMP_TYPE_START_DATE = EMP.START_DATE,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
         --晚发令插入ar_shift_change表
         IF EMP.START_DATE < SYSDATE THEN
           INSERT INTO AR_SHIFT_CHANGE
                (NO, PERSON_ID, CPNY_ID, DATE_STR, ACTIVITY, CREATE_DATE, END_DATE_STR,CHANGE_TYPE)
            VALUES
              (AR_SHIFT_CHANGE_SEQ.NEXTVAL,
               EMP.PERSON_ID,
               EMP.CPNY_ID,
               TO_CHAR(EMP.START_DATE, 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(SYSDATE - 1 , 'YYYY/MM/DD'),
               '人员类型发令');
         END IF;
      ELSIF EMP.TRANS_CODE = '278705' THEN --班次
        UPDATE HR_EMPLOYEE HR
           SET HR.SHIFT_NO = EMP.CUR_SHIFT_NO,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      ELSIF EMP.TRANS_CODE = '278704' THEN  --工资级号
        UPDATE HR_EMP_PA_INFO HR
           SET HR.PAY_GRADE = EMP.CUR_PAY_GRADE,
               HR.PAY_STEP = EMP.CUR_PAY_STEP,
               HR.BASE_PAY = EMP.CUR_BASE_PAY,
               HR.VARB_PAY = EMP.CUR_VARB_PAY,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      ELSIF EMP.TRANS_CODE = '14013588' THEN  --ID卡号
         UPDATE HR_EMPLOYEE HR
           SET HR.ID_CARD_NO=EMP.CUR_ID_CARD_NO,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      ELSIF EMP.TRANS_CODE = '14013616' THEN  --职务
         UPDATE HR_EMPLOYEE HR
           SET HR.JOB_TITLE_CD =EMP.CUR_JOB_TITLE_CD,
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID = EMP.PERSON_ID;
      END IF;

      --操作完修改状态
      UPDATE HR_EXPERIENCE_INSIDE A
         SET A.STATE = 1,
             A.ACTIVITY = 1
       WHERE A.PERSON_ID = EMP.PERSON_ID
         AND A.EXP_INSIDE_NO = EMP.EXP_INSIDE_NO;

      IF EMP.TRANS_CODE != '14013588' THEN --ID卡号变更除外

          --生效后添加到发令表中
          INSERT INTO HR_ASSIGNMENT
                (SUBSIDIARY_CODE,
                 EMPLOYEE_NUMBER,
                 ASSIGNMENT_START_DATE,
                 ASSIGNMENT_ID,
                 ASSIGNMENT_TYPE_1ST,
                 ASSIGNMENT_TYPE_2ND,
                 ASSIGNMENT_REASON,
                 ORGANIZATION_ID,
                 ORG_NAME_ENG,
                 ORG_NAME_LOCAL,
                 LOCATION_NAME,
                 ACC_DIV_CODE,
                 ACC_ORG_CODE,
                 GRADE_TYPE,
                 GRADE,
                 GRADE_TITLE,
                 GRADE_SENIORITY,
                 TITLE_SENIORITY,
                 JOB_FAMILY,
                 JOB_GROUP,
                 JOB_DETAIL,
                 POSITION,
                 SUPERVISOR,
                 FSE_YN,
                 ASSIGNMENT_CATEGORY,
                 PAY_GRADE,
                 PAY_STEP,
                 PAY_STRUCTURE,
                 SALARY_ANNUAL,
                 BASE_SALARY_MONTH,
                 VARIABLE_SALARY_MONTH,
                 BASE_PAY,
                 CREATE_DATE,
                 CREATED_BY,
                 ACTIVITY)
               SELECT
                 HR.CPNY_ID,
                 HR.EMPID,
                 EMP.START_DATE,
                 EMP.EXP_INSIDE_NO,
                 '人事发令',
                 DECODE(EMP.TRANS_CODE,'15861','部门变更',
                                      '278720','职责',
                                      '278706','人员类型',
                                      '278705','班次变更',
                                      '278704','工资信息变更',
                                      '14013616','职务变更'),
                 EMP.REMARK,
                 HR.DEPTNO,
                 get_dept_name(HR.DEPTNO,'zh'),
                 get_dept_name(HR.DEPTNO,'en'),
                 '',
                 '',
                 '',
                 '',
                 '',
                 HR.JOB_TITLE_CD,
                 '',
                 '',
                 '',
                 '',
                 HR.DUTY_NO,
                 HR.POSITION_NO,
                 '',
                 HR.FSE_YN,
                 '',
                 HRP.PAY_GRADE,
                 HRP.PAY_STEP,
                 '',
                 HRP.ANSAL ,
                 HRP.BASE_PAY,
                 HRP.VARB_PAY,
                 HRP.BASE_PAY,
                 SYSDATE,
                 'CHRS2',
                 1
               FROM HR_EMPLOYEE HR,
                    HR_EMP_PA_INFO HRP
               WHERE HR.PERSON_ID = HRP.PERSON_ID
                 AND HR.PERSON_ID = EMP.PERSON_ID;
          --晚发令修改人员日备份表
          UPDATE HR_EMP_HISTORY_STATUS A
             SET A.DEPTNO      = DECODE(EMP.TRANS_CODE,'15861',EMP.CUR_DEPTNO,A.DEPTNO),
                 A.PAY_AREA_CD = DECODE(EMP.TRANS_CODE,'15861',get_pay_area_cd_no(EMP.CUR_DEPTNO),A.PAY_AREA_CD),
                 A.BASE_WAGE = DECODE(EMP.TRANS_CODE,'278704',EMP.CUR_BASE_PAY,A.BASE_WAGE),
                 A.CHANGE_WAGE = DECODE(EMP.TRANS_CODE,'278704',EMP.CUR_VARB_PAY,A.CHANGE_WAGE),
                 A.PAY_GRADE   = DECODE(EMP.TRANS_CODE,'278704',EMP.CUR_PAY_GRADE,A.PAY_GRADE),
                 A.PAY_STEP    = DECODE(EMP.TRANS_CODE,'278704',EMP.CUR_PAY_STEP,A.PAY_STEP),
                 A.EMP_TYPE_CODE = DECODE(EMP.TRANS_CODE,'278706',EMP.CUR_EMP_TYPE_CODE,A.EMP_TYPE_CODE),
                 A.DUTY_NO = DECODE(EMP.TRANS_CODE,'278720',EMP.CUR_POSITION_NO,A.DUTY_NO)
           WHERE A.PERSON_ID = EMP.PERSON_ID
             AND A.CPNY_ID = IN_CPNY_ID
             AND A.DATE_STR BETWEEN TO_CHAR(EMP.START_DATE, 'YYYY/MM/DD') AND
                 TO_CHAR(SYSDATE - 1, 'YYYY/MM/DD');

           --晚发令更新for_cal表
           SELECT ADD_MONTHS(GET_AR_END_DATE(GET_AR_MONTH_LGE(SYSDATE,EMP.CPNY_ID,GET_AR_STATNO(EMP.PERSON_ID, EMP.CPNY_ID)),
                                                EMP.CPNY_ID, GET_AR_STATNO(EMP.PERSON_ID, EMP.CPNY_ID)),-1)
             INTO V_AR_MONTH_END_DATE
             FROM DUAL;
           IF EMP.START_DATE <= V_AR_MONTH_END_DATE AND V_AR_MONTH_END_DATE < SYSDATE THEN
                UPDATE HR_EMPLOYEE_FOR_CAL A
                   SET A.DEPTNO      = DECODE(EMP.TRANS_CODE,'15861',EMP.CUR_DEPTNO,A.DEPTNO),
                       A.PAY_AREA_CD = DECODE(EMP.TRANS_CODE,'15861',get_pay_area_cd_no(EMP.CUR_DEPTNO),A.PAY_AREA_CD),
                       A.EMP_TYPE_CODE = DECODE(EMP.TRANS_CODE,'278706',EMP.CUR_EMP_TYPE_CODE,A.EMP_TYPE_CODE),
                       A.POSITION_NO = DECODE(EMP.TRANS_CODE,'278720',EMP.CUR_POSITION_NO,A.POSITION_NO),
                       A.JOB_TITLE_CD = DECODE(EMP.TRANS_CODE,'14013616',EMP.CUR_JOB_TITLE_CD,A.JOB_TITLE_CD)
                 WHERE A.PERSON_ID = EMP.PERSON_ID;
           END IF;
       END IF;
    END LOOP;
      V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      V_RET := '用生效的发令信息修改人员信息表' || SQLCODE || SQLERRM;
  END;
end HR_ACTIVE_TRANSFER_ORDER;
/

