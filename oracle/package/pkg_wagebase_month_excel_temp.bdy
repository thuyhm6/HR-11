CREATE OR REPLACE PACKAGE BODY "PKG_WAGEBASE_MONTH_EXCEL_TEMP" is
  ---
  --工资输入项目数据验证
  procedure PR_VALID_TEMP_PAPARAM_DATA(V_PERSON_ID      IN VARCHAR2,
                                       V_CPNY_ID        IN VARCHAR2,
                                       V_DISTINCT_FIELD IN VARCHAR2,
                                       V_RET            IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
  
    UPDATE PA_PARAM_MONTH_DATA_TEMP A
       SET A.EMPID = trim(a.empid)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;

  
    --日期格式验证
    UPDATE PA_PARAM_MONTH_DATA_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[Start month date format error or empty!]',--开始月日期格式错误或为空!
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS
     (select 1
              from dual
             where IS_DATE(CASE WHEN LENGTH(A.Start_Month) = 5 THEN '0'||A.Start_Month ELSE A.Start_Month END, 'mmyyyy') = '1');
    
      --员工唯一验证
      UPDATE PA_PARAM_MONTH_DATA_TEMP A
         SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                  '[The employee no is incorrect or empty.]',--该社号不正确或为空
             A.RESULT_FLAG      = 'E'
       WHERE A.CPNY_ID = V_CPNY_ID
         AND A.UPLOAD_BY = V_PERSON_ID
         AND NOT EXISTS (SELECT PERSON_ID
                FROM HR_EMPLOYEE
               WHERE EMPID = A.EMPID
                 AND CPNY_ID = A.Cpny_Id);
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM PA_PARAM_MONTH_DATA_TEMP A
     WHERE A.UPLOAD_BY = V_PERSON_ID
       AND A.Cpny_Id = V_CPNY_ID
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
               '--ERROR: PR_VALID_TEMP_PAPARAM_DATA.PR_VALID_TEMP_PAPARAM_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_VALID_TEMP_PAPARAM_DATA;

  /******************************************************
  Desc: 工资基础项目数据结果导入
  *******************************************************/
  procedure PR_IMPORT_PAPARAM_DATA(V_PERSON_ID      IN VARCHAR2,
                                   V_CPNY_ID        IN VARCHAR2,
                                   V_DISTINCT_FIELD IN VARCHAR2,
                                   V_RET            IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_TEMP_PAPARAM_DATA(V_PERSON_ID,
                               V_CPNY_ID,
                               V_DISTINCT_FIELD,
                               V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      --创建备份（可以删除）
      INSERT INTO PA_PARAM_DATA_BAK2 (PARAM_DATA_NO,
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
                  UPDATE_DATE,
                  UPDATED_BY,
                  ORDERNO,
                  ACTIVITY,
                  CREATED_IP,
                  UPDATED_IP
                  )
           SELECT PARAM_DATA_NO,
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
                  UPDATE_DATE,
                  UPDATED_BY,
                  ORDERNO,
                  ACTIVITY,
                  CREATED_IP,
                  UPDATED_IP 
               FROM PA_PARAM_DATA
               WHERE PARAM_DATA_NO in (SELECT MAX(PARAM_DATA_NO) FROM PA_PARAM_DATA D,PA_PARAM_MONTH_DATA_TEMP T,HR_EMPLOYEE HR
               WHERE D.PERSON_ID = HR.PERSON_ID AND HR.EMPID = T.EMPID
                      AND HR.CPNY_ID = T.CPNY_ID AND T.UPLOAD_BY = V_PERSON_ID
                AND D.PARAM_NO = T.PARAM_NO GROUP BY T.EMPID );
                
/*      UPDATE PA_PARAM_DATA SET 
          START_MONTH = (SELECT START_MONTH           FROM PA_PARAM_MONTH_DATA_TEMP T
            WHERE T.CPNY_ID = V_CPNY_ID
              AND T.UPLOAD_BY = V_PERSON_ID
              AND T.RESULT_FLAG = 'N'
              AND t.UPLOAD_BY = V_PERSON_ID
              AND PERSON_ID = (select person_id
                     from hr_employee hr
                    where hr.empid = t.empid
                      and hr.cpny_id = t.cpny_id)),
           END_MONTH = (SELECT END_MONTH              FROM PA_PARAM_MONTH_DATA_TEMP T
            WHERE T.CPNY_ID = V_CPNY_ID
              AND T.UPLOAD_BY = V_PERSON_ID
              AND T.RESULT_FLAG = 'N'
              AND t.UPLOAD_BY = V_PERSON_ID
              AND PERSON_ID = (select person_id
                     from hr_employee hr
                    where hr.empid = t.empid
                      and hr.cpny_id = t.cpny_id)),
           CREATE_DATE = SYSDATE,
           CREATED_BY= (SELECT CREATED_BY            FROM PA_PARAM_MONTH_DATA_TEMP T
            WHERE T.CPNY_ID = V_CPNY_ID
              AND T.UPLOAD_BY = V_PERSON_ID
              AND T.RESULT_FLAG = 'N'
              AND PERSON_ID = (select person_id
                     from hr_employee hr
                    where hr.empid = t.empid
                      and hr.cpny_id = t.cpny_id))
          WHERE PERSON_ID = (select person_id
                     from hr_employee hr,PA_PARAM_MONTH_DATA_TEMP T
                    where hr.empid = t.empid
                      and hr.cpny_id = t.cpny_id
                      and t.UPLOAD_BY = V_PERSON_ID)
                AND PARAM_DATA_NO = (SELECT MAX(PARAM_DATA_NO) FROM PA_PARAM_DATA );*/

UPDATE PA_PARAM_DATA D
   SET (START_MONTH, END_MONTH, UPDATE_DATE, UPDATED_BY) =
       (SELECT T1.START_MONTH, T1.END_MONTH, SYSDATE, T1.CREATED_BY
          FROM (SELECT CASE WHEN LENGTH(T.START_MONTH) = 5 THEN '0'||T.START_MONTH ELSE T.START_MONTH END START_MONTH,
                       CASE WHEN LENGTH(T.END_MONTH) = 5 THEN '0'||T.END_MONTH ELSE T.END_MONTH END END_MONTH,
                       SYSDATE,
                       T.CREATED_BY,
                       HR.PERSON_ID
                  FROM PA_PARAM_MONTH_DATA_TEMP T, HR_EMPLOYEE HR
                 WHERE HR.EMPID = T.EMPID
                   AND HR.CPNY_ID = T.CPNY_ID
                   AND T.UPLOAD_BY = V_PERSON_ID) T1
         WHERE D.PERSON_ID = T1.PERSON_ID)
 WHERE EXISTS
 (SELECT 1
          FROM (SELECT T.START_MONTH,
                       T.END_MONTH,
                       SYSDATE,
                       T.CREATED_BY,
                       HR.PERSON_ID
                  FROM PA_PARAM_MONTH_DATA_TEMP T, HR_EMPLOYEE HR
                 WHERE HR.EMPID = T.EMPID
                   AND HR.CPNY_ID = T.CPNY_ID
                   AND T.UPLOAD_BY = V_PERSON_ID) T1
         WHERE D.PERSON_ID = T1.PERSON_ID)
   AND D.PARAM_DATA_NO IN
       (SELECT MAX(D.PARAM_DATA_NO)
          FROM PA_PARAM_DATA D, PA_PARAM_MONTH_DATA_TEMP T, HR_EMPLOYEE HR
         WHERE D.PERSON_ID = HR.PERSON_ID
           AND HR.EMPID = T.EMPID
           AND HR.CPNY_ID = T.CPNY_ID
           AND T.UPLOAD_BY = V_PERSON_ID
           AND D.PARAM_NO = T.PARAM_NO
         GROUP BY T.EMPID);                
              
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM PA_PARAM_MONTH_DATA_TEMP WHERE UPLOAD_BY = V_PERSON_ID;
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PR_VALID_TEMP_PAPARAM_DATA.PR_IMPORT_PAPARAM_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_IMPORT_PAPARAM_DATA;
 
end PKG_WAGEBASE_MONTH_EXCEL_TEMP;
/

