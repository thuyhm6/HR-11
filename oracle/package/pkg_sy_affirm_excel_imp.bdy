CREATE OR REPLACE PACKAGE BODY "PKG_SY_AFFIRM_EXCEL_IMP" IS
  /******************************************************************************
     NAME:       PKG_SY_AFFIRM_EXCEL_IMP
     PURPOSE:    最终确认excel导入处理

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015-4-7    weizhengchen       1. Created this package body.
  /******************************************************************************/
  procedure PR_VALID_AFFIRM_FINAL_DATA(V_PERSON_ID IN VARCHAR2,
                                    V_CPNY_ID   IN VARCHAR2,
                                    V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --初始化错误提示
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.UPLOAD_ERROR_MSG = '', A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --去除数据中的空格
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.AFFIRM_OBJECT = A.AFFIRM_OBJECT,
           A.APPLY_TYPE    = trim(A.APPLY_TYPE),
           A.AFFIRM_LEVEL  = trim(A.AFFIRM_LEVEL),
           A.AFFIRM_EMPID  = trim(A.AFFIRM_EMPID),
           A.AFFIRM_LOCAL_NAME      = trim(A.AFFIRM_LOCAL_NAME)
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;

    --上传数据重复数据检查
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[上传数据重复]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND (AFFIRM_OBJECT, APPLY_TYPE, AFFIRM_LEVEL, AFFIRM_EMPID) IN
     (SELECT AFFIRM_OBJECT, APPLY_TYPE, AFFIRM_LEVEL, AFFIRM_EMPID
              FROM SY_AFFIRM_RELATION_FINAL_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY AFFIRM_OBJECT, APPLY_TYPE, AFFIRM_LEVEL, AFFIRM_EMPID
            HAVING COUNT(1) > 1);

    --1:员工号验证
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社号不存在]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.AFFIRM_EMPID
               AND HR.CPNY_ID = V_CPNY_ID);

    --2:类型验证
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[考勤类型不合法]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (
           SELECT 1 FROM (SELECT C.* FROM (SELECT A.CODE_NO,
                   S.CONTENT
              FROM SY_CODE A, SY_CODE_PARAM SC, SY_GLOBAL_NAME S
             WHERE PARENT_CODE_NO in (21,31)
               AND A.CODE_NO = S.NO(+)
               AND S.LANGUAGE(+) = 'zh'
               AND SC.CPNY_ID = V_CPNY_ID
               AND A.CODE_NO = SC.CODE_NO
               AND A.ACTIVITY = 1) C
             UNION
            SELECT D.* FROM (SELECT T.CODE_NO,
                   U.CONTENT
              FROM SY_CODE T, SY_GLOBAL_NAME U, SY_CODE_PARAM P
             WHERE T.CODE_NO = U.NO(+)
               AND T.PARENT_CODE_NO = '16413'
               AND U.LANGUAGE(+) = 'zh'
               AND P.CODE_NO = T.CODE_NO
               AND P.CPNY_ID = V_CPNY_ID
               AND T.ACTIVITY = 1
               AND P.ACTIVITY = 1
               AND T.CODE_NO NOT IN (21,31)) D ) E
              WHERE E.CONTENT = A.APPLY_TYPE);

    --2:类型验证
    UPDATE SY_AFFIRM_RELATION_FINAL_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[部门不存在]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (
           SELECT 1 FROM HR_DEPARTMENT HR
           WHERE HR.ORG_NAME_LOCAL = A.AFFIRM_OBJECT
             AND HR.CPNY_ID = V_CPNY_ID
             AND HR.USE_YN = 'Y' );
    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM SY_AFFIRM_RELATION_FINAL_TEMP A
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
               '--ERROR: PKG_SY_AFFIRM_EXCEL_IMP.PR_VALID_AFFIRM_FINAL_DATA -- ' ||
               SQLERRM;
  end PR_VALID_AFFIRM_FINAL_DATA;
  /******************************************************
  Desc: 休假数据结果导入
  *******************************************************/
  procedure PR_IMPORT_AFFIRM_FINAL_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);
  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_AFFIRM_FINAL_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE

    DELETE FROM SY_AFFIRM_RELATION_FINAL T WHERE (T.AFFIRM_TYPE_ID,T.AFFIRM_OBJECT) IN (
          SELECT B.CODE_NO,D.DEPTNO
            FROM SY_AFFIRM_RELATION_FINAL_TEMP A,
                 SY_CODE B,
                 SY_GLOBAL_NAME C,
                 HR_DEPARTMENT D
           WHERE A.APPLY_TYPE = C.CONTENT
             AND B.CODE_NO = C.NO
             AND C.LANGUAGE = 'zh'
             AND A.AFFIRM_OBJECT = D.ORG_NAME_LOCAL
             AND D.CPNY_ID = V_CPNY_ID
             AND B.PARENT_CODE_NO IN (21,31,16413)
             );

      INSERT INTO SY_AFFIRM_RELATION_FINAL
            (AFFIRM_RELATION_NO,
             CPNY_ID,
             AFFIRMOR_ID,
             AFFIRM_TYPE_ID,
             AFFIRM_LEVEL,
             AFFIRM_OBJECT,
             CREATE_DATE,
             CREATED_BY,
             ACTIVITY)
            (SELECT SY_AFFIRM_RELATION_SEQ.NEXTVAL,
                    V_CPNY_ID,
                    E.PERSON_ID,
                    B.CODE_NO,
                    A.AFFIRM_LEVEL,
                    D.DEPTNO,
                    SYSDATE,
                    V_PERSON_ID,
                    1
            FROM SY_AFFIRM_RELATION_FINAL_TEMP A,
                 SY_CODE B,
                 SY_GLOBAL_NAME C,
                 HR_DEPARTMENT D,
                 HR_EMPLOYEE E
           WHERE A.APPLY_TYPE = C.CONTENT
             AND B.CODE_NO = C.NO
             AND C.LANGUAGE = 'zh'
             AND A.AFFIRM_OBJECT = D.ORG_NAME_LOCAL
             AND D.CPNY_ID = V_CPNY_ID
             AND B.PARENT_CODE_NO IN (21,31,16413)
             AND A.AFFIRM_EMPID = E.EMPID
             AND E.CPNY_ID = V_CPNY_ID
             AND D.USE_YN = 'Y');

      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM SY_AFFIRM_RELATION_FINAL_TEMP
       WHERE CPNY_ID = V_CPNY_ID
         AND UPLOAD_BY = V_PERSON_ID;

      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_SY_AFFIRM_EXCEL_IMP.PR_IMPORT_AFFIRM_FINAL_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_IMPORT_AFFIRM_FINAL_DATA;

END PKG_SY_AFFIRM_EXCEL_IMP;
/

