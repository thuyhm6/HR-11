CREATE OR REPLACE PACKAGE BODY "PKG_AR_DETAIL_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_AR_DETAIL_EXCEL_IMP
     PURPOSE:    明细excel导入处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-3-18    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_VALID_AR_DETAIL_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --去除数据中的空格
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.EMPID         = trim(A.EMPID),
           A.LOCAL_NAME    = trim(A.LOCAL_NAME),
           A.ITEM_NAME     = REPLACE(REPLACE(trim(A.ITEM_NAME), '）', ')'),
                                     '（',
                                     '('),
           A.AR_DATE_STR   = TO_CHAR(TO_DATE(REPLACE(trim(A.AR_DATE_STR),
                                                     '-',
                                                     '/'),
                                             'YYYY/MM/DD'),
                                     'YYYY/MM/DD'),
           A.AR_MONTH      = trim(A.AR_MONTH),
           A.LENGTH        = trim(A.LENGTH),
           A.AR_START_DATE = REPLACE(trim(A.AR_START_DATE), '-', '/'),
           A.AR_END_DATE   = REPLACE(trim(A.AR_END_DATE), '-', '/'),
           A.AR_START_TIME = trim(A.AR_START_TIME),
           A.AR_END_TIME   = trim(A.AR_END_TIME),
           A.DELETE_YN     = trim(A.DELETE_YN)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
  
    --1:员工号验证
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社号不存在]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND HR.CPNY_ID = V_CPNY_ID);
  
    --1:权限不足
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[此社号不在你的管辖范围内]',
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
               AND EXISTS
             (SELECT 1
                      FROM AR_SUPERVISOR_EMPTYPE_INFO AR
                     WHERE AR.PERSON_ID = V_PERSON_ID
                       AND HR.EMP_TYPE_CODE = AR.EMP_TYPE_CODE));
    --2:类型验证
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[考勤类型不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM AR_ITEM_PARAM A1, SY_GLOBAL_NAME S1
             WHERE A1.ITEM_NO = S1.NO(+)
               AND A1.CPNY_ID = A.CPNY_ID
               AND S1.CONTENT = A.ITEM_NAME
               AND ROWNUM = 1);
    --2:考勤关闭的验证
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[考勤已关闭]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND GET_DAILY_STATUS(AR_DATE_STR,
                            V_CPNY_ID,
                            (SELECT PERSON_ID
                               FROM HR_EMPLOYEE
                              WHERE EMPID = A.EMPID
                                AND CPNY_ID = A.CPNY_ID)) = 1;
  
    --日期验证
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[开始日期不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(A.AR_START_DATE || ' ' || A.AR_START_TIME) = 0
       AND A.AR_START_DATE IS NOT NULL;
  
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[结束日期不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(A.AR_END_DATE || ' ' || A.AR_END_TIME) = 0
       AND A.AR_END_DATE IS NOT NULL;
  
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[结束日期不能早于开始日期]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND COMPOSE_DATE(A.AR_END_DATE, A.AR_END_TIME) <
           COMPOSE_DATE(A.AR_START_DATE, A.AR_START_TIME)
       AND A.AR_END_DATE IS NOT NULL
       AND A.AR_START_DATE IS NOT NULL;
    --时间长度
    UPDATE AR_DETAIL_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[时间长度不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND CHECKNUMBER(A.LENGTH) = 0;
  
    --3:年假天数不足
    /*UPDATE AR_DETAIL_EXCEL_TEMP A
      SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[剩余年假天数不足]',
          A.RESULT_FLAG      = 'E'
    WHERE A.CPNY_ID = V_CPNY_ID
      AND A.UPLOAD_BY = V_PERSON_ID
      AND A.ITEM_NAME = '法定年假'
      AND EXISTS
    (SELECT 1
             FROM DUAL
            WHERE (SELECT SUM(B.LENGTH / 8)
                     FROM AR_DETAIL_EXCEL_TEMP B, HR_EMPLOYEE HR
                    WHERE B.EMPID = A.EMPID
                      AND B.EMPID = HR.EMPID
                      AND B.CPNY_ID = HR.CPNY_ID
                      AND A.ITEM_NAME = B.ITEM_NAME
                      AND A.ITEM_NAME = '法定年假') >
                  AR_VACATION_SURPLUS(GET_AR_CURRENT_YEAR((SELECT PERSON_ID
                                                            FROM HR_EMPLOYEE
                                                           WHERE EMPID =
                                                                 A.EMPID
                                                             AND CPNY_ID =
                                                                 A.CPNY_ID),
                                                          A.CPNY_ID),
                                      (SELECT PERSON_ID
                                         FROM HR_EMPLOYEE
                                        WHERE EMPID = A.EMPID
                                          AND CPNY_ID = A.CPNY_ID),
                                      A.CPNY_ID,
                                      ''));*/
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM AR_DETAIL_EXCEL_TEMP A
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
               '--ERROR: PKG_AR_DETAIL_EXCEL_IMP.PR_VALID_AR_DETAIL_DATA -- ' ||
               SQLERRM;
  end PR_VALID_AR_DETAIL_DATA;
  /******************************************************
  Desc: 休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_AR_DETAIL_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
    V_SQL        VARCHAR2(5000);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_AR_DETAIL_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      V_SQL := 'DELETE FROM AR_DETAIL_' || V_CPNY_ID || '
               WHERE (PERSON_ID,AR_DATE_STR) IN  (
                     SELECT PERSON_ID ,AR_DATE_STR
                       FROM AR_DETAIL_EXCEL_TEMP A, HR_EMP_HISTORY_STATUS B
                     WHERE A.EMPID = B.EMPID
                       AND B.CPNY_ID = A.CPNY_ID
                       AND A.AR_DATE_STR = B.DATE_STR
                       AND A.DELETE_YN = ''Y''
                       AND A.CPNY_ID = ''' || V_CPNY_ID || '''
                       AND A.UPLOAD_BY = ''' || V_PERSON_ID || '''
               )';
      EXECUTE IMMEDIATE V_SQL;
    
      V_SQL := 'INSERT INTO AR_DETAIL_' || V_CPNY_ID || '
            (PK_NO,
             PERSON_ID,
             FROM_TIME,
             TO_TIME,
             AR_DATE_STR,
             AR_MONTH_STR,
             QUANTITY,
             LOCK_YN,
             DATE_TYPE,
             UNIT,
             ITEM_NO,
             SHIFT_NO,
             STATUS_CODE,
             STATUS_NAME,
             REMARK,
             CREATE_DATE,
             CREATED_BY)
            SELECT AR_DETAIL_SEQ.NEXTVAL,
                   PERSON_ID,
                   PKG_AR_DETAIL_EXCEL_IMP.COMPOSE_DATE(AR_START_DATE, AR_START_TIME),
                   PKG_AR_DETAIL_EXCEL_IMP.COMPOSE_DATE(AR_END_DATE, AR_END_TIME),
                   AR_DATE_STR,
                   GET_AR_MONTH_LGE(TO_DATE(AR_DATE_STR,''YYYY/MM/DD''),A.CPNY_ID,GET_AR_STATNO(PERSON_ID, A.CPNY_ID)),
                   LENGTH,
                   ''Y'',
                   GET_AR_DATETYPE_DETAIL(PERSON_ID,AR_DATE_STR,A.CPNY_ID),
                   (SELECT A1.UNIT FROM AR_ITEM_PARAM A1,SY_GLOBAL_NAME S1
                           WHERE A1.ITEM_NO = S1.NO(+)
                             AND A1.CPNY_ID = A1.CPNY_ID
														 AND S1.LANGUAGE = ''zh''
                             AND S1.CONTENT=A.ITEM_NAME AND ROWNUM=1),
                   (SELECT A1.ITEM_NO FROM AR_ITEM_PARAM A1,SY_GLOBAL_NAME S1
                           WHERE A1.ITEM_NO = S1.NO(+)
                             AND A1.CPNY_ID = A.CPNY_ID
														 AND S1.LANGUAGE = ''zh''
                             AND S1.CONTENT=A.ITEM_NAME AND ROWNUM=1),
                   GET_AR_SHIFTNO(PERSON_ID,AR_DATE_STR,A.CPNY_ID),
                   B.STATUS_CODE,
                   GET_CODE_NAME(B.STATUS_CODE, ''zh''),
                   ''EXECL导入'',
                   SYSDATE,
                   ''' || V_PERSON_ID || '''
              FROM AR_DETAIL_EXCEL_TEMP A, HR_EMP_HISTORY_STATUS B
             WHERE A.EMPID = B.EMPID
               AND B.CPNY_ID = A.CPNY_ID
               AND A.AR_DATE_STR = B.DATE_STR
               AND A.CPNY_ID = ''' || V_CPNY_ID || '''
               AND A.UPLOAD_BY = ''' || V_PERSON_ID || '''';
    
      EXECUTE IMMEDIATE V_SQL;
      --明细导入备份
      INSERT INTO AR_DETAIL_HISTORY
        (PK_NO,
         CPNY_ID,
         PERSON_ID,
         AR_DATE_STR,
         NEW_QUANTITY,
         NEW_ITEM_NO,
         OPERATION,
         CREATE_DATE,
         CREATED_BY)
        SELECT AR_DETAIL_HISTORY_SEQ.NEXTVAL,
               V_CPNY_ID,
               B.PERSON_ID,
               AR_DATE_STR,
               A.LENGTH,
               (SELECT A1.ITEM_NO
                  FROM AR_ITEM_PARAM A1, SY_GLOBAL_NAME S1
                 WHERE A1.ITEM_NO = S1.NO(+)
                   AND A1.CPNY_ID = A.CPNY_ID
                   AND S1.CONTENT = A.ITEM_NAME
                   AND S1.LANGUAGE = 'zh'
                   AND ROWNUM = 1),
               'EXCEL',
               SYSDATE,
               V_PERSON_ID
          FROM AR_DETAIL_EXCEL_TEMP A, HR_EMP_HISTORY_STATUS B
         WHERE A.EMPID = B.EMPID
           AND B.CPNY_ID = A.CPNY_ID
           AND A.AR_DATE_STR = B.DATE_STR
           AND A.CPNY_ID = V_CPNY_ID
           AND A.UPLOAD_BY = V_PERSON_ID;
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM AR_DETAIL_EXCEL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
    
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_AR_DETAIL_EXCEL_IMP.PR_IMPORT_AR_DETAIL_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_AR_DETAIL_DATA;

  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
    val := TO_DATE(nvl(V_DATE, 'a'), 'YYYY/MM/DD HH24:MI:SS');
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE;

  /*************************
  把日期和时间合并成为日期格式
  **************************/
  FUNCTION COMPOSE_DATE(V_DATE IN VARCHAR2, V_TIME IN VARCHAR2) RETURN DATE IS
    val date;
  BEGIN
    IF V_DATE IS NULL THEN
      RETURN NULL;
    END IF;
    val := to_date(V_DATE || ' ' || V_TIME, 'YYYY/MM/DD HH24:MI:SS');
    RETURN val;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN SYSDATE;
  END COMPOSE_DATE;

end PKG_AR_DETAIL_EXCEL_IMP;
/

