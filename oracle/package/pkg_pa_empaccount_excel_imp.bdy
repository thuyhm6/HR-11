create or replace package body PKG_PA_EMPACCOUNT_EXCEL_IMP is

 procedure PR_VALID_PA_EMPACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    DELETE FROM PA_EMP_ACCOUNT_EXCEL_TEMP WHERE EMPID IS NULL;
    UPDATE PA_EMP_ACCOUNT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --去除数据中的空格
    UPDATE PA_EMP_ACCOUNT_EXCEL_TEMP A
       SET A.EMPID           = trim(A.EMPID),
           A.LOCAL_NAME      = trim(A.LOCAL_NAME),
           A.ACCOUNT_NO      = trim(A.ACCOUNT_NO),
           A.ACCOUNT_NAME    = trim(A.ACCOUNT_NAME),
           A.ACCOUNT_TYPE    = trim(A.ACCOUNT_TYPE)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
        --社保缴纳时间
    /*0UPDATE PA_EMP_ACCOUNT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社保缴纳时间不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(A.SECURITY_PAY_DATE) = 0
       AND A.SECURITY_PAY_DATE IS NOT NULL;*/
       --公积金缴纳时间
          /*UPDATE PA_EMP_ACCOUNT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[公积金缴纳时间不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND ISDATE(A.FUND_PAY_DATE) = 0
       AND A.FUND_PAY_DATE IS NOT NULL;*/
    --上传数据重复数据检查
    UPDATE PA_EMP_ACCOUNT_EXCEL_TEMP A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[Upload data duplication]', --上传数据重复
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (DEPTNO,
            EMPID,
            ACCOUNT_TYPE,
            ACCOUNT_NO,
            ACCOUNT_NAME
            ) IN
           (SELECT B.DEPTNO,
                    B.EMPID,
                    B.ACCOUNT_TYPE,
                    B.ACCOUNT_NO,
                    B.ACCOUNT_NAME
              FROM PA_EMP_ACCOUNT_EXCEL_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY B.DEPTNO,
                    B.EMPID,
                    B.ACCOUNT_TYPE,
                    B.ACCOUNT_NO,
                    B.ACCOUNT_NAME
            HAVING COUNT(1) > 1);
  
END PR_VALID_PA_EMPACCOUNT_DATA;
  /******************************************************
  Desc: 发令休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_PA_EMPACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_PA_EMPACCOUNT_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
      INSERT INTO PA_EMP_ACCOUNT a
        (PA_EMP_ACCOUNT_NO,
          PERSON_ID,
          ACCOUNT_TYPE,
          --ACCOUNT_ADDRESS,
          ACCOUNT_NO,
          ACCOUNT_NAME,
          ACTIVITY,
          SECURITY_NO,
          TAX_NO,
          --FUND_NO,
          --SECURITY_PAY_DATE,
          --FUND_PAY_DATE,
          CREATE_DATE,
          CREATED_BY
          )
        (SELECT PA_EMP_ACCOUNT_SEQ.NEXTVAL,
                HR.PERSON_ID,
                T.ACCOUNT_TYPE,
                --T.ACCOUNT_ADDRESS,
                T.ACCOUNT_NO,
                T.ACCOUNT_NAME,
                '1',
                T.SECURITY_NO,
                T.TAX_NO,
                --PKG_DECRYPT.ENCRYPT_DES(T.FUND_NO),
                --TO_CHAR(TO_DATE(T.SECURITY_PAY_DATE,'YYYY.MM.DD'),'YYYY.MM.DD'),
                --TO_CHAR(TO_DATE(T.FUND_PAY_DATE,'YYYY.MM.DD'),'YYYY.MM.DD'),
                TO_DATE('1990-01-01', 'YYYY-MM-DD'),
                T.UPLOAD_BY
           FROM PA_EMP_ACCOUNT_EXCEL_TEMP T, HR_EMPLOYEE HR
          WHERE T.EMPID = HR.EMPID
            AND T.CPNY_ID = V_CPNY_ID
            AND T.CPNY_ID = HR.CPNY_ID
            AND T.UPLOAD_BY = V_PERSON_ID
            AND T.RESULT_FLAG = 'N');
    
      --数据上传成功，更新创建时间
      UPDATE PA_EMP_ACCOUNT
         SET CREATE_DATE = SYSDATE
       WHERE CREATE_DATE = TO_DATE('1990-01-01', 'YYYY-MM-DD')
         AND CREATED_BY = V_PERSON_ID;
      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM PA_EMP_ACCOUNT_EXCEL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;
    
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_PA_EMPACCOUNT_EXCEL_IMP.PR_IMPORT_PA_EMPACCOUNT_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  end PR_IMPORT_PA_EMPACCOUNT_DATA;
  
    FUNCTION ISDATE(V_DATE IN VARCHAR2) RETURN INT IS
    val date;
  BEGIN
   -- val := TO_DATE(nvl(V_DATE, 'a'), 'YYYY-MM-DD HH24:MI');
    val := TO_DATE(nvl(V_DATE, '1990-01-01'), 'YYYY-MM-DD');
    RETURN 1;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN 0;
  END ISDATE;
end PKG_PA_EMPACCOUNT_EXCEL_IMP;
/

