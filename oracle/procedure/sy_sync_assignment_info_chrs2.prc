CREATE OR REPLACE PROCEDURE "SY_SYNC_ASSIGNMENT_INFO_CHRS2" IS

  OUT_STR VARCHAR2(5000);
  V_RESIGN_CNT NUMERIC(10);
  V_AR_MONTH_END_DATE DATE;
  --发令游标
  CURSOR CUR_EMP_ASSIGNMENT IS
    SELECT *
       FROM HR_EXPERIENCE_INSIDE T
      WHERE T.ACTIVITY =0
        AND T.STATE = 0
        AND T.START_DATE <= SYSDATE
       ORDER BY CREATE_DATE;
BEGIN
  BEGIN
    SELECT COUNT(1)
      INTO V_RESIGN_CNT
      FROM HR_RESIGNATION T1
     WHERE T1.TRANS_CODE='RESIGN'
       AND T1.STATE = 50
       AND NVL(T1.DEL_FLAG,'N')='N'
       AND T1.RESIGN_DATE <= SYSDATE
       ;
    IF V_RESIGN_CNT>0 THEN
    --用生效的发令信息修改人员信息表（离职）
         UPDATE HR_EMPLOYEE HR
           SET HR.STATUS_CODE = '1375',
               HR.EMP_OFFICE = '15120',
               (HR.DATE_LEFT,HR.DATE_RETIRE) = (
                                SELECT T1.RESIGN_DATE AS DATE_LEFT
                                       ,T1.RESIGN_DATE AS DATE_RETIRE
                                  FROM HR_RESIGNATION T1
                                 WHERE T1.TRANS_CODE='RESIGN'
                                   AND T1.STATE = 50
                                   AND T1.DEL_FLAG='N'
                                   AND T1.RESIGN_DATE <= SYSDATE
                                   AND T1.PERSON_ID=HR.PERSON_ID
                                               ),
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID IN (
                            SELECT T.PERSON_ID
                              FROM HR_RESIGNATION T
                              WHERE T.TRANS_CODE='RESIGN'
                               AND T.STATE = 50
                               AND T.DEL_FLAG='N'
                               AND T.RESIGN_DATE <= SYSDATE
         );
        --晚发令更新FOR_CAL表
        UPDATE HR_EMPLOYEE_FOR_CAL HR
           SET HR.STATUS_CODE = '1375',
               HR.EMP_OFFICE = '15120',
               (HR.DATE_LEFT,HR.DATE_RETIRE) = (
                                SELECT T1.RESIGN_DATE AS DATE_LEFT
                                       ,T1.RESIGN_DATE AS DATE_RETIRE
                                  FROM HR_RESIGNATION T1
                                 WHERE T1.TRANS_CODE='RESIGN'
                                   AND T1.STATE = 50
                                   AND T1.DEL_FLAG='N'
                                   AND T1.RESIGN_DATE <= SYSDATE
                                   AND T1.PERSON_ID=HR.PERSON_ID
                                               ),
               HR.UPDATE_DATE = SYSDATE,
               HR.UPDATED_BY = 'CHRS'
         WHERE HR.PERSON_ID IN (
                            SELECT T.PERSON_ID
                              FROM HR_RESIGNATION T
                              WHERE T.TRANS_CODE='RESIGN'
                               AND T.STATE = 50
                               AND T.DEL_FLAG='N'
                               AND T.RESIGN_DATE <= SYSDATE
         )
         AND ADD_MONTHS(GET_AR_END_DATE(GET_AR_MONTH_LGE(SYSDATE,HR.CPNY_ID,GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)),
                                            HR.CPNY_ID, GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)),-1)
                  >= ( SELECT T1.RESIGN_DATE
                                  FROM HR_RESIGNATION T1
                                 WHERE T1.TRANS_CODE='RESIGN'
                                   AND T1.STATE = 50
                                   AND T1.DEL_FLAG='N'
                                   AND T1.RESIGN_DATE <= SYSDATE
                                   AND T1.PERSON_ID=HR.PERSON_ID);
         INSERT INTO HR_ASSIGNMENT
                ( SUBSIDIARY_CODE,
                  EMPLOYEE_NUMBER,
                  ASSIGNMENT_START_DATE,
                  ASSIGNMENT_ID,
                  ASSIGNMENT_TYPE_1ST,
                  ASSIGNMENT_TYPE_2ND,
                  CREATE_DATE,
                  CREATED_BY,
                  ACTIVITY)
        SELECT REMP.CPNY_ID,
               REMP.EMPID,
               TRUNC(REMP.RESIGN_DATE),
               REMP.RESIGN_NO,
               'Resign',
               'Resign',
               SYSDATE,
               'CHRS',
               1
          FROM  HR_RESIGNATION REMP
         WHERE REMP.TRANS_CODE='RESIGN'
           AND REMP.STATE = 50
           AND NVL(REMP.DEL_FLAG,'N')='N'
           AND REMP.RESIGN_DATE <= SYSDATE
         ;
         UPDATE HR_RESIGNATION
            SET STATE=80,
                UPDATE_DATE=SYSDATE
          WHERE RESIGN_NO IN (
                          SELECT T.RESIGN_NO
                              FROM HR_RESIGNATION T
                              WHERE T.TRANS_CODE='RESIGN'
                               AND T.STATE = 50
                               AND T.DEL_FLAG='N'
                               AND T.RESIGN_DATE <= SYSDATE
                          )
            AND TRANS_CODE='RESIGN'
            AND STATE=50
						AND DEL_FLAG = 'N'
            AND RESIGN_DATE <= SYSDATE
            ;
        OUT_STR := '操作成功';
    END IF;
    IF OUT_STR = '操作成功' THEN
      COMMIT;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      OUT_STR := '用生效的发令信息修改人员信息表（离职）' || SQLCODE || SQLERRM;
  END;
  BEGIN
    OUT_STR := '';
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
             AND A.CPNY_ID = EMP.CPNY_ID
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
           COMMIT;
        END IF;
    END LOOP;
      OUT_STR := '操作成功';
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.PUT_LINE('用生效的发令信息修改人员信息表' || SQLCODE || SQLERRM);
  END;

  IF OUT_STR = '操作成功' THEN
    COMMIT;
  END IF;
end SY_SYNC_ASSIGNMENT_INFO_CHRS2;
/

