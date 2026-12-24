CREATE OR REPLACE PACKAGE BODY "PKG_EVS_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_RESUME_PROCESS
     PURPOSE:    改编流程处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-9   weizhengchen       1. Created this package body.
  /******************************************************************************/

  /************************
  初始化评价参数
  *************************/
  procedure PR_INIT_EVS_PARAM(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2) IS
    V_START_DATE  VARCHAR(20);
    V_COPY_OBJECT VARCHAR(20);
  BEGIN
    V_RET := 'OK';
    --查询评价基本信息
    SELECT EVS.EVS_START_DATE, EVS.COPY_OBJECT
      INTO V_START_DATE, V_COPY_OBJECT
      FROM EVS_RESUME_INFO EVS
     WHERE EVS.SEQ = V_SEQ;
  
    IF V_COPY_OBJECT IS NULL THEN
      SELECT EVS.EVS_START_DATE, EVS.SEQ
        INTO V_START_DATE, V_COPY_OBJECT
        FROM EVS_RESUME_INFO EVS
       WHERE SEQ IN ((SELECT MAX(TO_NUMBER(SEQ))
                       FROM EVS_RESUME_INFO EVS
                      WHERE (EVS.EVS_TYPE, EVS.CPNY_ID, EVS.EVS_CYCLE) IN
                            (SELECT EVS_TYPE, CPNY_ID, EVS_CYCLE
                               FROM EVS_RESUME_INFO
                              WHERE SEQ = V_SEQ)
                        AND SEQ <> V_SEQ
                        AND ACTIVITY <> 0));
    END IF;
    --考核日程
    INSERT INTO EVS_SCHEDULE
      (SEQ,
       RESUME_SEQ,
       SCHEDULE_TYPE,
       NO,
       NAME,
       DEPTNO,
       DEPTNAME,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       EVS_OBJECT,
       EVS_STEP,
       START_DATE,
       END_DATE,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       DEPT_TYPE)
      SELECT EVS_SCHEDULE_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     SCHEDULE_TYPE,
                     NO,
                     NAME,
                     DEPTNO,
                     DEPTNAME,
                     POST_GRADE_NO,
                     POST_GRADE_NAME,
                     EVS_OBJECT,
                     EVS_STEP,
                     START_DATE,
                     END_DATE,
                     ACTIVITY,
                     SYSDATE         CREATE_DATE,
                     V_ADMIN_IP      CREATE_IP,
                     V_PERSON_ID     CREATE_BY,
                     SYSDATE         UPDATE_DATE,
                     V_ADMIN_IP      UPEATE_IP,
                     V_PERSON_ID     UPEATE_BY,
                     DEPT_TYPE
                FROM EVS_SCHEDULE
               WHERE SCHEDULE_TYPE = 'CPNY'
                 AND RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  
    --分数
    INSERT INTO EVS_SCORE
      (SEQ,
       RESUME_SEQ,
       SCORE_TYPE,
       NO,
       NAME,
       DEPTNO,
       DEPTNAME,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       A,
       B,
       C,
       D,
       E,
       N,
       O,
       SUM,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY)
      SELECT EVS_PARAM_SEQ.NEXTVAL,
             V_SEQ,
             SCORE_TYPE,
             NO,
             NAME,
             DEPTNO,
             DEPTNAME,
             POST_GRADE_NO,
             POST_GRADE_NAME,
             A,
             B,
             C,
             D,
             E,
             N,
             O,
             SUM,
             ACTIVITY,
             SYSDATE               CREATE_DATE,
             V_ADMIN_IP            CREATE_IP,
             V_PERSON_ID           CREATE_BY,
             SYSDATE               UPDATE_DATE,
             V_ADMIN_IP            UPEATE_IP,
             V_PERSON_ID           UPEATE_BY
        FROM EVS_SCORE
       WHERE RESUME_SEQ = V_COPY_OBJECT
         AND SCORE_TYPE = 'CPNY'
         AND ACTIVITY = 1;
  
    IF V_CPNY_ID = 'TSTO' THEN
      --部门长个人日程
      INSERT INTO EVS_SCHEDULE
        (SEQ,
         RESUME_SEQ,
         SCHEDULE_TYPE,
         NO,
         NAME,
         PERSON_ID,
         DEPTNO,
         DEPTNAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         EVS_OBJECT,
         EVS_STEP,
         START_DATE,
         END_DATE,
         ACTIVITY,
         CREATE_DATE,
         CREATED_IP,
         CREATED_BY,
         UPDATE_DATE,
         UPDATED_IP,
         UPDATED_BY,
         DEPT_TYPE)
        SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
          FROM (SELECT V_SEQ,
                       'EMP',
                       HRE.EMPID,
                       HRE.LOCAL_NAME,
                       HRE.PERSON_ID,
                       HRE.DEPTNO,
                       HRD.ORG_NAME_LOCAL,
                       HRE.POST_GRADE_NO,
                       get_global_name(HRE.POST_GRADE_NO, 'zh'),
                       '',
                       '14015069',
                       V_START_DATE,
                       CASE
                         WHEN HRD.DEPT_TYPE = 14013954 THEN
                          TO_CHAR(TO_DATE(V_START_DATE, 'YYYY.MM.DD') + 2,
                                  'YYYY.MM.DD')
                         WHEN HRD.DEPT_TYPE = 14013953 THEN
                          TO_CHAR(TO_DATE(V_START_DATE, 'YYYY.MM.DD') + 4,
                                  'YYYY.MM.DD')
                         WHEN HRD.DEPT_TYPE = 14013952 THEN
                          TO_CHAR(TO_DATE(V_START_DATE, 'YYYY.MM.DD') + 6,
                                  'YYYY.MM.DD')
                       END,
                       1,
                       SYSDATE CREATE_DATE,
                       V_ADMIN_IP CREATE_IP,
                       V_PERSON_ID CREATE_BY,
                       SYSDATE UPDATE_DATE,
                       V_ADMIN_IP UPEATE_IP,
                       V_PERSON_ID UPEATE_BY,
                       DEPT_TYPE
                  FROM HR_DEPARTMENT HRD, HR_EMPLOYEE HRE
                 WHERE HRD.MANAGER_EMP_ID = HRE.PERSON_ID
                   AND HRD.CPNY_ID = 'TSTO'
                   AND HRD.DEPT_TYPE IN ('14013954', '14013953', '14013952')
                 ORDER BY HRD.ORDER_NO) EVS;
    END IF;
  
    --审批者规则
    INSERT INTO EVS_AFFIRM_RULE
      (SEQ,
       RESUME_SEQ,
       EVS_STEP,
       EVS_GROUP,
       RULE_ID,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     EVS_STEP,
                     EVS_GROUP,
                     RULE_ID,
                     ACTIVITY,
                     SYSDATE     CREATE_DATE,
                     V_ADMIN_IP  CREATE_IP,
                     V_PERSON_ID CREATE_BY,
                     SYSDATE     UPDATE_DATE,
                     V_ADMIN_IP  UPEATE_IP,
                     V_PERSON_ID UPEATE_BY,
                     ORDERNO
                FROM EVS_AFFIRM_RULE
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  
    --等级定义
    INSERT INTO EVS_GRADE
      (SEQ,
       RESUME_SEQ,
       EVS_TYPE,
       EVS_GRADE,
       IS_INCLUDE,
       START_SCORE,
       END_SCORE,
       SCORE,
       REMARK,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO,
       DISTRIBUTION_RATE)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     EVS_TYPE,
                     EVS_GRADE,
                     IS_INCLUDE,
                     START_SCORE,
                     END_SCORE,
                     SCORE,
                     REMARK,
                     ACTIVITY,
                     SYSDATE           CREATE_DATE,
                     V_ADMIN_IP        CREATE_IP,
                     V_PERSON_ID       CREATE_BY,
                     SYSDATE           UPDATE_DATE,
                     V_ADMIN_IP        UPEATE_IP,
                     V_PERSON_ID       UPEATE_BY,
                     ORDERNO,
                     DISTRIBUTION_RATE
                FROM EVS_GRADE
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  
    --考核基准配置
    INSERT INTO EVS_PARAM
      (SEQ,
       RESUME_SEQ,
       CODE_NO,
       CODE_NAME,
       FORMULA,
       REMARK,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO,
       START_STEP,
       LIST_TYPE,
       PARAM_TYPE)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     CODE_NO,
                     CODE_NAME,
                     FORMULA,
                     REMARK,
                     ACTIVITY,
                     SYSDATE     CREATE_DATE,
                     V_ADMIN_IP  CREATE_IP,
                     V_PERSON_ID CREATE_BY,
                     SYSDATE     UPDATE_DATE,
                     V_ADMIN_IP  UPEATE_IP,
                     V_PERSON_ID UPEATE_BY,
                     ORDERNO,
                     START_STEP,
                     LIST_TYPE,
                     PARAM_TYPE
                FROM EVS_PARAM
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  
    --考核对象类型定义
    INSERT INTO EVS_PARAM_OBJECT
      (SEQ,
       RESUME_SEQ,
       CODE_NO,
       CODE_NAME,
       FORMULA,
       IS_INCLUDE,
       EVS_TYPE,
       EVS_GRADE,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     CODE_NO,
                     CODE_NAME,
                     FORMULA,
                     IS_INCLUDE,
                     EVS_TYPE,
                     EVS_GRADE,
                     ACTIVITY,
                     SYSDATE     CREATE_DATE,
                     V_ADMIN_IP  CREATE_IP,
                     V_PERSON_ID CREATE_BY,
                     SYSDATE     UPDATE_DATE,
                     V_ADMIN_IP  UPEATE_IP,
                     V_PERSON_ID UPEATE_BY,
                     ORDERNO
                FROM EVS_PARAM_OBJECT
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
    --力量项目定义
    INSERT INTO EVS_ITEM
      (SEQ,
       RESUME_SEQ,
       GROUP_NO,
       ITEM_CODE,
       ITEM_NAME,
       REMARK,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     GROUP_NO,
                     ITEM_CODE,
                     ITEM_NAME,
                     REMARK,
                     ACTIVITY,
                     SYSDATE     CREATE_DATE,
                     V_ADMIN_IP  CREATE_IP,
                     V_PERSON_ID CREATE_BY,
                     SYSDATE     UPDATE_DATE,
                     V_ADMIN_IP  UPEATE_IP,
                     V_PERSON_ID UPEATE_BY,
                     ORDERNO
                FROM EVS_ITEM
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  
    INSERT INTO EVS_ITEM_PARAM
      (SEQ,
       RESUME_SEQ,
       ITEM_CODE,
       EVS_GROUP,
       EVS_OCC_GROUP,
       REMARK,
       ITEM_SCORE,
       ACTIVITY,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ORDERNO)
      SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
        FROM (SELECT V_SEQ,
                     ITEM_CODE,
                     EVS_GROUP,
                     EVS_OCC_GROUP,
                     REMARK,
                     ITEM_SCORE,
                     ACTIVITY,
                     CREATE_DATE,
                     CREATED_IP,
                     CREATED_BY,
                     UPDATE_DATE,
                     UPDATED_IP,
                     UPDATED_BY,
                     ORDERNO
                FROM EVS_ITEM_PARAM
               WHERE RESUME_SEQ = V_COPY_OBJECT
               ORDER BY TO_NUMBER(SEQ)) EVS;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_RESUME_PROCESS.PR_PROCESS_EXECUTE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  PROCEDURE PR_INIT_PROBATION_EVS IS
    V_COPY_OBJECT    VARCHAR(20);
    V_SEQ            VARCHAR(20);
    V_EVS_OBJECT_SEQ VARCHAR(20);
    --定义评价对象游标
    CURSOR BATCH_EVS_OBJECT IS
      SELECT EVS.CPNY_ID,
             EVS.PERSON_ID,
             EVS.EMPID,
             EVS.LOCAL_NAME,
             EVS.DEPTNO,
             EVS.POST_GRADE_NO,
             EVS.MAIN_BUSINESS,
             EVS.EMP_TYPE_CODE,
             TO_CHAR(EVS.END_PROBATION_DATE, 'YYYY.MM.DD') END_PROBATION_DATE,
             TO_CHAR(DATE_STARTED, 'YYYY.MM.DD') DATE_STARTED
        FROM HR_EMPLOYEE EVS
       WHERE EVS.END_PROBATION_DATE BETWEEN SYSDATE AND SYSDATE + 12
         AND EVS.CPNY_ID = 'SST'
         AND EVS.EMP_OFFICE = '15119'
         AND EVS.PERSON_ID NOT IN
             (SELECT PERSON_ID
                FROM EVS_PROBATION_RESUME_INFO
               WHERE CPNY_ID = 'SST');
  BEGIN
  
    --循环添加考核对象
    FOR EVS_OBJECT_ROW IN BATCH_EVS_OBJECT LOOP
      --查询评价基本信息
      SELECT MAX(TO_NUMBER(SEQ))
        INTO V_COPY_OBJECT
        FROM EVS_PROBATION_RESUME_INFO EVS
       WHERE EVS.CPNY_ID = EVS_OBJECT_ROW.CPNY_ID
         AND EVS.ACTIVITY <> 0;
      --获取序列号
      SELECT EVS_RESUME_INFO_SEQ.NEXTVAL INTO V_SEQ FROM DUAL;
      SELECT EVS_PARAM_SEQ.NEXTVAL INTO V_EVS_OBJECT_SEQ FROM DUAL;
      --插入评价概要信息
      INSERT INTO EVS_PROBATION_RESUME_INFO
        (SEQ,
         EVS_TYPE,
         PERSON_ID,
         EMPID,
         LOCAL_NAME,
         DEPTNO,
         DEPTNAME,
         PROBATION_END_DATE,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         MAIN_BUSINESS,
         MAIN_BUSINESS_NAME,
         EMP_TYPE_CODE,
         EMP_TYPE_NAME,
         ACTIVITY,
         CREATE_DATE,
         UPDATE_DATE,
         CPNY_ID,
         EVS_OBJECT_SEQ,
         DATE_STARTED,
         CHIDAO,
         KUANGGONG,
         SHIJIA)
        (SELECT V_SEQ,
                'probation',
                EVS_OBJECT_ROW.PERSON_ID,
                EVS_OBJECT_ROW.EMPID,
                EVS_OBJECT_ROW.LOCAL_NAME,
                EVS_OBJECT_ROW.DEPTNO,
                GET_DEPT_NAME(EVS_OBJECT_ROW.DEPTNO, 'zh'),
                EVS_OBJECT_ROW.END_PROBATION_DATE,
                EVS_OBJECT_ROW.POST_GRADE_NO,
                GET_CODE_NAME(EVS_OBJECT_ROW.POST_GRADE_NO, 'zh'),
                EVS_OBJECT_ROW.MAIN_BUSINESS,
                GET_CODE_NAME(EVS_OBJECT_ROW.MAIN_BUSINESS, 'zh'),
                EVS_OBJECT_ROW.EMP_TYPE_CODE,
                GET_CODE_NAME(EVS_OBJECT_ROW.EMP_TYPE_CODE, 'zh'),
                1,
                SYSDATE,
                SYSDATE,
                EVS_OBJECT_ROW.CPNY_ID,
                V_EVS_OBJECT_SEQ,
                EVS_OBJECT_ROW.DATE_STARTED,
                CHIDAO + ZAOTUI,
                KUANGGONG,
                ROUND(SHIJIA / 8, 1)
           FROM (SELECT MAX(KUANGGONG) KUANGGONG,
                        MAX(SHIJIA) SHIJIA,
                        MAX(CHIDAO) CHIDAO,
                        MAX(ZAOTUI) ZAOTUI
                   FROM (SELECT AR.ITEM_NO,
                                NVL(DECODE(AR.ITEM_NO, '141443', COUNT(1)), 0) KUANGGONG,
                                NVL(DECODE(AR.ITEM_NO, '141442', COUNT(1)), 0) ZAOTUI,
                                NVL(DECODE(AR.ITEM_NO, '141441', COUNT(1)), 0) CHIDAO,
                                NVL(DECODE(AR.ITEM_NO,
                                           '141454',
                                           SUM(AR.QUANTITY)),
                                    0) SHIJIA
                           FROM AR_DETAIL_SST_APPLY AR
                          WHERE AR.PERSON_ID = EVS_OBJECT_ROW.PERSON_ID
                            AND REPLACE(AR.AR_DATE_STR, '/', '.') BETWEEN
                                EVS_OBJECT_ROW.DATE_STARTED AND
                                EVS_OBJECT_ROW.END_PROBATION_DATE
                          GROUP BY AR.ITEM_NO) DETAIL));
      --插入evs_object
      INSERT INTO EVS_OBJECT
        (SEQ,
         RESUME_SEQ,
         PERSON_ID,
         EMPID,
         LOCAL_NAME,
         DEPTNO,
         DEPTNAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         MAIN_BUSINESS,
         MAIN_BUSINESS_NAME,
         ACTIVITY,
         CREATE_DATE,
         UPDATE_DATE,
         ORDERNO,
         ORDERNO_DEPT,
         EVS_TYPE)
        SELECT V_EVS_OBJECT_SEQ,
               V_SEQ,
               PERSON_ID,
               EMPID,
               LOCAL_NAME,
               DEPTNO,
               GET_DEPT_NAME(DEPTNO, 'zh'),
               POST_GRADE_NO,
               GET_CODE_NAME(POST_GRADE_NO, 'zh'),
               MAIN_BUSINESS,
               GET_CODE_NAME(MAIN_BUSINESS, 'zh'),
               14015352,
               SYSDATE,
               SYSDATE,
               PKG_EVS_PROCESS.GET_CODE_ORDERNO(POST_GRADE_NO),
               (SELECT ORDER_NO
                  FROM HR_DEPARTMENT HRD
                 WHERE HRD.CPNY_ID = HR.CPNY_ID
                   AND HRD.DEPTNO = HR.DEPTNO),
               'probation'
          FROM HR_EMPLOYEE HR
         WHERE HR.PERSON_ID = EVS_OBJECT_ROW.PERSON_ID;
      --插入自己倒审批表  审批等级为0  保存本人考核信息用
      INSERT INTO EVS_AFFIRM
        (SEQ,
         RESUME_SEQ,
         EVS_OBJECT_SEQ,
         CONFIRM_FLAG,
         AFFIRM_FLAG,
         AFFIRM_LEVEL,
         AFFIRMOR_ID,
         CREATE_DATE,
         UPDATE_DATE,
         ACTIVITY,
         EMPID,
         LOCAL_NAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         DEPTNO,
         DEPTNAME)
      VALUES
        (EVS_PARAM_SEQ.NEXTVAL,
         V_SEQ,
         V_EVS_OBJECT_SEQ,
         0,
         0,
         0,
         EVS_OBJECT_ROW.PERSON_ID,
         SYSDATE,
         SYSDATE,
         1,
         EVS_OBJECT_ROW.EMPID,
         EVS_OBJECT_ROW.LOCAL_NAME,
         EVS_OBJECT_ROW.POST_GRADE_NO,
         GET_CODE_NAME(EVS_OBJECT_ROW.POST_GRADE_NO, 'zh'),
         EVS_OBJECT_ROW.DEPTNO,
         GET_DEPT_NAME(EVS_OBJECT_ROW.DEPTNO, 'zh'));
      --考核日程
      INSERT INTO EVS_SCHEDULE
        (SEQ,
         RESUME_SEQ,
         SCHEDULE_TYPE,
         NO,
         NAME,
         DEPTNO,
         DEPTNAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         EVS_OBJECT,
         EVS_STEP,
         START_DATE,
         END_DATE,
         ACTIVITY,
         CREATE_DATE,
         UPDATE_DATE,
         DEPT_TYPE)
        SELECT EVS_SCHEDULE_SEQ.NEXTVAL, EVS.*
          FROM (SELECT V_SEQ,
                       SCHEDULE_TYPE,
                       NO,
                       NAME,
                       DEPTNO,
                       DEPTNAME,
                       POST_GRADE_NO,
                       POST_GRADE_NAME,
                       EVS_OBJECT,
                       EVS_STEP,
                       START_DATE,
                       END_DATE,
                       ACTIVITY,
                       SYSDATE         CREATE_DATE,
                       SYSDATE         UPDATE_DATE,
                       DEPT_TYPE
                  FROM EVS_SCHEDULE
                 WHERE SCHEDULE_TYPE = 'CPNY'
                   AND RESUME_SEQ = V_COPY_OBJECT
                 ORDER BY TO_NUMBER(SEQ)) EVS;
      --等级定义
      INSERT INTO EVS_GRADE
        (SEQ,
         RESUME_SEQ,
         EVS_TYPE,
         EVS_GRADE,
         IS_INCLUDE,
         START_SCORE,
         END_SCORE,
         SCORE,
         REMARK,
         ACTIVITY,
         CREATE_DATE,
         UPDATE_DATE,
         ORDERNO,
         DISTRIBUTION_RATE)
        SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
          FROM (SELECT V_SEQ,
                       EVS_TYPE,
                       EVS_GRADE,
                       IS_INCLUDE,
                       START_SCORE,
                       END_SCORE,
                       SCORE,
                       REMARK,
                       ACTIVITY,
                       SYSDATE           CREATE_DATE,
                       SYSDATE           UPDATE_DATE,
                       ORDERNO,
                       DISTRIBUTION_RATE
                  FROM EVS_GRADE
                 WHERE RESUME_SEQ = V_COPY_OBJECT
                 ORDER BY TO_NUMBER(SEQ)) EVS;
    
      --力量项目定义
      INSERT INTO EVS_ITEM_PROBATION
        (SEQ,
         RESUME_SEQ,
         ITEM_CONTENT,
         ITEM_SCORE,
         ACTIVITY,
         CREATE_DATE,
         UPDATE_DATE)
        SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.*
          FROM (SELECT V_SEQ,
                       ITEM_CONTENT,
                       ITEM_SCORE,
                       ACTIVITY,
                       SYSDATE      CREATE_DATE,
                       SYSDATE      UPDATE_DATE
                  FROM EVS_ITEM_PROBATION
                 WHERE RESUME_SEQ = V_COPY_OBJECT
                 ORDER BY TO_NUMBER(SEQ)) EVS;
    
    END LOOP;
  
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  /************************
  生成考核对象及考核者
  *************************/
  PROCEDURE PR_CREATE_EVS_TARGET(V_SEQ       IN VARCHAR2,
                               V_PERSON_ID IN VARCHAR2,
                               V_ADMIN_IP  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) IS
  V_SQL          VARCHAR2(4000);
  V_SUB_SQL      VARCHAR2(4000);
  V_EVS_ACTIVITY VARCHAR2(20);
  V_DATE_STARTED VARCHAR2(20);

  -- 1. 定义评价对象游标 (Cursor đối tượng đánh giá)
  CURSOR BATCH_EVS_PARAM_OBJECT IS
    SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME
      FROM EVS_PARAM_OBJECT EVS, EVS_FORMULA FORMULA
     WHERE EVS.FORMULA = FORMULA.SEQ
       AND EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY <> 0;
       
  -- 2. 考核表类型游标 (Cursor loại bảng đánh giá)
  CURSOR BATCH_EVS_LIST_TYPE IS
    SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME
      FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
     WHERE EVS.FORMULA = FORMULA.SEQ
       AND EVS.PARAM_TYPE = 'LIST'
       AND EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = 1
     ORDER BY EVS.SEQ;
     
  -- 3. 考核群游标 (Cursor nhóm đánh giá)
  CURSOR BATCH_EVS_GROUP IS
    SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME, EVS.SEQ
      FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
     WHERE EVS.FORMULA = FORMULA.SEQ
       AND EVS.PARAM_TYPE = 'GROUP'
       AND EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = 1
     ORDER BY EVS.SEQ;
     
  -- 4. 考核职业群游标 (Cursor nhóm nghề nghiệp)
  CURSOR BATCH_EVS_OCC_GROUP IS
    SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME, EVS.SEQ
      FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
     WHERE EVS.FORMULA = FORMULA.SEQ
       AND EVS.PARAM_TYPE = 'FAMILY'
       AND EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = 1
     ORDER BY EVS.SEQ;
     
BEGIN
  V_RET := 'OK';
  
  -- Lấy trạng thái kỳ đánh giá
  SELECT ACTIVITY
    INTO V_EVS_ACTIVITY
    FROM EVS_RESUME_INFO EVS
   WHERE EVS.SEQ = V_SEQ;

  -- Thầy Thủy: Đã bỏ chặn điều kiện V_EVS_ACTIVITY <> 2 để cho phép chạy nhiều lần bổ sung người.
  
  -- Lấy ngày chuẩn (Standard Date)
  SELECT TO_CHAR(EVS.STANDARD_DATE, 'DD-MM-YYYY')
    INTO V_DATE_STARTED
    FROM EVS_RESUME_INFO EVS
   WHERE EVS.SEQ = V_SEQ;

  -- Thầy Thủy: Đã bỏ toàn bộ lệnh DELETE để không làm mất dữ liệu của những người đã được tạo trước đó.

  -- =====================================================================
  -- INSERT BẢNG CHÍNH (EVS_OBJECT) - CHỈ INSERT NGƯỜI CHƯA TỒN TẠI
  -- =====================================================================
  V_SQL := 'INSERT INTO EVS_OBJECT
                (SEQ, RESUME_SEQ, PERSON_ID, EMPID, LOCAL_NAME, DEPTNO, DEPTNAME,
                 POST_GRADE_NO, POST_GRADE_NAME, MAIN_BUSINESS, MAIN_BUSINESS_NAME,
                 OBJECT_TYPE, OBJECT_TYPE_NAME, DATE_STARTED, ACTIVITY, CREATE_DATE,
                 CREATED_IP, CREATED_BY, UPDATE_DATE, UPDATED_IP, UPDATED_BY,
                 ORDERNO, ORDERNO_DEPT)
              SELECT EVS_PARAM_SEQ.NEXTVAL,''' || V_SEQ || ''',
                     PERSON_ID, EMPID, LOCAL_NAME, DEPTNO, GET_DEPT_NAME(DEPTNO,''vi''),
                     POST_GRADE_NO, GET_CODE_NAME(POST_GRADE_NO,''vi''),
                     MAIN_BUSINESS, GET_CODE_NAME(MAIN_BUSINESS,''vi''),
                     :OBJECT_TYPE, :OBJECT_TYPE_NAME, DATE_STARTED, 14015352,
                     SYSDATE,''' || V_ADMIN_IP || ''',''' || V_PERSON_ID || ''',
                     SYSDATE,''' || V_ADMIN_IP || ''',''' || V_PERSON_ID || ''',
                     PKG_EVS_PROCESS.GET_CODE_ORDERNO(POST_GRADE_NO),
                     (SELECT ORDER_NO FROM HR_DEPARTMENT HRD WHERE HRD.CPNY_ID = HR.CPNY_ID AND HRD.DEPTNO = HR.DEPTNO)
                FROM HR_EMPLOYEE HR
               WHERE HR.CPNY_ID = ''' || V_CPNY_ID || '''
                 AND HR.DATE_STARTED <= TO_DATE(''' || V_DATE_STARTED || ''',''DD-MM-YYYY'')
                 AND NOT EXISTS (SELECT 1 FROM EVS_OBJECT EO WHERE EO.RESUME_SEQ = ''' || V_SEQ || ''' AND EO.PERSON_ID = HR.PERSON_ID)
                 AND ';

  FOR EVS_PARAM_OBJECT_ROW IN BATCH_EVS_PARAM_OBJECT LOOP
    V_SUB_SQL := REPLACE(EVS_PARAM_OBJECT_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
    EXECUTE IMMEDIATE V_SQL || V_SUB_SQL
      USING EVS_PARAM_OBJECT_ROW.CODE_NO, EVS_PARAM_OBJECT_ROW.CODE_NAME;
  END LOOP;

  -- =====================================================================
  -- INSERT BẢNG BACKUP (EVS_OBJECT_BAK) - CHỈ INSERT NGƯỜI CHƯA TỒN TẠI
  -- =====================================================================
  V_SQL := 'INSERT INTO EVS_OBJECT_BAK
                (SEQ, RESUME_SEQ, PERSON_ID, EMPID, LOCAL_NAME, DEPTNO, DEPTNAME,
                 POST_GRADE_NO, POST_GRADE_NAME, MAIN_BUSINESS, MAIN_BUSINESS_NAME,
                 OBJECT_TYPE, OBJECT_TYPE_NAME, DATE_STARTED, ACTIVITY, CREATE_DATE,
                 CREATED_IP, CREATED_BY, UPDATE_DATE, UPDATED_IP, UPDATED_BY,
                 ORDERNO, ORDERNO_DEPT)
              SELECT EVS_PARAM_SEQ.NEXTVAL,''' || V_SEQ || ''',
                     PERSON_ID, EMPID, LOCAL_NAME, DEPTNO, GET_DEPT_NAME(DEPTNO,''vi''),
                     POST_GRADE_NO, GET_CODE_NAME(POST_GRADE_NO,''vi''),
                     MAIN_BUSINESS, GET_CODE_NAME(MAIN_BUSINESS,''vi''),
                     :OBJECT_TYPE, :OBJECT_TYPE_NAME, DATE_STARTED, 14015352,
                     SYSDATE,''' || V_ADMIN_IP || ''',''' || V_PERSON_ID || ''',
                     SYSDATE,''' || V_ADMIN_IP || ''',''' || V_PERSON_ID || ''',
                     PKG_EVS_PROCESS.GET_CODE_ORDERNO(POST_GRADE_NO),
                     (SELECT ORDER_NO FROM HR_DEPARTMENT HRD WHERE HRD.CPNY_ID = HR.CPNY_ID AND HRD.DEPTNO = HR.DEPTNO)
                FROM HR_EMPLOYEE HR
               WHERE HR.CPNY_ID = ''' || V_CPNY_ID || '''
                 AND HR.DATE_STARTED <= TO_DATE(''' || V_DATE_STARTED || ''',''DD-MM-YYYY'')
                 AND NOT EXISTS (SELECT 1 FROM EVS_OBJECT_BAK EOB WHERE EOB.RESUME_SEQ = ''' || V_SEQ || ''' AND EOB.PERSON_ID = HR.PERSON_ID)
                 AND ';

  FOR EVS_PARAM_OBJECT_ROW IN BATCH_EVS_PARAM_OBJECT LOOP
    V_SUB_SQL := REPLACE(EVS_PARAM_OBJECT_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
    EXECUTE IMMEDIATE V_SQL || V_SUB_SQL
      USING EVS_PARAM_OBJECT_ROW.CODE_NO, EVS_PARAM_OBJECT_ROW.CODE_NAME;
  END LOOP;

  -- =====================================================================
  -- UPDATE THÔNG TIN PHÂN LOẠI CHO NHÂN VIÊN
  -- =====================================================================
  
  -- 更新对象所属考核表 (Cập nhật loại bảng đánh giá)
  FOR EVS_LIST_TYPE_ROW IN BATCH_EVS_LIST_TYPE LOOP
    V_SUB_SQL := REPLACE(EVS_LIST_TYPE_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
    EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                         LIST_TYPE = ''' || EVS_LIST_TYPE_ROW.CODE_NO || ''',
                         LIST_TYPE_NAME = ''' || EVS_LIST_TYPE_ROW.CODE_NAME || '''
                        WHERE PERSON_ID IN (
                          SELECT PERSON_ID FROM HR_EMPLOYEE HR WHERE ' || V_SUB_SQL || '
                        ) AND RESUME_SEQ = ''' || V_SEQ || ''' ';
  END LOOP;
  
  -- 更新对象所属考核群 (Cập nhật nhóm đánh giá)
  FOR EVS_GROUP_ROW IN BATCH_EVS_GROUP LOOP
    V_SUB_SQL := REPLACE(EVS_GROUP_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
    EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                         EVS_GROUP = ''' || EVS_GROUP_ROW.CODE_NO || ''',
                         EVS_GROUP_NAME = ''' || EVS_GROUP_ROW.CODE_NAME || '''
                        WHERE PERSON_ID IN (
                          SELECT PERSON_ID FROM HR_EMPLOYEE HR WHERE ' || V_SUB_SQL || '
                        ) AND RESUME_SEQ = ''' || V_SEQ || ''' ';
  END LOOP;
  
  -- 更新对象所属考核职业群 (Cập nhật nhóm nghề nghiệp)
  FOR EVS_OCC_GROUP_ROW IN BATCH_EVS_OCC_GROUP LOOP
    V_SUB_SQL := REPLACE(EVS_OCC_GROUP_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
    EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                         EVS_OCC_GROUP = ''' || EVS_OCC_GROUP_ROW.CODE_NO || ''',
                         EVS_OCC_GROUP_NAME = ''' || EVS_OCC_GROUP_ROW.CODE_NAME || '''
                        WHERE PERSON_ID IN (
                          SELECT PERSON_ID FROM HR_EMPLOYEE HR WHERE ' || V_SUB_SQL || '
                        ) AND RESUME_SEQ = ''' || V_SEQ || ''' ';
  END LOOP;
  
  -- 更新考核对象考核类型信息 (Cập nhật loại đánh giá, năm, tháng)
  UPDATE EVS_OBJECT EVS
     SET (EVS.EVS_TYPE, EVS.EVS_YEAR, EVS.EVS_MONTH, EVS.EVS_CYCLE) =
         (SELECT RESUME.EVS_TYPE, RESUME.EVS_YEAR, RESUME.EVS_MONTH, RESUME.EVS_CYCLE
            FROM EVS_RESUME_INFO RESUME
           WHERE RESUME.SEQ = EVS.RESUME_SEQ)
   WHERE RESUME_SEQ = V_SEQ;

  -- =====================================================================
  -- INSERT WORKFLOW ĐÁNH GIÁ (EVS_AFFIRM) - CHẶN INSERT TRÙNG
  -- =====================================================================
  
  -- 1. Insert Tự đánh giá (Level 0)
  INSERT INTO EVS_AFFIRM
    (SEQ, RESUME_SEQ, EVS_OBJECT_SEQ, CONFIRM_FLAG, AFFIRM_FLAG, AFFIRM_LEVEL,
     AFFIRMOR_ID, CREATE_DATE, CREATED_BY, CREATED_IP, UPDATE_DATE, UPDATED_BY,
     UPDATED_IP, ACTIVITY, EMPID, LOCAL_NAME, POST_GRADE_NO, POST_GRADE_NAME,
     DEPTNO, DEPTNAME)
    SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.RESUME_SEQ, EVS.SEQ, 0, 0, 0,
           EVS.PERSON_ID, SYSDATE, V_ADMIN_IP, V_PERSON_ID, SYSDATE,
           V_ADMIN_IP, V_PERSON_ID, 1, EVS.EMPID, EVS.LOCAL_NAME,
           EVS.POST_GRADE_NO, EVS.POST_GRADE_NAME, EVS.DEPTNO, EVS.DEPTNAME
      FROM EVS_OBJECT EVS
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND NOT EXISTS (SELECT 1 FROM EVS_AFFIRM EA WHERE EA.RESUME_SEQ = EVS.RESUME_SEQ AND EA.EVS_OBJECT_SEQ = EVS.SEQ AND EA.AFFIRM_LEVEL = 0);

  -- 2. Insert Người đánh giá (Cấp quản lý)
  INSERT INTO EVS_AFFIRM
    (SEQ, RESUME_SEQ, EVS_OBJECT_SEQ, CONFIRM_FLAG, AFFIRM_FLAG, AFFIRM_LEVEL,
     AFFIRMOR_ID, CREATE_DATE, CREATED_BY, CREATED_IP, UPDATE_DATE, UPDATED_BY,
     UPDATED_IP, ACTIVITY)
    SELECT EVS_PARAM_SEQ.NEXTVAL, EVS.RESUME_SEQ, EVS.SEQ, 0, 0,
           DECODE(AFF.EVS_STEP, '14015061', 1, '14015062', 2, '14015063', 3, '14015064', 4),
           GET_MANAGER_ID(V_CPNY_ID, DEPTNO, AFF.RULE_ID),
           SYSDATE, V_ADMIN_IP, V_PERSON_ID, SYSDATE, V_ADMIN_IP, V_PERSON_ID, 1
      FROM EVS_OBJECT EVS, EVS_AFFIRM_RULE AFF
     WHERE EVS.RESUME_SEQ = AFF.RESUME_SEQ
       AND EVS.EVS_GROUP = AFF.EVS_GROUP
       AND EVS.RESUME_SEQ = V_SEQ
       AND AFF.ACTIVITY <> 2
       AND GET_MANAGER_ID(V_CPNY_ID, EVS.DEPTNO, AFF.RULE_ID) IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM EVS_AFFIRM EA 
            WHERE EA.RESUME_SEQ = EVS.RESUME_SEQ 
              AND EA.EVS_OBJECT_SEQ = EVS.SEQ 
              AND EA.AFFIRM_LEVEL = DECODE(AFF.EVS_STEP, '14015061', 1, '14015062', 2, '14015063', 3, '14015064', 4)
       );

  -- Cập nhật thông tin cơ bản của Người đánh giá
  UPDATE EVS_AFFIRM AFFIRM
     SET (AFFIRM.EMPID, AFFIRM.LOCAL_NAME, AFFIRM.POST_GRADE_NO,
          AFFIRM.POST_GRADE_NAME, AFFIRM.DEPTNO, AFFIRM.DEPTNAME) =
         (SELECT EMPID, LOCAL_NAME, POST_GRADE_NO, GET_CODE_NAME(POST_GRADE_NO, 'vi'),
                 DEPTNO, GET_DEPT_NAME(DEPTNO, 'vi')
            FROM HR_EMPLOYEE HR
           WHERE HR.PERSON_ID = AFFIRM.AFFIRMOR_ID)
   WHERE AFFIRM.RESUME_SEQ = V_SEQ
     AND AFFIRM.AFFIRM_LEVEL <> 0;

EXCEPTION
  WHEN OTHERS THEN
    V_RET := SQLCODE || '--ERROR: PKG_EVS_PROCESS.PR_CREATE_EVS_TARGET -- ' || SQLERRM;
    ROLLBACK;
END;

  /************************
  新增考核对象
  *************************/
  procedure PR_ADD_EVS_OBJECT(V_SEQ       IN VARCHAR2,
                              V_OBJECT_ID IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_CPNY_ID   IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2) IS
    V_SQL          VARCHAR(4000);
    V_SUB_SQL      VARCHAR(4000);
    V_EVS_ACTIVITY VARCHAR(20);
    V_DATE_STARTED VARCHAR(20);
    PER_DATE_STARTED VARCHAR(20);
  
    --定义评价对象游标
    CURSOR BATCH_EVS_PARAM_OBJECT IS
      SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME
        FROM EVS_PARAM_OBJECT EVS, EVS_FORMULA FORMULA
       WHERE EVS.FORMULA = FORMULA.SEQ
         AND EVS.RESUME_SEQ = V_SEQ
         AND EVS.ACTIVITY <> 0;
    --考核表类型游标
    CURSOR BATCH_EVS_LIST_TYPE IS
      SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME
        FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
       WHERE EVS.FORMULA = FORMULA.SEQ
         AND EVS.PARAM_TYPE = 'LIST'
         AND EVS.RESUME_SEQ = V_SEQ
         AND EVS.ACTIVITY = 1
       ORDER BY EVS.SEQ;
    --考核群游标
    CURSOR BATCH_EVS_GROUP IS
      SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME, EVS.SEQ
        FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
       WHERE EVS.FORMULA = FORMULA.SEQ
         AND EVS.PARAM_TYPE = 'GROUP'
         AND EVS.RESUME_SEQ = V_SEQ
         AND EVS.ACTIVITY = 1
       ORDER BY EVS.SEQ;
    --考核职业群游标
    CURSOR BATCH_EVS_OCC_GROUP IS
      SELECT FORMULA.FORMULA, EVS.CODE_NO, EVS.CODE_NAME, EVS.SEQ
        FROM EVS_PARAM EVS, EVS_FORMULA FORMULA
       WHERE EVS.FORMULA = FORMULA.SEQ
         AND EVS.PARAM_TYPE = 'FAMILY'
         AND EVS.RESUME_SEQ = V_SEQ
         AND EVS.ACTIVITY = 1
       ORDER BY EVS.SEQ;
  BEGIN
    V_RET := 'OK';
    SELECT COUNT(1)
      INTO V_EVS_ACTIVITY
      FROM EVS_OBJECT EVS
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.PERSON_ID = V_OBJECT_ID;
  
    IF V_EVS_ACTIVITY > 0 THEN
    --此人已是考核者，无需重复添加
      V_RET := 'Đây là người đánh giá, không cần thêm lại';
      RETURN;
    END IF;
  
    --获取基准日期
    SELECT EVS.STANDARD_DATE
      INTO V_DATE_STARTED
      FROM EVS_RESUME_INFO EVS
     WHERE EVS.SEQ = V_SEQ;
     
  
    FOR EVS_PARAM_OBJECT_ROW IN BATCH_EVS_PARAM_OBJECT LOOP
      V_SUB_SQL := REPLACE(EVS_PARAM_OBJECT_ROW.FORMULA,
                           '$D_DATE',
                           V_DATE_STARTED);
      EXECUTE IMMEDIATE 'INSERT INTO EVS_OBJECT
                  (SEQ,
                   RESUME_SEQ,
                   PERSON_ID,
                   EMPID,
                   LOCAL_NAME,
                   DEPTNO,
                   DEPTNAME,
                   POST_GRADE_NO,
                   POST_GRADE_NAME,
                   MAIN_BUSINESS,
                   MAIN_BUSINESS_NAME,
                   OBJECT_TYPE,
                   OBJECT_TYPE_NAME,
                   DATE_STARTED,
                   ACTIVITY,
                   CREATE_DATE,
                   CREATED_IP,
                   CREATED_BY,
                   UPDATE_DATE,
                   UPDATED_IP,
                   UPDATED_BY,
                   ORDERNO,
                   ORDERNO_DEPT)
                SELECT EVS_PARAM_SEQ.NEXTVAL,''' || V_SEQ || ''',
                       PERSON_ID,
                       EMPID,
                       LOCAL_NAME,
                       DEPTNO,
                       GET_DEPT_NAME(DEPTNO,''vi''),
                       POST_GRADE_NO,
                       GET_CODE_NAME(POST_GRADE_NO,''vi''),
                       MAIN_BUSINESS,
                       GET_CODE_NAME(MAIN_BUSINESS,''vi''),
                       ''' || EVS_PARAM_OBJECT_ROW.CODE_NO || ''',
                       ''' || EVS_PARAM_OBJECT_ROW.CODE_NAME || ''',
                       DATE_STARTED,
                       14015352,
                       SYSDATE,''' || V_ADMIN_IP || ''',''' ||
             V_PERSON_ID || ''',
                       SYSDATE,''' || V_ADMIN_IP || ''',''' ||
             V_PERSON_ID || ''',
                       PKG_EVS_PROCESS.GET_CODE_ORDERNO(POST_GRADE_NO),
                       (SELECT MAX(ORDER_NO) FROM HR_DEPARTMENT HRD WHERE HRD.CPNY_ID = HR.CPNY_ID AND HRD.DEPTNO = HR.DEPTNO)
                  FROM HR_EMPLOYEE HR
                 WHERE ' || V_SUB_SQL || '
                  AND HR.PERSON_ID = ''' || V_OBJECT_ID || '''';
    END LOOP;
  
    --更新对象所属考核表
    FOR EVS_LIST_TYPE_ROW IN BATCH_EVS_LIST_TYPE LOOP
      V_SUB_SQL := REPLACE(EVS_LIST_TYPE_ROW.FORMULA,
                           '$D_DATE',
                           V_DATE_STARTED);
      EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                     LIST_TYPE = ''' ||
                        EVS_LIST_TYPE_ROW.CODE_NO || ''',
                     LIST_TYPE_NAME = ''' ||
                        EVS_LIST_TYPE_ROW.CODE_NAME || '''
              WHERE PERSON_ID IN (
                SELECT PERSON_ID
                  FROM HR_EMPLOYEE HR
                 WHERE ' || V_SUB_SQL || '
                   AND HR.PERSON_ID = ''' ||
                        V_OBJECT_ID || '''
              ) AND RESUME_SEQ = ''' || V_SEQ ||
                        ''' ';
    END LOOP;
    --更新对象所属考核群
    FOR EVS_GROUP_ROW IN BATCH_EVS_GROUP LOOP
      V_SUB_SQL := REPLACE(EVS_GROUP_ROW.FORMULA, '$D_DATE', V_DATE_STARTED);
      EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                     EVS_GROUP = ''' ||
                        EVS_GROUP_ROW.CODE_NO || ''',
                     EVS_GROUP_NAME = ''' ||
                        EVS_GROUP_ROW.CODE_NAME || '''
              WHERE PERSON_ID IN (
                SELECT PERSON_ID
                  FROM HR_EMPLOYEE HR
                 WHERE ' || V_SUB_SQL || '
                   AND HR.PERSON_ID = ''' ||
                        V_OBJECT_ID || '''
              ) AND RESUME_SEQ = ''' || V_SEQ ||
                        ''' ';
    END LOOP;
    --更新对象所属考核职业群
    FOR EVS_OCC_GROUP_ROW IN BATCH_EVS_OCC_GROUP LOOP
      V_SUB_SQL := REPLACE(EVS_OCC_GROUP_ROW.FORMULA,
                           '$D_DATE',
                           V_DATE_STARTED);
      EXECUTE IMMEDIATE 'UPDATE EVS_OBJECT SET
                     EVS_OCC_GROUP = ''' ||
                        EVS_OCC_GROUP_ROW.CODE_NO || ''',
                     EVS_OCC_GROUP_NAME = ''' ||
                        EVS_OCC_GROUP_ROW.CODE_NAME || '''
              WHERE PERSON_ID IN (
                SELECT PERSON_ID
                  FROM HR_EMPLOYEE HR
                 WHERE ' || V_SUB_SQL || '
                   AND HR.PERSON_ID = ''' ||
                        V_OBJECT_ID || '''
              ) AND RESUME_SEQ = ''' || V_SEQ ||
                        ''' ';
    END LOOP;
    
    --更新考核对象考核类型信息
  UPDATE EVS_OBJECT EVS
       SET (EVS.EVS_TYPE, EVS.EVS_YEAR, EVS.EVS_MONTH, EVS.EVS_CYCLE) =
           (SELECT RESUME.EVS_TYPE,
                   RESUME.EVS_YEAR,
                   RESUME.EVS_MONTH,
                   RESUME.EVS_CYCLE
              FROM EVS_RESUME_INFO RESUME
             WHERE RESUME.SEQ = EVS.RESUME_SEQ)
     WHERE RESUME_SEQ = V_SEQ;
  
    --插入自己倒审批表  审批等级为0  保存本人考核信息用
    INSERT INTO EVS_AFFIRM
      (SEQ,
       RESUME_SEQ,
       EVS_OBJECT_SEQ,
       CONFIRM_FLAG,
       AFFIRM_FLAG,
       AFFIRM_LEVEL,
       AFFIRMOR_ID,
       CREATE_DATE,
       CREATED_BY,
       CREATED_IP,
       UPDATE_DATE,
       UPDATED_BY,
       UPDATED_IP,
       ACTIVITY,
       EMPID,
       LOCAL_NAME,
       POST_GRADE_NO,
       POST_GRADE_NAME,
       DEPTNO,
       DEPTNAME)
      SELECT EVS_PARAM_SEQ.NEXTVAL,
             EVS.RESUME_SEQ,
             EVS.SEQ,
             0,
             0,
             0,
             EVS.PERSON_ID,
             SYSDATE,
             V_ADMIN_IP,
             V_PERSON_ID,
             SYSDATE,
             V_ADMIN_IP,
             V_PERSON_ID,
             1,
             EVS.EMPID,
             EVS.LOCAL_NAME,
             EVS.POST_GRADE_NO,
             EVS.POST_GRADE_NAME,
             EVS.DEPTNO,
             EVS.DEPTNAME
        FROM EVS_OBJECT EVS
       WHERE EVS.RESUME_SEQ = V_SEQ
         AND EVS.PERSON_ID = V_OBJECT_ID;
    --生成考勤
    IF V_CPNY_ID = 'HTSV' THEN
      PR_CREATE_AR_DETAIL(V_SEQ, V_PERSON_ID, V_ADMIN_IP, V_RET);
    END IF;
  
    SELECT EVS.SEQ
      INTO V_RET
      FROM EVS_OBJECT EVS
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.PERSON_ID = V_OBJECT_ID;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_EVS_PROCESS.PR_ADD_EVS_OBJECT -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  开始考核
  *************************/
  PROCEDURE PR_EVS_START(V_SEQ       IN VARCHAR2,
                         V_PERSON_ID IN VARCHAR2,
                         V_ADMIN_IP  IN VARCHAR2,
                         V_CPNY_ID   IN VARCHAR2,
                         V_RET       IN OUT VARCHAR2) IS
    V_EVS_ACTIVITY VARCHAR2(20);
  BEGIN
    V_RET := 'OK';
  
    SELECT ACTIVITY
      INTO V_EVS_ACTIVITY
      FROM EVS_RESUME_INFO EVS
     WHERE EVS.SEQ = V_SEQ;
  
    IF V_EVS_ACTIVITY <> 2 THEN
    --更新 已开始的评级的评价人状态  
    UPDATE EVS_OBJECT EVS
       SET EVS.ACTIVITY   =
           (SELECT EP.START_STEP
              FROM EVS_PARAM EP
             WHERE EVS.LIST_TYPE = EP.CODE_NO
               AND EP.PARAM_TYPE = 'LIST'
               AND EP.RESUME_SEQ = V_SEQ),
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_IP  = V_ADMIN_IP,
           EVS.UPDATED_BY  = V_PERSON_ID
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = '14015352';
       
    --考核已经开始，无需重复操作
      V_RET := 'Đánh giá này đã thực hiện, không thể thực hiện lại, chỉ thay đôi trạng thái nhân viên chưa đánh giá';
      RETURN;
    END IF;
  
    --更新概要状态
    UPDATE EVS_RESUME_INFO SET ACTIVITY = 3 WHERE SEQ = V_SEQ;
    --更新考核对象状态
    UPDATE EVS_OBJECT EVS
       SET EVS.ACTIVITY   =
           (SELECT EP.START_STEP
              FROM EVS_PARAM EP
             WHERE EVS.LIST_TYPE = EP.CODE_NO
               AND EP.PARAM_TYPE = 'LIST'
               AND EP.RESUME_SEQ = V_SEQ),
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_IP  = V_ADMIN_IP,
           EVS.UPDATED_BY  = V_PERSON_ID
     WHERE EVS.RESUME_SEQ = V_SEQ;
  
    UPDATE EVS_OBJECT EVS
       SET EVS.ACTIVITY    = '14015358',
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_IP  = V_ADMIN_IP,
           EVS.UPDATED_BY  = V_PERSON_ID
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = '14015357'
       AND IS_HAS_NEXT('', EVS.SEQ, 1, 'IS_EMPTY') = 0;
  
    UPDATE EVS_OBJECT EVS
       SET EVS.ACTIVITY    = '14015359',
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_IP  = V_ADMIN_IP,
           EVS.UPDATED_BY  = V_PERSON_ID
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.ACTIVITY = '14015358'
       AND IS_HAS_NEXT('', EVS.SEQ, 2, 'IS_EMPTY') = 0;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_EVS_PROCESS.PR_EVS_START -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  结束考核
  *************************/
  PROCEDURE PR_EVS_END(V_SEQ       IN VARCHAR2,
                       V_PERSON_ID IN VARCHAR2,
                       V_ADMIN_IP  IN VARCHAR2,
                       V_CPNY_ID   IN VARCHAR2,
                       V_RET       IN OUT VARCHAR2) IS
    V_CNT NUMBER := 0;
  BEGIN
    V_RET := 'OK';
    SELECT COUNT(1)
      INTO V_CNT
      FROM EVS_OBJECT EVS
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.FINAL_GRADE IS NULL;
    IF V_CNT > 0 THEN
    --因全部评价没有结束，所以不能结束评价
      V_RET := 'Toàn bộ đánh giá chưa kết thúc, nên chưa thế kết thúc đánh giá';
    ELSE
      --更新概要状态
      UPDATE EVS_RESUME_INFO SET ACTIVITY = 4 WHERE SEQ = V_SEQ;
      --更新为结束状态
      UPDATE EVS_OBJECT EVS
         SET EVS.ACTIVITY = '14015361'
       WHERE EVS.RESUME_SEQ = V_SEQ;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_EVS_PROCESS.PR_EVS_START -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  确定等级反映
  *************************/
  PROCEDURE PR_CONFIRM_FINAL_GRADE(V_SEQ       IN VARCHAR2,
                                   V_PERSON_ID IN VARCHAR2,
                                   V_ADMIN_IP  IN VARCHAR2,
                                   V_CPNY_ID   IN VARCHAR2,
                                   V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --更新考核对象状态
    UPDATE EVS_OBJECT EVS
       SET EVS.FINAL_GRADE =
           (SELECT EVS_GRADE
              FROM (SELECT AFFIRM.EVS_OBJECT_SEQ,
                           AFFIRM.EVS_GRADE,
                           ROW_NUMBER() OVER(PARTITION BY AFFIRM.EVS_OBJECT_SEQ ORDER BY AFFIRM.AFFIRM_LEVEL DESC) CN
                      FROM EVS_AFFIRM AFFIRM
                     WHERE RESUME_SEQ = V_SEQ
                       AND AFFIRM.EVS_GRADE IS NOT NULL)
             WHERE CN = 1
               AND EVS_OBJECT_SEQ = EVS.SEQ)
     WHERE EVS.RESUME_SEQ = V_SEQ;
    --AND EVS.FINAL_GRADE IS NULL;
    --AND EVS.ACTIVITY = '14015363';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_EVS_PROCESS.PR_CONFIRM_FINAL_GRADE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  复制之前最后一次评价等级
  *************************/
  PROCEDURE PR_COPY_EVS_GRADE(V_SEQ       IN VARCHAR2,
                              V_PERSON_ID IN VARCHAR2,
                              V_ADMIN_IP  IN VARCHAR2,
                              V_EVS_STEP  IN VARCHAR2,
                              V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --更新考核对象状态
    UPDATE EVS_AFFIRM EVS
       SET (EVS.EVS_GRADE, EVS.EVS_POINT, EVS.ACTIVITY) =
           (SELECT EVS_GRADE, EVS_POINT, 1
              FROM (SELECT AFFIRM.EVS_OBJECT_SEQ,
                           AFFIRM.EVS_GRADE,
                           AFFIRM.EVS_POINT,
                           ROW_NUMBER() OVER(PARTITION BY AFFIRM.EVS_OBJECT_SEQ ORDER BY AFFIRM.AFFIRM_LEVEL DESC) CN
                      FROM EVS_AFFIRM AFFIRM
                     WHERE RESUME_SEQ = V_SEQ
                       AND AFFIRM_LEVEL <
                           (SELECT AFFIRM_LEVEL
                              FROM EVS_ACTIVITY_MAPPING
                             WHERE EVS_STEP = V_EVS_STEP))
             WHERE CN = 1
               AND EVS_OBJECT_SEQ = EVS.EVS_OBJECT_SEQ)
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.AFFIRMOR_ID = V_PERSON_ID
       AND EVS.AFFIRM_LEVEL =
           (SELECT AFFIRM_LEVEL
              FROM EVS_ACTIVITY_MAPPING
             WHERE EVS_STEP = V_EVS_STEP)
       AND EVS.EVS_OBJECT_SEQ IN
           (SELECT SEQ
              FROM EVS_OBJECT OBJECT
             WHERE OBJECT.RESUME_SEQ = V_SEQ
               AND OBJECT.ACTIVITY =
                   (SELECT ACTIVITY
                      FROM EVS_ACTIVITY_MAPPING
                     WHERE EVS_STEP = V_EVS_STEP));
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_EVS_PROCESS.PR_COPY_EVS_GRADE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  考勤数据生成
  *************************/
  PROCEDURE PR_CREATE_AR_DETAIL(V_SEQ       IN VARCHAR2,
                                V_PERSON_ID IN VARCHAR2,
                                V_ADMIN_IP  IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --先删除
    DELETE FROM EVS_AR_DETAIL WHERE RESUME_SEQ = V_SEQ;
    --生成考勤数据
    INSERT INTO EVS_AR_DETAIL
      (SEQ,
       RESUME_SEQ,
       EVS_OBJECT_SEQ,
       PERSON_ID,
       EMPID,
       LOCAL_NAME,
       CREATE_DATE,
       CREATED_IP,
       CREATED_BY,
       UPDATE_DATE,
       UPDATED_IP,
       UPDATED_BY,
       ACTIVITY,
       KUANGGONG,
       BINGJIA,
       CHANJIA,
       TINGGONG,
       HUNSANG,
       NIANJIA,
       CHIDAO,
       ZAOTUI)
      SELECT EVS_PARAM_SEQ.NEXTVAL,
             RESUME_SEQ,
             SEQ,
             PERSON_ID,
             EMPID,
             LOCAL_NAME,
             SYSDATE,
             V_ADMIN_IP,
             V_PERSON_ID,
             SYSDATE,
             V_ADMIN_IP,
             V_PERSON_ID,
             1,
             KUANGGONG,
             ROUND(BINGJIA / 8, 1),
             ROUND(CHANJIA / 8, 1),
             ROUND(TINGGONG / 8, 1),
             ROUND(HUNSANGJIA / 8, 1),
             ROUND(NIANJIA / 8, 1),
             CHIDAO,
             ZAOTUI
        FROM (SELECT RESUME_SEQ,
                     SEQ,
                     PERSON_ID,
                     EMPID,
                     LOCAL_NAME,
                     MAX(KUANGGONG) KUANGGONG,
                     MAX(BINGJIA) BINGJIA,
                     MAX(CHANJIA) CHANJIA,
                     MAX(TINGGONG) TINGGONG,
                     MAX(HUNSANGJIA) HUNSANGJIA,
                     MAX(NIANJIA) NIANJIA,
                     MAX(CHIDAO) CHIDAO,
                     MAX(ZAOTUI) ZAOTUI
                FROM (SELECT EVS.SEQ,
                             EVS.RESUME_SEQ,
                             EVS.PERSON_ID,
                             EVS.EMPID,
                             EVS.LOCAL_NAME,
                             NVL(DECODE(AR.ITEM_NO, '141443', COUNT(1)), 0) KUANGGONG,
                             NVL(DECODE(AR.ITEM_NO, '141442', COUNT(1)), 0) ZAOTUI,
                             NVL(DECODE(AR.ITEM_NO, '141441', COUNT(1)), 0) CHIDAO,
                             
                             NVL(DECODE(AR.ITEM_NO,
                                        '141464',
                                        SUM(AR.QUANTITY)),
                                 0) + NVL(DECODE(AR.ITEM_NO,
                                                 '141454',
                                                 SUM(AR.QUANTITY)),
                                          0) + NVL(DECODE(AR.ITEM_NO,
                                                          '14013784',
                                                          SUM(AR.QUANTITY)),
                                                   0) BINGJIA,
                             
                             NVL(DECODE(AR.ITEM_NO,
                                        '141461',
                                        SUM(AR.QUANTITY)),
                                 0) + NVL(DECODE(AR.ITEM_NO,
                                                 '141463',
                                                 SUM(AR.QUANTITY)),
                                          0) + NVL(DECODE(AR.ITEM_NO,
                                                          '141462',
                                                          SUM(AR.QUANTITY)),
                                                   0) +
                             NVL(DECODE(AR.ITEM_NO,
                                        '14013787',
                                        SUM(AR.QUANTITY)),
                                 0) + NVL(DECODE(AR.ITEM_NO,
                                                 '14013788',
                                                 SUM(AR.QUANTITY)),
                                          0) CHANJIA,
                             
                             NVL(DECODE(AR.ITEM_NO,
                                        '14013790',
                                        SUM(AR.QUANTITY)),
                                 0) TINGGONG,
                             
                             NVL(DECODE(AR.ITEM_NO,
                                        '141458',
                                        SUM(AR.QUANTITY)),
                                 0) + NVL(DECODE(AR.ITEM_NO,
                                                 '141459',
                                                 SUM(AR.QUANTITY)),
                                          0) HUNSANGJIA,
                             
                             NVL(DECODE(AR.ITEM_NO,
                                        '141456',
                                        SUM(AR.QUANTITY)),
                                 0) NIANJIA
                      
                        FROM AR_DETAIL_TSTO_APPLY AR,
                             EVS_OBJECT           EVS,
                             EVS_RESUME_INFO      RESUME
                       WHERE AR.PERSON_ID = EVS.PERSON_ID
                         AND EVS.RESUME_SEQ = RESUME.SEQ
                         AND RESUME.SEQ = V_SEQ
                         AND AR.AR_DATE_STR BETWEEN
                             REPLACE(RESUME.EVS_START_DATE, '.', '/') AND
                             REPLACE(RESUME.EVS_END_DATE, '.', '/')
                       GROUP BY EVS.SEQ,
                                EVS.RESUME_SEQ,
                                EVS.EMPID,
                                EVS.LOCAL_NAME,
                                EVS.PERSON_ID,
                                AR.ITEM_NO)
               GROUP BY RESUME_SEQ, SEQ, PERSON_ID, EMPID, LOCAL_NAME) DETAIL;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PKG_EVS_PROCESS.PR_EVS_START -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  考核者状态修改
  
  1 14015066  注册项目  14015354  目标登记要求  14015364  目标一次批准
  7 14015084  Confirm Objective - 1st 14015364  目标一次批准  14015365  目标二次批准
  8 14015085  Confirm Objective - 2nd 14015365  目标二次批准  14015356  自我评价
  2 14015069  本人考核  14015356  自我评价  14015357  一次评价
  3 14015070  一次考核  14015357  一次评价  14015358  二次评价
  4 14015071  二次考核  14015358  二次评价  14015359  三次评价
  5 14015072  三次考核  14015359  三次评价  14015360  四次评价
  6 14015073  四次考核  14015360  四次评价  14015363  完成
  
  *************************/
  PROCEDURE PR_MODIFY_OBJECT_ACTIVITY(V_SEQ       IN VARCHAR2,
                                      V_PERSON_ID IN VARCHAR2,
                                      V_ADMIN_IP  IN VARCHAR2,
                                      V_FLAG      IN VARCHAR2,
                                      V_RET       IN OUT VARCHAR2) IS
    V_ACTIVITY VARCHAR(20);
  BEGIN
    V_RET := 'OK';
    --退回 直接变成退回状态
    IF V_FLAG = '0' THEN
      V_ACTIVITY := '14015362';
    ELSE
      --获取下次状态
      SELECT GET_EVS_NEXT_ACTIVITY(ACTIVITY)
        INTO V_ACTIVITY
        FROM EVS_OBJECT EVS
       WHERE EVS.SEQ = V_SEQ;
      --目标一次批准 没有审批者 或者审批者是自己  就直接到 2次确认
      IF V_ACTIVITY = '14015364' THEN
        IF IS_CAN_SKIP_CURRENT_STEP(V_PERSON_ID, V_SEQ, 1) = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        END IF;
      END IF;
    
      --目标二次批准 没有审批者 或者审批者是自己  就直接到 自我评价14015356
      IF V_ACTIVITY = '14015365' THEN
        IF IS_CAN_SKIP_CURRENT_STEP(V_PERSON_ID, V_SEQ, 2) = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        END IF;
      END IF;
    
      --一次评价 没有审批者 或者审批者是自己  就直接到 2次评价
      IF V_ACTIVITY = '14015357' THEN
        IF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 1, 'IS_EMPTY') = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        ELSIF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 1, 'IS_SAME') <> 0 THEN
          --复制
          UPDATE EVS_AFFIRM AFF
             SET (AFF.EVS_POINT,
                  AFF.EVS_GRADE,
                  AFF.AFFIRM_CONTENT,
                  AFF.AFFIRM_FLAG) =
                 (SELECT AFF2.EVS_POINT,
                         AFF2.EVS_GRADE,
                         AFF2.AFFIRM_CONTENT,
                         AFF2.AFFIRM_FLAG
                    FROM EVS_AFFIRM AFF2
                   WHERE AFF2.EVS_OBJECT_SEQ = V_SEQ
                     AND AFF2.AFFIRM_LEVEL = 0)
           WHERE AFF.EVS_OBJECT_SEQ = V_SEQ
             AND AFF.AFFIRM_LEVEL = 1;
        END IF;
      END IF;
    
      --二次评价 没有审批者 或者审批者是自己  就直接到 3次评价
      IF V_ACTIVITY = '14015358' THEN
        IF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 2, 'IS_EMPTY') = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        ELSIF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 2, 'IS_SAME') <> 0 THEN
          --复制
          UPDATE EVS_AFFIRM AFF
             SET (AFF.EVS_POINT,
                  AFF.EVS_GRADE,
                  AFF.AFFIRM_CONTENT,
                  AFF.AFFIRM_FLAG) =
                 (SELECT AFF2.EVS_POINT,
                         AFF2.EVS_GRADE,
                         AFF2.AFFIRM_CONTENT,
                         AFF2.AFFIRM_FLAG
                    FROM EVS_AFFIRM AFF2
                   WHERE AFF2.EVS_OBJECT_SEQ = V_SEQ
                     AND AFF2.AFFIRM_LEVEL = 1)
           WHERE AFF.EVS_OBJECT_SEQ = V_SEQ
             AND AFF.AFFIRM_LEVEL = 2;
        END IF;
      END IF;
    
      --三次评价 没有审批者 或者审批者是自己  就直接到 4次评价
      IF V_ACTIVITY = '14015359' THEN
        IF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 3, 'IS_EMPTY') = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        ELSIF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 3, 'IS_SAME') <> 0 THEN
          --复制
          UPDATE EVS_AFFIRM AFF
             SET (AFF.EVS_POINT,
                  AFF.EVS_GRADE,
                  AFF.AFFIRM_CONTENT,
                  AFF.AFFIRM_FLAG) =
                 (SELECT AFF2.EVS_POINT,
                         AFF2.EVS_GRADE,
                         AFF2.AFFIRM_CONTENT,
                         AFF2.AFFIRM_FLAG
                    FROM EVS_AFFIRM AFF2
                   WHERE AFF2.EVS_OBJECT_SEQ = V_SEQ
                     AND AFF2.AFFIRM_LEVEL = 2)
           WHERE AFF.EVS_OBJECT_SEQ = V_SEQ
             AND AFF.AFFIRM_LEVEL = 3;
        END IF;
      END IF;
    
      --4次评价 没有审批者 或者审批者是自己  就直接到 结束
      IF V_ACTIVITY = '14015360' THEN
        IF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 4, 'IS_EMPTY') = 0 THEN
          V_ACTIVITY := GET_EVS_NEXT_ACTIVITY(V_ACTIVITY);
        ELSIF IS_HAS_NEXT(V_PERSON_ID, V_SEQ, 4, 'IS_SAME') <> 0 THEN
          --复制
          UPDATE EVS_AFFIRM AFF
             SET (AFF.EVS_POINT,
                  AFF.EVS_GRADE,
                  AFF.AFFIRM_CONTENT,
                  AFF.AFFIRM_FLAG) =
                 (SELECT AFF2.EVS_POINT,
                         AFF2.EVS_GRADE,
                         AFF2.AFFIRM_CONTENT,
                         AFF2.AFFIRM_FLAG
                    FROM EVS_AFFIRM AFF2
                   WHERE AFF2.EVS_OBJECT_SEQ = V_SEQ
                     AND AFF2.AFFIRM_LEVEL = 3)
           WHERE AFF.EVS_OBJECT_SEQ = V_SEQ
             AND AFF.AFFIRM_LEVEL = 4;
        END IF;
      END IF;
    END IF;
    --更新考核对象状态
    UPDATE EVS_OBJECT EVS
       SET EVS.ACTIVITY    = V_ACTIVITY,
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_BY  = V_PERSON_ID,
           EVS.UPDATED_IP  = V_ADMIN_IP
     WHERE EVS.SEQ = V_SEQ;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PR_MODIFY_OBJECT_ACTIVITY -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  试用期考核者状态修改
  *************************/
  PROCEDURE PR_MODIFY_PROBATION_ACTIVITY(V_SEQ       IN VARCHAR2,
                                         V_PERSON_ID IN VARCHAR2,
                                         V_ADMIN_IP  IN VARCHAR2,
                                         V_FLAG      IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2) IS
    V_ACTIVITY VARCHAR(20);
  BEGIN
    V_RET := 'OK';
    --退回 直接变成退回状态
    IF V_FLAG = '0' THEN
      V_ACTIVITY := '0';
    ELSE
      --获取下次状态
      SELECT EVS.ACTIVITY
        INTO V_ACTIVITY
        FROM EVS_PROBATION_RESUME_INFO EVS
       WHERE EVS.SEQ = V_SEQ;
      IF V_ACTIVITY = '1' THEN
      
        --更新第一个考核者为当前考核者
        UPDATE EVS_PROBATION_RESUME_INFO EVS
           SET EVS.CURRENT_AFFIRM_SEQ =
               (SELECT SEQ
                  FROM EVS_AFFIRM
                 WHERE RESUME_SEQ = EVS.SEQ
                   AND AFFIRM_LEVEL = 1)
         WHERE EVS.SEQ = V_SEQ;
        --插入待发送邮件
        INSERT INTO SY_EMAIL
          (SEQ,
           EMAIL,
           EMAIL_TITLE,
           EMAIL_CONTENT,
           SEND_FLAG,
           MAIL_LOGIN_EMPID,
           ACTIVITY,
           CREATE_DATE)
          SELECT SY_EMAIL_SEQ.NEXTVAL,
                 EMAIL,
                 EVS.LOCAL_NAME || '试用期评价',
                 '有试用期评价需要你处理，请尽快<a href="http://{MAIL_LOGIN_HOST}?reqSysType=Partner&' || 'reqCpny=SST&' || 'emp_number=[MAIL_LOGIN_EMPID]" style="text-decorationnone;">评价~</a>',
                 '0',
                 EVS.EMPID,
                 1,
                 SYSDATE
            FROM HR_PERSONAL_INFO          HR,
                 EVS_AFFIRM                EVS,
                 EVS_PROBATION_RESUME_INFO PRO
           WHERE HR.PERSON_ID = EVS.AFFIRMOR_ID
             AND EVS.RESUME_SEQ = PRO.SEQ
             AND PRO.SEQ = V_SEQ
             AND EVS.AFFIRM_LEVEL = 1;
        V_ACTIVITY := '2';
      END IF;
    END IF;
    --更新考核对象状态
    UPDATE EVS_PROBATION_RESUME_INFO EVS
       SET EVS.ACTIVITY    = V_ACTIVITY,
           EVS.UPDATE_DATE = SYSDATE,
           EVS.UPDATED_BY  = V_PERSON_ID,
           EVS.UPDATED_IP  = V_ADMIN_IP
     WHERE EVS.SEQ = V_SEQ;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PR_MODIFY_PROBATION_ACTIVITY -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  试用期考核者状态修改
  *************************/
  PROCEDURE PR_AFFIRM_EXECUTE(V_SEQ          IN VARCHAR2,
                              V_AFFIRM_LEVEL IN VARCHAR2,
                              V_RET          IN OUT VARCHAR2) IS
    V_ACTIVITY   VARCHAR(20);
    V_AFFIRM_SEQ VARCHAR(20);
  BEGIN
    V_RET := 'OK';
  
    SELECT MIN(T.SEQ)
      INTO V_AFFIRM_SEQ
      FROM EVS_AFFIRM T
     WHERE T.RESUME_SEQ = V_SEQ
       AND T.AFFIRM_LEVEL = TO_NUMBER(V_AFFIRM_LEVEL) + 1;
    --获取下次状态
    IF V_AFFIRM_SEQ IS NULL THEN
      --更新考核对象状态
      UPDATE EVS_PROBATION_RESUME_INFO EVS
         SET EVS.ACTIVITY = 3, EVS.UPDATE_DATE = SYSDATE
       WHERE EVS.SEQ = V_SEQ;
    ELSE
      --更新下一个考核者为当前考核者
      UPDATE EVS_PROBATION_RESUME_INFO EVS
         SET EVS.CURRENT_AFFIRM_SEQ = V_AFFIRM_SEQ
       WHERE EVS.SEQ = V_SEQ;
    
      --插入待发送邮件
      INSERT INTO SY_EMAIL
        (SEQ,
         EMAIL,
         EMAIL_TITLE,
         EMAIL_CONTENT,
         SEND_FLAG,
         MAIL_LOGIN_EMPID,
         ACTIVITY,
         CREATE_DATE)
        SELECT SY_EMAIL_SEQ.NEXTVAL,
               EMAIL,
               EVS.LOCAL_NAME || 'Đánh giá thử việc', --试用期评价
               --有试用期评价需要你处理，请尽快
               'Có đánh giá thử viecj cần bạn xử lý<a href="http://{MAIL_LOGIN_HOST}?reqSysType=Partner&' || 'reqCpny=SST&' || 'emp_number=[MAIL_LOGIN_EMPID]" style="text-decorationnone;"> đánh giá~</a>',
               '0',
               EVS.EMPID,
               1,
               SYSDATE
          FROM HR_PERSONAL_INFO          HR,
               EVS_AFFIRM                EVS,
               EVS_PROBATION_RESUME_INFO PRO
         WHERE HR.PERSON_ID = EVS.AFFIRMOR_ID
           AND EVS.RESUME_SEQ = PRO.SEQ
           AND PRO.SEQ = V_SEQ
           AND EVS.AFFIRM_LEVEL = TO_NUMBER(V_AFFIRM_LEVEL) + 1;
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE || '--ERROR: PR_MODIFY_PROBATION_ACTIVITY -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /************************
  评价者修改
  *************************/
  PROCEDURE PR_MODIFY_AFFIRM_INFO(V_RESUME_SEQ   IN VARCHAR2,
                                  V_SEQ          IN VARCHAR2,
                                  V_AFFIRM_ID    IN VARCHAR2,
                                  V_AFFIRM_LEVEL IN VARCHAR2,
                                  V_PERSON_ID    IN VARCHAR2,
                                  V_ADMIN_IP     IN VARCHAR2,
                                  V_RET          IN OUT VARCHAR2) IS
    V_CNT NUMBER := 0;
  BEGIN
    V_RET := 'OK';
    --查询是否存在 存在说明没有修改
    SELECT COUNT(1)
      INTO V_CNT
      FROM EVS_AFFIRM EVS
     WHERE EVS.EVS_OBJECT_SEQ = V_SEQ
       AND EVS.AFFIRMOR_ID = V_AFFIRM_ID
       AND EVS.AFFIRM_LEVEL = V_AFFIRM_LEVEL;
    --不存在，说明修改了  要先删除 重新插入
    IF V_CNT = 0 THEN
      --删除旧的
      DELETE FROM EVS_AFFIRM EVS
       WHERE EVS.EVS_OBJECT_SEQ = V_SEQ
         AND EVS.AFFIRM_LEVEL = V_AFFIRM_LEVEL;
      --新增新的
      INSERT INTO EVS_AFFIRM
        (SEQ,
         RESUME_SEQ,
         EVS_OBJECT_SEQ,
         CONFIRM_FLAG,
         AFFIRM_FLAG,
         AFFIRM_LEVEL,
         AFFIRMOR_ID,
         CREATE_DATE,
         CREATED_BY,
         CREATED_IP,
         UPDATE_DATE,
         UPDATED_BY,
         UPDATED_IP,
         ACTIVITY,
         EMPID,
         LOCAL_NAME,
         POST_GRADE_NO,
         POST_GRADE_NAME,
         DEPTNO,
         DEPTNAME)
        SELECT EVS_PARAM_SEQ.NEXTVAL,
               V_RESUME_SEQ,
               V_SEQ,
               0,
               0,
               V_AFFIRM_LEVEL,
               V_AFFIRM_ID,
               SYSDATE,
               V_ADMIN_IP,
               V_PERSON_ID,
               SYSDATE,
               V_ADMIN_IP,
               V_PERSON_ID,
               1,
               EVS.EMPID,
               EVS.LOCAL_NAME,
               EVS.POST_GRADE_NO,
               GET_CODE_NAME(EVS.POST_GRADE_NO, 'zh'),
               EVS.DEPTNO,
               GET_DEPT_NAME(EVS.DEPTNO, 'zh')
          FROM HR_EMPLOYEE EVS
         WHERE EVS.PERSON_ID = V_AFFIRM_ID;
    END IF;
  
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_EVS_PROCESS.PR_CONFIRM_FINAL_GRADE -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

  /******************************
  获取考核者id
  *******************************/
  FUNCTION GET_MANAGER_ID(V_CPNY_ID   IN VARCHAR2,
                          V_DEPTNO    IN VARCHAR2,
                          V_DEPT_TYPE IN VARCHAR2) RETURN VARCHAR2 IS
    V_MANAGER_EMP_ID VARCHAR2(20);
  BEGIN
    SELECT MANAGER_EMP_ID
      INTO V_MANAGER_EMP_ID
      FROM (SELECT DEPT_TYPE, MANAGER_EMP_ID
              FROM HR_DEPARTMENT
             WHERE CPNY_ID = V_CPNY_ID AND DEPT_LEVEL <> 1
             START WITH DEPTNO = V_DEPTNO
            CONNECT BY PRIOR PARENT_DEPT_NO = DEPTNO)
     WHERE DEPT_TYPE = DECODE(V_DEPT_TYPE,
                              '14015175',
                              '14013951',
                              '14015177',
                              '14015635');
    RETURN V_MANAGER_EMP_ID;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /***********************************
  根绝personid 获取人员信息
  ************************************/
  FUNCTION GET_PERSONAL_INFO(V_PERSON_ID IN VARCHAR2, V_TYPE IN VARCHAR2)
    RETURN VARCHAR2 IS
    V_EMP_INFO VARCHAR2(100);
  BEGIN
    EXECUTE IMMEDIATE 'SELECT ' || V_TYPE || '
                         FROM HR_EMPLOYEE HR
                        WHERE HR.PERSON_ID = ''' ||
                      V_PERSON_ID || ''' '
      INTO V_EMP_INFO;
    RETURN V_EMP_INFO;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /***********************************
  判断是否在考核期间
  ************************************/
  FUNCTION GET_EVS_LIMIT(V_PERSON_ID  IN VARCHAR2,
                         V_RESUME_SEQ IN VARCHAR2,
                         V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2 IS
    V_CNT NUMBER;
  BEGIN
    SELECT COUNT(1)
      INTO V_CNT
      FROM EVS_SCHEDULE ES, EVS_RESUME_INFO ER
     WHERE ES.RESUME_SEQ = ER.SEQ
       --AND ER.ACTIVITY = 3 --Kết thúc đánh giá
       AND ES.RESUME_SEQ = V_RESUME_SEQ
       AND ES.EVS_STEP = V_EVS_STEP
       AND ES.ACTIVITY = 1
       AND (ES.SCHEDULE_TYPE = 'CPNY' OR ES.PERSON_ID = V_PERSON_ID OR
           ES.NO =
           (SELECT DEPTNO FROM HR_EMPLOYEE WHERE PERSON_ID = V_PERSON_ID))
       AND ES.START_DATE <= TO_DATE(TO_CHAR(SYSDATE, 'DD-MM-YYYY'), 'DD-MM-YYYY')
       AND ES.END_DATE >= TO_DATE(TO_CHAR(SYSDATE, 'DD-MM-YYYY'), 'DD-MM-YYYY')
       AND EXISTS (SELECT 1
              FROM EVS_AFFIRM AFFIRM
             WHERE AFFIRM.AFFIRMOR_ID = V_PERSON_ID
               AND AFFIRM.AFFIRM_LEVEL =
                   (SELECT AFFIRM_LEVEL
                      FROM EVS_ACTIVITY_MAPPING
                     WHERE EVS_STEP = V_EVS_STEP)
               AND RESUME_SEQ = V_RESUME_SEQ);
    RETURN V_CNT;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  /***********************************
  反馈时间限制
  ************************************/
  FUNCTION GET_EVS_FEEDBACK(V_RESUME_SEQ IN VARCHAR2,
                            V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2 IS
    V_CNT        NUMBER := 1;
    V_START_DATE VARCHAR2(20);
  BEGIN
    SELECT MIN(START_DATE)
      INTO V_START_DATE
      FROM EVS_SCHEDULE ES, EVS_RESUME_INFO ER
     WHERE ES.RESUME_SEQ = ER.SEQ
       AND ER.ACTIVITY = 4
       AND ES.RESUME_SEQ = V_RESUME_SEQ
       AND ES.EVS_STEP = V_EVS_STEP
       AND ES.ACTIVITY = 1
       AND ES.SCHEDULE_TYPE = 'CPNY';
    --如果是空的给个最小值，表示都可以显示
    IF V_START_DATE IS NULL THEN
      V_START_DATE := '1949.10.01';
    END IF;
    --时间不到 不显示
    IF V_START_DATE > TO_CHAR(SYSDATE, 'YYYY.MM.DD') THEN
      V_CNT := 0;
    END IF;
  
    RETURN V_CNT;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  /***********************************
  判断是否在考核期间
  ************************************/
  FUNCTION GET_PROBATION_EVS_LIMIT(V_PERSON_ID  IN VARCHAR2,
                                   V_RESUME_SEQ IN VARCHAR2,
                                   V_EVS_STEP   IN VARCHAR2) RETURN VARCHAR2 IS
    V_CNT NUMBER;
  BEGIN
    IF V_EVS_STEP = '14015069' THEN
      SELECT COUNT(1)
        INTO V_CNT
        FROM EVS_SCHEDULE ES, EVS_PROBATION_RESUME_INFO ER
       WHERE ES.RESUME_SEQ = ER.SEQ
         AND ER.ACTIVITY IN (1, 2)
         AND ES.RESUME_SEQ = V_RESUME_SEQ
         AND ES.EVS_STEP = V_EVS_STEP
         AND ES.ACTIVITY = 1
         AND ES.SCHEDULE_TYPE = 'CPNY'
         AND ER.PERSON_ID = V_PERSON_ID
         AND ES.START_DATE <= TO_CHAR(SYSDATE, 'YYYY.MM.DD')
         AND ES.END_DATE >= TO_CHAR(SYSDATE, 'YYYY.MM.DD');
    ELSE
      SELECT COUNT(1)
        INTO V_CNT
        FROM EVS_SCHEDULE ES, EVS_PROBATION_RESUME_INFO ER
       WHERE ES.RESUME_SEQ = ER.SEQ
         AND ER.ACTIVITY = 4
         AND ES.RESUME_SEQ = V_RESUME_SEQ
         AND ES.EVS_STEP = V_EVS_STEP
         AND ES.ACTIVITY = 1
         AND ES.SCHEDULE_TYPE = 'CPNY'
         AND ER.PERSON_ID = V_PERSON_ID;
    END IF;
    RETURN V_CNT;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END;

  /***********************************
  获取考核信息
  ************************************/
  FUNCTION GET_EVS_AFFIRM_INFO(V_SEQ          IN VARCHAR2,
                               V_AFFIRM_LEVEL IN VARCHAR2,
                               V_PARAM        IN VARCHAR2) RETURN VARCHAR2 IS
    V_EMP_INFO VARCHAR2(3000);
  BEGIN
    EXECUTE IMMEDIATE 'SELECT ' || V_PARAM || '
                         FROM EVS_AFFIRM HR
                        WHERE HR.AFFIRM_LEVEL = ''' ||
                      V_AFFIRM_LEVEL || '''
                          AND HR.EVS_OBJECT_SEQ = ''' ||
                      V_SEQ || ''' '
      INTO V_EMP_INFO;
      IF V_EMP_INFO = 'A' THEN V_EMP_INFO := 'EX'; END IF;
         IF V_EMP_INFO = 'B' THEN V_EMP_INFO := 'VG' ; END IF;
          IF V_EMP_INFO = 'C' THEN V_EMP_INFO := 'GD' ; END IF;
            IF V_EMP_INFO = 'D' THEN V_EMP_INFO := 'NI' ; END IF;
              IF V_EMP_INFO = 'E' THEN V_EMP_INFO := 'UN' ; END IF;
    RETURN V_EMP_INFO;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /***********************************
  获取确认者信息
  ************************************/
  FUNCTION GET_EVS_CONFIRM_INFO(V_SEQ          IN VARCHAR2,
                                V_AFFIRM_LEVEL IN VARCHAR2,
                                V_PARAM        IN VARCHAR2) RETURN VARCHAR2 IS
    V_EMP_INFO VARCHAR2(3000);
  BEGIN
    EXECUTE IMMEDIATE 'SELECT ' || V_PARAM || '
                         FROM EVS_AFFIRM_CONFIRM HR
                        WHERE HR.AFFIRM_LEVEL = ''' ||
                      V_AFFIRM_LEVEL || '''
                          AND HR.EVS_OBJECT_SEQ = ''' ||
                      V_SEQ || ''' '
      INTO V_EMP_INFO;
    RETURN V_EMP_INFO;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /***********************************
  获取下一个状态
  ************************************/
  FUNCTION GET_EVS_NEXT_ACTIVITY(V_ACTIVITY IN VARCHAR2) RETURN VARCHAR2 IS
    V_NEXT_ACTIVITY VARCHAR2(100);
  BEGIN
    IF V_ACTIVITY = '14015362' THEN
      V_NEXT_ACTIVITY := '14015364';
    ELSE
      SELECT EVS_MAP.NEXT_ACTIVITY
        INTO V_NEXT_ACTIVITY
        FROM EVS_ACTIVITY_MAPPING EVS_MAP
       WHERE EVS_MAP.ACTIVITY = V_ACTIVITY;
    END IF;
    RETURN V_NEXT_ACTIVITY;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN V_ACTIVITY;
  END;

  /***********************************
  判断是否忽略此步骤
  ************************************/
  FUNCTION IS_CAN_SKIP_CURRENT_STEP(V_PERSON_ID    IN VARCHAR2,
                                    V_SEQ          IN VARCHAR2,
                                    V_AFFIRM_LEVEL IN VARCHAR2) RETURN NUMBER IS
    V_HAS NUMBER := 0;
  BEGIN
    SELECT COUNT(1)
      INTO V_HAS
      FROM EVS_AFFIRM EVS
     WHERE EVS.EVS_OBJECT_SEQ = V_SEQ
       AND EVS.AFFIRM_LEVEL = V_AFFIRM_LEVEL
       AND EVS.AFFIRMOR_ID <> V_PERSON_ID;
  
    RETURN V_HAS;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 1;
  END;

  /***********************************
  判断是否忽略此步骤
  ************************************/
  FUNCTION IS_HAS_NEXT(V_PERSON_ID    IN VARCHAR2,
                       V_SEQ          IN VARCHAR2,
                       V_AFFIRM_LEVEL IN VARCHAR2,
                       V_TYPE         IN VARCHAR2) RETURN NUMBER IS
    V_HAS NUMBER := 0;
  BEGIN
    IF V_TYPE = 'IS_EMPTY' THEN
      SELECT COUNT(1)
        INTO V_HAS
        FROM EVS_AFFIRM EVS
       WHERE EVS.EVS_OBJECT_SEQ = V_SEQ
         AND EVS.AFFIRM_LEVEL = V_AFFIRM_LEVEL;
    ELSE
      SELECT COUNT(1)
        INTO V_HAS
        FROM EVS_AFFIRM EVS
       WHERE EVS.EVS_OBJECT_SEQ = V_SEQ
         AND EVS.AFFIRM_LEVEL = V_AFFIRM_LEVEL
         AND EVS.AFFIRMOR_ID = V_PERSON_ID;
    END IF;
  
    RETURN V_HAS;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 1;
  END;

  /***********************************
  获取考核参数名称
  ************************************/
  FUNCTION GET_EVS_PARAM_NAME(V_SEQ        IN VARCHAR2,
                              V_PARAM_TYPE IN VARCHAR2,
                              V_PARAM_CODE IN VARCHAR2) RETURN VARCHAR2 IS
    V_PARAM_NAME VARCHAR2(100);
  BEGIN
    SELECT EVS.CODE_NAME
      INTO V_PARAM_NAME
      FROM EVS_PARAM EVS
     WHERE EVS.RESUME_SEQ = V_SEQ
       AND EVS.PARAM_TYPE = V_PARAM_TYPE
       AND EVS.CODE_NO = V_PARAM_CODE;
  
    RETURN V_PARAM_NAME;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '';
  END;

  /***********************************
  获取职级排序号
  ************************************/
  FUNCTION GET_CODE_ORDERNO(V_CODE_NO IN VARCHAR2) RETURN VARCHAR2 IS
    V_ORDERNO NUMBER;
  BEGIN
    SELECT SY.ORDERNO
      INTO V_ORDERNO
      FROM SY_CODE SY
     WHERE CODE_NO = V_CODE_NO;
  
    RETURN V_ORDERNO;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 99;
  END;

  /************************
  更新活动对象信息
  *************************/
  PROCEDURE UPDATE_ACTIVITY_EMP_INFO(V_SEQ IN VARCHAR2,
                                     V_RET IN OUT VARCHAR2) IS
  BEGIN
    V_RET := 'OK';
    --更新考核对象状态
    UPDATE HR_ACTIVITY_OBJECT ACT
       SET (PERSON_ID,
            EMPID,
            LOCAL_NAME,
            DEPTNO,
            DEPTNAME,
            POST_GRADE_NO,
            POST_GRADE_NAME,
            DATE_STARTED) =
           (SELECT HR.PERSON_ID,
                   HR.EMPID,
                   HR.LOCAL_NAME,
                   HR.DEPTNO,
                   get_dept_name(HR.DEPTNO, 'zh'),
                   HR.POST_GRADE_NO,
                   get_code_name(HR.POST_GRADE_NO, 'zh'),
                   TO_CHAR(HR.DATE_STARTED, 'YYYY.MM.DD')
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = ACT.EMPID)
     WHERE ACTIVITY_SEQ = V_SEQ;
    --删除社号错误的
    DELETE FROM HR_ACTIVITY_OBJECT ACT
     WHERE ACT.EMPID NOT IN (SELECT EMPID FROM HR_EMPLOYEE)
       AND ACTIVITY_SEQ = V_SEQ;
    --删除重复的数据
    DELETE FROM HR_ACTIVITY_OBJECT
     WHERE (EMPID) IN (SELECT EMPID
                         FROM HR_ACTIVITY_OBJECT
                        WHERE ACTIVITY_SEQ = V_SEQ
                        GROUP BY EMPID
                       HAVING COUNT(1) > 1)
       AND ROWID NOT IN (SELECT MIN(ROWID)
                           FROM HR_ACTIVITY_OBJECT
                          WHERE ACTIVITY_SEQ = V_SEQ
                          GROUP BY EMPID
                         HAVING COUNT(1) > 1)
       AND ACTIVITY_SEQ = V_SEQ;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_EVS_PROCESS.UPDATE_ACTIVITY_EMP_INFO -- ' ||
               SQLERRM;
      ROLLBACK;
  END;

END PKG_EVS_PROCESS;
/

