CREATE OR REPLACE PACKAGE BODY "PKG_ESS_LEAVE_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_ESS_LEAVE_EXCEL_IMP
     PURPOSE:    休假信息excel导入处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-7-10    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_VALID_ESS_LEAVE_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
    V_AFFIRM_COUNT_STR VARCHAR2(5000);
    V_AFFIRM_COUNT NUMBER;
  BEGIN
    V_ERR_CODE := 'OK';
    EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
    DELETE FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP WHERE EMPID IS NULL;
    
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A SET A.LEAVE_FROM_TIME =  '0'||A.LEAVE_FROM_TIME WHERE  length(A.LEAVE_FROM_TIME) = 4;
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A SET A.LEAVE_TO_TIME =  '0'||A.LEAVE_TO_TIME WHERE  length(A.LEAVE_TO_TIME) = 4;
    --初始化错误提示
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --去除数据中的空格
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.EMPID           = trim(A.EMPID),
           A.APPLY_NAME      = trim(A.APPLY_NAME),
           A.LEAVE_REASON    = trim(A.LEAVE_REASON),
           A.LEAVE_TYPE_CODE = trim(A.LEAVE_TYPE_CODE)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --上传数据重复数据检查
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[Upload data duplication]', --上传数据重复
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (DEPTNO, EMPID, APPLY_NAME, LEAVE_REASON, LEAVE_TYPE_CODE,
            LEAVE_FROM_TIME, LEAVE_TO_TIME, LEAVE_FROM_DATE, LEAVE_TO_DATE) IN
           (SELECT B.DEPTNO,
                   B.EMPID,
                   B.APPLY_NAME,
                   B.LEAVE_REASON,
                   B.LEAVE_TYPE_CODE,
                   B.LEAVE_FROM_TIME,
                   B.LEAVE_TO_TIME,
                   B.LEAVE_FROM_DATE,
                   B.LEAVE_TO_DATE
              FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY B.DEPTNO,
                      B.EMPID,
                      B.APPLY_NAME,
                      B.LEAVE_REASON,
                      B.LEAVE_TYPE_CODE,
                      B.LEAVE_FROM_TIME,
                      B.LEAVE_TO_TIME,
                      B.LEAVE_FROM_DATE,
                      B.LEAVE_TO_DATE
            HAVING COUNT(1) > 1);
  
    --1:员工号验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Have not employee no]',--社号不存在
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND HR.CPNY_ID = V_CPNY_ID);
               
    --1:申请时间验证
       
        --1:申请时长验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Apply Time Lengh Can Not Less Than Min Value]',--要提前一天申请
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND GET_AR_LEAVE_LENGTH(get_emp_personid(A.EMPID, A.CPNY_ID),
                               A.CPNY_ID,
                               COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME),
                               COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME),
                               A.LEAVE_TYPE_CODE) < (SELECT DISTINCT CASE WHEN T.UNIT = 'DAY' THEN T.MIN_VALUE*8 WHEN T.UNIT = 'MINUTE' THEN T.MIN_VALUE/60 ELSE T.MIN_VALUE END
                                  FROM AR_ITEM_PARAM  T WHERE   T.CPNY_ID = A.CPNY_ID
                                   AND T.APPLY_TYPE = A.LEAVE_TYPE_CODE
                                   AND T.APPLY_FLAG = '1' ) - 1;
  
    --1:权限不足
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[Employee no is not within your manage]', --此社号不在你的管辖范围内
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND EXISTS (SELECT 1
                      FROM AR_SUPERVISOR_INFO AR
                     WHERE AR.PERSON_ID = V_PERSON_ID
                       AND HR.DEPTNO = AR.DEPTNO)
               AND EXISTS (SELECT 1
                      FROM AR_SUPERVISOR_EMPTYPE_INFO AR
                     WHERE AR.PERSON_ID = V_PERSON_ID
                       AND HR.EMP_TYPE_CODE = AR.EMP_TYPE_CODE)
                OR HR.PERSON_ID = V_PERSON_ID);
    --2:休假类型验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The type of leave is not legal.]', --休假类型不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM SY_CODE SY, SY_GLOBAL_NAME SY1
             WHERE SY.CODE_NO = SY1.NO(+)
               AND SY1.LANGUAGE(+) = 'zh'
               AND SY.PARENT_CODE_NO = '21'
               AND SY1.NO = A.LEAVE_TYPE_CODE);
    --考勤申请锁定验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Date includes the locked date for attendance apply.]', --日期包含考勤申请锁定日期
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.UPLOAD_BY NOT IN ('35448253','35451298')
       AND A.LEAVE_TYPE_CODE <> '26'
       AND CHECK_LEAVE_TIME_HTSV(A.LEAVE_FROM_DATE,A.LEAVE_FROM_DATE||A.LEAVE_FROM_TIME, 
                                 A.LEAVE_TO_DATE||A.LEAVE_TO_TIME,GET_PERSON_ID(A.EMPID), A.LEAVE_TYPE_CODE) != 'OK';
       /*AND 1 = (SELECT MAX(AR.LOCK_ATTEN_FLAG)
                  FROM AR_DEPARTMENT_MANAGE AR
                 WHERE AR.DEPT_NO = (SELECT DEPTNO 
                                       FROM HR_EMPLOYEE E 
                                      WHERE E.EMPID = A.EMPID) 
                   AND AR.LOCK_DATE BETWEEN replace(replace(A.LEAVE_FROM_DATE,'.','-'),'/','-') 
                                          AND replace(replace(A.LEAVE_TO_DATE,'.','-'),'/','-'));*/
                                          
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[Date includes the locked date for attendance apply.]', --日期包含考勤申请锁定日期
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.UPLOAD_BY NOT IN ('35448253','35451298')
       AND A.LEAVE_TYPE_CODE = '26'
       AND CHECK_LEAVE_TIME_HTSV(A.LEAVE_FROM_DATE,A.LEAVE_FROM_DATE||A.LEAVE_FROM_TIME, 
                                 A.LEAVE_TO_DATE||A.LEAVE_TO_TIME,GET_PERSON_ID(A.EMPID), A.LEAVE_TYPE_CODE) != 'OK';
       /*AND 1 = (SELECT MAX(AR.LOCK_ATTEN_FLAG)
                  FROM AR_DEPARTMENT_MANAGE AR
                 WHERE AR.DEPT_NO = (SELECT DEPTNO 
                                       FROM HR_EMPLOYEE E 
                                      WHERE E.EMPID = A.EMPID) 
                   AND AR.LOCK_DATE BETWEEN replace(replace(A.LEAVE_FROM_DATE,'.','-'),'/','-') 
                                          AND replace(replace(A.LEAVE_TO_DATE,'.','-'),'/','-'));*/
                                          
    --休假时间验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The leave length is 0]', --休假时长为0
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND GET_AR_LEAVE_LENGTH(get_emp_personid(A.EMPID, A.CPNY_ID),
                               A.CPNY_ID,
                               COMPOSE_DATE(A.LEAVE_FROM_DATE,
                                            A.LEAVE_FROM_TIME),
                               COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME),
                               A.LEAVE_TYPE_CODE) <= 0;
    --休假开始日期验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The start date of the leave is not legal.]', --休假开始日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(LEAVE_FROM_DATE || ' ' || LEAVE_FROM_TIME) = 0;
  
    --休假结束日期验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The end date of the leave is not legal.]',--休假结束日期不合法
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(LEAVE_TO_DATE || ' ' || LEAVE_TO_TIME) = 0;
  
    --休假开始结束日期大小判断
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[The end date cannot be less than the start date.]', --休假结束日期不能小于开始日期
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS
     (SELECT 1
              FROM DUAL
             WHERE COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) >
                   COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME));
  
    --年假天数不足
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[The remaining annual leave days are insufficient.]', --剩余年假天数不足
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.LEAVE_TYPE_CODE = '26'
       AND GET_AR_LEAVE_LENGTH(get_emp_personid(A.EMPID, A.CPNY_ID),
                               A.CPNY_ID,
                               COMPOSE_DATE(A.LEAVE_FROM_DATE,
                                            A.LEAVE_FROM_TIME),
                               COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME),
                               A.LEAVE_TYPE_CODE) >
           ((AR_GET_VAC_FOR_ESS(A.LEAVE_FROM_DATE,
                                A.CPNY_ID,
                                get_emp_personid(A.EMPID, A.CPNY_ID),
                                '3')) *
           AR_GET_DAY_HOURS(get_emp_personid(A.EMPID, A.CPNY_ID),REPLACE(REPLACE(A.LEAVE_FROM_DATE,'-','/'),'.','/')));
    --:本次休假时间冲突验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[There is conflict with the time of other leave application.]', --与本次导入的其他休假申请时间上有冲突
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND EXISTS
     (SELECT 1
              FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP B
             WHERE B.EMPID = A.EMPID
               AND A.CPNY_ID = B.CPNY_ID
               AND A.LINE_ID <> B.LINE_ID
               AND A.UPLOAD_BY = B.UPLOAD_BY
               AND ((COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) <= COMPOSE_DATE(B.LEAVE_FROM_DATE, B.LEAVE_FROM_TIME) 
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) >= COMPOSE_DATE(B.LEAVE_TO_DATE, B.LEAVE_TO_TIME)) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) >= COMPOSE_DATE(B.LEAVE_FROM_DATE, B.LEAVE_FROM_TIME) 
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) <= COMPOSE_DATE(B.LEAVE_TO_DATE, B.LEAVE_TO_TIME)) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) < COMPOSE_DATE(B.LEAVE_FROM_DATE, B.LEAVE_FROM_TIME) 
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) > COMPOSE_DATE(B.LEAVE_FROM_DATE, B.LEAVE_FROM_TIME)) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) < COMPOSE_DATE(B.LEAVE_TO_DATE, B.LEAVE_TO_TIME) 
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) > COMPOSE_DATE(B.LEAVE_TO_DATE, B.LEAVE_TO_TIME))));
                 
     --:本次休假时间冲突验证
    UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[There is conflict with the time of other leave application.]', --与本次导入的其他休假申请时间上有冲突
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND EXISTS
     (SELECT 1
              FROM ESS_LEAVE_APPLY_TB B
             WHERE B.PERSON_ID = GET_PERSON_ID(A.EMPID)
               AND A.CPNY_ID = B.CPNY_ID
               AND B.AFFIRM_FLAG != '14014310'
               AND ((COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) <=  B.LEAVE_FROM_TIME
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) >= B.LEAVE_TO_TIME) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) >=  B.LEAVE_FROM_TIME
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) <=  B.LEAVE_TO_TIME) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) <  B.LEAVE_FROM_TIME 
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) > B.LEAVE_FROM_TIME) OR
                    (COMPOSE_DATE(A.LEAVE_FROM_DATE, A.LEAVE_FROM_TIME) <  B.LEAVE_TO_TIME
                 AND COMPOSE_DATE(A.LEAVE_TO_DATE, A.LEAVE_TO_TIME) >  B.LEAVE_TO_TIME)));
    
    --没有审批者
   UPDATE ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
          SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||'[No have approver.]',
              A.RESULT_FLAG      = 'E'
        WHERE A.CPNY_ID = V_CPNY_ID 
          AND A.UPLOAD_BY = V_PERSON_ID 
          AND 0 = (SELECT AFFIRM_COUNT FROM (SELECT B.LINE_ID,GET_COUNT_BY_SQL(PKG_AFFIRM_EMAIL.GET_AFFIRMOR_LIST('21',
                                                                           (GET_PERSON_ID(B.EMPID)),
                                                                           B.LEAVE_TYPE_CODE,
                                                                           GET_AR_LEAVE_LENGTH(GET_PERSON_ID(B.EMPID),
                                                                                               V_CPNY_ID,       
                                                                                               COMPOSE_DATE(B.LEAVE_FROM_DATE,
                                                                                                            B.LEAVE_FROM_TIME),
                                                                                               COMPOSE_DATE(B.LEAVE_TO_DATE,
                                                                                                            B.LEAVE_TO_TIME),
                                                                                               B.LEAVE_TYPE_CODE),
                                                                           'zh')) AFFIRM_COUNT FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP B 
                                                                                WHERE B.CPNY_ID = V_CPNY_ID 
                                                                                  AND B.UPLOAD_BY = V_PERSON_ID
                                                                                  ) C WHERE C.LINE_ID = A.LINE_ID);            
                   
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.RESULT_FLAG = 'E';
    IF V_ERR_CNT > 0 THEN
      V_ERR_CODE := 'NG';
    ELSE
      V_ERR_CODE := 'OK';
    END IF;
  
    v_ret := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_VALID_TEMP_SALES_DATA -- ' ||
               SQLERRM;
  end PR_VALID_ESS_LEAVE_DATA;
  /******************************************************
  Desc: 休假数据结果导入
  *******************************************************/
  /**procedure PR_IMPORT_ESS_LEAVE_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG      VARCHAR2(10);
    V_ERR_CODE        VARCHAR2(10);
    V_APPLY_NO        VARCHAR2(20);
    V_BATCH_APPLY_NO  VARCHAR2(20);
    V_PERSONID        VARCHAR2(10);
    V_APPLY_TYPE      VARCHAR2(10);
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_COUNT           NUMBER := 0;
    V_INDEX           NUMBER := 0;
    V_SQL             VARCHAR2(5000);
    --定义导入数据游标
    CURSOR BATCH_LEAVE_APPLY IS
      SELECT T.PERSON_ID,
             T.LEAVE_TYPE_CODE LEAVE_TYPE,
             T.LEAVE_FROM_TIME,
             T.LEAVE_TO_TIME,
             T.LEAVE_REASON
        FROM ESS_LEAVE_APPLY_TB_BATCH T
       WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
         AND T.APPLY_NO IS NULL;
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_ESS_LEAVE_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      INSERT INTO ess_leave_apply_tb_batch a
        (batch_apply_no,
         person_id,
         apply_date,
         leave_from_time,
         leave_to_time,
         leave_reason,
         create_date,
         created_by,
         activity,
         leave_type_no,
         leave_type_code,
         apply_length)
        (SELECT ESS_APPLY_SEQ.NEXTVAL,
                HR.PERSON_ID,
                T.UPLOAD_DATE,
                COMPOSE_DATE(T.LEAVE_FROM_TIME, T.LEAVE_FROM_SUB),
                COMPOSE_DATE(T.LEAVE_TO_TIME, T.LEAVE_TO_SUB),
                T.LEAVE_REASON,
                TO_DATE('1990-01-14', 'YYYY-MM-DD'),
                T.UPLOAD_BY,
                1,
                21,
                (select SY.CODE_NO
                   from sy_global_name sy1, sy_code sy
                  where sy.code_no = sy1.no
                    and sy1.language = 'zh'
                    and sy1.content = T.LEAVE_TYPE
                    AND SY.PARENT_CODE_NO = 21),
                GET_AR_LEAVE_LENGTH(HR.PERSON_ID,
                                    V_CPNY_ID,
                                    COMPOSE_DATE(T.LEAVE_FROM_TIME,
                                                 T.LEAVE_FROM_SUB),
                                    COMPOSE_DATE(T.LEAVE_TO_TIME,
                                                 T.LEAVE_TO_SUB),
                                    '')
           FROM ess_leave_apply_tb_batch_TEMP T, HR_EMPLOYEE HR
          WHERE T.EMPID = HR.EMPID
            AND T.CPNY_ID = V_CPNY_ID
            AND T.CPNY_ID = HR.CPNY_ID
            AND T.UPLOAD_BY = V_PERSON_ID
            AND T.RESULT_FLAG = 'N');
      --导入数据分组，决裁者一样的分配相同的apply_no
      SELECT COUNT(1)
        INTO V_COUNT
        FROM ess_leave_apply_tb_batch
       WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
         AND created_by = V_PERSON_ID
         AND APPLY_NO IS NULL;
      --一次导入分配一个相同的批次号
      SELECT ess_apply_seq.nextval INTO V_BATCH_APPLY_NO FROM DUAL;
      WHILE V_COUNT > 0 LOOP
        V_INDEX := 0;
        SELECT ess_apply_seq.nextval INTO V_APPLY_NO FROM DUAL;
        FOR LEAVE_APPLY_ROW IN BATCH_LEAVE_APPLY LOOP
          IF V_INDEX = 0 THEN
            UPDATE ess_leave_apply_tb_batch
               SET APPLY_NO = V_APPLY_NO
             WHERE BATCH_APPLY_NO = LEAVE_APPLY_ROW.BATCH_APPLY_NO;
            V_PERSONID        := LEAVE_APPLY_ROW.PERSON_ID;
            V_APPLY_TYPE      := LEAVE_APPLY_ROW.LEAVE_TYPE;
            V_LEAVE_FROM_TIME := LEAVE_APPLY_ROW.LEAVE_FROM_TIME;
            V_LEAVE_TO_TIME   := LEAVE_APPLY_ROW.LEAVE_TO_TIME;
          ELSE
            IF fn_checkAffirm(V_PERSONID,
                              '21',
                              GET_TYPECODE_FOR_AFFIRMLIST(V_PERSONID,
                                                          V_CPNY_ID,
                                                          V_APPLY_TYPE),
                              get_ar_leave_length(V_PERSONID,
                                                  V_CPNY_ID,
                                                  V_LEAVE_FROM_TIME,
                                                  V_LEAVE_TO_TIME,
                                                  ''),
                              LEAVE_APPLY_ROW.PERSON_ID,
                              '21',
                              GET_TYPECODE_FOR_AFFIRMLIST(LEAVE_APPLY_ROW.PERSON_ID,
                                                          V_CPNY_ID,
                                                          LEAVE_APPLY_ROW.LEAVE_TYPE),
                              get_ar_leave_length(LEAVE_APPLY_ROW.PERSON_ID,
                                                  V_CPNY_ID,
                                                  LEAVE_APPLY_ROW.LEAVE_FROM_TIME,
                                                  LEAVE_APPLY_ROW.LEAVE_TO_TIME,
                                                  '')) = 1 THEN
              UPDATE ess_leave_apply_tb_batch
                 SET APPLY_NO = V_APPLY_NO
               WHERE BATCH_APPLY_NO = LEAVE_APPLY_ROW.BATCH_APPLY_NO;
            END IF;
          END IF;
          V_INDEX := V_INDEX + 1;
        END LOOP;
        --按分组后的apply_no 插入决裁者
        SELECT get_affirmorlist_by_person_id('21',
                                             V_PERSONID,
                                             GET_TYPECODE_FOR_AFFIRMLIST(V_PERSONID,
                                                                         V_CPNY_ID,
                                                                         V_APPLY_TYPE),
                                             get_ar_leave_length(V_PERSONID,
                                                                 V_CPNY_ID,
                                                                 V_LEAVE_FROM_TIME,
                                                                 V_LEAVE_TO_TIME,
                                                                 ''))
          INTO V_SQL
          FROM DUAL;
        V_SQL := ' INSERT INTO ESS_AFFIRM A (ESS_AFFIRM_NO,  APPLY_NO, AFFIRM_FLAG, AFFIRM_LEVEL, AFFIRMOR_ID, ' ||
                 ' CREATE_DATE, CREATED_BY, ACTIVITY, APPLY_TYPE  ) ' ||
                 ' SELECT ESS_AFFIRM_SEQ.NEXTVAL, :V_APPLY_NO,0,TB.AFFIRM_LEVEL, TB.AFFIRMOR_ID, SYSDATE, :V_PERSON_ID,1,21 ' ||
                 ' FROM ( ' || V_SQL || ' ) TB ';
        EXECUTE IMMEDIATE V_SQL
          USING V_APPLY_NO, V_PERSONID;
        --按分好组的休假提取apply_no 插入休假表中
        insert into ess_leave_apply_tb
          (apply_no,
           person_id,
           apply_time,
           create_date,
           created_by,
           activity,
           current_affirm_id,
           leave_type_no,
           leave_type_code,
           affirm_flag,
           apply_type,
           BATCH_APPLY_NO)
        values
          (V_APPLY_NO,
           V_PERSON_ID,
           SYSDATE,
           TO_DATE('1990-01-14', 'YYYY-MM-DD'),
           V_PERSON_ID,
           0,
           (SELECT AFFIRMOR_ID
              FROM ESS_AFFIRM B
             WHERE B.APPLY_NO = V_APPLY_NO
               AND B.APPLY_TYPE = '21'
               AND B.AFFIRM_LEVEL = 1),
           21,
           21,
           -1,
           'BATCH',
           V_BATCH_APPLY_NO);
        SELECT COUNT(1)
          INTO V_COUNT
          FROM ess_leave_apply_tb_batch
         WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
           AND APPLY_NO IS NULL;
      END LOOP;
      --数据上传成功，更新创建时间
      UPDATE ess_leave_apply_tb
         SET CREATE_DATE = SYSDATE
       WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
         AND CREATED_BY = V_PERSON_ID;
      UPDATE ess_leave_apply_tb_batch
         SET CREATE_DATE = SYSDATE
       WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
         AND CREATED_BY = V_PERSON_ID;
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM ess_leave_apply_tb_batch_temp
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
  
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_IMPORT_TEMP_SALES_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_ESS_LEAVE_DATA;**/

  /******************************************************
  Desc: 发令休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_ASS_LEAVE_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
    V_AFFIRM_STR VARCHAR2(8000);
    
    CURSOR LEAVE_APPLY_TB_EXCEL IS

       SELECT  HR.PERSON_ID,
               HR.LOCAL_NAME,
               HR.POST_GRADE_NO,
               GET_GLOBAL_NAME(HR.POST_GRADE_NO,'vi') POST_GRADE_NAME,
               TB.APPLY_NO,
               TO_CHAR(TB.LEAVE_FROM_TIME,'DD/MM/YYYY') LEAVE_FROM_TIME,
               TO_CHAR(TB.LEAVE_TO_TIME,'DD/MM/YYYY') LEAVE_TO_TIME,
               '21' LEAVE_TYPE_NO,
               TB.LEAVE_TYPE_CODE,
               TB.APPLY_LENGTH,
               TO_CHAR(TB.CREATE_DATE,'DD/MM/YYYY') CREATE_DATE,
               TB.CREATED_BY
           FROM HR_EMPLOYEE HR,ESS_LEAVE_APPLY_TB TB
          WHERE HR.PERSON_ID = TB.PERSON_ID
            AND TB.CPNY_ID = V_CPNY_ID
            AND TB.CREATED_BY = V_PERSON_ID
            AND TB.CREATE_DATE = TO_DATE('1990-01-14','YYYY-MM-DD');
    
  BEGIN
    V_ERR_CODE := '';
    EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
    --数据验证
    PR_VALID_ESS_LEAVE_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      INSERT INTO ess_leave_apply_tb a
        (apply_no,
         person_id,
         apply_time,
         LEAVE_FROM_TIME,
         LEAVE_TO_TIME,
         LEAVE_REASON,
         create_date,
         created_by,
         activity,
         leave_type_no,
         leave_type_code,
         affirm_flag,
         APPLY_LENGTH,
         CPNY_ID)
        (SELECT ESS_APPLY_SEQ.NEXTVAL,
                HR.PERSON_ID,
                T.UPLOAD_DATE,
                COMPOSE_DATE(T.LEAVE_FROM_DATE, T.LEAVE_FROM_TIME),
                COMPOSE_DATE(T.LEAVE_TO_DATE, T.LEAVE_TO_TIME),
                T.LEAVE_REASON,
                TO_DATE('1990.01.14','YYYY.MM.DD'),
                T.UPLOAD_BY,
                1,
                21,
                T.LEAVE_TYPE_CODE,
                '14014306',
                GET_AR_LEAVE_LENGTH(HR.PERSON_ID,
                                    V_CPNY_ID,
                                    COMPOSE_DATE(T.LEAVE_FROM_DATE,
                                                 T.LEAVE_FROM_TIME),
                                    COMPOSE_DATE(T.LEAVE_TO_DATE,
                                                 T.LEAVE_TO_TIME),
                                    T.LEAVE_TYPE_CODE),
                V_CPNY_ID
           FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP T, HR_EMPLOYEE HR
          WHERE T.EMPID = HR.EMPID
            AND T.CPNY_ID = V_CPNY_ID
            AND T.CPNY_ID = HR.CPNY_ID
            AND T.UPLOAD_BY = V_PERSON_ID
            AND T.RESULT_FLAG = 'N');
    
      /**      INSERT INTO AR_APPLY_RESULT
        (APPLY_NO,
         PERSON_ID,
         APPLY_TYPE,
         APPLY_DATE,
         FROM_TIME,
         TO_TIME,
         CREATE_DATE,
         CREATED_BY,
         ACTIVITY)
        (SELECT APPLY_NO,
                PERSON_ID,
                LEAVE_TYPE_CODE,
                TO_DATE(TO_CHAR(LEAVE_FROM_TIME, 'YYYY-MM-DD'),
                        'YYYY-MM-DD'),
                LEAVE_FROM_TIME,
                LEAVE_TO_TIME,
                SYSDATE,
                V_PERSON_ID,
                1
           FROM ESS_LEAVE_APPLY_TB
          WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
            AND CREATED_BY = V_PERSON_ID);
      
      INSERT INTO AR_SHIFT_CHANGE
        (NO,
         PERSON_ID,
         CPNY_ID,
         DATE_STR,
         ACTIVITY,
         CREATE_DATE,
         END_DATE_STR,
         CHANGE_TYPE)
        (SELECT AR_SHIFT_CHANGE_SEQ.NEXTVAL,
                PERSON_ID,
                V_CPNY_ID,
                TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD'),
                0,
                SYSDATE,
                TO_CHAR(LEAVE_TO_TIME, 'YYYY/MM/DD'),
                '休假发令'
           FROM ESS_LEAVE_APPLY_TB
          WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
            AND CREATED_BY = V_PERSON_ID
            AND LEAVE_FROM_TIME < TO_DATE(TO_CHAR(SYSDATE, 'YYYY-MM-DD'),
                        'YYYY-MM-DD') );**/
                        
      FOR LEAVE_APPLY_TB_ROW IN LEAVE_APPLY_TB_EXCEL LOOP
          EXIT WHEN LEAVE_APPLY_TB_EXCEL%NOTFOUND;
         BEGIN
           
            --插入当前申请人进审批箱
            INSERT INTO SY_AFFIRM_EMAIL
                        (SEQ,
                         AFFIRM_TYPE,
                         APPLY_NO,
                         APPLY_TYPE,
                         APPLY_PERSON_ID,
                         AFFIRM_PERSON_ID,
                         TITLE,
                         AFFIRM_LEVEL,
                         AFFIRM_FLAG,
                         AFFIRM_URL,
                         ACTIVITY,
                         CREATE_DATE,
                         CREATED_IP,
                         CREATED_BY,
                         UPDATE_DATE,
                         UPDATED_IP,
                         UPDATED_BY,
                         APPLY_TYPE_CODE,
                         APPLY_PERSON_INFO,
                         APPLY_AFFIRM_FLAG,
                         APPLY_FLAG,
                         EMAIL_TITLE,
                         EMAIL_CONTENT,
                         SEND_FLAG,
                         AFFIRM_DATE,
                         READ_FLAG
                         )
                      VALUES
                        (ESS_AFFIRM_SEQ.NEXTVAL,
                         4,
                         LEAVE_APPLY_TB_ROW.APPLY_NO,
                         LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE,
                         LEAVE_APPLY_TB_ROW.PERSON_ID,
                         LEAVE_APPLY_TB_ROW.PERSON_ID,
                         GET_CODE_NAME(LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE,'vi') ||' Application('||LEAVE_APPLY_TB_ROW.LOCAL_NAME||')[Date:'||CASE WHEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME = LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME THEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ELSE LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ||'~'||LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME END||']',
                         0,
                         '0',
                         DECODE(LEAVE_APPLY_TB_ROW.LEAVE_TYPE_NO,'31','/ess/infoApply/viewApprovaledOt','21','/ess/infoApply/viewApprovaledLeave','218197','/ess/infoApply/viewAttendanceEx'),
                         DECODE(0,1,0,3),
                         SYSDATE,
                         '',
                         V_PERSON_ID,
                         SYSDATE,
                         '',
                         V_PERSON_ID,
                         LEAVE_APPLY_TB_ROW.LEAVE_TYPE_NO,
                         LEAVE_APPLY_TB_ROW.LOCAL_NAME||'/'||LEAVE_APPLY_TB_ROW.POST_GRADE_NAME,
                         '14014306',
                         '0',
                         '【approval to remind】【CHR】' || GET_CODE_NAME(LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE,'vi') || ' Application('||LEAVE_APPLY_TB_ROW.LOCAL_NAME||')[Date:'||CASE WHEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME = LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME THEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ELSE LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ||'~'||LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME END||']',
                         '',--您有未决裁的审批，请尽快<a href="http://{MAIL_LOGIN_HOST}?reqSysType=Partner&reqCpny=SST&emp_number=[MAIL_LOGIN_EMPID]" style="text-decorationnone;">approval~</a>
                         DECODE(0,1,0,2),
                         DECODE(0,0,SYSDATE),
                         '0');
          
            SELECT PKG_AFFIRM_EMAIL.GET_AFFIRMOR_LIST(LEAVE_APPLY_TB_ROW.LEAVE_TYPE_NO,
                                                      LEAVE_APPLY_TB_ROW.PERSON_ID,
                                                      LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE,
                                                      LEAVE_APPLY_TB_ROW.APPLY_LENGTH,
                                                      'zh') 
             INTO V_AFFIRM_STR 
             FROM DUAL;
                          
             V_AFFIRM_STR :=' INSERT INTO SY_AFFIRM_EMAIL A (SEQ,  AFFIRM_TYPE, APPLY_NO, APPLY_TYPE, APPLY_PERSON_ID,AFFIRM_PERSON_ID, TITLE, AFFIRM_LEVEL, AFFIRM_FLAG,AFFIRM_URL,ACTIVITY,CREATE_DATE,CREATED_IP,CREATED_BY,UPDATE_DATE,UPDATED_IP,UPDATED_BY,'||
                                    'APPLY_TYPE_CODE,APPLY_PERSON_INFO,APPLY_AFFIRM_FLAG,APPLY_FLAG,EMAIL_TITLE,EMAIL_CONTENT,SEND_FLAG,AFFIRM_DATE,READ_FLAG  ) ' ||
                                  ' SELECT ESS_AFFIRM_SEQ.NEXTVAL,'''||'1'||''','''||LEAVE_APPLY_TB_ROW.APPLY_NO||''','''||LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE||''','''||LEAVE_APPLY_TB_ROW.PERSON_ID||''', TB.AFFIRMOR_ID, GET_CODE_NAME('''||LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE||''','''||'vi'||''') ||'''||' Application('||'''||'''||LEAVE_APPLY_TB_ROW.LOCAL_NAME||'''||'''||')[Date:'||'''||'''||CASE WHEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME = LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME THEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ELSE LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ||'~'||LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME END||'''||'''||']'||''','||
                                         ' TB.AFFIRM_LEVEL, '''||'0'||''', DECODE('''||LEAVE_APPLY_TB_ROW.LEAVE_TYPE_NO||''','''||'31'||''','''||'/ess/infoApply/viewApprovaledOt'||''','''||'21'||''','''||'/ess/infoApply/viewApprovaledLeave'||''','''||'218197'||''','''||'/ess/infoApply/viewAttendanceEx'||'''), DECODE(TB.AFFIRM_LEVEL,1,0,3), '||
                                         '  SYSDATE, '''||''||''','||V_PERSON_ID||', SYSDATE,'''||''||''','||V_PERSON_ID||','''||LEAVE_APPLY_TB_ROW.LEAVE_TYPE_NO||''','''||LEAVE_APPLY_TB_ROW.LOCAL_NAME||'''||'''||'/'||'''||'''||LEAVE_APPLY_TB_ROW.POST_GRADE_NAME||''',14014306,0,'||
                                         '  '''||'【approval to remind】【CHR】'||'''||GET_CODE_NAME('''||LEAVE_APPLY_TB_ROW.LEAVE_TYPE_CODE||''','''||'vi'||''') ||'''|| ' Application('||'''||'''||LEAVE_APPLY_TB_ROW.LOCAL_NAME||'''||'''||')[Date:'||'''||'''||CASE WHEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME = LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME THEN LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ELSE LEAVE_APPLY_TB_ROW.LEAVE_FROM_TIME ||'~'||LEAVE_APPLY_TB_ROW.LEAVE_TO_TIME END||'''||'''||']'||''', '||
                                         '  '''||''||''',DECODE(TB.AFFIRM_LEVEL,1,0,2),DECODE(TB.AFFIRM_LEVEL,0,SYSDATE),'''||'0'||''' FROM (' || V_AFFIRM_STR || ' ) TB ';
                                     
                  --DBMS_OUTPUT.PUT_LINE(V_AFFIRM_STR);          
      
                  EXECUTE IMMEDIATE V_AFFIRM_STR;
             
          END;  
        END LOOP;                  
    
      --数据上传成功，更新创建时间
      UPDATE ess_leave_apply_tb
         SET CREATE_DATE = SYSDATE
       WHERE CREATE_DATE = TO_DATE('1990-01-14', 'YYYY-MM-DD')
         AND CREATED_BY = V_PERSON_ID;
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM ESS_LEAVE_APPLY_TB_EXCEL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
    
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_IMPORT_ASS_LEAVE_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_ASS_LEAVE_DATA;

  /******************************************************
  Desc: 店铺  工厂员工申请  添加到店铺排班表中
  *******************************************************/
  PROCEDURE PR_ADD_SHOP_SHIFT(V_APPLY_NO IN VARCHAR2,
                              V_ADMIN_ID IN VARCHAR2,
                              V_ADMIN_IP IN VARCHAR2,
                              V_RET      IN OUT VARCHAR2) is
  
    V_POST_FAMILY     VARCHAR2(10);
    V_PERSON_ID       VARCHAR2(10);
    V_APPLY_LENGTH    VARCHAR2(10);
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_APPLY_TYPE      VARCHAR2(10);
    V_CPNY_ID         VARCHAR2(10);
    V_ITEM_NO         VARCHAR2(10);
    V_START_TIME      DATE;
    V_END_TIME        DATE;
    V_BURUJIA         VARCHAR2(10) := '141462';
  
    CURSOR CUS_CALENDER(CUR_IN_FROMTIME DATE,
                        CUR_IN_TOTIME   DATE,
                        CUR_CPNY_ID     VARCHAR2) IS
      SELECT TO_CHAR(T.DDATE - 1, 'YYYY/MM/DD') AR_DATE_STR,
             T.DDATE - 1 / 24 DDATE
        FROM AR_CALENDER T
       WHERE T.DDATE BETWEEN CUR_IN_FROMTIME + 1 / 24 AND CUR_IN_TOTIME + 1
         AND T.CPNY_ID = CUR_CPNY_ID;
  
  BEGIN
    V_RET := 'OK';
  
    SELECT POST_FAMILY,
           ESS.PERSON_ID,
           ESS.APPLY_LENGTH,
           ESS.LEAVE_FROM_TIME,
           ESS.LEAVE_TO_TIME,
           ESS.LEAVE_TYPE_CODE,
           HR.CPNY_ID
      INTO V_POST_FAMILY,
           V_PERSON_ID,
           V_APPLY_LENGTH,
           V_LEAVE_FROM_TIME,
           V_LEAVE_TO_TIME,
           V_APPLY_TYPE,
           V_CPNY_ID
      FROM HR_EMPLOYEE HR, ESS_LEAVE_APPLY_TB ESS
     WHERE HR.PERSON_ID = ESS.PERSON_ID
       AND ESS.APPLY_NO = V_APPLY_NO;
  
    SELECT AR.ITEM_NO
      INTO V_ITEM_NO
      FROM AR_ITEM_PARAM AR
     WHERE AR.CPNY_ID = V_CPNY_ID
       AND AR.APPLY_TYPE = V_APPLY_TYPE
       AND GET_GLOBAL_NAME(AR.APPLY_TYPE, 'zh') =
           GET_GLOBAL_NAME(AR.ITEM_NO, 'zh');
           
    V_START_TIME := V_LEAVE_FROM_TIME;
  
    IF V_ITEM_NO <> V_BURUJIA THEN
      FOR CALENDER_ROW IN CUS_CALENDER(V_LEAVE_FROM_TIME,
                                       V_LEAVE_TO_TIME,
                                       V_CPNY_ID) LOOP
        IF CALENDER_ROW.DDATE > V_LEAVE_TO_TIME THEN
          V_END_TIME := V_LEAVE_TO_TIME;
        ELSE
          V_END_TIME := CALENDER_ROW.DDATE;
        END IF;
      
        --获取时长
        SELECT GET_AR_LEAVE_LENGTH(V_PERSON_ID,
                                   V_CPNY_ID,
                                   V_START_TIME,
                                   V_END_TIME,
                                   V_APPLY_TYPE)
          INTO V_APPLY_LENGTH
          FROM DUAL;
      
        V_START_TIME := CALENDER_ROW.DDATE + 1 / 24;
        /*店铺、工厂员工单独计算*/
        IF V_APPLY_LENGTH > 0 AND
           PKG_TEMP_EMP_PROCESS.GET_EMP_TYPE_FLAG(V_CPNY_ID,
                                                  V_PERSON_ID,
                                                  V_POST_FAMILY) = 1 THEN
          IF V_CPNY_ID IN ('SPC_BJ', 'HAE', 'SPC_DL') THEN
            --如果有  先删除
            DELETE FROM AR_SHOP_SHIFT
             WHERE PERSON_ID = V_PERSON_ID
               AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR;
          
            --添加记录
            INSERT INTO AR_SHOP_SHIFT
              (SEQ,
               PERSON_ID,
               AR_DATE_STR,
               MINUS_LENGTH,
               ITEM_NO,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               ACTIVITY,
               CONFIRM_MINUS_LENGTH,
               CONFIRM_ITEM_NO,
               FINAL_CONFIRM_MINUS_LENGTH,
               FINAL_CONFIRM_ITEM_NO)
            VALUES
              (AR_SHOP_SHIFT_SEQ.NEXTVAL,
               V_PERSON_ID,
               CALENDER_ROW.AR_DATE_STR,
               V_APPLY_LENGTH,
               V_ITEM_NO,
               SYSDATE,
               V_ADMIN_ID,
               V_ADMIN_IP,
               SYSDATE,
               V_ADMIN_ID,
               V_ADMIN_IP,
               2,
               V_APPLY_LENGTH,
               V_ITEM_NO,
               V_APPLY_LENGTH,
               V_ITEM_NO);
          ELSE
            --如果有  先删除
            DELETE FROM AR_SHOP_SHIFT_SH
             WHERE PERSON_ID = V_PERSON_ID
               AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR;
            --添加记录
            INSERT INTO AR_SHOP_SHIFT_SH
              (SEQ,
               PERSON_ID,
               AR_DATE_STR,
               MINUS_LENGTH,
               ITEM_NO,
               CREATE_DATE,
               CREATED_BY,
               CREATED_IP,
               UPDATE_DATE,
               UPDATED_BY,
               UPDATED_IP,
               ACTIVITY,
               CONFIRM_MINUS_LENGTH,
               CONFIRM_ITEM_NO,
               FINAL_CONFIRM_MINUS_LENGTH,
               FINAL_CONFIRM_ITEM_NO)
            VALUES
              (AR_SHOP_SHIFT_SEQ.NEXTVAL,
               V_PERSON_ID,
               CALENDER_ROW.AR_DATE_STR,
               V_APPLY_LENGTH,
               V_ITEM_NO,
               SYSDATE,
               V_ADMIN_ID,
               V_ADMIN_IP,
               SYSDATE,
               V_ADMIN_ID,
               V_ADMIN_IP,
               2,
               V_APPLY_LENGTH,
               V_ITEM_NO,
               V_APPLY_LENGTH,
               V_ITEM_NO);
          END IF;
        END IF;
      END LOOP;
    END IF;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_ADD_SHOP_SHIFT -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_ADD_SHOP_SHIFT;

  /******************************************************
  Desc: 店铺  工厂员工申请  添加到店铺排班表中
  *******************************************************/
  PROCEDURE PR_DELETE_SHOP_SHIFT(V_APPLY_NO IN VARCHAR2,
                                 V_RET      IN OUT VARCHAR2) is
  
    V_POST_FAMILY     VARCHAR2(10);
    V_PERSON_ID       VARCHAR2(10);
    V_APPLY_LENGTH    VARCHAR2(10);
    V_LEAVE_FROM_TIME DATE;
    V_LEAVE_TO_TIME   DATE;
    V_APPLY_TYPE      VARCHAR2(10);
    V_CPNY_ID         VARCHAR2(10);
    V_ITEM_NO         VARCHAR2(10);
    V_START_TIME      DATE;
    V_END_TIME        DATE;
    V_BURUJIA         VARCHAR2(10) := '141462';
  
    CURSOR CUS_CALENDER(CUR_IN_FROMTIME DATE,
                        CUR_IN_TOTIME   DATE,
                        CUR_CPNY_ID     VARCHAR2) IS
      SELECT TO_CHAR(T.DDATE - 1, 'YYYY/MM/DD') AR_DATE_STR,
             T.DDATE - 1 / 24 DDATE
        FROM AR_CALENDER T
       WHERE T.DDATE BETWEEN CUR_IN_FROMTIME + 1 / 24 AND CUR_IN_TOTIME + 1
         AND T.CPNY_ID = CUR_CPNY_ID;
  
  BEGIN
    V_RET := 'OK';
    SELECT POST_FAMILY,
           ESS.PERSON_ID,
           ESS.APPLY_LENGTH,
           ESS.LEAVE_FROM_TIME,
           ESS.LEAVE_TO_TIME,
           ESS.LEAVE_TYPE_CODE,
           HR.CPNY_ID
      INTO V_POST_FAMILY,
           V_PERSON_ID,
           V_APPLY_LENGTH,
           V_LEAVE_FROM_TIME,
           V_LEAVE_TO_TIME,
           V_APPLY_TYPE,
           V_CPNY_ID
      FROM HR_EMPLOYEE HR, ESS_LEAVE_APPLY_TB ESS
     WHERE HR.PERSON_ID = ESS.PERSON_ID
       AND ESS.APPLY_NO = V_APPLY_NO;
  
    SELECT AR.ITEM_NO
      INTO V_ITEM_NO
      FROM AR_ITEM_PARAM AR
     WHERE AR.CPNY_ID = V_CPNY_ID
       AND AR.APPLY_TYPE = V_APPLY_TYPE
       AND GET_GLOBAL_NAME(AR.APPLY_TYPE, 'zh') =
           GET_GLOBAL_NAME(AR.ITEM_NO, 'zh');
           
    V_START_TIME := V_LEAVE_FROM_TIME;
  
    IF V_ITEM_NO <> V_BURUJIA THEN
      FOR CALENDER_ROW IN CUS_CALENDER(V_LEAVE_FROM_TIME,
                                       V_LEAVE_TO_TIME,
                                       V_CPNY_ID) LOOP
        IF CALENDER_ROW.DDATE > V_LEAVE_TO_TIME THEN
          V_END_TIME := V_LEAVE_TO_TIME;
        ELSE
          V_END_TIME := CALENDER_ROW.DDATE;
        END IF;
      
        --获取时长
        SELECT GET_AR_LEAVE_LENGTH(V_PERSON_ID,
                                   V_CPNY_ID,
                                   V_START_TIME,
                                   V_END_TIME,
                                   V_APPLY_TYPE)
          INTO V_APPLY_LENGTH
          FROM DUAL;
      
        V_START_TIME := CALENDER_ROW.DDATE + 1 / 24;
        /*店铺、工厂员工单独计算*/
        IF V_APPLY_LENGTH > 0 AND
           PKG_TEMP_EMP_PROCESS.GET_EMP_TYPE_FLAG(V_CPNY_ID,
                                                  V_PERSON_ID,
                                                  V_POST_FAMILY) = 1 THEN
        
          IF V_CPNY_ID IN ('SPC_BJ', 'HAE', 'SPC_DL') THEN
            --如果有  先删除
            DELETE FROM AR_SHOP_SHIFT
             WHERE PERSON_ID = V_PERSON_ID
               AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR;
          ELSE
            --如果有  先删除
            DELETE FROM AR_SHOP_SHIFT_SH
             WHERE PERSON_ID = V_PERSON_ID
               AND AR_DATE_STR = CALENDER_ROW.AR_DATE_STR;
          END IF;
        END IF;
      END LOOP;
    END IF;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMPSALES_EXCEL_IMP.PR_DELETE_SHOP_SHIFT -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_DELETE_SHOP_SHIFT;

  --裁决者验证,验证两个申请的裁决者是否完全一样
  /**  FUNCTION fn_checkAffirm(IN_PERSON_ID     IN VARCHAR2,
                          IN_APPLY_NO      IN VARCHAR2,
                          IN_APPLY_TYPE    IN VARCHAR2,
                          IN_APPLY_LENGTH  IN VARCHAR2,
                          IN_PERSON_ID2    IN VARCHAR2,
                          IN_APPLY_NO2     IN VARCHAR2,
                          IN_APPLY_TYPE2   IN VARCHAR2,
                          IN_APPLY_LENGTH2 IN VARCHAR2) RETURN INT IS
    VAR_TOT       NUMBER;
    V_AFFIRM1_SQL VARCHAR2(4000);
    V_AFFIRM2_SQL VARCHAR2(4000);
    V_SQL         VARCHAR2(8000);
  BEGIN
    SELECT get_affirmorlist_by_person_id(IN_APPLY_NO,
                                         IN_PERSON_ID,
                                         IN_APPLY_TYPE,
                                         IN_APPLY_LENGTH)
      INTO V_AFFIRM1_SQL
      FROM DUAL;
    SELECT get_affirmorlist_by_person_id(IN_APPLY_NO2,
                                         IN_PERSON_ID2,
                                         IN_APPLY_TYPE2,
                                         IN_APPLY_LENGTH2)
      INTO V_AFFIRM2_SQL
      FROM DUAL;
  
    V_SQL := ' SELECT COUNT(1) FROM (' || V_AFFIRM1_SQL || ' MINUS ' ||
             V_AFFIRM2_SQL || ') ';
    EXECUTE IMMEDIATE V_SQL
      INTO VAR_TOT;
  
    IF VAR_TOT > 0 THEN
      RETURN 0;
    ELSE
      V_SQL := ' SELECT COUNT(1) FROM (' || V_AFFIRM2_SQL || ' MINUS ' ||
               V_AFFIRM1_SQL || ') ';
      EXECUTE IMMEDIATE V_SQL
        INTO VAR_TOT;
      IF VAR_TOT > 0 THEN
        RETURN 0;
      ELSE
        RETURN 1;
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END fn_checkAffirm;**/
  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
    IF V_DATE IS NOT NULL THEN
      val := TO_DATE(nvl(V_DATE, 'a'), 'YYYY-MM-DD HH24:MI');
    END IF;
    --val := TO_DATE(nvl(V_DATE, 'a'), 'YYYY-MM-DD');
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE;
  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION COMPOSE_DATE(V_DATE IN VARCHAR2, V_TIME IN VARCHAR2) RETURN DATE IS
    val date;
  BEGIN
    val := to_date(V_DATE || ' ' || V_TIME, 'YYYY-MM-DD HH24:MI');
    RETURN val;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN SYSDATE;
  END COMPOSE_DATE;

end PKG_ESS_LEAVE_EXCEL_IMP;
/

