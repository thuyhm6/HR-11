CREATE OR REPLACE PACKAGE BODY "PKG_ACCOUNT_EXCEL_IMP" is
/******************************************************
  *********************工资计算对象数据验证**********************************/
  procedure PR_VALID_TEMP_ACCOUNT_DATA(V_PERSON_ID  IN VARCHAR2,
                                         V_CPNY_ID   IN VARCHAR2,
                                         V_RET       IN OUT VARCHAR2) is
    V_ERR_CODE VARCHAR2(10);
    V_ERR_CNT  NUMERIC(10);
  BEGIN
    V_ERR_CODE := 'OK';
    --去除数据中的空格
    UPDATE PA_ACCOUNT_TEMP A
       SET A.EMPID         = trim(A.EMPID),
           A.Cpny_Id    = trim(A.Cpny_Id),
           A.CALC_FLAG = trim(A.CALC_FLAG),
           A.UPDATE_REMARK = trim(A.UPDATE_REMARK),
           A.UPLOAD_ERROR_MSG = '',
           A.RESULT_FLAG = 'N'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID;
    --上传数据重复数据检查
    UPDATE PA_ACCOUNT_TEMP A
       SET A.UPLOAD_ERROR_MSG = A.UPLOAD_ERROR_MSG || '[上传数据重复]',
           A.RESULT_FLAG      = 'E'
     WHERE A.UPLOAD_BY = V_PERSON_ID
       AND EXISTS (SELECT 1
              FROM PA_ACCOUNT_TEMP B
             WHERE B.CPNY_ID = V_CPNY_ID
               AND B.UPLOAD_BY = V_PERSON_ID
             GROUP BY B.EMPID, B.CALC_FLAG, B.CPNY_ID
            HAVING COUNT(1) > 1);

      --员工唯一验证
    UPDATE PA_ACCOUNT_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[社号不正确]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT PERSON_ID
              FROM HR_EMPLOYEE
             WHERE EMPID = A.EMPID
               AND CPNY_ID = A.CPNY_ID);
  --权限验证
    UPDATE PA_ACCOUNT_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') ||
                                '[此社号不在你的管辖范围内]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS
     (SELECT 1
              FROM HR_EMPLOYEE HR
             WHERE HR.EMPID = A.EMPID
               AND HR.CPNY_ID = A.CPNY_ID
               AND HR.DEPTNO IN
                   (SELECT DEPTNO
                      FROM PA_SUPERVISOR_INFO
                     WHERE PERSON_ID = V_PERSON_ID)
               AND HR.EMP_TYPE_CODE IN
                   (SELECT EMP_TYPE_CODE CODE_NO
                      FROM PA_SUPERVISOR_EMPTYPE_INFO P, HR_JOB_TYPE_SETUP HP
                     WHERE P.EMP_TYPE_CODE = HP.JOBTYPE_NO
                       AND HP.CPNY_ID = V_CPNY_ID
                       AND P.PERSON_ID = V_PERSON_ID));

     --计算标识验证
    UPDATE PA_ACCOUNT_TEMP A
       SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[计算标识错误]',
           A.RESULT_FLAG      = 'E'
     WHERE A.CPNY_ID = V_CPNY_ID
       AND A.UPLOAD_BY = V_PERSON_ID
       AND NOT EXISTS (SELECT 1
              FROM dual
             WHERE A.CALC_FLAG=decode(A.CALC_FLAG,'Y','Y','N','N',null));
      --该员工账号信息不存在
      UPDATE PA_ACCOUNT_TEMP A
				 SET A.UPLOAD_ERROR_MSG = NVL(A.UPLOAD_ERROR_MSG, '') || '[该员工账号信息不存在]',
						 A.RESULT_FLAG      = 'E'
			 WHERE A.CPNY_ID = V_CPNY_ID
				 AND A.UPLOAD_BY = V_PERSON_ID
				 AND NOT EXISTS
						 (SELECT 1
								FROM PA_ACCOUNT_TEMP T2, HR_EMP_PA_INFO T1,HR_EMPLOYEE H
							 WHERE T1.PERSON_ID = H.PERSON_ID
								 AND T2.EMPID = H.EMPID
								 AND T2.CPNY_ID = H.CPNY_ID
								 AND T2.CPNY_ID = V_CPNY_ID
								 AND T2.UPLOAD_BY = V_PERSON_ID);

    --结果返回
    SELECT COUNT(1)
      INTO V_ERR_CNT
      FROM PA_ACCOUNT_TEMP A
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
               '--ERROR: PKG_ALLOWANCE_EXCEL_IMP.PR_VALIDATE_TEMP_ACCOUNT_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_VALID_TEMP_ACCOUNT_DATA;

  /******************************************************
  Desc: 工资计算对象数据结果导入
  *******************************************************/
  procedure PR_IMPORT_ACCOUNT_DATA(V_PERSON_ID IN VARCHAR2,
                                     V_CPNY_ID   IN VARCHAR2,
                                     V_RET       IN OUT VARCHAR2) is
    V_VALID_FLAG VARCHAR2(10);
    V_ERR_CODE   VARCHAR2(10);

  BEGIN
    V_ERR_CODE := '';
    --数据验证
    PR_VALID_TEMP_ACCOUNT_DATA(V_PERSON_ID, V_CPNY_ID, V_RET);
    V_VALID_FLAG := V_RET;
    IF V_VALID_FLAG != 'OK' THEN
      V_ERR_CODE := 'NG';
    ELSE
			 UPDATE HR_EMP_PA_INFO T1
          SET (T1.CALC_FLAG,T1.UPDATE_REMARK,T1.UPDATED_BY,T1.UPDATE_DATE) =
              (SELECT NVL(T2.CALC_FLAG, T1.CALC_FLAG),
                      T2.UPDATE_REMARK,
                      T2.UPLOAD_BY,
                      SYSDATE
                 FROM PA_ACCOUNT_TEMP T2, HR_EMPLOYEE H
                WHERE H.EMPID = T2.EMPID
                  AND T2.CPNY_ID = T2.CPNY_ID
                  AND H.PERSON_ID = T1.PERSON_ID
                  AND T2.CPNY_ID = V_CPNY_ID
                  AND T2.UPLOAD_BY = V_PERSON_ID )
        WHERE EXISTS (SELECT 1
                 FROM PA_ACCOUNT_TEMP A, HR_EMPLOYEE H
                WHERE A.EMPID = H.EMPID
                  AND H.PERSON_ID = T1.PERSON_ID
                  AND A.CPNY_ID = H.CPNY_ID
                  AND A.CPNY_ID = V_CPNY_ID
                  AND A.UPLOAD_BY = V_PERSON_ID);


      --数据上传成功，清理当前用户下的临时数据
      DELETE FROM PA_ACCOUNT_TEMP
       WHERE UPLOAD_BY = V_PERSON_ID;
      V_ERR_CODE := 'OK';
    END IF;
    V_RET := V_ERR_CODE;
  EXCEPTION
    WHEN OTHERS THEN
      V_RET := SQLCODE ||
               '--ERROR: PKG_ALLOWANCE_EXCEL_IMP.PR_IMPORT_ACCOUNT_DATA -- ' ||
               SQLERRM;
      ROLLBACK;
  END PR_IMPORT_ACCOUNT_DATA;

end PKG_ACCOUNT_EXCEL_IMP;
/

