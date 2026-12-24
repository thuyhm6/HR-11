CREATE OR REPLACE PACKAGE BODY "PKG_TEMP_EMP_PROCESS" IS
  /******************************************************************************
     NAME:       PKG_RESUME_PROCESS
     PURPOSE:    改编流程处理
  
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-9-9   weizhengchen       1. Created this package body.
  /******************************************************************************/

  /******************************
     月考勤锁定状态
  *******************************/
  FUNCTION AR_MONTH_LOCK_STATUS(IN_PERSON_ID   VARCHAR2,
                                IN_AR_DATE_STR VARCHAR2,
                                IN_CPNY_ID     VARCHAR2) RETURN VARCHAR2 IS
    VAR_ACTIVITY VARCHAR2(20);
  BEGIN
  
    EXECUTE IMMEDIATE ' SELECT DECODE(NVL(MAX(AR.LOCK_YN),''N''),''Y'',1,0) 
                           FROM AR_DETAIL_' ||
                      IN_CPNY_ID || ' AR
                          WHERE PERSON_ID =  ''' ||
                      IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' ||
                      IN_AR_DATE_STR || ''' '
      INTO VAR_ACTIVITY;
    IF VAR_ACTIVITY = 0 THEN
      SELECT NVL(MAX(PPS.AR_LOCK_FLAG), 0) AR_LOCK_FLAG --0未锁定1已锁定
        INTO VAR_ACTIVITY
        FROM PA_PAY_SCHEDULE PPS
       WHERE PPS.CPNY_ID = IN_CPNY_ID
         AND PPS.SALARY_DISTIN_NO = 14015882
         AND IN_AR_DATE_STR BETWEEN
             TO_CHAR(PPS.AR_START_DATE, 'YYYY/MM/DD') AND
             TO_CHAR(PPS.AR_END_DATE, 'YYYY/MM/DD')
         AND PPS.ACTIVITY = 1;
    END IF;
    RETURN VAR_ACTIVITY;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN '0';
  END AR_MONTH_LOCK_STATUS;

  /******************************
     获取排班信息
  *******************************/
  FUNCTION AR_GET_SHIFT_VALUE(IN_PERSON_ID   VARCHAR2,
                              IN_AR_DATE_STR VARCHAR2,
                              IN_CPNY_ID     VARCHAR2,
                              IN_FLAG        VARCHAR2)
  
   RETURN VARCHAR2 IS
    VAR_DATE_STR VARCHAR2(20);
    VAR_SQL_STR  VARCHAR2(200);
    VAR_MONTH    VARCHAR2(10) := SUBSTR(IN_AR_DATE_STR, 1, 7);
    VAR_ACTIVITY VARCHAR2(20);
  
  BEGIN
    BEGIN
      IF IN_FLAG = 'ACTIVITY' THEN
        IF AR_MONTH_LOCK_STATUS(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID) = '1' THEN
          RETURN '3';
        END IF;
      END IF;
    
      IF IN_CPNY_ID IN ('HTSV', 'HAE', 'SPC_DL') THEN
        IF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO' THEN
          VAR_SQL_STR := ' GET_CODE_NO(FINAL_CONFIRM_ITEM_NO,'''',''' ||
                         IN_CPNY_ID || ''',''AR_ITEM_NAME'') ';
        ELSE
          VAR_SQL_STR := IN_FLAG;
        END IF;
      
        EXECUTE IMMEDIATE 'SELECT ' || VAR_SQL_STR || '
                           FROM AR_SHOP_SHIFT
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' ||
                          IN_AR_DATE_STR || ''' '
          INTO VAR_DATE_STR;
        IF VAR_DATE_STR IS NULL THEN
          IF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO' THEN
            VAR_SQL_STR := ' GET_GLOBAL_NAME(FINAL_CONFIRM_ITEM_NO,''zh'') ';
          ELSE
            VAR_SQL_STR := IN_FLAG;
          END IF;
        
          EXECUTE IMMEDIATE 'SELECT ' || VAR_SQL_STR || '
                               FROM AR_SHOP_SHIFT
                              WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                                AND AR_DATE_STR = ''' ||
                            IN_AR_DATE_STR || ''' '
            INTO VAR_DATE_STR;
        END IF;
      ELSE
        --表头月份显示
        IF IN_PERSON_ID = '123456789' THEN
          SELECT MIN(AR.IMONTH)
            INTO VAR_DATE_STR
            FROM AR_CALENDER AR
           WHERE TO_CHAR(AR.DDATE, 'Q') =
                 TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'Q')
             AND AR.CPNY_ID = IN_CPNY_ID
             AND AR.IYEAR = SUBSTR(IN_AR_DATE_STR, 1, 4);
          --额定工时统计
        ELSIF SUBSTR(IN_FLAG, 1, 8) = 'CALENDER' THEN
          IF IN_CPNY_ID = 'SPC_HZ' THEN
            VAR_DATE_STR := '167';
          ELSE
            SELECT MIN(AR.IYEAR) || '/' ||
                   LPAD(MIN(AR.IMONTH) + SUBSTR(IN_FLAG, 9, 1), 2, 0)
              INTO VAR_MONTH
              FROM AR_CALENDER AR
             WHERE TO_CHAR(AR.DDATE, 'Q') =
                   TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'Q')
               AND AR.CPNY_ID = IN_CPNY_ID
               AND AR.IYEAR = SUBSTR(IN_AR_DATE_STR, 1, 4);
          
            SELECT COUNT(1) * 8
              INTO VAR_DATE_STR
              FROM AR_CALENDER
             WHERE CPNY_ID = IN_CPNY_ID
               AND DDATE_STR LIKE VAR_MONTH || '%'
               AND TYPEID = 1440;
          END IF;
          --实际工时
        ELSIF SUBSTR(IN_FLAG, 1, 6) = 'DETAIL' THEN
          SELECT MIN(AR.IYEAR) ||
                 LPAD(MIN(AR.IMONTH) + SUBSTR(IN_FLAG, 7, 1), 2, 0)
            INTO VAR_MONTH
            FROM AR_CALENDER AR
           WHERE TO_CHAR(AR.DDATE, 'Q') =
                 TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'Q')
             AND AR.CPNY_ID = IN_CPNY_ID
             AND AR.IYEAR = SUBSTR(IN_AR_DATE_STR, 1, 4);
        
          EXECUTE IMMEDIATE 'SELECT NVL(SUM(QUANTITY), 0)
                              FROM AR_DETAIL_' ||
                            IN_CPNY_ID || '
                             WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || '''
                               AND AR_MONTH_STR = ''' ||
                            VAR_MONTH || '''
                               AND ITEM_NO = ''141439'''
            INTO VAR_DATE_STR;
        ELSE
          --考勤状态读取
          IF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO' THEN
            VAR_SQL_STR := ' GET_CODE_NO(FINAL_CONFIRM_ITEM_NO,'''',''' ||
                           IN_CPNY_ID || ''',''AR_ITEM_NAME'') ';
          ELSIF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO_2' THEN
            VAR_SQL_STR := ' GET_CODE_NO(FINAL_CONFIRM_ITEM_NO_2,'''',''' ||
                           IN_CPNY_ID || ''',''AR_ITEM_NAME'') ';
          ELSE
            VAR_SQL_STR := IN_FLAG;
          END IF;
        
          EXECUTE IMMEDIATE 'SELECT ' || VAR_SQL_STR || '
                             FROM AR_SHOP_SHIFT_SH
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_DATE_STR = ''' ||
                            IN_AR_DATE_STR || ''' '
            INTO VAR_DATE_STR;
          IF VAR_DATE_STR IS NULL THEN
            IF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO' THEN
              VAR_SQL_STR := ' GET_GLOBAL_NAME(FINAL_CONFIRM_ITEM_NO,''zh'') ';
            ELSIF IN_FLAG = 'FINAL_CONFIRM_ITEM_NO_2' THEN
              VAR_SQL_STR := ' GET_GLOBAL_NAME(FINAL_CONFIRM_ITEM_NO_2,''zh'') ';
            ELSE
              VAR_SQL_STR := IN_FLAG;
            END IF;
          
            EXECUTE IMMEDIATE 'SELECT ' || VAR_SQL_STR || '
                               FROM AR_SHOP_SHIFT_SH
                              WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || ''' 
                                AND AR_DATE_STR = ''' ||
                              IN_AR_DATE_STR || ''' '
              INTO VAR_DATE_STR;
          END IF;
        END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
    END;
    RETURN VAR_DATE_STR;
  END AR_GET_SHIFT_VALUE;

  procedure PR_VALID_SHIFT_DATA(V_PERSON_ID IN VARCHAR2,
                                V_CPNY_ID   IN VARCHAR2,
                                V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
  
    --1:员工号验证
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[数据重复，一人一天一条数据]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (EMPID, AR_DATE_STR) IN
           (SELECT EMPID, AR_DATE_STR
              FROM AR_SHIFT_EXCEL_TEMP
             WHERE CPNY_ID = V_CPNY_ID
               AND UPLOAD_BY = V_PERSON_ID
             GROUP BY EMPID, AR_DATE_STR
            HAVING COUNT(1) > 1);
  
    --1:员工号验证
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社号不存在]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND HR.CPNY_ID = A.CPNY_ID);
  
    --1:时间验证
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[上班时间不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.SHIFT_FROM_TIME IS NOT NULL
       AND LENGTH(A.SHIFT_FROM_TIME) <> 4;
  
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[上班时间不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.SHIFT_TO_TIME IS NOT NULL
       AND LENGTH(A.SHIFT_TO_TIME) <> 4;
  
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[考勤日期不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE_YYYYMMDD(AR_DATE_STR) = 0;
  
    UPDATE AR_SHIFT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[考勤类型不能为空]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ITEM_NO IS NULL;
  
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM ORG_INFO_EXCEL_TEMP A
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND A.RESULT_FLAG = 'E';
    IF V_ERR_CNT > 0 THEN
      V_ERR_CODE := 'NG';
    ELSE
      V_ERR_CODE := 'OK';
    END IF;
  
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.PR_VALID_SHIFT_DATA -- ' ||
               SQLERRM;
  end PR_VALID_SHIFT_DATA;

  /******************************************************
  Desc: 休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_SHIFT_DATA(V_PERSON_ID IN VARCHAR2,
                                 V_CPNY_ID   IN VARCHAR2,
                                 V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_SHIFT_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      IF V_CPNY_ID IN ('HTSV', 'SPC_DL', 'HAE') THEN
      
        DELETE FROM AR_SHOP_SHIFT SHIFT
         WHERE EXISTS (SELECT 1
                  FROM AR_SHIFT_EXCEL_TEMP AR, HR_EMPLOYEE HR
                 WHERE AR.EMPID = HR.EMPID
                   AND AR.CPNY_ID = HR.CPNY_ID
                   AND AR.CPNY_ID = V_CPNY_ID
                   AND AR.UPLOAD_BY = V_PERSON_ID
                   AND HR.PERSON_ID = SHIFT.PERSON_ID
                   AND SHIFT.AR_DATE_STR =
                       TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'),
                               'YYYY/MM/DD'));
      
        INSERT INTO AR_SHOP_SHIFT
          (SEQ,
           PERSON_ID,
           AR_DATE_STR,
           SHIFT_FROM_TIME,
           SHIFT_TO_TIME,
           MINUS_LENGTH,
           ITEM_NO,
           CREATE_DATE,
           CREATED_BY,
           UPDATE_DATE,
           UPDATED_BY,
           ACTIVITY,
           CONFIRM_FROM_TIME,
           CONFIRM_TO_TIME,
           CONFIRM_MINUS_LENGTH,
           CONFIRM_ITEM_NO,
           FINAL_CONFIRM_FROM_TIME,
           FINAL_CONFIRM_TO_TIME,
           FINAL_CONFIRM_MINUS_LENGTH,
           FINAL_CONFIRM_ITEM_NO,
           WORKING_HOUR)
          select AR_SHOP_SHIFT_SEQ.NEXTVAL,
                 HR.PERSON_ID,
                 TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'), 'YYYY/MM/DD'),
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 SYSDATE,
                 V_PERSON_ID,
                 SYSDATE,
                 V_PERSON_ID,
                 0,
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 AR.WORKING_HOUR
            FROM AR_SHIFT_EXCEL_TEMP AR, HR_EMPLOYEE HR
           WHERE AR.EMPID = HR.EMPID
             AND AR.CPNY_ID = HR.CPNY_ID
             AND AR.CPNY_ID = V_CPNY_ID
             AND AR.UPLOAD_BY = V_PERSON_ID;
      
      ELSE
      
        DELETE FROM AR_SHOP_SHIFT_SH SHIFT
         WHERE EXISTS (SELECT 1
                  FROM AR_SHIFT_EXCEL_TEMP AR, HR_EMPLOYEE HR
                 WHERE AR.EMPID = HR.EMPID
                   AND AR.CPNY_ID = HR.CPNY_ID
                   AND AR.CPNY_ID = V_CPNY_ID
                   AND AR.UPLOAD_BY = V_PERSON_ID
                   AND HR.PERSON_ID = SHIFT.PERSON_ID
                   AND SHIFT.AR_DATE_STR =
                       TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'),
                               'YYYY/MM/DD'));
      
        INSERT INTO AR_SHOP_SHIFT_SH
          (SEQ,
           PERSON_ID,
           AR_DATE_STR,
           SHIFT_FROM_TIME,
           SHIFT_TO_TIME,
           MINUS_LENGTH,
           ITEM_NO,
           CREATE_DATE,
           CREATED_BY,
           UPDATE_DATE,
           UPDATED_BY,
           ACTIVITY,
           CONFIRM_FROM_TIME,
           CONFIRM_TO_TIME,
           CONFIRM_MINUS_LENGTH,
           CONFIRM_ITEM_NO,
           FINAL_CONFIRM_FROM_TIME,
           FINAL_CONFIRM_TO_TIME,
           FINAL_CONFIRM_MINUS_LENGTH,
           FINAL_CONFIRM_ITEM_NO,
           WORKING_HOUR,
           CONFIRM_WORKING_HOUR,
           FINAL_CONFIRM_WORKING_HOUR)
          select AR_SHOP_SHIFT_SEQ.NEXTVAL,
                 HR.PERSON_ID,
                 TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'), 'YYYY/MM/DD'),
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 SYSDATE,
                 V_PERSON_ID,
                 SYSDATE,
                 V_PERSON_ID,
                 0,
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 substr(AR.SHIFT_FROM_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_FROM_TIME, 3, 2),
                 substr(AR.SHIFT_TO_TIME, 1, 2) || ':' ||
                 substr(AR.SHIFT_TO_TIME, 3, 2),
                 AR.MINUS_LENGTH,
                 AR.ITEM_NO,
                 AR.WORKING_HOUR,
                 AR.WORKING_HOUR,
                 AR.WORKING_HOUR
            FROM AR_SHIFT_EXCEL_TEMP AR, HR_EMPLOYEE HR
           WHERE AR.EMPID = HR.EMPID
             AND AR.CPNY_ID = HR.CPNY_ID
             AND AR.CPNY_ID = V_CPNY_ID
             AND AR.UPLOAD_BY = V_PERSON_ID;
      END IF;
    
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
               TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'), 'YYYY/MM/DD'),
               0,
               SYSDATE,
               TO_CHAR(TO_DATE(AR.AR_DATE_STR, 'YYYYMMDD'), 'YYYY/MM/DD'),
               '排班导入'
          FROM AR_SHIFT_EXCEL_TEMP AR, HR_EMPLOYEE HR
         WHERE AR.EMPID = HR.EMPID
           AND AR.CPNY_ID = HR.CPNY_ID
           AND AR.CPNY_ID = V_CPNY_ID
           AND AR.UPLOAD_BY = V_PERSON_ID;
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM AR_SHIFT_EXCEL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
    
      V_ERR_CODE := 'OK';
      AR_DETAIL_CHANGESHIFT_PROC(V_CPNY_ID, V_RET);
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.PR_IMPORT_SHIFT_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_SHIFT_DATA;

  /******************************************************
  Desc: 店铺、工厂员工明细计算
  
  {"CODE_NO":"141439","CODENAME":"正常出勤"},
  {"CODE_NO":"141440","CODENAME":"休息"},
  {"CODE_NO":"141443","CODENAME":"旷工"},
  {"CODE_NO":"141441","CODENAME":"迟到"},
  {"CODE_NO":"141442","CODENAME":"早退"},
  {"CODE_NO":"31","CODENAME":"加班"},
  {"CODE_NO":"141454","CODENAME":"事假"},
  {"CODE_NO":"141464","CODENAME":"病假"}
  *******************************************************/
  PROCEDURE AR_DETAIL_CAL_TEMP_EMP(IN_PERSON_ID   VARCHAR2,
                                   IN_AR_DATE_STR VARCHAR2,
                                   OUT_STR        OUT VARCHAR2) IS
    V_CPNY_ID VARCHAR2(10);
  BEGIN
    --数据验证
    SELECT MAX(CPNY_ID)
      INTO V_CPNY_ID
      FROM HR_EMPLOYEE HR
     WHERE HR.PERSON_ID = IN_PERSON_ID;
  
    /*清除 AR_DETAIL 表中未上锁记录*/
    EXECUTE IMMEDIATE 'DELETE FROM AR_DETAIL_' || V_CPNY_ID ||
                      ' WHERE PERSON_ID = :PERSON_ID ' ||
                      '   AND AR_DATE_STR = :AR_DATE_STR '
      USING IN_PERSON_ID, IN_AR_DATE_STR;
  
    --打卡读取
    AR_RECORD_READ_SPC(IN_PERSON_ID,
                       IN_AR_DATE_STR,
                       V_CPNY_ID,
                       'OTHER',
                       OUT_STR);
    IF V_CPNY_ID IN ('HTSV', 'SPC_DL', 'HAE') THEN
      PKG_TEMP_EMP_PROCESS.AR_DETAIL_CAL_TEMP_BJ(IN_PERSON_ID,
                                                 IN_AR_DATE_STR,
                                                 OUT_STR);
    ELSE
      PKG_TEMP_EMP_PROCESS.AR_DETAIL_CAL_TEMP_SH(IN_PERSON_ID,
                                                 IN_AR_DATE_STR,
                                                 OUT_STR);
    END IF;
  
    /*EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID || '
     AR SET (DEPT_NO,POST_GRADE_NO) =
     (SELECT DEPTNO,POST_GRADE_NO 
        FROM HR_EMP_HISTORY_STATUS HR
       WHERE HR.PERSON_ID = AR.PERSON_ID 
         AND HR.DATE_STR = AR.AR_DATE_STR)
    WHERE DEPT_NO IS NULL';*/
  
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      OUT_STR := SQLCODE ||
                 '--ERROR: PKG_TEMP_EMP_PROCESS.AR_DETAIL_CAL_TEMP_EMP -- ' ||
                 SQLERRM;
      ROLLBACK;
  END AR_DETAIL_CAL_TEMP_EMP;

  /******************************************************
  Desc: 员工调店安排-加盟店
  *******************************************************/
  procedure PR_IMPORT_CHANGE_SHOP(V_PERSON_ID IN VARCHAR2,
                                  V_CPNY_ID   IN VARCHAR2,
                                  V_RET       IN OUT VARCHAR2) is
  BEGIN
    --更新调店信息
    UPDATE HR_EMP_HISTORY_STATUS HR
       SET HR.SHOP_DEPT_NO =
           (SELECT DEPT_NAME
              FROM ESS_CHANGE_SHOP_TEMP ESS
             WHERE ESS.EMPID = HR.EMPID
               AND ESS.CPNY_ID = HR.CPNY_ID
               AND TO_CHAR(TO_DATE(ESS.AR_DATE_STR, 'YYYYMMDD'),
                           'YYYY/MM/DD') = HR.DATE_STR)
     WHERE EXISTS (SELECT 1
              FROM ESS_CHANGE_SHOP_TEMP ESS
             WHERE ESS.EMPID = HR.EMPID
               AND ESS.CPNY_ID = HR.CPNY_ID
               AND TO_CHAR(TO_DATE(ESS.AR_DATE_STR, 'YYYYMMDD'),
                           'YYYY/MM/DD') = HR.DATE_STR);
    --数据上传成功，清理当前用户下的临时数据
    DELETE FROM ESS_CHANGE_SHOP_TEMP
     WHERE CPNY_ID = V_CPNY_ID
       AND UPLOAD_BY = V_PERSON_ID;
  
    V_RET := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.ESS_CHANGE_SHOP_TEMP -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_CHANGE_SHOP;

  /******************************************************
  Desc: 店铺、工厂员工明细计算
  
  {"CODE_NO":"141439","CODENAME":"正常出勤"},
  {"CODE_NO":"141440","CODENAME":"休息"},
  {"CODE_NO":"141443","CODENAME":"旷工"},
  {"CODE_NO":"141441","CODENAME":"迟到"},
  {"CODE_NO":"141442","CODENAME":"早退"},
  {"CODE_NO":"31","CODENAME":"加班"},
  {"CODE_NO":"141454","CODENAME":"事假"},
  {"CODE_NO":"141464","CODENAME":"病假"}
  *******************************************************/
  PROCEDURE AR_DETAIL_CAL_TEMP_BJ(IN_PERSON_ID   VARCHAR2,
                                  IN_AR_DATE_STR VARCHAR2,
                                  OUT_STR        OUT VARCHAR2) IS
    V_SHIFT_FROM_TIME     DATE;
    V_SHIFT_TO_TIME       DATE;
    V_SHIFT_FROM_TIME_STR VARCHAR2(20);
    V_SHIFT_TO_TIME_STR   VARCHAR2(20);
    V_MINUS_LENGTH        VARCHAR2(10);
    V_WORKING_HOUR        VARCHAR2(10);
    V_ITEM_NO             VARCHAR2(10);
    V_POST_FAMILY         VARCHAR2(50);
    V_POST_GRADE_NO       VARCHAR2(50);
    V_EMP_TYPE_CODE       VARCHAR2(50);
    V_DEPT_NO             VARCHAR2(50);
    V_CPNY_ID             VARCHAR2(10);
    V_SHIFT_NO            VARCHAR2(10) := '14015888'; --正常班 统一默认班次
    V_AR_MONTH            VARCHAR2(10);
    V_TYPEID              VARCHAR2(10);
    V_IS_EXISTS           VARCHAR2(20) := 'NOT EXISTS';
    V_TENGXUN_OT          VARCHAR2(20);
    V_COUNT               NUMBER;
    V_QUANTITY            NUMBER;
  
    V_STATUS_CODE VARCHAR2(20);
    V_STATUS_NAME VARCHAR2(20);
  
    VAR_FINAL_ITEM_NORMAL     VARCHAR2(10) := '141439'; -- 常量，"正常出勤"的考勤项目
    VAR_FINAL_ITEM_HOLIDAY    VARCHAR2(10) := '141440'; -- 常量，"休息"的考勤项目
    VAR_FINAL_ITEM_ABSENT     VARCHAR2(10) := '141443'; -- 常量，"旷工"的考勤项目
    VAR_FINAL_ITEM_OT         VARCHAR2(10) := '141444'; -- 常量，平日加班
    VAR_FINAL_ITEM_HOLIDAY_OT VARCHAR2(10) := '141446'; -- 常量，法定假加班
    VAR_FINAL_ITEM_EARLYDAY   VARCHAR2(10) := '141442'; -- 常量，早退
    VAR_FINAL_ITEM_TARDINESS  VARCHAR2(10) := '141441'; -- 常量，迟到
    VAR_FINAL_ITEM_TENGXUN_OT VARCHAR2(10) := '80000237'; -- 常量，腾讯加班
    VAR_FINAL_BURUJIA         INT := 141462; -- 常量，哺乳假
    VAR_FINAL_BURUJIA_AP_TYPE INT := 16415; -- 常量，哺乳假 申请类型
  
    VAR_FINAL_FULL_DAY_OT VARCHAR2(10) := '111111'; --整日加班
    
    VAR_DUTY_NO VARCHAR2(200);-- chenchao,20170602,
     VAR_NO_NORMAL_SHIFT_F VARCHAR(10);--chenchao,20170602
     VAR_FINAL_HOLIDAY_OT       INT := 141446; -- 常量，"法定加班"的考勤项目号 141446,20170602
      VAR_GROUPNO          VARCHAR2(10); --员工组号,如未分组则值为'constant',20170602
  BEGIN
    --数据验证
    SELECT HR.POST_FAMILY,
           HR.POST_GRADE_NO,
           HR.EMP_TYPE_CODE,
           HR.DEPTNO,
           IN_AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
           IN_AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
           DECODE(HR.POST_FAMILY,
                  '14015817',
                  NVL(AR.FINAL_CONFIRM_MINUS_LENGTH, -8),
                  NVL(AR.FINAL_CONFIRM_MINUS_LENGTH, -7)),
           CASE
             WHEN HR.EMP_TYPE_CODE = '14015550' THEN
              CASE--2017/06/01
                WHEN TO_NUMBER(decode(AR.FINAL_CONFIRM_MINUS_LENGTH,null,0,'NaN',0,AR.FINAL_CONFIRM_MINUS_LENGTH)) = 0 THEN
                 7
                ELSE
                 TO_NUMBER(decode(AR.FINAL_CONFIRM_MINUS_LENGTH,null,0,'NaN',0,AR.FINAL_CONFIRM_MINUS_LENGTH))
              END
             ELSE
              CASE
                WHEN WORKING_HOUR IS NULL THEN
                 CASE
                   WHEN AR.FINAL_CONFIRM_MINUS_LENGTH IS NULL AND
                        AR.FINAL_CONFIRM_ITEM_NO = VAR_FINAL_ITEM_NORMAL THEN
                    DECODE(HR.POST_FAMILY, '14015817', 8, 7)
                   WHEN decode(AR.FINAL_CONFIRM_MINUS_LENGTH,null,0,'NaN',0,AR.FINAL_CONFIRM_MINUS_LENGTH) > 0 THEN
                    DECODE(HR.POST_FAMILY, '14015817', 8, 7)
                   ELSE
                    DECODE(HR.POST_FAMILY, '14015817', 8, 7) +
                    decode(AR.FINAL_CONFIRM_MINUS_LENGTH,null,0,'NaN',0,AR.FINAL_CONFIRM_MINUS_LENGTH)
                 END
                ELSE
                 nvl(WORKING_HOUR,0) - decode(AR.FINAL_CONFIRM_MINUS_LENGTH,null,0,'NaN',0,AR.FINAL_CONFIRM_MINUS_LENGTH)
              END
           END,
           NVL(AR.FINAL_CONFIRM_ITEM_NO, VAR_FINAL_ITEM_ABSENT),
           CPNY_ID,
           HR.AR_MONTH,
           HR.STATUS_CODE,
           GET_GLOBAL_NAME(HR.STATUS_CODE, 'zh'),
           NVL(AR.PERSON_ID, 'NOT EXISTS'),
           NVL(AR.TENGXUN_OT, 0),
           DUTY_NO --20170602
      INTO V_POST_FAMILY,
           V_POST_GRADE_NO,
           V_EMP_TYPE_CODE,
           V_DEPT_NO,
           V_SHIFT_FROM_TIME_STR,
           V_SHIFT_TO_TIME_STR,
           V_MINUS_LENGTH,
           V_WORKING_HOUR,
           V_ITEM_NO,
           V_CPNY_ID,
           V_AR_MONTH,
           V_STATUS_CODE,
           V_STATUS_NAME,
           V_IS_EXISTS,
           V_TENGXUN_OT,
           VAR_DUTY_NO --20170602
      FROM HR_EMP_HISTORY_STATUS HR, AR_SHOP_SHIFT AR
     WHERE HR.PERSON_ID = AR.PERSON_ID(+)
       AND HR.DATE_STR = AR.AR_DATE_STR(+)
       AND HR.DATE_STR = IN_AR_DATE_STR
       AND HR.PERSON_ID = IN_PERSON_ID
       AND AR.ACTIVITY(+) <> 2;
  
    --字符串 转日期
    BEGIN
      SELECT CASE
               WHEN LENGTH(V_SHIFT_FROM_TIME_STR) = 16 THEN
                TO_DATE(V_SHIFT_FROM_TIME_STR, 'YYYY/MM/DD HH24:MI')
               ELSE
                NULL
             END,
             CASE
               WHEN LENGTH(V_SHIFT_TO_TIME_STR) = 16 THEN
                TO_DATE(V_SHIFT_TO_TIME_STR, 'YYYY/MM/DD HH24:MI')
               ELSE
                NULL
             END
        INTO V_SHIFT_FROM_TIME, V_SHIFT_TO_TIME
        FROM DUAL;
    EXCEPTION
      WHEN OTHERS THEN
        V_SHIFT_FROM_TIME := NULL;
        V_SHIFT_TO_TIME   := NULL;
    END;
  
    --获取日期类型   节假日为休息  其他都为平日
    SELECT TYPEID
      INTO V_TYPEID
      FROM AR_CALENDER
     WHERE DDATE_STR = IN_AR_DATE_STR
       AND CPNY_ID = V_CPNY_ID;
  
    --判断是否存在数据
    SELECT NVL(MAX(AR.PERSON_ID), 'NOT EXISTS')
      INTO V_IS_EXISTS
      FROM AR_SHOP_SHIFT AR
     WHERE AR.AR_DATE_STR = IN_AR_DATE_STR
       AND AR.PERSON_ID = IN_PERSON_ID;
  
    IF V_IS_EXISTS = 'NOT EXISTS' AND
       IN_AR_DATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD') THEN
      INSERT INTO AR_SHOP_SHIFT
        (SEQ,
         PERSON_ID,
         AR_DATE_STR,
         ITEM_NO,
         CREATE_DATE,
         UPDATE_DATE,
         ACTIVITY,
         CONFIRM_ITEM_NO,
         FINAL_CONFIRM_ITEM_NO)
        SELECT AR_SHOP_SHIFT_SEQ.NEXTVAL,
               IN_PERSON_ID,
               IN_AR_DATE_STR,
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT),
               SYSDATE,
               SYSDATE,
               0,
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT),
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT)
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1
                  FROM AR_SHOP_SHIFT AR
                 WHERE AR.PERSON_ID = IN_PERSON_ID
                   AND AR.AR_DATE_STR = IN_AR_DATE_STR);
    END IF;
  
    IF V_EMP_TYPE_CODE = '14015550' AND V_CPNY_ID = 'SPC_DL' THEN
      V_TYPEID := '1440';
    ELSE
      --法定假的加班   为法定假加班，其他为平日加班，无周末加班
      IF V_ITEM_NO = VAR_FINAL_ITEM_OT AND V_TYPEID = '1442' THEN
        V_ITEM_NO      := VAR_FINAL_ITEM_HOLIDAY_OT;
        V_MINUS_LENGTH := V_WORKING_HOUR + V_MINUS_LENGTH;
      END IF;
    
      --法定假的加班   为法定假加班，其他为平日加班，无周末加班
      IF V_ITEM_NO IN (VAR_FINAL_ITEM_NORMAL,
                       VAR_FINAL_ITEM_EARLYDAY,
                       VAR_FINAL_ITEM_TARDINESS) AND V_TYPEID = '1442' AND
         V_MINUS_LENGTH <= 0 THEN
        V_ITEM_NO      := VAR_FINAL_ITEM_HOLIDAY_OT;
        V_MINUS_LENGTH := V_WORKING_HOUR + V_MINUS_LENGTH;
      END IF;
    
      --法定整日加班
      IF V_ITEM_NO = VAR_FINAL_FULL_DAY_OT AND V_TYPEID = '1442' THEN
        V_ITEM_NO := VAR_FINAL_ITEM_HOLIDAY_OT;
      END IF;
    
      --如果排的是休息，按休息计算考勤
      IF V_TYPEID <> '1442' THEN
        IF VAR_FINAL_ITEM_HOLIDAY = V_ITEM_NO THEN
          V_TYPEID := '1441';
        ELSE
          V_TYPEID := '1440';
        END IF;
      END IF;
    END IF;
    --获取班次
    SELECT SHIFT_NO
      INTO V_SHIFT_NO
      FROM AR_SHIFT010
     WHERE SHIFT_ID =
           DECODE(V_TYPEID, '1440', 'NORMAL_SHIFT', 'REST_SHIFT')
       AND CPNY_ID = V_CPNY_ID
       AND ACTIVITY = 1;
   
    --腾讯加班计算
    IF V_TENGXUN_OT <> 0 THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
        SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
               IN_PERSON_ID,
               ITEM_NO,
               V_SHIFT_NO,
               V_SHIFT_FROM_TIME,
               V_SHIFT_TO_TIME,
               IN_AR_DATE_STR,
               V_AR_MONTH,
               V_TENGXUN_OT,
               'N',
               SUBSTR(PARAM.DATE_TYPE, 1, 4),
               SYSDATE,
               PARAM.UNIT
          FROM AR_ITEM_PARAM PARAM
         WHERE PARAM.GROUP_NO = 'constant'
           AND ITEM_NO = VAR_FINAL_ITEM_TENGXUN_OT
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1;
    END IF;
  
    /*当前项目记录置于临时表中*/
    INSERT INTO AR_DETAIL_TEMP
      (NO,
       PERSON_ID,
       ITEM_NO,
       SHIFT_NO,
       FROM_TIME,
       TO_TIME,
       AR_DATE_STR,
       AR_MONTH_STR,
       QUANTITY,
       LOCK_YN,
       DATE_TYPE,
       CREATE_DATE,
       UNIT)
      SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
             IN_PERSON_ID,
             ITEM_NO,
             V_SHIFT_NO,
             V_SHIFT_FROM_TIME,
             V_SHIFT_TO_TIME,
             IN_AR_DATE_STR,
             V_AR_MONTH,
             CASE
               WHEN ITEM_NO IN (VAR_FINAL_ITEM_NORMAL,
                                VAR_FINAL_ITEM_HOLIDAY,
                                VAR_FINAL_ITEM_ABSENT) THEN
                V_WORKING_HOUR
               WHEN ITEM_NO IN
                    (VAR_FINAL_ITEM_HOLIDAY, VAR_FINAL_ITEM_ABSENT) THEN
                TO_CHAR(DECODE(V_POST_FAMILY, '14015817', 8, 7))
               ELSE
                TO_CHAR(ABS(V_MINUS_LENGTH))
             END,
             'N',
             SUBSTR(PARAM.DATE_TYPE, 1, 4),
             SYSDATE,
             PARAM.UNIT
        FROM AR_ITEM_PARAM PARAM
       WHERE PARAM.GROUP_NO = 'constant'
         AND ITEM_NO = DECODE(V_ITEM_NO,
                              VAR_FINAL_FULL_DAY_OT,
                              VAR_FINAL_ITEM_OT,
                              V_ITEM_NO)
         AND CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 1;
  
    --插入正常出勤记录
    IF V_ITEM_NO NOT IN (VAR_FINAL_ITEM_NORMAL,
                         VAR_FINAL_ITEM_HOLIDAY,
                         VAR_FINAL_FULL_DAY_OT,
                         VAR_FINAL_ITEM_HOLIDAY_OT) THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
        SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
               IN_PERSON_ID,
               ITEM_NO,
               V_SHIFT_NO,
               V_SHIFT_FROM_TIME,
               V_SHIFT_TO_TIME,
               IN_AR_DATE_STR,
               V_AR_MONTH,
               V_WORKING_HOUR,
               'N',
               SUBSTR(PARAM.DATE_TYPE, 1, 4),
               SYSDATE,
               PARAM.UNIT
          FROM AR_ITEM_PARAM PARAM
         WHERE PARAM.GROUP_NO = 'constant'
           AND ITEM_NO = VAR_FINAL_ITEM_NORMAL
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1
           AND V_WORKING_HOUR >
               TO_CHAR(ABS(DECODE(V_ITEM_NO,
                                  VAR_FINAL_ITEM_OT,
                                  '0',
                                  V_MINUS_LENGTH)));
    END IF;
  
    --删除排班的哺乳假
    DELETE FROM AR_DETAIL_TEMP
     WHERE PERSON_ID = IN_PERSON_ID
       AND ITEM_NO = VAR_FINAL_BURUJIA;
  
    --取申请表数据 进行计算
    SELECT COUNT(1)
      INTO V_COUNT
      FROM AR_APPLY_RESULT AR
     WHERE PERSON_ID = IN_PERSON_ID
       AND AR.APPLY_TYPE = VAR_FINAL_BURUJIA_AP_TYPE
       AND IN_AR_DATE_STR BETWEEN TO_CHAR(AR.FROM_TIME, 'YYYY/MM/DD') AND
           TO_CHAR(AR.TO_TIME, 'YYYY/MM/DD');
  
    --获取日期类型   节假日为休息  其他都为平日
    SELECT NVL(SUM(QUANTITY), 0)
      INTO V_QUANTITY
      FROM AR_DETAIL_TEMP
     WHERE AR_DATE_STR = IN_AR_DATE_STR
       AND PERSON_ID = IN_PERSON_ID
       AND ITEM_NO = VAR_FINAL_ITEM_NORMAL;
  
    IF V_COUNT > 0 AND V_QUANTITY > 0 AND V_TYPEID = '1440' THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
      VALUES
        (AR_DETAIL_TEMP_SEQ.NEXTVAL,
         IN_PERSON_ID,
         VAR_FINAL_BURUJIA,
         V_SHIFT_NO,
         V_SHIFT_FROM_TIME,
         V_SHIFT_TO_TIME,
         IN_AR_DATE_STR,
         V_AR_MONTH,
         1,
         'N',
         V_TYPEID,
         SYSDATE,
         'HOUR');
    END IF;
  
    DELETE FROM AR_DETAIL_TEMP WHERE QUANTITY <= 0;
            
--------------------北京想把物流管理、资材、配送、配送管理、出货 排班的人  ，当为节假日的时候，不为休息的直接转成法定日加班这样,20170602
    BEGIN
    /*取员工所在组号,若无组信息则为'constant'*/
        SELECT GROUP_NO
          INTO VAR_GROUPNO
          FROM AR_EMP_GROUP
         WHERE PERSON_ID = IN_PERSON_ID;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          VAR_GROUPNO := 'constant';
        WHEN OTHERS THEN
          VAR_GROUPNO := 'constant';
         
      END;
       BEGIN
          /*取员工所在组号,若无组信息则为'constant'*/
          SELECT 'Y'
            INTO VAR_NO_NORMAL_SHIFT_F
            FROM AR_DYNAMIC_GROUP AG
           WHERE AG.GROUP_NO=VAR_GROUPNO
              AND AG.GROUP_ID='NO_NORMAL_SHIFT';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            VAR_NO_NORMAL_SHIFT_F := 'N';
          WHEN OTHERS THEN
           VAR_NO_NORMAL_SHIFT_F := 'N';
           
        END;
      /*IF V_CPNY_ID='HTSV' AND 
      (V_POST_FAMILY IN ('14015818','14015814') OR VAR_DUTY_NO='14015645' OR VAR_NO_NORMAL_SHIFT_F='Y') 
      THEN*/
      IF V_CPNY_ID='HTSV' AND  (VAR_DUTY_NO IN ('14016396','14016395','14015673','14015674','14016397') )
      THEN
          UPDATE AR_DETAIL_TEMP
         SET ITEM_NO = VAR_FINAL_HOLIDAY_OT
       WHERE AR_DETAIL_TEMP.DATE_TYPE=1442--法定日
         AND ITEM_NO = VAR_FINAL_ITEM_NORMAL;
      END IF;
     
     -------------------------------------------------------------------------------------------------

    
    /*汇总临时表数据插入日考勤明细表*/
    EXECUTE IMMEDIATE 'INSERT INTO AR_DETAIL_' || V_CPNY_ID ||
                      ' (PK_NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, ' ||
                      ' AR_MONTH_STR, QUANTITY, LOCK_YN, DATE_TYPE, UNIT, CREATE_DATE, POST_GRADE_NO, DEPT_NO,STATUS_CODE, STATUS_NAME) ' ||
                      ' SELECT AR_DETAIL_SEQ.NEXTVAL, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, ' ||
                      ' AR_DATE_STR, AR_MONTH_STR, QUANTITY, ''N'', DATE_TYPE, NVL(UNIT,''HOUR''), CREATE_DATE, ''' ||
                      V_POST_GRADE_NO || ''', ''' || V_DEPT_NO || ''',''' ||
                      V_STATUS_CODE || ''',''' || V_STATUS_NAME ||
                      ''' FROM AR_DETAIL_TEMP WHERE  PERSON_ID = :IN_PERSON_ID '
      USING IN_PERSON_ID;
    OUT_STR := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      OUT_STR := SQLCODE ||
                 '--ERROR: PKG_TEMP_EMP_PROCESS.AR_DETAIL_CAL_TEMP_EMP -- ' ||
                 SQLERRM;
      ROLLBACK;
  END AR_DETAIL_CAL_TEMP_BJ;

  /******************************************************
  Desc: 店铺、工厂员工明细计算
  
  {"CODE_NO":"141439","CODENAME":"正常出勤"},
  {"CODE_NO":"141440","CODENAME":"休息"},
  {"CODE_NO":"141443","CODENAME":"旷工"},
  {"CODE_NO":"141441","CODENAME":"迟到"},
  {"CODE_NO":"141442","CODENAME":"早退"},
  {"CODE_NO":"31","CODENAME":"加班"},
  {"CODE_NO":"141454","CODENAME":"事假"},
  {"CODE_NO":"141464","CODENAME":"病假"}
  *******************************************************/
  PROCEDURE AR_DETAIL_CAL_TEMP_SH(IN_PERSON_ID   VARCHAR2,
                                  IN_AR_DATE_STR VARCHAR2,
                                  OUT_STR        OUT VARCHAR2) IS
    V_SHIFT_FROM_TIME     DATE;
    V_SHIFT_TO_TIME       DATE;
    V_SHIFT_FROM_TIME_STR VARCHAR2(20);
    V_SHIFT_TO_TIME_STR   VARCHAR2(20);
    V_MINUS_LENGTH        VARCHAR2(10);
    V_WORKING_HOUR        VARCHAR2(10);
    V_ITEM_NO             VARCHAR2(10);
    V_ITEM_LEN_1          VARCHAR2(10);
    V_ITEM_NO_2           VARCHAR2(10);
    V_ITEM_LEN_2          VARCHAR2(10);
    V_POST_FAMILY         VARCHAR2(50);
    V_POST_GRADE_NO       VARCHAR2(50);
    V_DEPT_NO             VARCHAR2(50);
    V_CPNY_ID             VARCHAR2(10);
    V_SHIFT_NO            VARCHAR2(10) := '14015888'; --正常班 统一默认班次
    V_AR_MONTH            VARCHAR2(10);
    V_TYPEID              VARCHAR2(10);
    V_IS_EXISTS           VARCHAR2(20) := 'NOT EXISTS';
    V_COUNT               NUMBER;
    V_COMPANY_TYPEID      VARCHAR2(20);
  
    V_STATUS_CODE VARCHAR2(20);
    V_STATUS_NAME VARCHAR2(20);
  
    VAR_FINAL_ITEM_NORMAL     INT := 141439; -- 常量，"正常出勤"的考勤项目
    VAR_FINAL_ITEM_HOLIDAY    INT := 141440; -- 常量，"休息"的考勤项目
    VAR_FINAL_ITEM_ABSENT     INT := 141443; -- 常量，"旷工"的考勤项目
    VAR_FINAL_ITEM_HOLIDAY_OT INT := 141446; -- 常量，法定假加班
  
    VAR_FINAL_BURUJIA         INT := 141462; -- 常量，哺乳假
    VAR_FINAL_BURUJIA_AP_TYPE INT := 16415; -- 常量，哺乳假 申请类型
  
  BEGIN
  
    --数据验证
    SELECT HR.POST_FAMILY,
           HR.POST_GRADE_NO,
           HR.DEPTNO,
           IN_AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
           IN_AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
           NVL(AR.FINAL_CONFIRM_MINUS_LENGTH, 0),
           DECODE(HR.POST_FAMILY,
                  '14015817',
                  NVL(AR.FINAL_CONFIRM_WORKING_HOUR, -8),
                  NVL(AR.FINAL_CONFIRM_WORKING_HOUR, -7)),
           NVL(AR.FINAL_CONFIRM_ITEM_NO, VAR_FINAL_ITEM_ABSENT),
           FINAL_CONFIRM_ITEM_LEN_1,
           FINAL_CONFIRM_ITEM_NO_2,
           FINAL_CONFIRM_ITEM_LEN_2,
           CPNY_ID,
           HR.AR_MONTH,
           HR.STATUS_CODE,
           GET_GLOBAL_NAME(HR.STATUS_CODE, 'zh'),
           NVL(AR.PERSON_ID, 'NOT EXISTS')
      INTO V_POST_FAMILY,
           V_POST_GRADE_NO,
           V_DEPT_NO,
           V_SHIFT_FROM_TIME_STR,
           V_SHIFT_TO_TIME_STR,
           V_MINUS_LENGTH,
           V_WORKING_HOUR,
           V_ITEM_NO,
           V_ITEM_LEN_1,
           V_ITEM_NO_2,
           V_ITEM_LEN_2,
           V_CPNY_ID,
           V_AR_MONTH,
           V_STATUS_CODE,
           V_STATUS_NAME,
           V_IS_EXISTS
      FROM HR_EMP_HISTORY_STATUS HR, AR_SHOP_SHIFT_SH AR
     WHERE HR.PERSON_ID = AR.PERSON_ID(+)
       AND HR.DATE_STR = AR.AR_DATE_STR(+)
       AND HR.DATE_STR = IN_AR_DATE_STR
       AND HR.PERSON_ID = IN_PERSON_ID
       AND AR.ACTIVITY(+) <> 2;
  
    --字符串 转日期
    BEGIN
      SELECT CASE
               WHEN LENGTH(V_SHIFT_FROM_TIME_STR) = 16 THEN
                TO_DATE(V_SHIFT_FROM_TIME_STR, 'YYYY/MM/DD HH24:MI')
               ELSE
                NULL
             END,
             CASE
               WHEN LENGTH(V_SHIFT_TO_TIME_STR) = 16 THEN
                TO_DATE(V_SHIFT_TO_TIME_STR, 'YYYY/MM/DD HH24:MI')
               ELSE
                NULL
             END
        INTO V_SHIFT_FROM_TIME, V_SHIFT_TO_TIME
        FROM DUAL;
    EXCEPTION
      WHEN OTHERS THEN
        V_SHIFT_FROM_TIME := NULL;
        V_SHIFT_TO_TIME   := NULL;
    END;
  
    --获取日期类型   节假日为休息  其他都为平日
    SELECT TYPEID
      INTO V_TYPEID
      FROM AR_CALENDER
     WHERE DDATE_STR = IN_AR_DATE_STR
       AND CPNY_ID = V_CPNY_ID;
  
    --判断是否存在数据
    SELECT NVL(MAX(AR.PERSON_ID), 'NOT EXISTS')
      INTO V_IS_EXISTS
      FROM AR_SHOP_SHIFT_SH AR
     WHERE AR.AR_DATE_STR = IN_AR_DATE_STR
       AND AR.PERSON_ID = IN_PERSON_ID;
  
    IF V_IS_EXISTS = 'NOT EXISTS' AND
       IN_AR_DATE_STR < TO_CHAR(SYSDATE, 'YYYY/MM/DD') THEN
      INSERT INTO AR_SHOP_SHIFT_SH
        (SEQ,
         PERSON_ID,
         AR_DATE_STR,
         ITEM_NO,
         CREATE_DATE,
         UPDATE_DATE,
         ACTIVITY,
         CONFIRM_ITEM_NO,
         FINAL_CONFIRM_ITEM_NO)
        SELECT AR_SHOP_SHIFT_SEQ.NEXTVAL,
               IN_PERSON_ID,
               IN_AR_DATE_STR,
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT),
               SYSDATE,
               SYSDATE,
               0,
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT),
               DECODE(V_TYPEID,
                      '1442',
                      VAR_FINAL_ITEM_HOLIDAY,
                      VAR_FINAL_ITEM_ABSENT)
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1
                  FROM AR_SHOP_SHIFT AR
                 WHERE AR.PERSON_ID = IN_PERSON_ID
                   AND AR.AR_DATE_STR = IN_AR_DATE_STR);
    END IF;
  
    --法定假的加班   为法定假加班，其他为平日加班，无周末加班
    IF V_TYPEID = '1442' AND V_ITEM_NO = VAR_FINAL_ITEM_NORMAL THEN
      V_ITEM_NO := VAR_FINAL_ITEM_HOLIDAY_OT;
    END IF;
  
    --如果排的是休息，按休息计算考勤
    IF V_TYPEID <> '1442' THEN
      IF VAR_FINAL_ITEM_HOLIDAY = V_ITEM_NO THEN
        V_TYPEID := '1441';
      ELSE
        V_TYPEID := '1440';
      END IF;
    END IF;
  
    --获取班次
    SELECT SHIFT_NO
      INTO V_SHIFT_NO
      FROM AR_SHIFT010
     WHERE SHIFT_ID =
           DECODE(V_TYPEID, '1440', 'NORMAL_SHIFT', 'REST_SHIFT')
       AND CPNY_ID = V_CPNY_ID
       AND ACTIVITY = 1;
  
    /*当前项目记录置于临时表中*/
    INSERT INTO AR_DETAIL_TEMP
      (NO,
       PERSON_ID,
       ITEM_NO,
       SHIFT_NO,
       FROM_TIME,
       TO_TIME,
       AR_DATE_STR,
       AR_MONTH_STR,
       QUANTITY,
       LOCK_YN,
       DATE_TYPE,
       CREATE_DATE,
       UNIT)
      SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
             IN_PERSON_ID,
             ITEM_NO,
             V_SHIFT_NO,
             V_SHIFT_FROM_TIME,
             V_SHIFT_TO_TIME,
             IN_AR_DATE_STR,
             V_AR_MONTH,
             CASE
               WHEN ITEM_NO IN
                    (VAR_FINAL_ITEM_NORMAL, VAR_FINAL_ITEM_HOLIDAY_OT) THEN
                TO_CHAR(ABS(V_WORKING_HOUR))
               WHEN ITEM_NO IN
                    (VAR_FINAL_ITEM_HOLIDAY, VAR_FINAL_ITEM_ABSENT) THEN
                TO_CHAR(DECODE(V_POST_FAMILY, '14015817', 8, 7))
               WHEN ITEM_NO = '141462' THEN
                '1'
               ELSE
                CASE
                  WHEN TO_CHAR(ABS(NVL(V_ITEM_LEN_1, V_MINUS_LENGTH))) = 0 THEN
                   TO_CHAR(DECODE(V_POST_FAMILY, '14015817', 8, 7))
                  ELSE
                   TO_CHAR(ABS(NVL(V_ITEM_LEN_1, V_MINUS_LENGTH)))
                END
             END,
             'N',
             V_TYPEID,
             SYSDATE,
             PARAM.UNIT
        FROM AR_ITEM_PARAM PARAM
       WHERE PARAM.GROUP_NO = 'constant'
         AND ITEM_NO = V_ITEM_NO
         AND CPNY_ID = V_CPNY_ID
         AND ACTIVITY = 1;
  
    IF V_ITEM_NO_2 IS NOT NULL AND V_ITEM_LEN_2 IS NOT NULL THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
        SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
               IN_PERSON_ID,
               ITEM_NO,
               V_SHIFT_NO,
               V_SHIFT_FROM_TIME,
               V_SHIFT_TO_TIME,
               IN_AR_DATE_STR,
               V_AR_MONTH,
               V_ITEM_LEN_2,
               'N',
               V_TYPEID,
               SYSDATE,
               PARAM.UNIT
          FROM AR_ITEM_PARAM PARAM
         WHERE PARAM.GROUP_NO = 'constant'
           AND ITEM_NO = V_ITEM_NO_2
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1;
    END IF;
  
    --插入正常出勤记录
    IF V_ITEM_NO NOT IN (VAR_FINAL_ITEM_NORMAL,
                         VAR_FINAL_ITEM_HOLIDAY,
                         VAR_FINAL_ITEM_HOLIDAY_OT) THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
        SELECT AR_DETAIL_TEMP_SEQ.NEXTVAL,
               IN_PERSON_ID,
               ITEM_NO,
               V_SHIFT_NO,
               V_SHIFT_FROM_TIME,
               V_SHIFT_TO_TIME,
               IN_AR_DATE_STR,
               V_AR_MONTH,
               V_WORKING_HOUR,
               'N',
               V_TYPEID,
               SYSDATE,
               PARAM.UNIT
          FROM AR_ITEM_PARAM PARAM
         WHERE PARAM.GROUP_NO = 'constant'
           AND ITEM_NO = VAR_FINAL_ITEM_NORMAL
           AND CPNY_ID = V_CPNY_ID
           AND ACTIVITY = 1
           AND V_WORKING_HOUR > 0;
    END IF;
  
    --删除排班的哺乳假
    DELETE FROM AR_DETAIL_TEMP
     WHERE PERSON_ID = IN_PERSON_ID
       AND ITEM_NO = VAR_FINAL_BURUJIA;
  
    --取申请表数据 进行计算
    SELECT COUNT(1)
      INTO V_COUNT
      FROM AR_APPLY_RESULT AR
     WHERE PERSON_ID = IN_PERSON_ID
       AND AR.APPLY_TYPE = VAR_FINAL_BURUJIA_AP_TYPE
       AND IN_AR_DATE_STR BETWEEN TO_CHAR(AR.FROM_TIME, 'YYYY/MM/DD') AND
           TO_CHAR(AR.TO_TIME, 'YYYY/MM/DD');
  
    --获取日期类型   节假日为休息  其他都为平日
    SELECT TYPEID
      INTO V_COMPANY_TYPEID
      FROM AR_CALENDER
     WHERE DDATE_STR = IN_AR_DATE_STR
       AND CPNY_ID = V_CPNY_ID;
  
    IF V_COUNT > 0 AND ((V_COMPANY_TYPEID = '1440' AND V_CPNY_ID = 'SPC_NJ') OR
       (V_TYPEID = '1440' AND V_CPNY_ID <> 'SPC_NJ')) THEN
      INSERT INTO AR_DETAIL_TEMP
        (NO,
         PERSON_ID,
         ITEM_NO,
         SHIFT_NO,
         FROM_TIME,
         TO_TIME,
         AR_DATE_STR,
         AR_MONTH_STR,
         QUANTITY,
         LOCK_YN,
         DATE_TYPE,
         CREATE_DATE,
         UNIT)
      VALUES
        (AR_DETAIL_TEMP_SEQ.NEXTVAL,
         IN_PERSON_ID,
         VAR_FINAL_BURUJIA,
         V_SHIFT_NO,
         V_SHIFT_FROM_TIME,
         V_SHIFT_TO_TIME,
         IN_AR_DATE_STR,
         V_AR_MONTH,
         1,
         'N',
         V_TYPEID,
         SYSDATE,
         'HOUR');
    END IF;
  
    DELETE FROM AR_DETAIL_TEMP WHERE QUANTITY <= 0;
    /*汇总临时表数据插入日考勤明细表*/
    EXECUTE IMMEDIATE 'INSERT INTO AR_DETAIL_' || V_CPNY_ID ||
                      ' (PK_NO, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, AR_DATE_STR, ' ||
                      ' AR_MONTH_STR, QUANTITY, LOCK_YN, DATE_TYPE, UNIT, CREATE_DATE, POST_GRADE_NO, DEPT_NO,STATUS_CODE, STATUS_NAME) ' ||
                      ' SELECT AR_DETAIL_SEQ.NEXTVAL, PERSON_ID, ITEM_NO, FROM_TIME, TO_TIME, SHIFT_NO, ' ||
                      ' AR_DATE_STR, AR_MONTH_STR, QUANTITY, ''N'', DATE_TYPE, NVL(UNIT,''HOUR''), CREATE_DATE, ''' ||
                      V_POST_GRADE_NO || ''', ''' || V_DEPT_NO || ''',''' ||
                      V_STATUS_CODE || ''',''' || V_STATUS_NAME ||
                      ''' FROM AR_DETAIL_TEMP WHERE  PERSON_ID = :IN_PERSON_ID '
      USING IN_PERSON_ID;
    OUT_STR := 'OK';
  EXCEPTION
    WHEN OTHERS THEN
      OUT_STR := SQLCODE ||
                 '--ERROR: PKG_TEMP_EMP_PROCESS.AR_DETAIL_CAL_TEMP_EMP -- ' ||
                 SQLERRM;
      ROLLBACK;
  END AR_DETAIL_CAL_TEMP_SH;

  FUNCTION GET_AR_SHOP_LEAVE_LENGTH(IN_PERSON_ID    VARCHAR2,
                                    IN_CPNY_ID      VARCHAR2,
                                    LEAVE_FROM_TIME DATE,
                                    LEAVE_TO_TIME   DATE,
                                    APPLY_TYPE_CODE NUMBER,
                                    IN_POST_FAMILY  VARCHAR2) RETURN NUMBER IS
    VAR_APPLY_LENGTH    NUMBER := 0;
    VAR_LEAVE_FROM_TIME DATE;
    VAR_LEAVE_TO_TIME   DATE;
    V_TYPEID            VARCHAR2(10);
    VAR_IN_DATE         DATE;
    VAR_DAY_LENGTH      NUMBER;
    VAR_DATE_TYPE       VARCHAR2(30); --休假的适用日期类型有效期
    VAR_ITEM_NO         VARCHAR2(20);
  
  BEGIN
    VAR_APPLY_LENGTH := 0;
    --leave apply start date
    VAR_LEAVE_FROM_TIME := LEAVE_FROM_TIME;
    --leave apply end date
    VAR_LEAVE_TO_TIME := LEAVE_TO_TIME;
  
    VAR_IN_DATE := VAR_LEAVE_FROM_TIME;
  
    --工厂员工8小时一天 其他7小时
    IF IN_POST_FAMILY IN ('14015817', '14015818') THEN
      VAR_DAY_LENGTH := 8;
    ELSE
      VAR_DAY_LENGTH := 7;
    END IF;
  
    --获取申请休假的日期有效期
    BEGIN
      SELECT DISTINCT AIP.DATE_TYPE
        INTO VAR_DATE_TYPE
        FROM AR_ITEM_PARAM AIP
       WHERE AIP.CPNY_ID = IN_CPNY_ID
         AND AIP.APPLY_TYPE = APPLY_TYPE_CODE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_DATE_TYPE := '1440';
      WHEN OTHERS THEN
        VAR_DATE_TYPE := '1440';
    END;
  
    IF IN_CPNY_ID = 'SPC_NJ' AND APPLY_TYPE_CODE = '16415' THEN
      SELECT COUNT(1) * VAR_DAY_LENGTH
        INTO VAR_APPLY_LENGTH
        FROM AR_CALENDER AR
       WHERE AR.CPNY_ID = IN_CPNY_ID
         AND AR.TYPEID = '1440'
         AND AR.DDATE_STR BETWEEN TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD') AND
             TO_CHAR(LEAVE_TO_TIME, 'YYYY/MM/DD');
    
    ELSE
      IF TO_CHAR(LEAVE_FROM_TIME, 'YYYYMMDD') =
         TO_CHAR(LEAVE_TO_TIME, 'YYYYMMDD') THEN
      
        --获取日期类型   节假日为休息  其他都为平日
        SELECT TYPEID
          INTO V_TYPEID
          FROM AR_CALENDER
         WHERE DDATE_STR = TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD')
           AND CPNY_ID = IN_CPNY_ID;
        IF IN_CPNY_ID IN ('HTSV', 'HAE', 'SPC_DL') THEN
          SELECT NVL(MAX(FINAL_CONFIRM_ITEM_NO), '11111')
            INTO VAR_ITEM_NO
            FROM AR_SHOP_SHIFT
           WHERE PERSON_ID = IN_PERSON_ID
             AND AR_DATE_STR = TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD');
        ELSE
          SELECT NVL(MAX(FINAL_CONFIRM_ITEM_NO), '11111')
            INTO VAR_ITEM_NO
            FROM AR_SHOP_SHIFT_SH
           WHERE PERSON_ID = IN_PERSON_ID
             AND AR_DATE_STR = TO_CHAR(LEAVE_FROM_TIME, 'YYYY/MM/DD');
        END IF;
        --休息按周末计算
        IF VAR_ITEM_NO = '141440' THEN
          V_TYPEID := '1441';
        ELSIF V_TYPEID <> '1442' THEN
          V_TYPEID := '1440';
        END IF;
      
        IF VAR_DATE_TYPE LIKE '%' || V_TYPEID || '%' THEN
          VAR_APPLY_LENGTH := (LEAVE_TO_TIME - LEAVE_FROM_TIME) * 24;
          IF VAR_APPLY_LENGTH = 0 OR VAR_APPLY_LENGTH > VAR_DAY_LENGTH THEN
            VAR_APPLY_LENGTH := VAR_DAY_LENGTH;
          END IF;
        END IF;
      ELSE
        --请假日期时间段循环
        WHILE VAR_LEAVE_TO_TIME >= VAR_IN_DATE - 1 / 24 LOOP
          BEGIN
            --获取日期类型   节假日为休息  其他都为平日
            SELECT TYPEID
              INTO V_TYPEID
              FROM AR_CALENDER
             WHERE DDATE_STR = TO_CHAR(VAR_IN_DATE, 'YYYY/MM/DD')
               AND CPNY_ID = IN_CPNY_ID;
          
            IF IN_CPNY_ID IN ('HTSV', 'HAE', 'SPC_DL') THEN
              SELECT NVL(MAX(FINAL_CONFIRM_ITEM_NO), '11111')
                INTO VAR_ITEM_NO
                FROM AR_SHOP_SHIFT
               WHERE PERSON_ID = IN_PERSON_ID
                 AND AR_DATE_STR = TO_CHAR(VAR_IN_DATE, 'YYYY/MM/DD');
            ELSE
              SELECT NVL(MAX(FINAL_CONFIRM_ITEM_NO), '11111')
                INTO VAR_ITEM_NO
                FROM AR_SHOP_SHIFT_SH
               WHERE PERSON_ID = IN_PERSON_ID
                 AND AR_DATE_STR = TO_CHAR(VAR_IN_DATE, 'YYYY/MM/DD');
            END IF;
            --休息按周末计算
            IF VAR_ITEM_NO = '141440' THEN
              V_TYPEID := '1441';
            ELSIF V_TYPEID <> '1442' THEN
              V_TYPEID := '1440';
            END IF;
          
            IF VAR_DATE_TYPE LIKE '%' || V_TYPEID || '%' THEN
              /*班次循环 请假时间与班次时间对比*/
              VAR_APPLY_LENGTH := VAR_APPLY_LENGTH + VAR_DAY_LENGTH;
            END IF;
            --日期自增，循环
            VAR_IN_DATE := VAR_IN_DATE + 1;
          END;
        END LOOP;
      END IF;
    END IF;
    --计算的结果如果有小数，保留两位小数
    VAR_APPLY_LENGTH := ROUND(VAR_APPLY_LENGTH, 2);
  
    RETURN VAR_APPLY_LENGTH;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END;

  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
    val := TO_DATE('2016/01/14 ' || nvl(V_DATE, 'a'), 'YYYY/MM/DD HH24:MI');
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE;

  /*****************
  验证字符串是否为日期类型
  ******************/
  FUNCTION ISDATE_YYYYMMDD(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
    val := TO_DATE(nvl(V_DATE, 'a'), 'YYYYMMDD');
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE_YYYYMMDD;

  FUNCTION FN_GET_SUMMATY(V_PERSON_ID    IN VARCHAR2,
                          V_AR_FROM_DATE IN VARCHAR2,
                          V_AR_TO_DATE   IN VARCHAR2,
                          V_ITEM_TYPE    IN VARCHAR2) RETURN INT IS
    VAR_CPNY_ID VARCHAR2(10);
    VAR_SQL_STR VARCHAR2(3000);
    VAR_RESULT  INT;
  BEGIN
    SELECT CPNY_ID
      INTO VAR_CPNY_ID
      FROM HR_EMPLOYEE
     WHERE PERSON_ID = V_PERSON_ID;
  
    IF V_ITEM_TYPE = 'ACTUAL_WORK_DAYS' THEN
      VAR_SQL_STR := 'SELECT COUNT(1) FROM (SELECT AR_DATE_STR
		          FROM AR_DETAIL_' || VAR_CPNY_ID ||
                     ' AR 
		       	 WHERE AR.PERSON_ID = ''' || V_PERSON_ID || '''
	            AND AR.DATE_TYPE = ''1440''';
      IF V_AR_FROM_DATE IS NOT NULL THEN
        VAR_SQL_STR := VAR_SQL_STR || ' AND AR.AR_DATE_STR >= ''' ||
                       V_AR_FROM_DATE || '''';
      END IF;
      IF V_AR_TO_DATE IS NOT NULL THEN
        VAR_SQL_STR := VAR_SQL_STR || ' AND AR.AR_DATE_STR <= ''' ||
                       V_AR_TO_DATE || '''';
      END IF;
      VAR_SQL_STR := VAR_SQL_STR || ' GROUP BY AR_DATE_STR )';
    
      EXECUTE IMMEDIATE VAR_SQL_STR
        INTO VAR_RESULT;
    END IF;
    RETURN VAR_RESULT;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END FN_GET_SUMMATY;

  /******************************
     获取日考勤明细
  *******************************/
  FUNCTION AR_GET_DETAIL_VALUE(IN_PERSON_ID   VARCHAR2,
                               IN_AR_DATE_STR VARCHAR2,
                               IN_CPNY_ID     VARCHAR2)
  
   RETURN VARCHAR2 IS
    VAR_DATE_STR    VARCHAR2(20);
    VAR_DATE_TYPE   VARCHAR2(20);
    VAR_QUANTITY    NUMBER(4, 2) := 0;
    VAR_AR_DATE_STR VARCHAR2(20) := SUBSTR(IN_AR_DATE_STR, 1, 4) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 5, 2) || '/' ||
                                    SUBSTR(IN_AR_DATE_STR, 7, 2);
  
  BEGIN
    BEGIN
      EXECUTE IMMEDIATE 'SELECT MAX(DATE_TYPE)
                           FROM AR_DETAIL_' ||
                        IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' ||
                        VAR_AR_DATE_STR || ''' '
        INTO VAR_DATE_TYPE;
      IF VAR_DATE_TYPE IS NULL THEN
        VAR_DATE_STR := ' ';
      ELSIF VAR_DATE_TYPE = '1440' THEN
        EXECUTE IMMEDIATE 'SELECT GET_GLOBAL_NAME(MAX(ITEM_NO),''zh''),SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || ' AR
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' ||
                          VAR_AR_DATE_STR || ''' 
                           AND EXISTS (SELECT 1
                                FROM AR_ITEM
                               WHERE AR_ITEM.ITEM_NO = AR.ITEM_NO
                                 AND AR_ITEM.ITEM_GROUP_CODE = ''1431'')'
          INTO VAR_DATE_STR, VAR_QUANTITY;
        IF VAR_QUANTITY > 0 THEN
          VAR_DATE_STR := REPLACE(VAR_DATE_STR, '假', '') || VAR_QUANTITY;
        ELSE
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                            IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                            AND AR_DATE_STR = ''' ||
                            VAR_AR_DATE_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015981'',''218198'',''141444'',''14016213'')'
            INTO VAR_QUANTITY;
          IF VAR_QUANTITY > 0 THEN
            VAR_DATE_STR := VAR_QUANTITY;
          ELSE
            EXECUTE IMMEDIATE 'SELECT GET_GLOBAL_NAME(MAX(ITEM_NO),''zh''),SUM(QUANTITY)
                             FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || ''' 
                              AND AR_DATE_STR = ''' ||
                              VAR_AR_DATE_STR || ''' 
                             AND ITEM_NO IN ( ''141443'',''14015448'')'
              INTO VAR_DATE_STR, VAR_QUANTITY;
            IF VAR_QUANTITY > 0 THEN
              VAR_DATE_STR := SUBSTR(VAR_DATE_STR, 1, 1) || VAR_QUANTITY;
            END IF;
          END IF;
        END IF;
      ELSE
      
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                             FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                            WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                              AND AR_DATE_STR = ''' ||
                          VAR_AR_DATE_STR || ''' 
                            AND ITEM_NO IN (''14016214'',
                                            ''278598'',
                                            ''278599'',
                                            ''141445'',
                                            ''141446'',
                                            ''141452'',
                                            ''141453''
                                            )'
          INTO VAR_QUANTITY;
        IF VAR_QUANTITY > 0 THEN
          VAR_DATE_STR := VAR_QUANTITY || '';
        ELSE
          VAR_DATE_STR := '休';
        END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
    END;
    RETURN VAR_DATE_STR;
  END AR_GET_DETAIL_VALUE;

  /******************************
     获取日考勤汇总
  *******************************/
  FUNCTION AR_GET_SUMMARY_VALUE(IN_PERSON_ID    VARCHAR2,
                                IN_AR_MONTH_STR VARCHAR2,
                                IN_CPNY_ID      VARCHAR2,
                                IN_POST_FAMILY  VARCHAR2,
                                IN_TYPE         VARCHAR2)
  
   RETURN VARCHAR2 IS
    VAR_DATE_STR      VARCHAR2(50);
    VAR_QUANTITY      NUMBER(9, 2) := 0;
    VAR_TEMP          NUMBER(9, 2) := 0;
    VAR_EMP_TYPE_CODE VARCHAR2(20);
    VAR_FIX_OT_LENGTH NUMBER(9, 2) := 0;
    VAR_QUANTITY1      NUMBER(9, 2) := 0;
  BEGIN
    BEGIN
      IF IN_TYPE = 'NOATT' THEN
      
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND DATE_TYPE = ''1440'' 
                     GROUP BY AR_DATE_STR)'
          INTO VAR_TEMP;
      
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND DATE_TYPE = ''1440'' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14015981'',''218198'',''141444'',''14016213'')
                     GROUP BY AR_DATE_STR)'
          INTO VAR_QUANTITY;
        VAR_QUANTITY := VAR_TEMP - VAR_QUANTITY;
      ELSIF IN_TYPE = 'ATT' THEN
        EXECUTE IMMEDIATE 'SELECT COUNT(1) FROM (SELECT COUNT(1)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''14016213'',
                                        ''141468'',
                                        ''14013806'',
                                        ''14013807''
                                        )
                     GROUP BY AR_DATE_STR)'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'WORK_HOUR' THEN
          ---除去加班转调休时长 加上使用调休时长 后加MXQ
       IF IN_CPNY_ID = 'HTSV' THEN 
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141462'',
                                        ''14013845''
                                        )'
          INTO VAR_QUANTITY;
        ELSE
                  EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''14016213'',
                                        ''141462''
                                        )'
          INTO VAR_QUANTITY;
        END IF ;
       VAR_QUANTITY := VAR_QUANTITY - VAR_QUANTITY1; 
      ELSIF IN_TYPE = 'OT1' THEN
      
        IF IN_CPNY_ID IN ('SPC_SH', 'SPC_NJ', 'SPC_HZ') AND
           PKG_TEMP_EMP_PROCESS.GET_EMP_TYPE_FLAG(IN_CPNY_ID,
                                                  IN_PERSON_ID,
                                                  IN_POST_FAMILY) = 1 THEN
          SELECT MAX(EMP_TYPE_CODE)
            INTO VAR_EMP_TYPE_CODE
            FROM HR_EMPLOYEE
           WHERE PERSON_ID = IN_PERSON_ID;
        
          IF VAR_EMP_TYPE_CODE = '14015550' THEN
            VAR_QUANTITY := 0;
          ELSE
            EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                              IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                              IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                              IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''14016214'',
                                        ''14015981'',
                                        ''278598'',
                                        ''278599'',
                                        ''218198'',
                                        ''141444'',
                                        ''141445'',
                                        ''141446'',
                                        ''141452'',
                                        ''141453'',
                                        ''141459'',
                                        ''14016213'',
                                        ''141462''
                                        )'
              INTO VAR_QUANTITY;
            IF VAR_QUANTITY > 0 THEN
              --SPC_HZ 杭州额定工时167 不变
              IF IN_CPNY_ID = 'SPC_HZ' THEN
                VAR_TEMP := 167;
              ELSE
                SELECT COUNT(1) * 8
                  INTO VAR_TEMP
                  FROM AR_CALENDER AR
                 WHERE CPNY_ID = IN_CPNY_ID
                   AND AR.TYPEID = 1440
                   AND DDATE_STR LIKE SUBSTR(IN_AR_MONTH_STR, 1, 4) || '/' ||
                       SUBSTR(IN_AR_MONTH_STR, 5, 2) || '%'
                   AND EXISTS
                 (SELECT 1
                          FROM HR_EMP_HISTORY_STATUS HR
                         WHERE HR.DATE_STR = AR.DDATE_STR
                           AND HR.PERSON_ID = IN_PERSON_ID);
              END IF;
              IF IN_CPNY_ID = 'SPC_SH' THEN
                EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                                  IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                                  IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                                  IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''218198'',''141444'',''141456'',
                               ''141455'',''141458'',''141459'',''141460'',''141461'',''141462'',''141464'',
                               ''141465'',''217878'',''218125'',''9300''
                                        )'
                           ---2017.06.02 看下是不是状态多了
                  INTO VAR_QUANTITY;
              ELSE
                EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                                  IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                                  IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                                  IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141439'',''14015448'',''218198'',''141444'',''141456'',''141459'',''141462''
                                        )'
                  INTO VAR_QUANTITY;
              END IF;
            
              VAR_QUANTITY := VAR_QUANTITY - VAR_TEMP;
            ELSE
              VAR_QUANTITY := 0;
            END IF;
          END IF;
        ELSIF IN_CPNY_ID IN ('HTSV') THEN
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                            IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                            IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''218198'',''141444''
                                        )'
            INTO VAR_QUANTITY;
          --去掉固定加班小时数
         /** SELECT  NVL(MAX(FIX_OT_LENGTH),0)   INTO VAR_FIX_OT_LENGTH
            FROM AR_FIX_OT
           WHERE PERSON_ID = IN_PERSON_ID
              and IN_AR_MONTH_STR >= START_DATE
              AND IN_AR_MONTH_STR <= END_DATE;
             VAR_QUANTITY := VAR_QUANTITY - VAR_FIX_OT_LENGTH;
             IF VAR_QUANTITY < 0 THEN 
               VAR_QUANTITY :=0;
             END IF;**/
        ELSE
          EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                            IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                            IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''218198'',''141444''
                                        )'
            INTO VAR_QUANTITY;
        END IF;
      ELSIF IN_TYPE = 'OT2' THEN 
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141445'',''278598''
                                        )'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'OT3' THEN
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141446'',''278599''
                                        )'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'TENCENT_OT' THEN
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''80000237'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'LEAVE' THEN
        --休假查询时IN_POST_FAMILY  为item_no
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO = ''' ||
                          IN_POST_FAMILY || ''''
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'NURSING_LEAVE' THEN
        --哺乳假
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141462'',''14013787'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'TARDINESS_EARLYDAY' THEN
        --迟到早退
        EXECUTE IMMEDIATE 'SELECT COUNT(1)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141441'',''141442'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'ABSENTEEISM' THEN
        --旷工
        EXECUTE IMMEDIATE 'SELECT COUNT(1)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                           AND ITEM_NO IN (''141443'')'
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'OTHER_LEAVE' THEN
        --除事假、病假意外其它假别
        EXECUTE IMMEDIATE 'SELECT SUM(QUANTITY)
                           FROM AR_DETAIL_' ||
                          IN_CPNY_ID || '
                          WHERE PERSON_ID = ''' ||
                          IN_PERSON_ID || ''' 
                            AND AR_MONTH_STR = ''' ||
                          IN_AR_MONTH_STR || ''' 
                          AND ITEM_NO IN (SELECT ITEM_NO FROM AR_ITEM 
                                       WHERE ITEM_GROUP_CODE = ''1431'' 
                                             AND ACTIVITY = ''1'' 
                                             AND ITEM_NO NOT IN (''141454'',''141465''))'
        
          INTO VAR_QUANTITY;
      ELSIF IN_TYPE = 'ALMUERZO' THEN
      
        SELECT MAX(EMP_TYPE_CODE)
          INTO VAR_EMP_TYPE_CODE
          FROM HR_EMPLOYEE
         WHERE PERSON_ID = IN_PERSON_ID;
      
         IF VAR_EMP_TYPE_CODE = '14015550' THEN
              VAR_QUANTITY := 0;
         ELSE
              --正餐
              EXECUTE IMMEDIATE 'SELECT COUNT(1)
                               FROM AR_DETAIL_' ||
                                IN_CPNY_ID || '
                              WHERE PERSON_ID = ''' ||
                                IN_PERSON_ID || ''' 
                                AND AR_MONTH_STR = ''' ||
                                IN_AR_MONTH_STR || ''' 
                              AND ITEM_NO IN (''141439'',''141446'',''278599'',''14016214'')
                              AND QUANTITY >= 4'
                INTO VAR_QUANTITY;
          END IF;
      END IF;
      IF IN_CPNY_ID = 'HTSV' THEN
        IF IN_TYPE = 'EWAICANBU_BJ' THEN
          --北京餐补额外
          EXECUTE IMMEDIATE 'SELECT COUNT(1)
                             FROM AR_DETAIL_'||IN_CPNY_ID ||'
                            WHERE PERSON_ID = '''||IN_PERSON_ID ||''' 
                            AND AR_MONTH_STR = '''||IN_AR_MONTH_STR||''' 
                            AND ITEM_NO IN (''14016214'',
                                            ''80000249'', 
                                            ''14015981'',
                                            ''278598'', 
                                            ''218198'',
                                            ''141444'',
                                            ''141445'', 
                                            ''141452'',
                                            ''141453'',
                                            ''14016213'',
                                            ''80000237''
                                            )
                            AND QUANTITY >= 4'
            INTO VAR_QUANTITY; 
        ELSIF IN_TYPE = 'ALLOWANCE' THEN
          --收银津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(ALLOWANCE,0))
                             FROM AR_SHOP_SHIFT
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND TO_CHAR(TO_DATE(AR_date_str,''YYYY/MM/DD''),''YYYYMM'') = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;
        ELSIF IN_TYPE = 'P_SPCIALSHOP_SUB' THEN
          --特殊店铺补助
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SPCIALSHOP_SUB,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = '''||IN_PERSON_ID||''' 
                              AND AR_MONTH = '''||IN_AR_MONTH_STR ||''''
            INTO VAR_QUANTITY;   
        ELSIF IN_TYPE = 'P_ACTIVITY_FEE' THEN
          --活动费 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_ACTIVITY_FEE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;
         ELSIF IN_TYPE = 'P_SHOP_SUB' THEN
          --店铺补助 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SHOP_SUB,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_HEALTH_BT' THEN
          --卫生津贴 
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_HEALTH_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_PINZHI_BT' THEN
          --品质津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_PINZHI_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_ZHIWU_BT' THEN
          --职务津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_ZHIWU_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_SHENGCHAN_BT' THEN
          --生产津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_SHENGCHAN_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_MULTIFUNCTIONAL_SUB' THEN
          --多功能技师补助
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_MULTIFUNCTIONAL_SUB,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'LUNCH_ALLOWANCE' THEN
          --餐补
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(LUNCH_ALLOWANCE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_GAOWEN_BT' THEN
          --高温津贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_GAOWEN_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_LENGDONG_BT' THEN
          --冷冻补贴
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_LENGDONG_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_YEBU_BT' THEN
          --夜补奖金
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_YEBU_BT,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;   
         ELSIF IN_TYPE = 'P_TRAIN_FEE' THEN
          --扣除培训费用
          EXECUTE IMMEDIATE 'SELECT SUM(NVL(P_TRAIN_FEE,0))
                             FROM AR_DETAIL_CONFIRM
                            WHERE PERSON_ID = ''' ||
                            IN_PERSON_ID || ''' 
                              AND AR_MONTH = ''' ||
                            IN_AR_MONTH_STR || ''''
            INTO VAR_QUANTITY;     
        END IF;
      END IF;
      IF VAR_QUANTITY <= 0 THEN
        VAR_DATE_STR := ' ';
      ELSE
        VAR_DATE_STR := VAR_QUANTITY || '';
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_DATE_STR := '';
    END;
    RETURN VAR_DATE_STR;
  END AR_GET_SUMMARY_VALUE;

  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_INIT(V_AR_MONTH IN VARCHAR2,
                            V_CPNY_ID  IN VARCHAR2,
                            V_RET      IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';
  
    --大连的 只确认车间生成的
    IF V_CPNY_ID = 'SPC_DL' THEN
      INSERT INTO AR_DETAIL_CONFIRM
        (AR_MONTH, CPNY_ID, PERSON_ID, ACTIVITY)
        SELECT V_AR_MONTH, V_CPNY_ID, HR.PERSON_ID, 0
          FROM HR_EMPLOYEE HR
         WHERE CPNY_ID = V_CPNY_ID
           AND HR.EMPID NOT LIKE '111111%'
           AND HR.DATE_STARTED <
               ADD_MONTHS(TO_DATE(V_AR_MONTH, 'YYYYMM'), 1)
           AND (HR.DATE_LEFT IS NULL OR
               HR.DATE_LEFT > TO_DATE(V_AR_MONTH, 'YYYYMM'))
           AND NOT EXISTS (SELECT 1
                  FROM AR_DETAIL_CONFIRM AR
                 WHERE AR.PERSON_ID = HR.PERSON_ID
                   AND AR.AR_MONTH = V_AR_MONTH)
           AND (HR.POST_FAMILY IN ('14015817', '14015818') OR
               HR.PERSON_ID IN
               (SELECT B.PERSON_ID
                   FROM AR_DYNAMIC_GROUP A, AR_EMP_GROUP B
                  WHERE A.GROUP_NO = B.GROUP_NO
                    AND A.GROUP_ID = 'NO_NORMAL_SHIFT'
                    AND A.CPNY_ID = 'SPC_DL'));
    ELSE
      INSERT INTO AR_DETAIL_CONFIRM
        (AR_MONTH, CPNY_ID, PERSON_ID, ACTIVITY)
        SELECT V_AR_MONTH, V_CPNY_ID, HR.PERSON_ID, 0
          FROM HR_EMPLOYEE HR
         WHERE HR.EMPID NOT LIKE '111111%'
           AND CPNY_ID = V_CPNY_ID
           AND HR.DATE_STARTED <
               ADD_MONTHS(TO_DATE(V_AR_MONTH, 'YYYYMM'), 1)
           AND (HR.DATE_LEFT IS NULL OR
               HR.DATE_LEFT > TO_DATE(V_AR_MONTH, 'YYYYMM'))
           AND NOT EXISTS (SELECT 1
                  FROM AR_DETAIL_CONFIRM AR
                 WHERE AR.PERSON_ID = HR.PERSON_ID
                   AND AR.AR_MONTH = V_AR_MONTH);
    END IF;
  
    DELETE FROM AR_DETAIL_CONFIRM AR
     WHERE AR_MONTH = V_AR_MONTH
       AND CPNY_ID = V_CPNY_ID
       AND NOT EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.PERSON_ID = AR.PERSON_ID
               AND HR.EMPID NOT LIKE '111111%'
               AND CPNY_ID = V_CPNY_ID
               AND HR.DATE_STARTED <
                   ADD_MONTHS(TO_DATE(V_AR_MONTH, 'YYYYMM'), 1)
               AND (HR.DATE_LEFT IS NULL OR
                   HR.DATE_LEFT > TO_DATE(V_AR_MONTH, 'YYYYMM')));
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_INIT -- ' ||
               SQLERRM;
  end AR_SUMMARY_INIT;
  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_APPLY(V_PERSON_ID IN VARCHAR2,
                             V_AR_MONTH  IN VARCHAR2,
                             V_CPNY_ID   IN VARCHAR2,
                             V_EMPIDS    IN VARCHAR2,
                             V_RET       IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM CON
       SET ACTIVITY = 3, CREATE_DATE = SYSDATE, CREATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND PERSON_ID IN (' || V_EMPIDS || ')';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID ||
                      ' CON
       SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || ''' 
     WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
       AND LOCK_YN = ''N'' 
       AND PERSON_ID IN (' || V_EMPIDS || ')';
    /*EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID || ' CON
      SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' || V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''N''
      AND EXISTS (SELECT 1
             FROM HR_EMPLOYEE HR, AR_SUPERVISOR_INFO AR
            WHERE HR.DEPTNO = AR.DEPTNO
              AND AR.PERSON_ID = ''' || V_PERSON_ID || ''' 
              AND HR.CPNY_ID = ''' || V_CPNY_ID || ''' 
              AND CON.PERSON_ID = HR.PERSON_ID)';*/
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_APPLY -- ' ||
               SQLERRM;
  end AR_SUMMARY_APPLY;

  /******************************
     月考勤确认申请
  *******************************/
  PROCEDURE AR_SUMMARY_CONFIRM(V_PERSON_ID IN VARCHAR2,
                               V_AR_MONTH  IN VARCHAR2,
                               V_CPNY_ID   IN VARCHAR2,
                               V_EMPIDS    IN VARCHAR2,
                               V_ACTIVITY  IN VARCHAR2,
                               V_RET       IN OUT VARCHAR2) is
  
  BEGIN
    V_RET := 'OK';
  
    EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM CON
       SET ACTIVITY = ' || V_ACTIVITY ||
                      ', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND ACTIVITY = 3
       AND PERSON_ID IN (' || V_EMPIDS || ')';
  --否决
    IF V_ACTIVITY = 2 THEN
      EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID ||
                        ' CON
      SET LOCK_YN = ''N'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                        V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''Y''
      AND PERSON_ID IN (' || V_EMPIDS || ')';
      
          EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_CONFIRM CON
       SET ACTIVITY = ' || V_ACTIVITY ||
                      ', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' ||
                      V_PERSON_ID || '''
     WHERE AR_MONTH = ''' || V_AR_MONTH || '''
       AND PERSON_ID IN (' || V_EMPIDS || ')';
    END IF;
    --通过
    IF V_ACTIVITY = 1 THEN
      IF V_CPNY_ID = 'HTSV'THEN 
        PKG_TEMP_EMP_PROCESS.AR_PA_SUMMARY_HTSV(V_PERSON_ID ,
                                 V_AR_MONTH  ,
                                 V_EMPIDS   ,
                                 V_RET);
      END IF;
    END IF;
    /*EXECUTE IMMEDIATE 'UPDATE AR_DETAIL_' || V_CPNY_ID || ' CON
      SET LOCK_YN = ''Y'', UPDATE_DATE = SYSDATE, UPDATED_BY = ''' || V_PERSON_ID || ''' 
    WHERE AR_MONTH_STR = ''' || V_AR_MONTH || ''' 
      AND LOCK_YN = ''N''
      AND EXISTS (SELECT 1
             FROM HR_EMPLOYEE HR, AR_SUPERVISOR_INFO AR
            WHERE HR.DEPTNO = AR.DEPTNO
              AND AR.PERSON_ID = ''' || V_PERSON_ID || ''' 
              AND HR.CPNY_ID = ''' || V_CPNY_ID || ''' 
              AND CON.PERSON_ID = HR.PERSON_ID)';*/
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_SUMMARY_CONFIRM -- ' ||
               SQLERRM;
  end AR_SUMMARY_CONFIRM;

  /*****************
  获取人员的计算类型 排班 or 班次
  ******************/
  FUNCTION GET_EMP_TYPE_FLAG(IN_CPNY_ID     VARCHAR2,
                             IN_PERSON_ID   VARCHAR2,
                             IN_POST_FAMILY VARCHAR2) RETURN INT IS
    VAR_CNT INT := 0;
    VAR_DUTY_NO VARCHAR2(30);
  BEGIN
    SELECT DUTY_NO INTO VAR_DUTY_NO FROM HR_EMPLOYEE WHERE PERSON_ID  = IN_PERSON_ID;
    
    IF IN_POST_FAMILY IN ('14015816', '14015815') OR
       (IN_POST_FAMILY = '14015817' AND IN_CPNY_ID IN ('HTSV', 'SPC_SH')) OR
       ((IN_POST_FAMILY IN ('14015814', '14015818') OR VAR_DUTY_NO IN ('14015672','80000008')) AND
       IN_CPNY_ID = 'SPC_SH') THEN
    
      RETURN 1;
    ELSE
      SELECT COUNT(1)
        INTO VAR_CNT
        FROM AR_DYNAMIC_GROUP A, AR_EMP_GROUP B
       WHERE A.GROUP_NO = B.GROUP_NO
         AND A.GROUP_ID = 'SHOP_SHIFT'
         AND A.CPNY_ID = IN_CPNY_ID
         AND B.PERSON_ID = IN_PERSON_ID;
      IF VAR_CNT > 0 THEN
        RETURN 1;
      ELSE
        RETURN 0;
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END GET_EMP_TYPE_FLAG;

  /*****************
  是否是北京物流员工  北京物流  周末加班按平日计算
  ******************/
  FUNCTION GET_WULIU_FLAG(IN_PERSON_ID VARCHAR2) RETURN INT IS
    VAR_CNT INT := 0;
  BEGIN
    SELECT COUNT(1)
      INTO VAR_CNT
      FROM HR_EMPLOYEE HR
     WHERE HR.PERSON_ID = IN_PERSON_ID
       AND HR.POSITION = '14016385'
       AND EXISTS
     (SELECT B1.DEPTID
              FROM HR_DEPARTMENT B1
             WHERE B1.DEPTNO = HR.DEPTNO
             START WITH B1.DEPTNO = 'BJ060301'
            CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO);
  
    IF VAR_CNT > 0 THEN
      RETURN 1;
    ELSE
      RETURN 0;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END GET_WULIU_FLAG;

  /*****************
  是否是北京物流员工  北京物流  周末加班按平日计算
  ******************/
  FUNCTION GET_DEPT_FLAG(IN_DEPT_NO VARCHAR2) RETURN INT IS
    VAR_CNT       INT := 0;
    VAR_DEPT_NAME VARCHAR2(50);
  BEGIN
    SELECT GET_DEPT_NAME(IN_DEPT_NO, 'zh') INTO VAR_DEPT_NAME FROM DUAL;
  
    IF VAR_DEPT_NAME LIKE '%支援技师%' THEN
      RETURN 1;
    ELSIF VAR_DEPT_NAME LIKE '%后备技师%' THEN
      RETURN 2;
    ELSE
      RETURN 3;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END GET_DEPT_FLAG;
  
 /*****************
  考勤确认
  ******************/
  procedure  AR_PA_SUMMARY_HTSV(IN_PERSON_ID VARCHAR2,
                                  IN_AR_MONTH  VARCHAR2,
                                  V_EMPIDS     IN VARCHAR2,
                                  V_RET        IN OUT VARCHAR2)  IS
  BEGIN 
    IF IN_AR_MONTH > '201703' THEN
       EXECUTE IMMEDIATE 'DELETE FROM pa_param_data
       WHERE START_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND END_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND ACTIVITY = ''1''
         AND PARAM_NO IN (''18'',''22'',''24'',''87'',''88'',''9903'',''9904'',''9905'',''9906'',''9907'',''9908'',''9910'',''9911'',''9912'')
         AND CPNY_ID = ''HTSV''
         AND PERSON_ID IN (' || V_EMPIDS || ')';
    ELSE
      EXECUTE IMMEDIATE 'DELETE FROM pa_param_data
       WHERE START_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND END_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND ACTIVITY = ''1''
         AND PARAM_NO =''18''
         AND CPNY_ID = ''HTSV''
         AND PERSON_ID IN (' || V_EMPIDS || ')';
    END IF;     
       --收银津贴
       EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            18,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''ALLOWANCE''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''ALLOWANCE'') <> '' ''
                             '; 
      IF IN_AR_MONTH > '201703' THEN
       --活动                      
       EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            24,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_ACTIVITY_FEE''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE  WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_ACTIVITY_FEE'') <> '' ''
                             '; 
           --店铺补助                  
             EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            22,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SHOP_SUB''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SHOP_SUB'') <> '' ''
                              '; 
             --卫生                
                 EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9903,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_HEALTH_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_HEALTH_BT'') <> '' ''
                             '; 
          ---品质                   
            EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9904,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_PINZHI_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_PINZHI_BT'') <> '' ''
                             ';  
                ---职务          
                EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9905,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_ZHIWU_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_ZHIWU_BT'') <> '' ''
                             '; 
          --生产                   
          EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9906,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SHENGCHAN_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SHENGCHAN_BT'') <> '' ''
                             '; 
          --店铺特殊                   
          EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9907,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SPCIALSHOP_SUB''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_SPCIALSHOP_SUB'') <> '' ''
                             '; 
          --多功能                   
             EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9908,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_MULTIFUNCTIONAL_SUB''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_MULTIFUNCTIONAL_SUB'') <> '' ''
                             ';  
           --餐补                  
           EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            87,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''LUNCH_ALLOWANCE''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''LUNCH_ALLOWANCE'') <> '' ''
                             ';  
         --高温                    
          EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            88,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_GAOWEN_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_GAOWEN_BT'')  <> '' ''
                             '; 
          --冷冻                   
            EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9910,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_LENGDONG_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_LENGDONG_BT'')  <> '' ''
                             ';  
         --夜班                 
         EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9911,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_YEBU_BT''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_YEBU_BT'') <> '' ''
                             '; 
         --扣除培训费用               
         EXECUTE IMMEDIATE  'INSERT INTO pa_param_data(
                            PARAM_DATA_NO,
                            PARAM_NO,
                            PERSON_ID,
                            RETURN_VALUE,
                            START_MONTH,
                            END_MONTH,
                            BATCH_IMPORT_MARK,
                            IS_APPLY,
                            APPLY_NO,
                            REMARK,
                            CPNY_ID,
                            CREATE_DATE,
                            CREATED_BY,
                            ACTIVITY
                            ) SELECT  pa_param_data_seq.nextval,
                            9912,
                            PERSON_ID,
                            PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_TRAIN_FEE''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM''),
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            ''HTSV'',
                            SYSDATE,
                            ''' || IN_PERSON_ID || ''',
                            ''1''
                             FROM HR_EMPLOYEE WHERE PERSON_ID IN (' || V_EMPIDS || ') AND
                             PKG_TEMP_EMP_PROCESS.AR_GET_SUMMARY_VALUE(PERSON_ID, ''' || IN_AR_MONTH || ''',CPNY_ID,get_post_family(PERSON_ID,CPNY_ID), ''P_TRAIN_FEE'') <> '' ''
                             ';                              
                             
                             
      /*EXECUTE IMMEDIATE 'DELETE FROM pa_param_data
       WHERE START_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND END_MONTH = TO_CHAR(ADD_MONTHS(TO_DATE(''' || IN_AR_MONTH || ''',''YYYYMM''),1),''YYYYMM'')
         AND ACTIVITY = ''1''
         AND PARAM_NO IN (''18'',''22'',''24'',''87'',''88'',''9903'',''9904'',''9905'',''9906'',''9907'',''9908'',''9910'',''9911'')
         AND CPNY_ID = ''HTSV''
         AND PERSON_ID = '''||IN_PERSON_ID||'''
         AND (RETURN_VALUE IS NULL OR RETURN_VALUE == ''0'' OR RETURN_VALUE == '' '')'*/
         END IF;
  EXCEPTION
    WHEN OTHERS THEN
      v_ret := SQLCODE ||
               '--ERROR: PKG_TEMP_EMP_PROCESS.AR_PA_SUMMARY_HTSV -- ' ||
               SQLERRM;
  END AR_PA_SUMMARY_HTSV;  

END PKG_TEMP_EMP_PROCESS;
/

