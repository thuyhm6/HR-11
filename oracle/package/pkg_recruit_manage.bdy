CREATE OR REPLACE PACKAGE BODY "PKG_RECRUIT_MANAGE" IS
  /******************************************************************************
     NAME:       PKG_RECRUIT_MANAGE
     PURPOSE:    招聘处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-25    weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  
  招聘处理
  *************************/
  procedure PR_RECRUIT_EXECUTE(V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_TYPE      IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) IS
  BEGIN
    IF V_TYPE = 'CANCEL' THEN
      PR_CANCEL_RECRUIT(V_PERSON_ID,
                        V_ADMIN_IP,
                        V_CPNY_ID,
                        V_EMPIDS,
                        V_RET);
    ELSIF V_TYPE = 'CONFIRM' THEN
      PR_CONFIRM_RECRUIT(V_PERSON_ID,
                         V_ADMIN_IP,
                         V_CPNY_ID,
                         V_EMPIDS,
                         V_RET);
    ELSIF V_TYPE = 'CONFIRM_BATCH' THEN
      PR_CONFIRM_RECRUIT_BATCH(V_PERSON_ID,
                               V_ADMIN_IP,
                               V_CPNY_ID,
                               V_EMPIDS,
                               V_RET);
    ELSIF V_TYPE = 'EXP_BATCH' THEN
      PR_CONFIRM_EXP_BATCH(V_PERSON_ID,
                           V_ADMIN_IP,
                           V_CPNY_ID,
                           V_EMPIDS,
                           V_RET);
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_RECRUIT_EXECUTE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  拉回采用合格者
  *************************/
  PROCEDURE PR_CANCEL_RECRUIT(V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_EMPIDS    IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --删除临时记录的EMPID
    DELETE FROM HR_RECRUIT_EXECUTE A
     WHERE A.CREATED_BY = V_PERSON_ID
       AND TYPE = 'CANCEL';
    --向临时表插入本次要操作的MEPID
    EXECUTE IMMEDIATE 'INSERT INTO HR_RECRUIT_EXECUTE
                      (PERSON_ID, CREATED_BY, TYPE)
                      SELECT PERSON_ID,''' ||
                      V_PERSON_ID || ''',
                             ''CANCEL'' FROM HR_EMPLOYEE_RECRUIT
                      WHERE PERSON_ID IN ( ' ||
                      V_EMPIDS || ')
                      AND CONFIRM_DATE > SYSDATE - 3';
  
    --删除教育信息
    DELETE FROM HR_EDUCATION
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除教育信息附件
    DELETE FROM ESS_FILE
     WHERE APPLY_TYPE = 'hrEducation'
       AND APPLY_NO IN
           (SELECT EDUC_NO
              FROM HR_EDUCATION
             WHERE PERSON_ID IN (SELECT PERSON_ID
                                   FROM HR_RECRUIT_EXECUTE
                                  WHERE CREATED_BY = V_PERSON_ID
                                    AND TYPE = 'CANCEL'));
    --删除经历信息
    DELETE FROM HR_WORK_EXPERIENCE
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除家庭信息
    DELETE FROM HR_FAMILY
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除住址信息
    DELETE FROM HR_ADDRESS_MATTERS
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除登录账户权限信息
    DELETE FROM SY_USER_RELATION
     WHERE USER_NO IN (SELECT USER_NO
                         FROM HR_RECRUIT_EXECUTE A, SY_USER B
                        WHERE A.PERSON_ID = B.PERSON_ID
                          AND A.CREATED_BY = V_PERSON_ID
                          AND A.TYPE = 'CANCEL');
    --删除登录账户信息
    DELETE FROM SY_USER
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除附加信息
    DELETE FROM HR_PERSONAL_INFO
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除基本信息 日信息
    DELETE FROM HR_EMP_HISTORY_STATUS
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除基本信息
    DELETE FROM HR_EMPLOYEE
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除班组记录
    DELETE FROM AR_SHIFTGROUP_MANAGEMENT
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除发令信息
    DELETE FROM HR_EXPERIENCE_INSIDE
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --大连删除银行账户信息mxq
    DELETE FROM PA_EMP_ACCOUNT
       WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --更新招聘信息状态为未采用
    UPDATE HR_EMPLOYEE_RECRUIT A
       SET ACTIVITY    = 0,
           CANCEL_DATE = SYSDATE,
           UPDATE_DATE = SYSDATE,
           UPDATED_BY  = V_PERSON_ID,
           UPDATED_IP  = V_ADMIN_IP
     WHERE ACTIVITY = 1
       AND PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CANCEL');
    --删除临时记录的EMPID
    DELETE FROM HR_RECRUIT_EXECUTE A
     WHERE A.CREATED_BY = V_PERSON_ID
       AND TYPE = 'CANCEL';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CANCEL_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  发令确认
  *************************/
  procedure PR_CONFIRM_RECRUIT(V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --删除临时记录的EMPID
    DELETE FROM HR_RECRUIT_EXECUTE A
     WHERE A.CREATED_BY = V_PERSON_ID
       AND TYPE = 'CONFIRM';
    --向临时表插入本次要操作的MEPID
    EXECUTE IMMEDIATE 'INSERT INTO HR_RECRUIT_EXECUTE
                      (PERSON_ID, CREATED_BY, TYPE)
                      SELECT PERSON_ID,''' ||
                      V_PERSON_ID || ''',
                             ''CONFIRM'' FROM HR_EMPLOYEE_RECRUIT
                      WHERE PERSON_ID IN ( ' ||
                      V_EMPIDS || ')';
    --基本信息
    INSERT INTO HR_EMPLOYEE
      (PERSON_ID,
       CPNY_ID,
       DEPTNO,
       EMPID,
       LOCAL_NAME,
       ENGLISH_NAME,
       EMP_TYPE_CODE,
       DATE_STARTED,
       END_PROBATION_DATE,
       IS_PROBATION,
       MAIN_BUSINESS,
       COST_CENTER,
       POST_FAMILY,
       POST_GRADE_NO,
       POSITION_NO,
       EMP_OFFICE,
       SHIFT_NO,
       PAY_STEP_NO,
       SOCIAL_DIFFERENTIATION,
       PERSON_SUPPLIER_COMPANY,
       ACTIVITY,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP)
      SELECT PERSON_ID,
             CPNY_ID,
             DEPTNO,
             EMPID,
             LOCAL_NAME,
             ENGLISH_NAME,
             EMP_TYPE_CODE,
             TO_DATE(DATE_STARTED, 'DD/MM/YYYY'),
             TO_DATE(END_PROBATION_DATE, 'DD/MM/YYYY'),
             IS_PROBATION,
             MAIN_BUSINESS,
             COST_CENTER,
             POST_FAMILY,
             POST_GRADE_NO,
             POSITION_NO,
             15119,
             SHIFT_NO,
             PAY_STEP_NO,
             JOIN_TYPE,
             PERSON_SUPPLIER_COMPANY,
             1,
             sysdate,
             CREATED_BY,
             CREATED_IP
        FROM HR_EMPLOYEE_RECRUIT
       WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
    --账户信息表银行
    INSERT INTO PA_EMP_ACCOUNT 
           (PA_EMP_ACCOUNT_NO,
                  PERSON_ID,
                  ACCOUNT_NO,
                  CREATE_DATE,
                  CREATED_BY,
                  ACTIVITY)
      SELECT pa_emp_account_seq.nextval,
             PERSON_ID,
              ACCOUNT_NO,
              SYSDATE,
              V_PERSON_ID,
              '1'
         FROM HR_EMPLOYEE_RECRUIT
       WHERE CPNY_ID = 'SPC_DL'
         AND ACTIVITY = 0
         AND ACCOUNT_NO  IS NOT NULL
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');

                              
    --员工日状态表
    INSERT INTO HR_EMP_HISTORY_STATUS
      (EMPID,
       PERSON_ID,
       CPNY_ID,
       DATE_STR,
       AR_MONTH,
       EMP_TYPE_CODE,
       DEPTNO,
       LOCAL_NAME,
       POSITION_NO,
       POST_GRADE_NO,
       POST_FAMILY_NO,
       SHIFT_GROUP,
       PAY_STEP_NO)
      SELECT HR.EMPID,
             HR.PERSON_ID,
             HR.CPNY_ID,
             AR.DDATE_STR,
             TO_CHAR(AR.DDATE, 'YYYYMM'),
             HR.EMP_TYPE_CODE,
             HR.DEPTNO,
             HR.LOCAL_NAME,
             HR.POSITION_NO,
             HR.POST_GRADE_NO,
             HR.POST_FAMILY,
             HR.SHIFT_NO,
             HR.PAY_STEP_NO
        FROM HR_EMPLOYEE HR, AR_CALENDER AR
       WHERE HR.CPNY_ID = AR.CPNY_ID
         AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
             TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY') || '/12/31'
         AND HR.PERSON_ID IN (SELECT PERSON_ID
                                FROM HR_RECRUIT_EXECUTE
                               WHERE CREATED_BY = V_PERSON_ID
                                 AND TYPE = 'CONFIRM');
  
    --附加信息
    INSERT INTO HR_PERSONAL_INFO
      (PERSON_ID,
       IDCARD_NO,
       IDCARD_START_DATE,
       ISSUING_AUTHORITY,
       SEXCODE,
       DOB,
       MARITAL_STATUS_CODE,
       NATIONALITY_CODE,
       NATION_CODE,
       HOME_PHONE,
       CELLPHONE,
       EXIST_SINGLE,
       SING_ID,
       EMAIL_SECOND,
       RELIGION,
       CV_UPDATE_STATUS,
       REG_PLACE,
       ORIGIN,
       HEIGHT,
       WEIGHT,
       REMARK,
       ACTIVITY,
       PERSON_SUPPLIER_COMPANY,
       PHOTO_PATH)
      SELECT PERSON_ID,
             IDCARD_NO,
             IDCARD_START_DATE,
             ISSUING_AUTHORITY,
             SEXCODE,
             TO_DATE(DOB, 'DD/MM/YYYY'),
             MARITAL_STATUS_CODE,
             NATIONALITY_CODE,
             NATION_CODE,
             HOME_PHONE,
             COMPANY_PHONE,
             EXIST_SINGLE,
             SING_ID,
             EMAIL,
             RELIGION,
             CV_UPDATE_STATUS,
             REG_PLACE,
             ORIGIN,
             HEIGHT,
             WEIGHT,
             REMARK,       
             1,
             PERSON_SUPPLIER_COMPANY,
             PHOTO_PATH
        FROM HR_EMPLOYEE_RECRUIT
       WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
    --户籍地址
    INSERT INTO HR_ADDRESS_MATTERS
           (ADDRESS_NO,
           PERSON_ID,
           ADDRESS_TYPE,
           EFFECTIVE_START_DATE,
           ADDRESS_CONTENT,
           NATIONALITY,
           ACTIVITY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
    SELECT HR_ADDRESS_MATTERS_SEQ.NEXTVAL,
           PERSON_ID,
           HUJIADDRESS_TYPE,
           TO_DATE(HUJIYOUXIAO_START_DATE,'DD/MM/YYYY'),
           HUJIADDRESS_CONTENT,
           HUJIGUOJI,
           1,
           SYSDATE,
           CREATED_BY,
           CREATED_IP,
           SYSDATE,
           UPDATED_BY,
           UPDATED_IP
    FROM HR_EMPLOYEE_RECRUIT
      WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND (HUJIYOUXIAO_START_DATE IS NOT NULL OR HUJIADDRESS_CONTENT IS NOT NULL)
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');     
    --地址
     INSERT INTO HR_ADDRESS_MATTERS
           (ADDRESS_NO,
           PERSON_ID,
           ADDRESS_TYPE,
           EFFECTIVE_START_DATE,
           ADDRESS_CONTENT,
           NATIONALITY,
           ACTIVITY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
    SELECT HR_ADDRESS_MATTERS_SEQ.NEXTVAL,
           PERSON_ID,
           ADDRESS_TYPE,
           TO_DATE(EFFECTIVE_START_DATE,'DD/MM/YYYY'),
           ADDRESS_CONTENT,
           NATIONALITY,
           1,
           SYSDATE,
           CREATED_BY,
           CREATED_IP,
           SYSDATE,
           UPDATED_BY,
           UPDATED_IP
    FROM HR_EMPLOYEE_RECRUIT
      WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');             
    --教育信息
    INSERT INTO HR_EDUCATION
      (EDUC_NO,
       PERSON_ID,
       DEGREE_CODE,
       FINAL_DEGREE_WHETHER,
       INSTITUTION_NAME,
       PLACE,
       SUBJECT,
       SUBJECT_SECOND,
       SCHOOL_LENGTH,
       EDU_DEG_NUM,
       START_DATE,
       END_DATE,
       SITE_COUNTRY,
       REMARK,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ORDERNO,
       ACTIVITY)
      SELECT HR_EDU_SEQ.NEXTVAL,
             PERSON_ID,
             DEGREE_CODE,
             FINAL_DEGREE_WHETHER,
             INSTITUTION_NAME,
             ADDRESS,
             SUBJECT,
             SUBJECT_SECOND,
             SCHOOL_LENGTH,
             EDU_DEG_NUM,
             START_DATE,
             END_DATE,
             SITE_COUNTRY,
             REMARK,
             SYSDATE,
             CREATED_BY,
             CREATED_IP,
             SYSDATE,
             UPDATED_BY,
             UPDATED_IP,
             ORDERNO,
             1
        FROM HR_EDUCATION_RECRUIT
       WHERE ACTIVITY = 1
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
    --教育信息附件
    INSERT INTO ESS_FILE
      (FILE_NO,
       APPLY_NO,
       APPLY_TYPE,
       FILE_URL,
       FILE_NAME,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY)
      SELECT ESS_FILE_SEQ.NEXTVAL,
             APPLY_NO,
             'hrEducation',
             FILE_URL,
             FILE_NAME,
             SYSDATE,
             CREATED_BY,
             1
        FROM ESS_FILE
       WHERE APPLY_TYPE = 'EDU_RECRUIT'
         AND APPLY_NO IN
             (SELECT SEQ
                FROM HR_EDUCATION_RECRUIT
               WHERE ACTIVITY = 1
                 AND PERSON_ID IN (SELECT PERSON_ID
                                     FROM HR_RECRUIT_EXECUTE
                                    WHERE CREATED_BY = V_PERSON_ID
                                      AND TYPE = 'CONFIRM'));
    --经历信息
    INSERT INTO HR_WORK_EXPERIENCE
      (WORK_EXPER_NO,
       PERSON_ID,
       CPNY_NAME,
       DEPT_NAME,
       START_DATE,
       END_DATE,
       DUTY,
       POSITION,
       PAY_YEAR,
       RESIGN_REASON,
       REMARK,
       ACTIVITY，
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP)
      SELECT SEQ,
             PERSON_ID,
             CPNY_NAME,
             DEPT_NAME,
             TO_DATE(START_DATE, 'DD/MM/YYYY'),
             TO_DATE(END_DATE, 'DD/MM/YYYY'),
             DUTY,
             POSITION,
             PAYROLL,
             LEFT_REASON,
             REMARK,
             1,
             SYSDATE,
             CREATED_BY,
             CREATED_IP,
             SYSDATE,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_WORK_EXPERIENCE_RECRUIT
       WHERE ACTIVITY = 1
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
    --家庭信息
    INSERT INTO HR_FAMILY
      (FAMILY_NO,
       PERSON_ID,
       FAM_NAME,
       FAM_TYPE_CODE,
       GENDER,
       FAM_BORNDATE,
       EMERGENCY_LIAISON_OFFICE,
       FAM_ADDRESS,
       FAM_FAMILY_PHONE,
       FAM_EMAIL,
       FAM_PHONE,
       WORK_PHONE,
       OCUPATION,
       FAM_COMPANY_NAME,
       REMARKS,
       ACTIVITY,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP)
      SELECT SEQ,
             PERSON_ID,
             FAM_NAME,
             FAM_TYPE_CODE,
             GENDER,
             TO_DATE(FAM_BORNDATE,'DD/MM/YYYY'),
             EMERGENCY_CONTACT_YN,
             FAM_ADDRESS,
             FAM_FAMILY_PHONE,
             FAM_EMAIL,
             FAM_PHONE,
             WORK_PHONE,
             OCCUPATION,
             WORK_UNIT,
             REMARK,
             1,
             SYSDATE,
             CREATED_BY,
             CREATED_IP,
             SYSDATE,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_FAMILY_RECRUIT
       WHERE ACTIVITY = 1
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
    --添加账户信息 登录用户名、密码
    INSERT INTO SY_USER
      (USER_NO,
       PERSON_ID,
       CPNY_ID,
       USER_NAME,
       PASSWORD,
       special_param,
       CREATE_DATE,
       CREATED_BY,
       ACTIVITY)
      SELECT SY_USER_SEQ.NEXTVAL,
             PERSON_ID,
             CPNY_ID,
             EMPID,
             EMPID, --NVL(SUBSTR(PKG_DECRYPT.DECRYPT_DES(IDCARD_NO), LENGTH(PKG_DECRYPT.DECRYPT_DES(IDCARD_NO)) - 5), EMPID),
             'general',
             SYSDATE,
             'GERP',
             1
        FROM HR_EMPLOYEE_RECRUIT
       WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM')
         AND PERSON_ID NOT IN (SELECT PERSON_ID FROM SY_USER);
    --添加登录权限信息
    INSERT INTO SY_USER_RELATION
      (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
      SELECT USER_NO,
             (SELECT MAX(ROLE_GROUP_NO)
                FROM SY_ROLE_GROUP
               WHERE ROLE_GROUP_ID = '00002'
                 AND CPNY_ID = V_CPNY_ID),
             SYSDATE,
             'GERP',
             1
        FROM SY_USER SY, HR_EMPLOYEE_RECRUIT HR
       WHERE SY.PERSON_ID = HR.PERSON_ID
         AND HR.POST_GRADE_NO != '90000325' --Không cấp quyền cho công nhân
         AND NOT EXISTS (SELECT USER_NO
                FROM SY_USER_RELATION
               WHERE USER_NO = SY.USER_NO);
  
    --初始化班组记录
    INSERT INTO AR_SHIFTGROUP_MANAGEMENT
      (AR_SHIFTGROUP_MANAGE_NO,
       PERSON_ID,
       SHIFT_NO,
       START_DATE,
       REMARK,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       ACTIVITY)
      SELECT AR_SHIFTGROUP_MANAGEMENT_SEQ.NEXTVAL,
             HRE.PERSON_ID,
             '400224',
             TO_DATE(HRE.DATE_STARTED, 'DD/MM/YYYY'),
             'Recruitment[' ||
             TO_CHAR(TO_DATE(HRE.DATE_STARTED, 'DD/MM/YYYY'), 'YYYY-MM-DD') || ']',
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             1
        FROM HR_EMPLOYEE_RECRUIT HRE
       WHERE CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 0
         AND PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
  
    --添加招聘发令信息
    INSERT INTO HR_EXPERIENCE_INSIDE
      (SEQ,
       TRANS_CODE,
       PERSON_ID,
       START_DATE,
       DEPTNO,
       EMP_TYPE_CODE,
       EMP_OFFICE,
       END_PROBATION_DATE,
       POST_GRADE_NO,
       POST_FAMILY,
       JOB_TYPE,
       DUTY_NO,
       POSITION_NO,
       WORK_HOUR_TYPE,
       WAGE_TYPE,
       MAIN_BUSINESS,
       PAY_STEP_NO,
       REMARK,
       ACTIVITY,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP)
      SELECT HR_EXP_INSID_SEQ.NEXTVAL,
             A.JOIN_TYPE,
             PERSON_ID,
             DATE_STARTED,
             DEPTNO,
             EMP_TYPE_CODE,
             '15119',
             END_PROBATION_DATE,
             POST_GRADE_NO,
             POST_FAMILY,
             JOB_TYPE,
             DUTY_NO,
             POSITION_NO,
             WORK_HOUR_TYPE,
             WAGE_TYPE,
             MAIN_BUSINESS,
             PAY_STEP_NO,
             'Recruitment orders automatically generated',
             1,
             CREATE_DATE,
             CREATED_BY,
             CREATED_IP,
             UPDATE_DATE,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_EMPLOYEE_RECRUIT A
       WHERE PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM');
  
    --发令表里添加试用期结束信息
    INSERT INTO HR_EXPERIENCE_INSIDE
      (SEQ,
       TRANS_CODE,
       PERSON_ID,
       START_DATE,
       DEPTNO,
       EMP_TYPE_CODE,
       EMP_OFFICE,
       END_PROBATION_DATE,
       POST_GRADE_NO,
       POST_FAMILY,
       JOB_TYPE,
       POSITION_NO,
       MAIN_BUSINESS,
       PAY_STEP_NO,
       REMARK,
       ACTIVITY,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP)
      SELECT HR_EXP_INSID_SEQ.NEXTVAL,
             '400422',
             PERSON_ID,
             TO_CHAR(TO_DATE(END_PROBATION_DATE, 'DD/MM/YYYY') + 1,
                     'DD/MM/YYYY'),
             DEPTNO,
             '10414',
             '15119',
             END_PROBATION_DATE,
             POST_GRADE_NO,
             POST_FAMILY,
             JOB_TYPE,
             POSITION_NO,
             MAIN_BUSINESS,
             PAY_STEP_NO,
             'Recruitment orders automatically generated',
             0,
             CREATE_DATE,
             CREATED_IP,
             CREATED_BY,
             UPDATE_DATE,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_EMPLOYEE_RECRUIT A
       WHERE PERSON_ID IN (SELECT PERSON_ID
                             FROM HR_RECRUIT_EXECUTE
                            WHERE CREATED_BY = V_PERSON_ID
                              AND TYPE = 'CONFIRM')
         AND EMP_TYPE_CODE = '10420'
         AND END_PROBATION_DATE IS NOT NULL;
    --更新招聘信息状态为已采用
    UPDATE HR_EMPLOYEE_RECRUIT A
       SET ACTIVITY     = 1,
           CONFIRM_DATE = SYSDATE,
           UPDATE_DATE  = SYSDATE,
           UPDATED_BY   = V_PERSON_ID,
           UPDATED_IP   = V_ADMIN_IP
     WHERE PERSON_ID IN (SELECT PERSON_ID
                           FROM HR_RECRUIT_EXECUTE
                          WHERE CREATED_BY = V_PERSON_ID
                            AND TYPE = 'CONFIRM');
    --删除临时记录的EMPID
    DELETE FROM HR_RECRUIT_EXECUTE A
     WHERE A.CREATED_BY = V_PERSON_ID
       AND TYPE = 'CONFIRM';
    --自动插入考勤数据
    --AR_CREATE_ARDETAIL_TSTO_P;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  批量入社发令确认
  *************************/
  procedure PR_CONFIRM_RECRUIT_BATCH(V_PERSON_ID IN VARCHAR2,
                                     V_ADMIN_IP  IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_SEQ       IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) IS
    V_CNT        NUMBER := 0;
    V_ACTIVITY   VARCHAR2(1);
    V_EMPID      VARCHAR2(20);
    V_EMPID_TYPE VARCHAR2(20);
  
    --发令确定对象
    CURSOR BATCH_EMPLOYEE IS
      SELECT A.SEQ,
             REPLACE(A.DATE_STARTED, '/', '') DATE_STARTED,
             A.EMP_TYPE_CODE,
             A.POST_FAMILY,
             A.WORK_AREA,
             A.EMPLOYEE_OWNED,
             A.EMPID_TYPE
        FROM HR_EMPLOYEE_RECRUIT_BATCH A
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY = 0
         AND A.REGISTER_SEQ = V_SEQ
         AND A.EMPID_TYPE = 1
       ORDER BY A.SEQ;
  BEGIN
    V_RET := 'OK';
    --查看信息确认状态
    SELECT ACTIVITY
      INTO V_ACTIVITY
      FROM HR_RECRUIT_REGISTER_INFO
     WHERE CPNY_ID = V_CPNY_ID
       AND SEQ = V_SEQ;
    --查看是否有需要确认的信息
    SELECT COUNT(1)
      INTO V_CNT
      FROM HR_EMPLOYEE_RECRUIT_BATCH A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.ACTIVITY = 0
       AND A.REGISTER_SEQ = V_SEQ;
    IF V_ACTIVITY = 1 THEN
      V_RET := 'Information has been confirmed without repeated confirmation.';
    ELSIF V_CNT < 1 THEN
      V_RET := 'No data that needs to be confirmed';
    ELSE
      --用原社号的更新社号 person_id
  /*    UPDATE HR_EMPLOYEE_RECRUIT_BATCH A
         SET (EMPID, PERSON_ID, UPDATE_DATE, UPDATED_BY, UPDATED_IP) =
             (SELECT HR.EMPID,
                     HR.PERSON_ID,
                     SYSDATE,
                     V_PERSON_ID,
                     V_ADMIN_IP
                FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
               WHERE HR.PERSON_ID = HRP.PERSON_ID
                 AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = A.IDCARD_NO
                 AND PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(HR.EMPLOYEE_OWNED) =
                     PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(A.EMPLOYEE_OWNED)
                 AND HR.CPNY_ID = V_CPNY_ID)
       WHERE A.REGISTER_SEQ = V_SEQ
         AND A.CPNY_ID = V_CPNY_ID
         AND A.EMPID_TYPE = 2
         AND A.ACTIVITY = 0;**/
    
      --分配唯一的personID，empid
FOR BATCH_EMPLOYEE_ROW IN BATCH_EMPLOYEE LOOP
      
        IF V_CPNY_ID = 'SPC_SH' THEN
          IF BATCH_EMPLOYEE_ROW.EMP_TYPE_CODE IN ('10418', '14016138') THEN
            V_EMPID_TYPE := 'F';
          ELSE
            V_EMPID_TYPE := BATCH_EMPLOYEE_ROW.EMPLOYEE_OWNED;
          END IF;
        ELSE
          SELECT DECODE(BATCH_EMPLOYEE_ROW.EMP_TYPE_CODE,
                        '14015550',
                        'TEMP',
                        'NORMAL')
            INTO V_EMPID_TYPE
            FROM DUAL;
        END IF;
        /*HR_GET_EMP_NO(V_CPNY_ID,
                      BATCH_EMPLOYEE_ROW.DATE_STARTED,
                      V_EMPID_TYPE,
                      BATCH_EMPLOYEE_ROW.POST_FAMILY,
                      BATCH_EMPLOYEE_ROW.WORK_AREA,
                      V_EMPID);
        UPDATE HR_EMPLOYEE_RECRUIT_BATCH A
           SET A.PERSON_ID   = HR_PERSON_ID_SEQ.NEXTVAL,
               A.EMPID       = PKG_RECRUIT_MANAGE.FN_GET_EMPID(A.CPNY_ID,
                                                               A.DEPTNO,
                                                               A.WORK_AREA,
                                                               V_EMPID_TYPE,
                                                               A.POST_FAMILY,
                                                               V_EMPID),
              
               A.UPDATE_DATE = SYSDATE,
               A.UPDATED_BY  = V_PERSON_ID,
               A.UPDATED_IP  = V_ADMIN_IP
         WHERE A.SEQ = BATCH_EMPLOYEE_ROW.SEQ;*/
      END LOOP;
      --基本信息
      INSERT INTO HR_EMPLOYEE
        (PERSON_ID,
         CPNY_ID,
         DEPTNO,
         EMPID,
         LOCAL_NAME,
         ENGLISH_NAME,
         DATE_STARTED,
         END_PROBATION_DATE,
         PROMOTION_DAY,
         SOCIAL_DIFFERENTIATION,
         POST_FAMILY,
         POST_GRADE_NO,
         SHIFT_NO,
         MAIN_BUSINESS,
         POSITION_NO,
         EMP_TYPE_CODE,
         COST_CENTER,
         PAY_STEP_NO,
         EMP_OFFICE,
         IS_PROBATION,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT PERSON_ID,
               CPNY_ID,
               DEPTNO,
               EMPID,
               VIETNAM_NAME,
               ENGLISH_NAME,
               TO_DATE(DATE_STARTED,  'YYYY/MM/DD'),
               TO_DATE(END_PROBATION_DATE, 'YYYY/MM/DD'),
               NEXT_PROMOTE_DATE1,
               JOIN_TYPE,
               POST_FAMILY,
               POST_GRADE_NO,
               '400224',    --lipeng 2018/03/10
               MAIN_BUSINESS,
               POSITION_NO,
               EMP_TYPE_CODE,
               COST_CENTER,
               PAY_STEP_NO,
               15119,
               CASE WHEN TEST_NOT = 'Y' THEN '1' ELSE '0' END AS IS_PROBATION,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1;
    
   -- 学历信息
   
   -- 用原社号的修改基本信息        
     /*      
      UPDATE HR_EMPLOYEE H
         SET (
         DEPTNO,
         EMPID,
         LOCAL_NAME,
         ENGLISH_NAME,
         DATE_STARTED,
         END_PROBATION_DATE,
         PROMOTION_DAY,
         SOCIAL_DIFFERENTIATION,
         POST_GRADE_NO,
         MAIN_BUSINESS,
         POSITION_NO,
         EMP_TYPE_CODE,
         COST_CENTER,
         PAY_STEP_NO,
         EMP_OFFICE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY) =
             (SELECT
               DEPTNO,
               EMPID,
               VIETNAM_NAME,
               ENGLISH_NAME,
               TO_DATE(DATE_STARTED,  'DD/MM/YYYY'),
               TO_DATE(END_PROBATION_DATE, 'DD/MM/YYYY'),
               NEXT_PROMOTE_DATE1,
               JOIN_TYPE,
               POST_GRADE_NO,
               MAIN_BUSINESS,
               POSITION_NO,
               EMP_TYPE_CODE,
               COST_CENTER,
               PAY_STEP_NO,
               15119,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
                FROM HR_EMPLOYEE_RECRUIT_BATCH A
               WHERE A.CPNY_ID = V_CPNY_ID
                 AND A.ACTIVITY = 0
                 AND A.REGISTER_SEQ = V_SEQ
                 AND A.EMPID_TYPE = 2
                 AND A.PERSON_ID = H.PERSON_ID)
       WHERE H.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);
                                
                                **/
    
      --员工日状态表(先删除防止数据重复造成添加失败)
      DELETE FROM HR_EMP_HISTORY_STATUS HR
       WHERE (DATE_STR,PERSON_ID) IN (SELECT TO_CHAR(TO_DATE(REPLACE(DATE_STARTED, '/', ''), 'YYYYMMDD'),'YYYY/MM/DD'),A.PERSON_ID
                             FROM HR_EMPLOYEE_RECRUIT_BATCH A
                            WHERE A.CPNY_ID = V_CPNY_ID
                              AND A.ACTIVITY = 0
                              AND A.PERSON_ID = HR.PERSON_ID
                              AND A.REGISTER_SEQ = V_SEQ
                              AND A.EMPID_TYPE = 2);
      
      INSERT INTO HR_EMP_HISTORY_STATUS
        (EMPID,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         AR_MONTH,
         EMP_TYPE_CODE,
         DEPTNO,
         LOCAL_NAME,
         POSITION_NO,
         POST_GRADE_NO,
         POST_FAMILY_NO,
         PAY_STEP_NO)
        SELECT HR.EMPID,
               HR.PERSON_ID,
               HR.CPNY_ID,
               AR.DDATE_STR,
               TO_CHAR(AR.DDATE, 'YYYYMM'),
               HR.EMP_TYPE_CODE,
               HR.DEPTNO,
               HR.LOCAL_NAME,
               HR.POSITION_NO,
               HR.POST_GRADE_NO,
               HR.POST_FAMILY,
               HR.PAY_STEP_NO
          FROM HR_EMPLOYEE HR, AR_CALENDER AR
         WHERE HR.CPNY_ID = AR.CPNY_ID
           AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
               TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY') || '/12/31'
           AND HR.PERSON_ID IN (SELECT PERSON_ID
                                  FROM HR_EMPLOYEE_RECRUIT_BATCH A
                                 WHERE A.CPNY_ID = V_CPNY_ID
                                   AND A.ACTIVITY = 0
                                   AND A.REGISTER_SEQ = V_SEQ);
                  
   /*   UPDATE   HR_EMP_HISTORY_STATUS H
      SET (EMPID,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         AR_MONTH,
         EMP_TYPE_CODE,
         DUTY_NO,
         DEPTNO,
         STATUS_CODE,
         POSITION,
         LOCAL_NAME,
         POSITION_NO,
         POST_GRADE_NO,
         POST_FAMILY,
         SHOP_DEPT_NO,
         PAY_STEP_NO)= (SELECT HR.EMPID,
               HR.PERSON_ID,
               HR.CPNY_ID,
               AR.DDATE_STR,
               TO_CHAR(AR.DDATE, 'YYYYMM'),
               HR.EMP_TYPE_CODE,
               HR.DUTY_NO,
               HR.DEPTNO,
               HR.STATUS_CODE,
               HR.POSITION,
               HR.LOCAL_NAME,
               HR.POSITION_NO,
               HR.POST_GRADE_NO,
               HR.POST_FAMILY,
               HR.DEPTNO,
               HR.PAY_STEP_NO
          FROM HR_EMPLOYEE HR, AR_CALENDER AR
         WHERE HR.CPNY_ID = AR.CPNY_ID
           AND HR.PERSON_ID = H.PERSON_ID
           AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
               TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY') || '/12/31' )
           WHERE H.PERSON_ID IN (SELECT PERSON_ID 
                                  FROM HR_EMPLOYEE_RECRUIT_BATCH A
                                 WHERE A.CPNY_ID = V_CPNY_ID
                                   AND A.ACTIVITY = 0
                                   AND A.REGISTER_SEQ = V_SEQ
                                   AND A.EMPID_TYPE = 2);         */
                  
      --附加信息
      INSERT INTO HR_PERSONAL_INFO
        (PERSON_ID,
         IDCARD_NO,
         IDCARD_START_DATE,
         ISSUING_AUTHORITY,
         DOB,
         SEXCODE,
         NATIONALITY_CODE,
         NATION_CODE,
         RELIGION,
         MARITAL_STATUS_CODE,
         EMAIL_SECOND,
         EMAIL,
         SING_ID,
         HOME_PHONE,
         CELLPHONE,
         REG_PLACE,
         ORIGIN,
         GRADUATION_ACHIEVEMENT,
         AVERAGE_SCORE,
         LANGUAGE_ABILITY,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT PERSON_ID,
               IDCARD_NO,
               IDCARD_S_DATE,
               ISSUING_AUTHORITY,
               TO_DATE(DOB, 'YYYY/MM/DD'),
               SEXCODE,
               NATIONALITY_CODE,
               NATION_CODE,
               RELIGION_CODE,
               MARITAL_STATUS_CODE,
               EMAIL_SECOND,
               EMAIL,
               SING_ID,
               HOME_PHONE,
               TELEPHONE,
               REG_PLACE,
               ADDRESS_CONTENT,
               GRADUATION_ACHIEVEMENT,
               AVERAGE_SCORE,
               LANGUAGE_ABILITY,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1;
   -- 用原社号  更新 基本信息
   /*
      UPDATE HR_PERSONAL_INFO P
         SET (
         IDCARD_NO,
         IDCARD_START_DATE,
         ISSUING_AUTHORITY,
         DOB,
         SEXCODE,
         NATIONALITY_CODE,
         NATION_CODE,
         RELIGION,
         MARITAL_STATUS_CODE,
         EMAIL_SECOND,
         SING_ID,
         HOME_PHONE,
         CELLPHONE,
         REG_PLACE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY) =
             (SELECT 
               PKG_DECRYPT.ENCRYPT_DES(IDCARD_NO),
               IDCARD_S_DATE,
               ISSUING_AUTHORITY,
               TO_DATE(DOB, 'DD/MM/YYYY'),
               SEXCODE,
               NATIONALITY_CODE,
               NATION_CODE,
               RELIGION_CODE,
               MARITAL_STATUS_CODE,
               EMAIL,
               SING_ID,
               PKG_DECRYPT.ENCRYPT_DES(HOME_PHONE),
               PKG_DECRYPT.ENCRYPT_DES(TELEPHONE),
               REG_PLACE,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
                FROM HR_EMPLOYEE_RECRUIT_BATCH A
               WHERE A.CPNY_ID = V_CPNY_ID
                 AND A.ACTIVITY = 0
                 AND A.REGISTER_SEQ = V_SEQ
                 AND A.EMPID_TYPE = 2
                 AND A.PERSON_ID = P.PERSON_ID)
       WHERE P.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);
                         
      DELETE FROM HR_CONTRACT WHERE PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);
     **/      
      --合同信息
      INSERT INTO HR_CONTRACT
        (CONTRACT_NO,
         PERSON_ID,
         START_CONTRACT_DATE,
         END_CONTRACT_DATE,
         TOTAL_PERIOD,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT HR_CONTRACT_SEQ.NEXTVAL,
               PERSON_ID,
               TO_DATE(CONTRACT_START_DATE, 'DD/MM/YYYY') CONTRACT_START_DATE,
               TO_DATE(CONTRACT_END_DATE, 'DD/MM/YYYY') CONTRACT_END_DATE,
               '1',
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND A.CONTRACT_TYPE_CODE IS NOT NULL
           AND A.CONTRACT_START_DATE IS NOT NULL;
           
 --地址信息
 /*
      INSERT INTO HR_ADDRESS_MATTERS
        (ADDRESS_NO,
         PERSON_ID,
         ADDRESS_TYPE,
         ADDRESS_CONTENT,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT HR_ADDRESS_MATTERS_SEQ.NEXTVAL,
               PERSON_ID,
               14013841,
               ADDRESS_CONTENT,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND A.ADDRESS_CONTENT IS NOT NULL;
                  **/
      --学历信息
      INSERT INTO HR_EDUCATION
        (EDUC_NO,
         PERSON_ID,
         DEGREE_CODE,
         INSTITUTION_NAME,
         SUBJECT,
         START_DATE,
         END_DATE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT hr_edu_seq.nextval,
               PERSON_ID,
               FINAL_DEGREE_CODE,
               INSTITUTION_NAME,
               SUBJECT_NAME,
               START_DATE,
               END_DATE,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND (FINAL_DEGREE_CODE IS NOT NULL OR
               INSTITUTION_NAME IS NOT NULL);
     --  用原社号  更新学历信息
     /*          
        UPDATE HR_EDUCATION HE SET    
          (PERSON_ID,
           DEGREE_CODE,
           INSTITUTION_NAME,
           SUBJECT,
           START_DATE,
           END_DATE,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP,
           ACTIVITY) = 
          (SELECT  PERSON_ID,
                 FINAL_DEGREE_CODE,
                 INSTITUTION_NAME,
                 SUBJECT_NAME,
                 START_DATE,
                 END_DATE,
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP,
                 1
            FROM HR_EMPLOYEE_RECRUIT_BATCH A
           WHERE A.CPNY_ID = V_CPNY_ID
             AND A.ACTIVITY = 0
             AND A.REGISTER_SEQ = V_SEQ
             AND A.EMPID_TYPE = 2
             AND HE.PERSON_ID = A.PERSON_ID
             AND (FINAL_DEGREE_CODE IS NOT NULL OR
                 INSTITUTION_NAME IS NOT NULL))
         WHERE HE.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);   
    **/
      --紧急联系人信息
    /**  INSERT INTO HR_EMERGENCY_ADDRESS
        (EMERGENCY_NO,
         PERSON_ID,
         EMER_NAME,
         EMER_PHONE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT HR_EMERGENCY_ADDRESS_SEQ.NEXTVAL,
               PERSON_ID,
               EMER_NAME,
               PKG_DECRYPT.ENCRYPT_DES(EMER_PHONE),
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND (EMER_NAME IS NOT NULL OR EMER_PHONE IS NOT NULL);
           
     UPDATE HR_EMERGENCY_ADDRESS HEA
      SET ( PERSON_ID,
         EMER_NAME,
         EMER_PHONE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)=
         (SELECT  PERSON_ID,
               EMER_NAME,
               PKG_DECRYPT.ENCRYPT_DES(EMER_PHONE),
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 2
           AND A.PERSON_ID = HEA.PERSON_ID
           AND (EMER_NAME IS NOT NULL OR EMER_PHONE IS NOT NULL))
       WHERE HEA.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);   
      --经历信息
      INSERT INTO HR_WORK_EXPERIENCE
        (WORK_EXPER_NO,
         PERSON_ID,
         CPNY_NAME,
         WORK_ADDRESS,
         START_DATE,
         END_DATE,
         POSITION,
         PAY_YEAR,
         CELLPHONE,
         WITNESS,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT hr_w_exp_seq.nextval,
               PERSON_ID,
               JINGLI_COMPANY_NAME,
               JINGLI_WORK_ADDRESS,
               TO_DATE(JINGLI_SDATE, 'YYYY.MM.DD'),
               TO_DATE(JINGLI_EDATE, 'YYYY.MM.DD'),
               JINGLI_ZHIWU,
               JINGLI_NIANXIN,
               PKG_DECRYPT.ENCRYPT_DES(JINGLI_COMPANY_PHONE),
               JINGLI_ZHENGMINGREN,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND JINGLI_COMPANY_NAME IS NOT NULL;
           
      UPDATE HR_WORK_EXPERIENCE  HW
       SET (PERSON_ID,
         CPNY_NAME,
         WORK_ADDRESS,
         START_DATE,
         END_DATE,
         POSITION,
         PAY_YEAR,
         CELLPHONE,
         WITNESS,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)=
         (SELECT PERSON_ID,
               JINGLI_COMPANY_NAME,
               JINGLI_WORK_ADDRESS,
               TO_DATE(JINGLI_SDATE, 'YYYY.MM.DD'),
               TO_DATE(JINGLI_EDATE, 'YYYY.MM.DD'),
               JINGLI_ZHIWU,
               JINGLI_NIANXIN,
               PKG_DECRYPT.ENCRYPT_DES(JINGLI_COMPANY_PHONE),
               JINGLI_ZHENGMINGREN,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 2
           AND HW.PERSON_ID = A.PERSON_ID
           AND JINGLI_COMPANY_NAME IS NOT NULL)
         WHERE HW.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);   
    
      --家庭信息
      INSERT INTO HR_FAMILY
        (FAMILY_NO,
         PERSON_ID,
         FAM_NAME,
         FAM_TYPE_CODE,
         OCUPATION,
         AGE,
         NATIONALITY,
         FAM_EDUCATION,
         FAM_FAMILY_PHONE,
         FAM_PHONE,
         WORK_PHONE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)
        SELECT HR_FAMILY_SEQ.NEXTVAL,
               PERSON_ID,
               JIAREN_NAME,
               JIAREN_GUANXI,
               JIAREN_ZHIYE,
               JIAREN_AGE,
               JIAREN_GUOJIA,
               JIAREN_XUELI,
               PKG_DECRYPT.ENCRYPT_DES(JIAREN_HOME_PHONE),
               PKG_DECRYPT.ENCRYPT_DES(JIAREN_PHONE_NUMBER),
               JIAREN_WORK_DAIWEI,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1
           AND JIAREN_NAME IS NOT NULL;
           
      UPDATE HR_FAMILY HF
       SET ( 
         PERSON_ID,
         FAM_NAME,
         FAM_TYPE_CODE,
         OCUPATION,
         AGE,
         NATIONALITY,
         FAM_EDUCATION,
         FAM_FAMILY_PHONE,
         FAM_PHONE,
         WORK_PHONE,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY)=
          (SELECT 
               PERSON_ID,
               JIAREN_NAME,
               JIAREN_GUANXI,
               JIAREN_ZHIYE,
               JIAREN_AGE,
               JIAREN_GUOJIA,
               JIAREN_XUELI,
               PKG_DECRYPT.ENCRYPT_DES(JIAREN_HOME_PHONE),
               PKG_DECRYPT.ENCRYPT_DES(JIAREN_PHONE_NUMBER),
               JIAREN_WORK_DAIWEI,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 2
           AND A.PERSON_ID = HF.PERSON_ID
           AND JIAREN_NAME IS NOT NULL)
          WHERE HF.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);    **/
      --初始化班组记录
    INSERT INTO AR_SHIFTGROUP_MANAGEMENT
      (AR_SHIFTGROUP_MANAGE_NO,
       PERSON_ID,
       SHIFT_NO,
       START_DATE,
       REMARK,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       ACTIVITY)
      SELECT AR_SHIFTGROUP_MANAGEMENT_SEQ.NEXTVAL,
             A.PERSON_ID,
             '400224',
             TO_DATE(A.DATE_STARTED, 'YYYY/MM/DD'),
             'Recruitment[' || TO_CHAR(TO_DATE(A.DATE_STARTED, 'YYYY/MM/DD'), 'DD-MM-YYYY') || ']',
             SYSDATE,
             V_PERSON_ID,
             V_ADMIN_IP,
             1
        FROM HR_EMPLOYEE_RECRUIT_BATCH A
       WHERE CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY = 0
         AND A.REGISTER_SEQ = V_SEQ
         AND A.EMPID_TYPE = 1;
      
      --添加账户信息 登录用户名、密码
      INSERT INTO SY_USER
        (USER_NO,
         PERSON_ID,
         CPNY_ID,
         USER_NAME,
         PASSWORD,
         special_param,
         CREATE_DATE,
         CREATED_BY,
         ACTIVITY)
        SELECT SY_USER_SEQ.NEXTVAL,
               PERSON_ID,
               CPNY_ID,
               EMPID,
               EMPID, --NVL(SUBSTR(IDCARD_NO, LENGTH(IDCARD_NO) - 5), EMPID),
               'general',
               SYSDATE,
               'GERP',
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1;
           
      UPDATE SY_USER SU
        SET (
         PERSON_ID,
         CPNY_ID,
         USER_NAME,
         PASSWORD,
         special_param,
         CREATE_DATE,
         CREATED_BY,
         ACTIVITY)=(        
         SELECT 
               PERSON_ID,
               CPNY_ID,
               EMPID,
               NVL(SUBSTR(IDCARD_NO, LENGTH(IDCARD_NO) - 5), EMPID),
               'general',
               SYSDATE,
               'GERP',
               1
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND SU.PERSON_ID = A.PERSON_ID
           AND A.EMPID_TYPE = 2)
         WHERE SU.PERSON_ID IN (SELECT PERSON_ID
                               FROM HR_EMPLOYEE_RECRUIT_BATCH A
                              WHERE A.CPNY_ID = V_CPNY_ID
                                AND A.ACTIVITY = 0
                                AND A.REGISTER_SEQ = V_SEQ
                                AND A.EMPID_TYPE = 2);    
           
      --添加登录权限信息
      INSERT INTO SY_USER_RELATION
        (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
        SELECT USER_NO,
               (SELECT MAX(ROLE_GROUP_NO)
                  FROM SY_ROLE_GROUP
                 WHERE ROLE_GROUP_ID = '00002'
                   AND CPNY_ID = V_CPNY_ID),
               SYSDATE,
               'GERP',
               1
          FROM SY_USER SY, HR_EMPLOYEE_RECRUIT_BATCH HR
       WHERE SY.PERSON_ID = HR.PERSON_ID
         AND HR.POST_GRADE_NO != '90000325' --Không cấp quyền cho công nhân
         AND NOT EXISTS (SELECT USER_NO
                  FROM SY_USER_RELATION
                 WHERE USER_NO = SY.USER_NO);
                 
      --添加登录权限信息
      INSERT INTO SY_USER_RELATION
        (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
        SELECT USER_NO,
               (SELECT MAX(ROLE_GROUP_NO)
                  FROM SY_ROLE_GROUP
                 WHERE ROLE_GROUP_ID = '00002'
                   AND CPNY_ID = V_CPNY_ID),
               SYSDATE,
               'GERP',
               1
          FROM SY_USER SY, HR_EMPLOYEE_RECRUIT_BATCH HR
       WHERE SY.PERSON_ID = HR.PERSON_ID
         AND HR.POST_GRADE_NO != '90000325' --Không cấp quyền cho công nhân
         AND NOT EXISTS (SELECT USER_NO
                  FROM SY_USER_RELATION
                 WHERE USER_NO = SY.USER_NO);
    
      --添加招聘发令信息
      INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         TRANS_CODE,
         TRANS_RESOURCE,
         PERSON_ID,
         START_DATE,
         DEPTNO,
         EMP_TYPE_CODE,
         EMP_OFFICE,
         END_PROBATION_DATE,
         POST_FAMILY,
         POST_GRADE_NO,
         POSITION_NO,
         MAIN_BUSINESS,
         COST_CENTER,
         PAY_STEP_NO,
         REMARK,
         ACTIVITY,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               JOIN_TYPE,
               JOIN_DETAIL_TYPE,
               PERSON_ID,
               TO_CHAR(TO_DATE(DATE_STARTED, 'YYYY/MM/DD'),
                       'DD/MM/YYYY'),
               DEPTNO,
               EMP_TYPE_CODE,
               '15119',
               TO_CHAR(TO_DATE(END_PROBATION_DATE, 'YYYY/MM/DD'),
                       'DD/MM/YYYY'),
               POST_FAMILY,
               POST_GRADE_NO,
               POSITION_NO,
               MAIN_BUSINESS,
               COST_CENTER,
               PAY_STEP_NO,
                'Recruitment orders automatically generated',
               1,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1;
    
      --发令表里添加试用期结束信息
      INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         TRANS_CODE,
         TRANS_RESOURCE,
         PERSON_ID,
         START_DATE,
         DEPTNO,
         EMP_TYPE_CODE,
         EMP_OFFICE,
         END_PROBATION_DATE,
         POST_FAMILY,
         POST_GRADE_NO,
         POSITION_NO,
         MAIN_BUSINESS,
         COST_CENTER,
         PAY_STEP_NO,
         REMARK,
         ACTIVITY,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               '400422',
               JOIN_DETAIL_TYPE,
               PERSON_ID,
               TO_CHAR(TO_DATE(END_PROBATION_DATE, 'YYYY/MM/DD') + 1,
                       'DD/MM/YYYY'),
               DEPTNO,
               '10414',
               '15119',
               TO_CHAR(TO_DATE(END_PROBATION_DATE, 'YYYY/MM/DD'),
                       'DD/MM/YYYY'),
               POST_FAMILY,
               POST_GRADE_NO,
               POSITION_NO,
               MAIN_BUSINESS,
               COST_CENTER,
               PAY_STEP_NO,
               'Recruitment orders automatically generated',
               0,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.END_PROBATION_DATE IS NOT NULL
           AND A.EMP_TYPE_CODE = '10420'
           AND A.REGISTER_SEQ = V_SEQ
           AND A.EMPID_TYPE = 1;
    
      --添加招聘发令信息  用旧社号 只需添加复职发令
    /*  INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         TRANS_CODE,
         PERSON_ID,
         START_DATE,
         DEPTNO,
         EMP_TYPE_CODE,
         EMPLOYEE_BELONG,
         EMP_OFFICE,
         END_PROBATION_DATE,
         POST_GRADE_NO,
         POST_FAMILY,
         JOB_TYPE,
         DUTY_NO,
         WORK_HOUR_TYPE,
         WAGE_TYPE,
         REMARK,
         ACTIVITY,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               '123350',
               PERSON_ID,
               TO_CHAR(TO_DATE(REPLACE(DATE_STARTED, '/', ''), 'YYYYMMDD'),
                       'YYYY.MM.DD'),
               DEPTNO,
               EMP_TYPE_CODE,
               EMPLOYEE_OWNED,
               STATUS_CODE,
               TO_CHAR(TO_DATE(END_PROBATION_DATE, 'YYYYMMDD'),
                       'YYYY.MM.DD'),
               POST_GRADE_NO,
               POST_FAMILY,
               POSITION,
               DUTY_NO,
               WORK_HOUR_TYPE,
               WAGE_TYPE,
               'Recruitment orders automatically generated',
               0,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP
          FROM HR_EMPLOYEE_RECRUIT_BATCH A
         WHERE A.CPNY_ID = V_CPNY_ID
           AND A.ACTIVITY = 0
           AND A.REGISTER_SEQ = V_SEQ
           AND A.DATE_STARTED NOT IN (SELECT TO_CHAR(DATE_STARTED,'YYYYMMDD') FROM HR_EMPLOYEE WHERE EMPID = A.EMPID)
           AND A.EMPID_TYPE = 2;
           
       --添加招聘发令信息  用旧社号 只需添加复职保留 入社日期发令
        INSERT INTO HR_EXPERIENCE_INSIDE
          (SEQ,
           TRANS_CODE,
           PERSON_ID,
           START_DATE,
           DEPTNO,
           EMP_TYPE_CODE,
           EMPLOYEE_BELONG,
           EMP_OFFICE,
           END_PROBATION_DATE,
           POST_GRADE_NO,
           POST_FAMILY,
           JOB_TYPE,
           DUTY_NO,
           WORK_HOUR_TYPE,
           WAGE_TYPE,
           REMARK,
           ACTIVITY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
          SELECT HR_EXP_INSID_SEQ.NEXTVAL,
                 '80000265',
                 PERSON_ID,
                 TO_CHAR(TO_DATE(REPLACE(DATE_STARTED, '/', ''), 'YYYYMMDD'),
                         'YYYY.MM.DD'),
                 DEPTNO,
                 EMP_TYPE_CODE,
                 EMPLOYEE_OWNED,
                 STATUS_CODE,
                 TO_CHAR(TO_DATE(END_PROBATION_DATE, 'YYYYMMDD'),
                         'YYYY.MM.DD'),
                 POST_GRADE_NO,
                 POST_FAMILY,
                 POSITION,
                 DUTY_NO,
                 WORK_HOUR_TYPE,
                 WAGE_TYPE,
                 'Recruitment orders automatically generated',
                 0,
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP
            FROM HR_EMPLOYEE_RECRUIT_BATCH A
           WHERE A.CPNY_ID = V_CPNY_ID
             AND A.ACTIVITY = 0
             AND A.REGISTER_SEQ = V_SEQ
             AND A.DATE_STARTED IN (SELECT TO_CHAR(DATE_STARTED,'YYYYMMDD') FROM HR_EMPLOYEE WHERE EMPID = A.EMPID)
             AND A.EMPID_TYPE = 2;
    **/
      --更新招聘信息状态为已采用
      UPDATE HR_EMPLOYEE_RECRUIT_BATCH A
         SET A.ACTIVITY = 1
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY = 0
         AND A.REGISTER_SEQ = V_SEQ;
      --更新注册信息状态为已确认
      UPDATE HR_RECRUIT_REGISTER_INFO A
         SET A.ACTIVITY    = 1,
             A.UPDATE_DATE = SYSDATE,
             A.UPDATED_BY  = V_PERSON_ID,
             A.UPDATED_IP  = V_ADMIN_IP
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY = 0
         AND A.SEQ = V_SEQ;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT_BATCH -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  批量发令确认
  *************************/
  procedure PR_CONFIRM_EXP_BATCH(V_PERSON_ID IN VARCHAR2,
                                 V_ADMIN_IP  IN VARCHAR2,
                                 V_CPNY_ID   IN VARCHAR2,
                                 V_SEQ       IN VARCHAR2,
                                 V_RET       IN OUT VARCHAR2) IS
    V_CNT           NUMBER := 0;
    V_ACTIVITY      VARCHAR2(1);
    V_REGISTER_TYPE VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
    --查看信息确认状态
    SELECT ACTIVITY, REGISTER_TYPE
      INTO V_ACTIVITY, V_REGISTER_TYPE
      FROM HR_RECRUIT_REGISTER_INFO
     WHERE CPNY_ID = V_CPNY_ID
       AND SEQ = V_SEQ;
    --查看是否有需要确认的信息
    SELECT COUNT(1)
      INTO V_CNT
      FROM HR_EXPERIENCE_INSIDE_BATCH A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.ACTIVITY = 0
       AND A.REGISTER_SEQ = V_SEQ;
    IF V_ACTIVITY = 1 THEN
      V_RET := '信息已经确认,无需重复确认.';
    ELSIF V_CNT < 1 THEN
      V_RET := '没有需要确认的数据';
    ELSE
      --更新需要确认的信息状态为1
      UPDATE HR_EXPERIENCE_INSIDE_BATCH B
         SET ACTIVITY = 1
       WHERE B.ACTIVITY = 0
         AND B.REGISTER_SEQ = V_SEQ;
      --更新注册信息状态为已确认
      UPDATE HR_RECRUIT_REGISTER_INFO A
         SET A.ACTIVITY    = 1,
             A.UPDATE_DATE = SYSDATE,
             A.UPDATED_BY  = V_PERSON_ID,
             A.UPDATED_IP  = V_ADMIN_IP
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.ACTIVITY = 0
         AND A.SEQ = V_SEQ;
    
      --添加发令信息 
      INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         PERSON_ID,
         START_DATE,
         TRANS_CODE,
         TRANS_RESOURCE,
         DEPTNO,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         EMP_OFFICE,
         POST_GRADE_NO,
         EMP_TYPE_CODE,
         POST_FAMILY,
         REMARK,
         POSITION_NO,
         PAY_STEP_NO,
         MAIN_BUSINESS,
         COST_CENTER)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               A.PERSON_ID,
               B.START_DATE,
               B.TRANS_CODE,
               B.TRANS_REASON,
               NVL(B.DEPTNO, A.DEPTNO),
               SYSDATE,
               B.CREATED_BY,
               B.CREATED_IP,
               SYSDATE,
               B.UPDATED_BY,
               B.UPDATED_IP,
               0,
               CASE
                 WHEN B.TRANS_CODE IN ('14013966', '14013965') THEN
                  '15120'
                 ELSE '15119'
                   ---NVL(B.STATUS_CODE, DECODE(A.STATUS_CODE, '1375', '14891'))原来，不导入可能会空
                  --NVL(B.STATUS_CODE,GET_EMP_HISTORY_INFO(A.PERSON_ID,TO_CHAR(TO_DATE(B.START_DATE, 'YYYYMMDD'), 'YYYY/MM/DD'),'STATUS_CODE'))
               END,
               NVL(B.NEW_POST_GRADE_NO, A.POST_GRADE_NO),
               NVL(B.EMP_TYPE_CODE, A.EMP_TYPE_CODE),
               NVL(B.POST_FAMILY, A.POST_FAMILY),
               NVL(B.REMARKS, 'Batch orders'),
               NVL(B.POSITION_NO, A.POSITION_NO),
               NVL(B.PAY_STEP_NO, A.PAY_STEP_NO),
               NVL(B.MAIN_BUSINESS, A.MAIN_BUSINESS),
               NVL(B.COST_CENTER, A.COST_CENTER)
          FROM HR_EXPERIENCE_INSIDE_BATCH B, HR_EMPLOYEE A
         WHERE B.EMPID = A.EMPID
           AND B.CPNY_ID = A.CPNY_ID
           AND B.ACTIVITY <> 2
           AND B.REGISTER_SEQ = V_SEQ;
    
      --发令生效处理
      PR_EXPERIENCE_EXECUTE_SINGLE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_EXP_BATCH -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  生效发令处理
  *************************/
  procedure PR_EXPERIENCE_EXECUTE IS
    --定义导入数据游标
    CURSOR BATCH_EXPERIENCE IS
      SELECT B.SEQ,
             B.REGISTER_SEQ,
             A.REGISTER_TYPE,
             B.CPNY_ID,
             B.EMPID,
             B.START_DATE,
             B.TRANS_CODE,
             B.TRANS_REASON,
             B.DEPTNO,
             B.DEPTNAME,
             B.MAIN_BUSINESS,
             B.POSITION_NO,
             B.NEW_POST_GRADE_NO,
             B.LEVEL_GRADE,
             B.WORK_AREA,
             B.COST_CENTER,
             B.UPDATED_BY,
             B.UPDATED_IP
        FROM HR_RECRUIT_REGISTER_INFO A, HR_EXPERIENCE_INSIDE_BATCH B
       WHERE A.SEQ = B.REGISTER_SEQ
         AND A.ACTIVITY = 1
         AND B.ACTIVITY = 3
         AND TO_DATE(B.START_DATE,'DD/MM/YYYY') <= TO_DATE(TO_CHAR(SYSDATE, 'YYYYMMDD'),'YYYY.MM.DD')
       ORDER BY B.START_DATE, B.CREATE_DATE;
  BEGIN
    FOR BATCH_EXP_ROW IN BATCH_EXPERIENCE LOOP
      --transfer
      IF BATCH_EXP_ROW.REGISTER_TYPE = '14014412' THEN
        UPDATE HR_EMPLOYEE A
           SET DEPTNO        = BATCH_EXP_ROW.DEPTNO,
               MAIN_BUSINESS = BATCH_EXP_ROW.MAIN_BUSINESS,
               POSITION_NO   = BATCH_EXP_ROW.POSITION_NO,
               WORK_AREA     = BATCH_EXP_ROW.WORK_AREA,
               UPDATE_DATE   = SYSDATE,
               UPDATED_BY    = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP    = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
        --离职发令
      ELSIF BATCH_EXP_ROW.REGISTER_TYPE = '14014417' THEN
        UPDATE HR_EMPLOYEE A
           SET STATUS_CODE = '1375',
               EMP_OFFICE  = '15120',
               DATE_LEFT   = TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
               UPDATE_DATE = SYSDATE,
               UPDATED_BY  = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP  = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
            /**INSERT INTO HR_EMP_HISTORY_STATUS
              (EMPID,
               PERSON_ID,
               CPNY_ID,
               DATE_STR,
               AR_MONTH,
               EMP_TYPE_CODE,
               DUTY_NO,
               DEPTNO,
               STATUS_CODE,
               POSITION,
               LOCAL_NAME,
               POSITION_NO,
               POST_GRADE_NO,
               POST_FAMILY,
               SHOP_DEPT_NO,
               PAY_STEP_NO)
              SELECT HR.EMPID,
                     HR.PERSON_ID,
                     HR.CPNY_ID,
                     AR.DDATE_STR,
                     TO_CHAR(AR.DDATE, 'YYYYMM'),
                     HR.EMP_TYPE_CODE,
                     HR.DUTY_NO,
                     HR.DEPTNO,
                     HR.STATUS_CODE,
                     HR.POSITION,
                     HR.LOCAL_NAME,
                     HR.POSITION_NO,
                     HR.POST_GRADE_NO,
                     HR.POST_FAMILY,
                     HR.DEPTNO,
                     HR.PAY_STEP_NO
                FROM HR_EMPLOYEE HR, AR_CALENDER AR
               WHERE HR.CPNY_ID = AR.CPNY_ID
                 AND HR.EMPID = BATCH_EXP_ROW.EMPID
                 AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
                     TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'YYYYMMDD'), 'YYYY/MM/DD')
                 AND NOT EXISTS (SELECT 1
                                        FROM HR_EMP_HISTORY_STATUS STA
                                       WHERE STA.PERSON_ID = HR.PERSON_ID
                                         AND STA.DATE_STR = AR.DDATE_STR);**/
        --组织变更
      ELSIF BATCH_EXP_ROW.REGISTER_TYPE = '14014413' AND
            BATCH_EXP_ROW.TRANS_CODE = '218038' THEN
        UPDATE HR_EMPLOYEE A
           SET DEPTNO      = BATCH_EXP_ROW.DEPTNO,
               WORK_AREA   = BATCH_EXP_ROW.WORK_AREA,
               UPDATE_DATE = SYSDATE,
               UPDATED_BY  = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP  = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
      ELSIF BATCH_EXP_ROW.REGISTER_TYPE = '14014413' AND
            BATCH_EXP_ROW.TRANS_CODE = '123347' THEN
        UPDATE HR_EMPLOYEE A
           SET POST_GRADE_NO = BATCH_EXP_ROW.NEW_POST_GRADE_NO,
               UPDATE_DATE   = SYSDATE,
               UPDATED_BY    = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP    = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
      ELSIF BATCH_EXP_ROW.REGISTER_TYPE = '14014413' AND
            BATCH_EXP_ROW.TRANS_CODE = '123348' THEN
        UPDATE HR_EMPLOYEE A
           SET POST_GRADE_NO = BATCH_EXP_ROW.NEW_POST_GRADE_NO,
               UPDATE_DATE   = SYSDATE,
               UPDATED_BY    = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP    = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
        --晋升
      ELSIF BATCH_EXP_ROW.REGISTER_TYPE = '14014415' THEN
        UPDATE HR_EMPLOYEE A
           SET POST_GRADE_NO = BATCH_EXP_ROW.NEW_POST_GRADE_NO,
               UPDATE_DATE   = SYSDATE,
               UPDATED_BY    = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP    = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.EMPID = BATCH_EXP_ROW.EMPID
           AND A.CPNY_ID = BATCH_EXP_ROW.CPNY_ID;
      
      END IF;
    
      --添加发令信息
      INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         PERSON_ID,
         START_DATE,
         TRANS_CODE,
         TRANS_RESOURCE,
         DEPTNO,
         EMP_OFFICE,
         EMP_TYPE_CODE,
         POST_GRADE_NO,
         POST_FAMILY,
         MAIN_BUSINESS,
         COST_CENTER,
         ACTIVITY,
         POSITION_NO,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP)
        SELECT SEQ,
               A.PERSON_ID,
               TO_DATE(B.START_DATE, 'DD/MM/YYYY'),
               B.TRANS_CODE,
               B.TRANS_REASON,
               B.DEPTNO,
               CASE
                 WHEN B.TRANS_CODE IN ('14013966', '14013965') THEN
                  '15120'
                 ELSE '15119' END,
               B.EMP_TYPE_CODE,
               NVL(B.NEW_POST_GRADE_NO, A.POST_GRADE_NO),
               B.POST_FAMILY,
               NVL(B.MAIN_BUSINESS, A.MAIN_BUSINESS),
               NVL(B.COST_CENTER, A.COST_CENTER),
               1,
               NVL(B.POSITION_NO, A.POSITION_NO),
               SYSDATE,
               B.CREATED_BY,
               B.CREATED_IP,
               SYSDATE,
               B.UPDATED_BY,
               B.UPDATED_IP
          FROM HR_EXPERIENCE_INSIDE_BATCH B, HR_EMPLOYEE A
         WHERE B.EMPID = A.EMPID
           AND B.CPNY_ID = A.CPNY_ID
           AND B.SEQ = BATCH_EXP_ROW.SEQ;
    
      --更新确认后的信息状态为1
      UPDATE HR_EXPERIENCE_INSIDE_BATCH B
         SET B.ACTIVITY = 1
       WHERE B.SEQ = BATCH_EXP_ROW.SEQ;
    END LOOP;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /******************************
   社号生成逻辑
  ******************************/
  PROCEDURE HR_GET_EMP_NO(V_CPNY_ID      IN VARCHAR,
                          V_DATE_STARTED IN VARCHAR,
                          V_EMP_TYPE     IN VARCHAR,
                          V_POST_FAMILY  IN VARCHAR2,
                          V_WORK_AREA    IN VARCHAR2,
                          OUT_EMPID      OUT VARCHAR2) IS
    V_COMPANY VARCHAR2(2);
    V_TYPE    VARCHAR2(10);
    V_YY      VARCHAR2(2);
    V_NO      NUMBER;
  BEGIN
  
    V_YY := TO_CHAR(TO_DATE(replace(V_DATE_STARTED, '/', ''), 'DD/MM/YYYY'),
                    'YY');
  
    DBMS_OUTPUT.ENABLE(1000000);
  
    BEGIN
      
        SELECT SEQ
          INTO V_NO
          FROM HR_EMPID_RULE
         WHERE CPNY_ID = V_CPNY_ID
           AND YYYY = V_YY
           AND EMP_TYPE = V_EMP_TYPE;
  
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
    END;
  
    IF V_NO IS NULL THEN
      V_NO := 1;
      INSERT INTO HR_EMPID_RULE
      (CPNY_ID, YYYY, EMP_TYPE, SEQ)
      VALUES
        (V_CPNY_ID, V_YY, V_EMP_TYPE, V_NO);
      COMMIT;
    ELSE
      V_NO := V_NO + 1;
     
        UPDATE HR_EMPID_RULE
           SET SEQ = V_NO
         WHERE CPNY_ID = V_CPNY_ID
           AND YYYY = V_YY
           AND EMP_TYPE = V_EMP_TYPE;

      COMMIT;
    END IF;
  
    DBMS_OUTPUT.PUT_LINE(V_COMPANY);
    DBMS_OUTPUT.PUT_LINE(V_YY);
    DBMS_OUTPUT.PUT_LINE(TO_CHAR(V_NO));
  
  IF V_CPNY_ID = 'HTSV' THEN
      OUT_EMPID := '43' || V_YY || LPAD(TO_CHAR(V_NO), 4, '0');
    ELSE
      OUT_EMPID := '91' || V_YY || LPAD(TO_CHAR(V_NO), 4, '0');
    END IF;
  
    DBMS_OUTPUT.PUT_LINE(OUT_EMPID);
  
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLERRM);
      ROLLBACK;
    
  END;

  /******************************
   社号生成逻辑
  ******************************/
  PROCEDURE HR_GET_LS_EMP_NO(V_CPNY_ID IN VARCHAR, OUT_EMPID OUT VARCHAR2) IS
    V_NO NUMBER;
  BEGIN
  
    BEGIN
      SELECT SEQ
        INTO V_NO
        FROM HR_EMPID_RULE
       WHERE CPNY_ID = V_CPNY_ID
         AND EMP_TYPE = 'LS';
    EXCEPTION
      WHEN OTHERS THEN
        V_NO := NULL;
    END;
  
    IF V_NO IS NULL THEN
      V_NO := 1;
      INSERT INTO HR_EMPID_RULE
      VALUES
        (V_CPNY_ID, '16', 'LS', V_NO, '111', '111');
      COMMIT;
    ELSE
      V_NO := V_NO + 1;
    
      UPDATE HR_EMPID_RULE
         SET SEQ = V_NO
       WHERE CPNY_ID = V_CPNY_ID
         AND EMP_TYPE = 'LS';
    END IF;
    --LS + 5位数字
    OUT_EMPID := 'LS' || LPAD(TO_CHAR(V_NO), 5, '0');
  
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
    
  END;
  /************************
  处理临时工EMPID
  *************************/
  procedure PR_SET_LS_EMPID IS
    VAR_EMPID VARCHAR2(20);
    --定义导入数据游标
    CURSOR BATCH_LS IS
      SELECT SEQ, CPNY_ID
        FROM PA_TEMP_SELLER_INFO
       WHERE EMPID IS NULL
       ORDER BY SEQ;
  BEGIN
    FOR BATCH_LS_ROW IN BATCH_LS LOOP
      HR_GET_LS_EMP_NO(BATCH_LS_ROW.CPNY_ID, VAR_EMPID);
      --更新确认后的信息状态为1
      UPDATE PA_TEMP_SELLER_INFO B
         SET B.EMPID = VAR_EMPID
       WHERE B.SEQ = BATCH_LS_ROW.SEQ;
    END LOOP;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /************************
  小时工入离职确认
  *************************/
  procedure TEMP_EMP_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) IS
    V_DATE_LEFT    VARCHAR2(20);
    V_EMPID        VARCHAR2(20);
    V_CPNY_ID      VARCHAR2(20);
    V_DATE_STARTED VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
  
    SELECT DATE_LEFT, CPNY_ID, DATE_STARTED
      INTO V_DATE_LEFT, V_CPNY_ID, V_DATE_STARTED
      FROM HR_TEMP_EMPLOYEE
     WHERE SEQ = V_SEQ;
  
    UPDATE HR_TEMP_EMPLOYEE
       SET ACTIVITY     = V_FLAG,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           CONFIRM_DATE = SYSDATE
     WHERE SEQ = V_SEQ;
  
    IF V_FLAG = 1 THEN
      IF V_DATE_LEFT IS NULL THEN
        --获取社号
        HR_GET_EMP_NO(V_CPNY_ID,
                      V_DATE_STARTED,
                      'TEMP',
                      '111',
                      '111',
                      V_EMPID);
        --分配PERSON_ID，EMPID
        UPDATE HR_TEMP_EMPLOYEE A
           SET PERSON_ID = HR_PERSON_ID_SEQ.NEXTVAL,
               EMPID     = PKG_RECRUIT_MANAGE.FN_GET_EMPID(A.CPNY_ID,
                                                           A.DEPTNO,
                                                           '',
                                                           'TEMP',
                                                           '14015815',
                                                           V_EMPID)
         WHERE SEQ = V_SEQ;
        --基本信息
        INSERT INTO HR_EMPLOYEE
          (PERSON_ID,
           CPNY_ID,
           DEPTNO,
           EMPID,
           LOCAL_NAME,
           DATE_STARTED,
           EMP_TYPE_CODE,
           EMP_OFFICE,
           STATUS_CODE,
           POST_FAMILY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP,
           ACTIVITY)
          SELECT PERSON_ID,
                 CPNY_ID,
                 DEPTNO,
                 EMPID,
                 LOCAL_NAME,
                 TO_DATE(DATE_STARTED, 'YYYYMMDD'),
                 '14015550',
                 '15119',
                 '14015819',
                 '14015815',
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP,
                 1
            FROM HR_TEMP_EMPLOYEE
           WHERE SEQ = V_SEQ;
      
        --员工日状态表
        INSERT INTO HR_EMP_HISTORY_STATUS
          (EMPID,
           PERSON_ID,
           CPNY_ID,
           DATE_STR,
           AR_MONTH,
           EMP_TYPE_CODE,
           DEPTNO,
           LOCAL_NAME,
           POSITION_NO,
           POST_GRADE_NO,
           POST_FAMILY_NO)
          SELECT HR.EMPID,
                 HR.PERSON_ID,
                 HR.CPNY_ID,
                 AR.DDATE_STR,
                 TO_CHAR(AR.DDATE, 'YYYYMM'),
                 HR.EMP_TYPE_CODE,
                 HR.DEPTNO,
                 HR.LOCAL_NAME,
                 HR.POSITION_NO,
                 HR.POST_GRADE_NO,
                 HR.POST_FAMILY
            FROM HR_EMPLOYEE HR, AR_CALENDER AR
           WHERE HR.CPNY_ID = AR.CPNY_ID
             AND AR.DDATE_STR BETWEEN
                 TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
                 TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY') || '/12/31'
             AND HR.PERSON_ID IN (SELECT PERSON_ID
                                    FROM HR_RECRUIT_EXECUTE
                                   WHERE CREATED_BY = PERSON_ID
                                     AND TYPE = 'CONFIRM');
      
        --附加信息
        INSERT INTO HR_PERSONAL_INFO
          (PERSON_ID,
           IDCARD_NO,
           SEXCODE,
           DOB,
           CELLPHONE,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP,
           ACTIVITY)
          SELECT PERSON_ID,
                 ID_CARD_NO,
                 SEXCODE,
                 TO_DATE(DOB, 'YYYYMMDD'),
                 PHONE,
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP,
                 1
            FROM HR_TEMP_EMPLOYEE
           WHERE SEQ = V_SEQ;
      
        --添加账户信息 登录用户名、密码
        INSERT INTO SY_USER
          (USER_NO,
           PERSON_ID,
           CPNY_ID,
           USER_NAME,
           PASSWORD,
           special_param,
           CREATE_DATE,
           CREATED_BY,
           ACTIVITY)
          SELECT SY_USER_SEQ.NEXTVAL,
                 PERSON_ID,
                 CPNY_ID,
                 EMPID,
                 EMPID,  --NVL(SUBSTR(ID_CARD_NO, LENGTH(ID_CARD_NO) - 5), EMPID),
                 'general',
                 SYSDATE,
                 'GERP',
                 1
            FROM HR_TEMP_EMPLOYEE
           WHERE SEQ = V_SEQ;
        --添加登录权限信息
        INSERT INTO SY_USER_RELATION
          (USER_NO, ROLE_GROUP_NO, CREATE_DATE, CREATED_BY, ACTIVITY)
          SELECT USER_NO,
                 (SELECT MAX(ROLE_GROUP_NO)
                    FROM SY_ROLE_GROUP
                   WHERE ROLE_GROUP_ID = '00002'
                     AND CPNY_ID = V_CPNY_ID),
                 SYSDATE,
                 'GERP',
                 1
            FROM SY_USER SY
           WHERE NOT EXISTS (SELECT USER_NO
                    FROM SY_USER_RELATION
                   WHERE USER_NO = SY.USER_NO);
        --添加招聘发令信息
        INSERT INTO HR_EXPERIENCE_INSIDE
          (SEQ,
           TRANS_CODE,
           PERSON_ID,
           START_DATE,
           DEPTNO,
           ACTIVITY,
           EMP_OFFICE,
           EMP_TYPE_CODE,
           POST_FAMILY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
          SELECT HR_EXP_INSID_SEQ.NEXTVAL,
                 '14015867',
                 PERSON_ID,
                 TO_CHAR(TO_DATE(DATE_STARTED, 'YYYYMMDD'), 'YYYY.MM.DD'),
                 DEPTNO,
                 1,
                 '14015819',
                 '14015550',
                 '14015815',
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP
            FROM HR_TEMP_EMPLOYEE HRE
           WHERE SEQ = V_SEQ;
      
        --账户信息
        INSERT INTO PA_EMP_ACCOUNT
          (PA_EMP_ACCOUNT_NO,
           PERSON_ID,
           ACCOUNT_NO,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           ACTIVITY)
          SELECT PA_EMP_ACCOUNT_SEQ.NEXTVAL,
                 PERSON_ID,
                 BANK_NO,
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 1
            FROM HR_TEMP_EMPLOYEE HRE
           WHERE SEQ = V_SEQ
             AND BANK_NO IS NOT NULL;
      ELSE
        UPDATE HR_EMPLOYEE
           SET EMP_OFFICE = '15120',
               DATE_LEFT  = TO_DATE(V_DATE_LEFT, 'YYYYMMDD')
         WHERE PERSON_ID =
               (SELECT PERSON_ID FROM HR_TEMP_EMPLOYEE WHERE SEQ = V_SEQ);
        --添加退社发令信息
        INSERT INTO HR_EXPERIENCE_INSIDE
          (SEQ,
           TRANS_CODE,
           PERSON_ID,
           START_DATE,
           DEPTNO,
           ACTIVITY,
           EMP_OFFICE,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
          SELECT HR_EXP_INSID_SEQ.NEXTVAL,
                 14013966,
                 PERSON_ID,
                 TO_CHAR(TO_DATE(DATE_LEFT, 'YYYYMMDD'), 'YYYY.MM.DD'),
                 DEPTNO,
                 1,
                 '15120',
                 CREATE_DATE,
                 CREATED_BY,
                 CREATED_IP,
                 UPDATE_DATE,
                 UPDATED_BY,
                 UPDATED_IP
            FROM HR_TEMP_EMPLOYEE HRE
           WHERE SEQ = V_SEQ;
      
        --删除历史表数据
        DELETE FROM HR_EMP_HISTORY_STATUS HIS
         WHERE HIS.PERSON_ID =
               (SELECT PERSON_ID FROM HR_TEMP_EMPLOYEE WHERE SEQ = V_SEQ)
           AND HIS.DATE_STR >
               TO_CHAR(TO_DATE(V_DATE_LEFT, 'YYYYMMDD'), 'YYYY/MM/DD');
      
      END IF;
    ELSE
      IF V_DATE_LEFT IS NOT NULL THEN
        UPDATE HR_TEMP_EMPLOYEE
           SET DATE_LEFT = NULL, EMP_OFFICE = '15119'
         WHERE SEQ = V_SEQ;
      END IF;
    END IF;
    --自动插入考勤数据
    PR_EXPERIENCE_EXECUTE_SINGLE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  正式工离职确认
  *************************/
  procedure EMP_LEFT_CONFIRM(V_SEQ       IN VARCHAR,
                             V_FLAG      IN VARCHAR,
                             V_PERSON_ID IN VARCHAR2,
                             V_ADMIN_IP  IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) IS
    V_DATE_LEFT VARCHAR2(20);
    V_REMARK    VARCHAR2(2000);
    V_TRANS_RESOURCE  VARCHAR2(2000);
    VAR_CPNY_ID VARCHAR2(2000);
  BEGIN
    V_RET := 'OK';
  
    IF V_FLAG = 1 THEN
      SELECT CPNY_ID INTO VAR_CPNY_ID 
      FROM HR_EMPLOYEE WHERE PERSON_ID = V_PERSON_ID;
    
      SELECT DATE_LEFT, REMARK,TRANS_RESOURCE
        INTO V_DATE_LEFT, V_REMARK,V_TRANS_RESOURCE
        FROM HR_EMPLOYEE_LEFT_INFO
       WHERE PERSON_ID = V_SEQ
         AND ACTIVITY = 0;
    
      UPDATE HR_EXPERIENCE_INSIDE
         SET ACTIVITY = '2'
       WHERE TO_DATE(START_DATE,'DD/MM/YYYY') >
             TO_DATE(V_DATE_LEFT, 'YYYY.MM.DD')
         AND PERSON_ID = V_SEQ;
         
    IF VAR_CPNY_ID <> 'SPC_NJ' THEN 
      --添加退社发令信息
      INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         PERSON_ID,
         START_DATE,
         TRANS_CODE,
         DEPTNO,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         EMP_OFFICE,
         POST_GRADE_NO,
         EMP_TYPE_CODE,
         POST_FAMILY,
         EMPLOYEE_BELONG,
         END_PROBATION_DATE,
         JOB_TYPE,
         DUTY_NO,
         WORK_HOUR_TYPE,
         WAGE_TYPE,
         REMARK,
         POSITION_NO,
         MAIN_BUSINESS,
         PAY_STEP_NO)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               A.PERSON_ID,
               TO_CHAR(TO_DATE(V_DATE_LEFT, 'YYYYMMDD'), 'DD/MM/YYYY'),
               '123317',
               A.DEPTNO,
               SYSDATE,
               V_PERSON_ID,
               V_ADMIN_IP,
               SYSDATE,
               V_PERSON_ID,
               V_ADMIN_IP,
               0,
               '15120',
               A.POST_GRADE_NO,
               A.EMP_TYPE_CODE,
               A.POST_FAMILY,
               A.EMPLOYEE_OWNED,
               TO_CHAR(A.END_PROBATION_DATE, 'YYYY.MM.DD'),
               A.POSITION,
               A.DUTY_NO,
               A.WORK_HOUR_TYPE,
               A.WAGE_TYPE,
               V_REMARK,
               A.POSITION_NO,
               A.MAIN_BUSINESS,
               A.PAY_STEP_NO
          FROM HR_EMPLOYEE A
         WHERE PERSON_ID = V_SEQ;
      ELSE 
       INSERT INTO HR_EXPERIENCE_INSIDE
        (SEQ,
         PERSON_ID,
         START_DATE,
         DEPTNO,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         EMP_OFFICE,
         POST_GRADE_NO,
         EMP_TYPE_CODE,
         POST_FAMILY,
         EMPLOYEE_BELONG,
         END_PROBATION_DATE,
         JOB_TYPE,
         DUTY_NO,
         WORK_HOUR_TYPE,
         WAGE_TYPE,
         REMARK,
         POSITION_NO,
         MAIN_BUSINESS,
         PAY_STEP_NO,
         TRANS_CODE)
        SELECT HR_EXP_INSID_SEQ.NEXTVAL,
               A.PERSON_ID,
               TO_CHAR(TO_DATE(V_DATE_LEFT, 'YYYYMMDD'), 'DD/MM/YYYY'),
               A.DEPTNO,
               SYSDATE,
               V_PERSON_ID,
               V_ADMIN_IP,
               SYSDATE,
               V_PERSON_ID,
               V_ADMIN_IP,
               0,
               '15120',
               A.POST_GRADE_NO,
               A.EMP_TYPE_CODE,
               A.POST_FAMILY,
               A.EMPLOYEE_OWNED,
               TO_CHAR(A.END_PROBATION_DATE, 'YYYY.MM.DD'),
               A.POSITION,
               A.DUTY_NO,
               A.WORK_HOUR_TYPE,
               A.WAGE_TYPE,
               V_REMARK,
               A.POSITION_NO,
               A.MAIN_BUSINESS,
               A.PAY_STEP_NO,
               V_TRANS_RESOURCE
          FROM HR_EMPLOYEE A
         WHERE PERSON_ID = V_SEQ;
      END IF;
    
    END IF;
  
    UPDATE HR_EMPLOYEE_LEFT_INFO
       SET ACTIVITY     = V_FLAG,
           CONFIRM_BY   = V_PERSON_ID,
           CONFIRM_IP   = V_ADMIN_IP,
           CONFIRM_DATE = SYSDATE
     WHERE PERSON_ID = V_SEQ
       AND ACTIVITY = 0;
  
    PR_EXPERIENCE_EXECUTE_SINGLE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  员工调店确认
  *************************/
  PROCEDURE CHANGE_SHOP_CONFIRM(V_SEQ       IN VARCHAR,
                                V_FLAG      IN VARCHAR,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) IS
    VAR_DEPT_NO     VARCHAR2(20);
    VAR_CHANGE_DATE VARCHAR2(20);
    VAR_PERSON_ID   VARCHAR2(20);
    VAR_OP_DATE     DATE;
    VAR_OP_BY       VARCHAR2(20);
    VAR_OP_IP       VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
    IF V_FLAG <> 3 THEN
      SELECT ESS.DEPTNO,
             ESS.CHANGE_DATE,
             ESS.PERSON_ID,
             ESS.CREATE_DATE,
             ESS.CREATED_BY,
             ESS.CREATED_IP
        INTO VAR_DEPT_NO,
             VAR_CHANGE_DATE,
             VAR_PERSON_ID,
             VAR_OP_DATE,
             VAR_OP_BY,
             VAR_OP_IP
        FROM ESS_CHANGE_SHOP ESS
       WHERE SEQ = V_SEQ;
    
      IF V_FLAG = 1 THEN
      
        --发令表里添加部门调动的发令
        INSERT INTO HR_EXPERIENCE_INSIDE
          (SEQ,
          MAIN_BUSINESS,
           TRANS_CODE,
           PERSON_ID,
           START_DATE,
           DEPTNO,
           EMP_TYPE_CODE,
           EMPLOYEE_BELONG,
           EMP_OFFICE,
           END_PROBATION_DATE,
           POST_GRADE_NO,
           POST_FAMILY,
           JOB_TYPE,
           DUTY_NO,
           POSITION_NO,
           WORK_HOUR_TYPE,
           WAGE_TYPE,
           PAY_STEP_NO,
           REMARK,
           ACTIVITY,
           CREATE_DATE,
           CREATED_BY,
           CREATED_IP,
           UPDATE_DATE,
           UPDATED_BY,
           UPDATED_IP)
          SELECT HR_EXP_INSID_SEQ.NEXTVAL,
                 MAIN_BUSINESS,
                 '218038',
                 PERSON_ID,
                 VAR_CHANGE_DATE,
                 VAR_DEPT_NO,
                 EMP_TYPE_CODE,
                 EMPLOYEE_OWNED,
                 STATUS_CODE,
                 TO_CHAR(END_PROBATION_DATE, 'DD/MM/YYYY'),
                 POST_GRADE_NO,
                 POST_FAMILY,
                 POSITION,
                 DUTY_NO,
                 POSITION_NO,
                 WORK_HOUR_TYPE,
                 WAGE_TYPE,
                 PAY_STEP_NO,
                 '正式调店确认',
                 0,
                 VAR_OP_DATE,
                 VAR_OP_IP,
                 VAR_OP_BY,
                 VAR_OP_DATE,
                 VAR_OP_BY,
                 VAR_OP_IP
            FROM HR_EMPLOYEE A
           WHERE PERSON_ID = VAR_PERSON_ID;
      END IF;
      --更新调店状态
      UPDATE ESS_CHANGE_SHOP ESS
         SET ESS.ACTIVITY    = V_FLAG,
             ESS.UPDATE_DATE = SYSDATE,
             ESS.UPDATED_BY  = V_PERSON_ID,
             ESS.UPDATED_IP  = V_ADMIN_IP
       WHERE SEQ = V_SEQ;
    
      COMMIT;
    
      IF V_FLAG = 1 THEN
        --执行发令生效存储
        PR_EXPERIENCE_EXECUTE_SINGLE;
      END IF;
    ELSE
      --更新调店状态
      UPDATE ESS_CHANGE_SHOP ESS
         SET ESS.CONFIRM_FLAG = 1,
             ESS.UPDATE_DATE  = SYSDATE,
             ESS.UPDATED_BY   = V_PERSON_ID,
             ESS.UPDATED_IP   = V_ADMIN_IP
       WHERE SEQ = V_SEQ;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_CONFIRM_RECRUIT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  奖励信息  晋升
  *************************/
  procedure HR_REWARD_JINSHENG IS
  
    V_PERSON_ID VARCHAR2(10);
    --定义导入数据游标
    CURSOR BATCH_EXPERIENCE IS
      SELECT REWARD_NO,
             PERSON_ID,
             REWARD_TYPE,
             REWARD_DATE,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_REWARD A
       WHERE A.ACTIVITY = 1
       ORDER BY A.REWARD_NO;
  BEGIN
    FOR BATCH_EXP_ROW IN BATCH_EXPERIENCE LOOP
    
      --晋升更新上次晋升日期
      IF BATCH_EXP_ROW.REWARD_TYPE = '晋升' THEN
        UPDATE HR_EMPLOYEE A
           SET PROMOTION_DAY = TO_CHAR(BATCH_EXP_ROW.REWARD_DATE,
                                       'YYYY.MM.DD')
         WHERE A.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
           AND A.CPNY_ID = 'HTSV';
      END IF;
    
    END LOOP;
  
  END;

  /************************
  发令处理 个人发令
  *************************/
  procedure PR_EXPERIENCE_EXECUTE_SINGLE IS
  
    VAR_CPNY_ID VARCHAR2(10);
    VAR_EMPID VARCHAR2(10);--原empid
    V_EMPID_TYPE VARCHAR2(10);
    V_EMPID  VARCHAR2(10);--新生成empid
    V_PERSON_ID VARCHAR2(10);
    V_HR_EDU_SEQ VARCHAR2(10);
    V_USER_NO  VARCHAR2(10);
    V_EMP_OFFICE  VARCHAR2(10);
    
    --定义导入数据游标
    CURSOR BATCH_EXPERIENCE IS
      SELECT SEQ,
             TRANS_CODE,
             TRANS_RESOURCE,
             PERSON_ID,
             START_DATE,
             DEPTNO,
             EMP_TYPE_CODE,
             EMPLOYEE_BELONG,
             EMP_OFFICE,
             END_PROBATION_DATE,
             POST_GRADE_NO,
             POST_FAMILY,
             JOB_TYPE,
             DUTY_NO,
             WORK_HOUR_TYPE,
             WAGE_TYPE,
             POSITION,
             POSITION_NO,
             MAIN_BUSINESS,
             COST_CENTER,
             PAY_STEP_NO,
             REMARK,
             UPDATED_BY,
             UPDATED_IP
        FROM HR_EXPERIENCE_INSIDE A
       WHERE A.ACTIVITY = 0
         AND TO_DATE(A.START_DATE,'DD/MM/YYYY') <= TO_DATE(TO_CHAR(SYSDATE, 'YYYY.MM.DD'),'YYYY/MM/DD')
       ORDER BY TO_DATE(A.START_DATE,'DD/MM/YYYY'), A.CREATE_DATE;
  BEGIN
        --删除离职的试用期结束
    DELETE  FROM HR_EXPERIENCE_INSIDE B  WHERE B.TRANS_CODE = '400422'
    AND B.PERSON_ID IN (SELECT H.PERSON_ID FROM HR_EMPLOYEE H WHERE H.EMP_OFFICE = '15120')
    AND TO_DATE(B.START_DATE,'DD/MM/YYYY') > TO_DATE(TO_CHAR(SYSDATE, 'YYYY.MM.DD'),'YYYY/MM/DD')
    AND B.ACTIVITY <> 1;
    
    FOR BATCH_EXP_ROW IN BATCH_EXPERIENCE LOOP
    -- 离职
    IF BATCH_EXP_ROW.EMP_OFFICE = '15120' THEN
       
         UPDATE HR_EMPLOYEE A
           SET DEPTNO             = BATCH_EXP_ROW.DEPTNO,
               EMP_TYPE_CODE      = BATCH_EXP_ROW.EMP_TYPE_CODE,
               POST_GRADE_NO      = BATCH_EXP_ROW.POST_GRADE_NO,
               POST_FAMILY        = BATCH_EXP_ROW.POST_FAMILY,
               POSITION           = BATCH_EXP_ROW.POSITION,
               POSITION_NO        = BATCH_EXP_ROW.POSITION_NO,
               MAIN_BUSINESS   = BATCH_EXP_ROW.MAIN_BUSINESS,
               COST_CENTER      = BATCH_EXP_ROW.COST_CENTER,
               PAY_STEP_NO       = BATCH_EXP_ROW.PAY_STEP_NO,
               LIZHIREASON        = BATCH_EXP_ROW.TRANS_RESOURCE,
               EMP_OFFICE         = '15120',
               DATE_LEFT           = TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
               UPDATE_DATE     = SYSDATE,
               UPDATED_BY       = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP         = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
         
         SELECT CPNY_ID,EMPID
          INTO VAR_CPNY_ID,VAR_EMPID
          FROM HR_EMPLOYEE
         WHERE PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
         
         IF VAR_CPNY_ID IN ('HSTV', 'HAE', 'SPC_HZ') THEN
          IF BATCH_EXP_ROW.START_DATE > '2017.01.01' THEN
            DELETE FROM HR_EMP_HISTORY_STATUS
             WHERE PERSON_ID = BATCH_EXP_ROW.PERSON_ID
               AND DATE_STR >
                   TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                           'YYYY/MM/DD');
          
            EXECUTE IMMEDIATE ' DELETE FROM AR_DETAIL_' || VAR_CPNY_ID ||
                              ' WHERE  PERSON_ID = :PERSON_ID ' ||
                              ' AND AR_DATE_STR > :AR_DATE_STR '
              USING BATCH_EXP_ROW.PERSON_ID, TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'), 'YYYY/MM/DD');
              UPDATE HR_DEPARTMENT SET MANAGER_EMP_ID = NULL WHERE MANAGER_EMP_ID = BATCH_EXP_ROW.PERSON_ID AND ACTIVITY = '1' AND  CPNY_ID = VAR_CPNY_ID;

            --删除排班数据
            DELETE FROM AR_SHOP_SHIFT_SH AR
             WHERE AR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
               AND AR.AR_DATE_STR >
                   TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                           'YYYY/MM/DD');
            
           --防止离职日期置后造成日状态表数据丢失 （后加）               
            INSERT INTO HR_EMP_HISTORY_STATUS
                            (EMPID,
                             PERSON_ID,
                             CPNY_ID,
                             DATE_STR,
                             AR_MONTH,
                             EMP_TYPE_CODE,
                             DEPTNO,
                             LOCAL_NAME,
                             POSITION,
                             POSITION_NO,
                             POST_GRADE_NO,
                             POST_FAMILY_NO,
                             PAY_STEP_NO)
                            SELECT HR.EMPID,
                                   HR.PERSON_ID,
                                   HR.CPNY_ID,
                                   AR.DDATE_STR,
                                   TO_CHAR(AR.DDATE, 'YYYYMM'),
                                   HR.EMP_TYPE_CODE,
                                   HR.DEPTNO,
                                   HR.LOCAL_NAME,
                                   HR.POSITION,
                                   HR.POSITION_NO,
                                   HR.POST_GRADE_NO,
                                   HR.POST_FAMILY,
                                   HR.PAY_STEP_NO
                              FROM HR_EMPLOYEE HR, AR_CALENDER AR
                             WHERE HR.CPNY_ID = AR.CPNY_ID
                               AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
                                   TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'), 'YYYY/MM/DD')
                               AND HR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
                               AND NOT EXISTS (SELECT 1
                                                      FROM HR_EMP_HISTORY_STATUS STA
                                                     WHERE STA.PERSON_ID = HR.PERSON_ID
                                                       AND STA.DATE_STR = AR.DDATE_STR) ;
          END IF;
        ELSE 
          DELETE FROM HR_EMP_HISTORY_STATUS
           WHERE PERSON_ID = BATCH_EXP_ROW.PERSON_ID
             AND DATE_STR >=
                 TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                         'YYYY/MM/DD');
        
          EXECUTE IMMEDIATE ' DELETE FROM AR_DETAIL_' || VAR_CPNY_ID ||
                            ' WHERE  PERSON_ID = :PERSON_ID ' ||
                            ' AND AR_DATE_STR >= :AR_DATE_STR '
            USING BATCH_EXP_ROW.PERSON_ID, TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'), 'YYYY/MM/DD');
        
          --删除排班数据
          DELETE FROM AR_SHOP_SHIFT AR
           WHERE AR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
             AND AR.AR_DATE_STR >=
                 TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                         'YYYY/MM/DD');
                         
          UPDATE HR_DEPARTMENT SET MANAGER_EMP_ID = NULL WHERE MANAGER_EMP_ID = BATCH_EXP_ROW.PERSON_ID AND ACTIVITY = '1' AND  CPNY_ID = VAR_CPNY_ID;
         --防止离职日期置后造成日状态表数据丢失    （后加）                        
          INSERT INTO HR_EMP_HISTORY_STATUS
                            (EMPID,
                             PERSON_ID,
                             CPNY_ID,
                             DATE_STR,
                             AR_MONTH,
                             EMP_TYPE_CODE,
                             DEPTNO,
                             LOCAL_NAME,
                             POSITION,
                             POSITION_NO,
                             POST_GRADE_NO,
                             POST_FAMILY_NO,
                             PAY_STEP_NO)
                            SELECT HR.EMPID,
                                   HR.PERSON_ID,
                                   HR.CPNY_ID,
                                   AR.DDATE_STR,
                                   TO_CHAR(AR.DDATE, 'YYYYMM'),
                                   HR.EMP_TYPE_CODE,
                                   HR.DEPTNO,
                                   HR.LOCAL_NAME,
                                   HR.POSITION,
                                   HR.POSITION_NO,
                                   HR.POST_GRADE_NO,
                                   HR.POST_FAMILY,
                                   HR.PAY_STEP_NO
                              FROM HR_EMPLOYEE HR, AR_CALENDER AR
                             WHERE HR.CPNY_ID = AR.CPNY_ID
                               AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
                                   TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY')-1, 'YYYY/MM/DD')
                               AND HR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
                               AND NOT EXISTS (SELECT 1
                                                      FROM HR_EMP_HISTORY_STATUS STA
                                                     WHERE STA.PERSON_ID = HR.PERSON_ID
                                                       AND STA.DATE_STR = AR.DDATE_STR) ;
        END IF;
        ELSIF BATCH_EXP_ROW.EMP_OFFICE = '15119'  THEN 
              UPDATE HR_EMPLOYEE A
           SET DEPTNO             = BATCH_EXP_ROW.DEPTNO,
               EMP_TYPE_CODE      = BATCH_EXP_ROW.EMP_TYPE_CODE,
               POST_GRADE_NO      = BATCH_EXP_ROW.POST_GRADE_NO,
               POST_FAMILY        = BATCH_EXP_ROW.POST_FAMILY,
               POSITION           = BATCH_EXP_ROW.POSITION,
               POSITION_NO        = BATCH_EXP_ROW.POSITION_NO,
               MAIN_BUSINESS      = BATCH_EXP_ROW.MAIN_BUSINESS,
               COST_CENTER      = BATCH_EXP_ROW.COST_CENTER,
               PAY_STEP_NO      = BATCH_EXP_ROW.PAY_STEP_NO,
               LIZHIREASON        = '',
               EMP_OFFICE         = '15119',
               DATE_LEFT          = NULL,
               UPDATE_DATE        = SYSDATE,
               UPDATED_BY         = BATCH_EXP_ROW.UPDATED_BY,
               UPDATED_IP         = BATCH_EXP_ROW.UPDATED_IP
         WHERE A.PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
        
        ELSE 
                   --试用期结束
                   IF  BATCH_EXP_ROW.TRANS_CODE = '400422'  THEN 
                       UPDATE HR_EMPLOYEE A
                               SET END_PROBATION_DATE   = TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                                    UPDATE_DATE = SYSDATE,
                                     UPDATED_BY  = BATCH_EXP_ROW.UPDATED_BY,
                                     UPDATED_IP  = BATCH_EXP_ROW.UPDATED_IP
                           WHERE A.PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
             END IF; 
    END IF;
    IF  BATCH_EXP_ROW.TRANS_CODE = '400419'  THEN 
                       UPDATE HR_EMPLOYEE A
                               SET PROMOTION_DAY   = BATCH_EXP_ROW.START_DATE, 
                                    UPDATE_DATE = SYSDATE,
                                     UPDATED_BY  = BATCH_EXP_ROW.UPDATED_BY,
                                     UPDATED_IP  = BATCH_EXP_ROW.UPDATED_IP
                           WHERE A.PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
             END IF; 
        
        
      
         UPDATE HR_EMP_HISTORY_STATUS
           SET EMP_TYPE_CODE = BATCH_EXP_ROW.EMP_TYPE_CODE,
               DEPTNO        = BATCH_EXP_ROW.DEPTNO,
               POSITION      = BATCH_EXP_ROW.POSITION,
               POSITION_NO   = BATCH_EXP_ROW.POSITION_NO,
               POST_GRADE_NO = BATCH_EXP_ROW.POST_GRADE_NO,
               POST_FAMILY_NO   = BATCH_EXP_ROW.POST_FAMILY,
               PAY_STEP_NO   = BATCH_EXP_ROW.PAY_STEP_NO
         WHERE PERSON_ID = BATCH_EXP_ROW.PERSON_ID
           AND DATE_STR >=
               TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                       'YYYY/MM/DD');
UPDATE INF_ZKNET_PSN INF
         SET (LOCAL_NAME,
              DATE_STARTED,
              DEPTNO,
              IDCARD_NO,
              DUTY_NO,
              CELLPHONE,
              EMP_OFFICE,
              UPDATE_DATE,
              TRANSFER_TYPE,
              TRANSFER_FLAG) =
             (SELECT HR.LOCAL_NAME,
                     TO_CHAR(HR.DATE_STARTED, 'DD/MM/YYYY'),
                     HR.DEPTNO,
                     PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO),
                     GET_GLOBAL_NAME(HR.DUTY_NO, 'zh'),
                     PKG_DECRYPT.DECRYPT_DES(HRP.CELLPHONE),
                     HR.EMP_OFFICE,
                     SYSDATE,
                     '2',
                     '0'
                FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
               WHERE HR.PERSON_ID = HRP.PERSON_ID
                 AND HR.EMPID = INF.EMPID
                 AND HR.CPNY_ID = INF.CPNY_ID)
       WHERE INF.PERSON_ID = BATCH_EXP_ROW.PERSON_ID;
  
INSERT INTO AR_SHIFT_CHANGE
        (NO,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         ACTIVITY,
         CREATE_DATE,
         END_DATE_STR,
         CHANGE_TYPE)
        SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
               HR.PERSON_ID,
               HR.CPNY_ID,
               TO_CHAR(TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY'),
                       'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(SYSDATE - 1, 'YYYY/MM/DD'),
               '个人发令'
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
           AND TO_DATE(BATCH_EXP_ROW.START_DATE, 'DD/MM/YYYY') < SYSDATE;
  
INSERT INTO HR_EMP_HISTORY_STATUS
        (EMPID,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         AR_MONTH,
         EMP_TYPE_CODE,
         DEPTNO,
         LOCAL_NAME,
         POSITION,
         POSITION_NO,
         POST_GRADE_NO,
         POST_FAMILY_NO,
         PAY_STEP_NO)
        SELECT HR.EMPID,
               HR.PERSON_ID,
               HR.CPNY_ID,
               AR.DDATE_STR,
               TO_CHAR(AR.DDATE, 'YYYYMM'),
               HR.EMP_TYPE_CODE,
               HR.DEPTNO,
               HR.LOCAL_NAME,
               HR.POSITION,
               HR.POSITION_NO,
               HR.POST_GRADE_NO,
               HR.POST_FAMILY,
               HR.PAY_STEP_NO
          FROM HR_EMPLOYEE HR, AR_CALENDER AR
         WHERE HR.CPNY_ID = AR.CPNY_ID
           AND AR.DDATE_STR BETWEEN TO_CHAR(HR.DATE_STARTED, 'YYYY/MM/DD') AND
               TO_CHAR(ADD_MONTHS(SYSDATE, 12), 'YYYY') || '/12/31'
           AND (HR.PERSON_ID, AR.DDATE_STR) NOT IN
               (SELECT PERSON_ID, DATE_STR FROM HR_EMP_HISTORY_STATUS)
           AND HR.PERSON_ID = BATCH_EXP_ROW.PERSON_ID
           AND HR.EMP_OFFICE <> '15120';
           
      --更新确认后的信息状态为1
      UPDATE HR_EXPERIENCE_INSIDE B
         SET B.ACTIVITY = 1
       WHERE B.ACTIVITY <> 1 
       AND B.SEQ = BATCH_EXP_ROW.SEQ;
    
    END LOOP;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                           '--ERROR: PKG_RECRUIT_MANAGE.PR_RECRUIT_EXECUTE -- ' ||
                           SQLERRM);
      ROLLBACK;
  END;
  
  /************************
  获取员工号
  *************************/
FUNCTION FN_GET_EMPID(V_CPNY_ID     IN VARCHAR2,
                        V_DEPTNO      IN VARCHAR2,
                        V_WORK_AREA   IN VARCHAR2,
                        V_TYPE        IN VARCHAR2,
                        V_POST_FAMILY IN VARCHAR2,
                        V_EMPID       IN VARCHAR2) RETURN VARCHAR2 IS
    V_EMP_ID   VARCHAR2(20);
    V_TEMP     VARCHAR2(20);
    V_DEPT_STR VARCHAR2(1);
    V_DEPT_EMP VARCHAR2(1);
    V_EMP_TYPE VARCHAR2(10);
  BEGIN
   
      V_EMP_ID := REPLACE(LPAD(V_EMPID, 8), ' ', '0');

  
    RETURN V_EMP_ID;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  /************************
  获取员工号前缀 上海
  *************************/
  FUNCTION FN_GET_EMPID_SH(V_EMP_TYPE IN VARCHAR2) RETURN VARCHAR2 IS
    V_STR VARCHAR2(20);
  BEGIN
    IF V_EMP_TYPE = 'F' THEN
      V_STR := 'F';
    ELSIF V_EMP_TYPE = '80000135' THEN
      V_STR := 'J';
    ELSIF V_EMP_TYPE IN
          ('14016030', '80000127', '80000128', '80000129', '14015591') THEN
      V_STR := 'W';
    ELSE
      V_STR := 'NORMAL';
    END IF;
  
    RETURN V_STR;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 'NORMAL';
  END;

  PROCEDURE PR_VALID_EMP_DATA(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
  
    --判断法人身份证号是否存在
    UPDATE HR_EMPLOYEE_RECRUIT_BATCH HRE
       SET (EMPID_TYPE, MSG, IS_EXISTS, EMP_TYPE) =
           (SELECT 1,
                   '已存在(社号:' || HR.EMPID || ')',
                   2,
                   DECODE(SUBSTR(HR.EMPID, 1, 1),
                          'F',
                          'F',
                          'J',
                          'J',
                          'W',
                          'W',
                          'NORMAL')
              FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
             WHERE HR.PERSON_ID = HRP.PERSON_ID
               AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = HRE.IDCARD_NO
               AND PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(HR.EMPLOYEE_OWNED) =
                   PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(HRE.EMPLOYEE_OWNED)
               AND HR.CPNY_ID = V_CPNY_ID)
     WHERE EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
             WHERE HR.PERSON_ID = HRP.PERSON_ID
               AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = HRE.IDCARD_NO
               AND PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(HR.EMPLOYEE_OWNED) =
                   PKG_RECRUIT_MANAGE.FN_GET_EMPID_SH(HRE.EMPLOYEE_OWNED)
               AND HR.CPNY_ID = V_CPNY_ID)
       AND HRE.REGISTER_SEQ = V_SEQ;
       
    --判断法人身份证号是否存在 SPC_SH W J 人员提示离职
    UPDATE HR_EMPLOYEE_RECRUIT_BATCH HRE
       SET (EMPID_TYPE, MSG, IS_EXISTS, EMP_TYPE) =
           (SELECT 1,
                   '(社号:' || HR.EMPID || ')已进行离职处理',
                   2,
                   DECODE(SUBSTR(HR.EMPID, 1, 1),
                          'F',
                          'F',
                          'J',
                          'J',
                          'W',
                          'W',
                          'NORMAL')
              FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
             WHERE HR.PERSON_ID = HRP.PERSON_ID
               AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = HRE.IDCARD_NO 
               AND (HR.EMPID LIKE 'W%' OR HR.EMPID LIKE 'J%')
               AND HR.CPNY_ID = 'SPC_SH'
               AND HRE.CPNY_ID = 'SPC_SH'
               AND HRE.IS_EXISTS = 2
               AND HRE.EMPID_TYPE = 1
               AND HR.STATUS_CODE <> '1375' )
     WHERE EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
             WHERE HR.PERSON_ID = HRP.PERSON_ID
               AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = HRE.IDCARD_NO 
               AND (HR.EMPID LIKE 'W%' OR HR.EMPID LIKE 'J%')
               AND HR.CPNY_ID = 'SPC_SH'
               AND HRE.CPNY_ID = 'SPC_SH'
               AND HRE.IS_EXISTS = 2
               AND HRE.EMPID_TYPE = 1
               AND HR.STATUS_CODE <> '1375' )
       AND HRE.REGISTER_SEQ = V_SEQ;
  
    --更新社号是否需要 使用原社号
  
    --驻在员
   /** UPDATE HR_EMPLOYEE_RECRUIT_BATCH
       SET EMPID_TYPE = 2
     WHERE REGISTER_SEQ = V_SEQ
       AND IS_EXISTS = 2
       AND EMP_TYPE_CODE IN ('10418', '14016138')
       AND EMP_TYPE = 'F';**/
  
    --非驻在员
    UPDATE HR_EMPLOYEE_RECRUIT_BATCH
       SET EMPID_TYPE = 2
     WHERE REGISTER_SEQ = V_SEQ
       AND IS_EXISTS = 2
       AND EMP_TYPE = FN_GET_EMPID_SH(EMPLOYEE_OWNED);
  
    --重名提示
    UPDATE HR_EMPLOYEE_RECRUIT_BATCH HRE
       SET MSG = MSG || (SELECT '名称重复(姓名:' || ZH_CONCAT(HR.LOCAL_NAME) || ')'
                           FROM HR_EMPLOYEE HR
                          WHERE PKG_RECRUIT_MANAGE.FN_REPLACE_NAME(HR.LOCAL_NAME) =
                                PKG_RECRUIT_MANAGE.FN_REPLACE_NAME(HRE.MING)
                            AND HR.CPNY_ID = V_CPNY_ID)
     WHERE EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE PKG_RECRUIT_MANAGE.FN_REPLACE_NAME(HR.LOCAL_NAME) =
                   PKG_RECRUIT_MANAGE.FN_REPLACE_NAME(HRE.MING)
               AND HR.CPNY_ID = V_CPNY_ID)
       AND HRE.REGISTER_SEQ = V_SEQ;
  
    v_ret := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_RECRUIT_MANAGE.PR_VALID_EMP_DATA -- ' ||
               SQLERRM;
  end PR_VALID_EMP_DATA;

  /************************
  判断身份证号是否重复
  *************************/
  FUNCTION FN_IS_EXISTS_IDCARD(V_ID_CARD IN VARCHAR2,
                               V_CPNY_ID IN VARCHAR2) RETURN VARCHAR2 IS
    V_STR VARCHAR2(200) := 'OK';
  BEGIN
    SELECT ZH_CONCAT(EMPID)
      INTO V_STR
      FROM HR_EMPLOYEE HR, HR_PERSONAL_INFO HRP
     WHERE HR.PERSON_ID = HRP.PERSON_ID
       AND PKG_DECRYPT.DECRYPT_DES(HRP.IDCARD_NO) = V_ID_CARD
       AND HR.CPNY_ID = V_CPNY_ID;
  
    IF V_STR IS NULL THEN
      V_STR := '此身份者号未进行过入社发令，请在此页面录用个人信息进行入职操作。';
    ELSE
      V_STR := '已存在(社号:' || V_STR || ')。' || '如需使用旧社号，请去个人发令页面进行复职发令。' ||
               '如要重新生成新社号，请在此页面重新录用个人信息。';
    END IF;
  
    RETURN V_STR;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 'OK';
  END;

  /************************
  去掉名字中的字母
  *************************/
  FUNCTION FN_REPLACE_NAME(V_NAME IN VARCHAR2) RETURN VARCHAR2 IS
    V_STR VARCHAR2(20);
  BEGIN
  
    V_STR := REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(V_NAME,
                                                                     'A',
                                                                     ''),
                                                             'B',
                                                             ''),
                                                     'C',
                                                     ''),
                                             'D',
                                             ''),
                                     'E',
                                     ''),
                             'F',
                             ''),
                     'G',
                     '');
    RETURN V_STR;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN V_NAME;
  END;

END PKG_RECRUIT_MANAGE;
/

