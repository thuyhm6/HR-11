CREATE OR REPLACE PROCEDURE "AR_VACATION_REIMBURSE_SAL_PRO" (CPNY_ID_I VARCHAR2) IS

  MONTH       NUMBER;
  V_CNT       NUMBER;
  YEARMONTH   VARCHAR(10);
  V_PERIOD_NAME VARCHAR(10);
  VAR_INSERT  VARCHAR(32000);
  VAR_SUB_INSERT  VARCHAR(8000);
  V_GROUP_ID  VARCHAR2(20);
  V_CATEGURY  VARCHAR2(20);
  V_GUID      VARCHAR2(100);
  V_BASE_FORMUAL VARCHAR2(3000);

  --定义导入数据游标
  CURSOR CUR_ACCRUAL_DATA IS
    SELECT T.LEGAL_ENTITY_NAME,T.SEGMENT1,T.USER_JE_CATEGORY_NAME
       FROM XXGLF_JE_S_IF T
      WHERE T.USER_JE_CATEGORY_NAME = V_CATEGURY
        AND T.PERIOD_NAME = V_PERIOD_NAME
        AND T.GROUP_ID = '19900114'
      GROUP BY T.LEGAL_ENTITY_NAME,T.SEGMENT1,T.USER_JE_CATEGORY_NAME;

BEGIN
    V_CATEGURY :=  PKG_ANNUAL_BONUS.F_GET_CATEGURY(CPNY_ID_I, 'LEAVE');

    EXECUTE IMMEDIATE
           ' SELECT MAX(PA_MONTH) FROM PA_SUMMARY_' || CPNY_ID_I
      INTO YEARMONTH;

    SELECT substr(YEARMONTH,5,6),
         substr(YEARMONTH,1,4) || '-' || substr(YEARMONTH,5,6)
    INTO MONTH, V_PERIOD_NAME
    FROM DUAL;

  IF CPNY_ID_I IS NULL THEN
    RETURN;
  END IF;
  BEGIN
    DELETE PA_VACATION_SALARY Y
     WHERE Y.CPNY_ID = CPNY_ID_I
       AND Y.PA_MONTH = YEARMONTH;

    IF CPNY_ID_I = 'LGECH' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211811'', ''211816'',''211812'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEHN' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211808'', ''211809'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD) + PKG_ANNUAL_BONUS.F_GET_CHANGE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD,H.CHANGE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEPN' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD) + PKG_ANNUAL_BONUS.F_GET_CHANGE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD,H.CHANGE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEND' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD) + PKG_ANNUAL_BONUS.F_GET_CHANGE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD,H.CHANGE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEYT' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEQD' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211808'', ''211809'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEKS' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211808'', ''211809'', ''210901'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEQA' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211812'', ''210841'',''210839'',''211809'',''210840'',''210853'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD) + PKG_ANNUAL_BONUS.F_GET_CHANGE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD,H.CHANGE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGETR' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211808'', ''210901'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEHZ' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO IN (''211808'', ''211809'')
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGETA' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD) + PKG_ANNUAL_BONUS.F_GET_CHANGE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD,H.CHANGE_SALARY_STD)';
    ELSIF CPNY_ID_I = 'LGEQH' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := ' CASE WHEN EMP_TYPE_NAME = ''技能职'' THEN
                               TO_NUMBER(GET_GRADE_STEP_OTHER(H.CPNY_ID,
                                      H.PA_MONTH,
                                      H.PAY_GRADE,
                                      H.PAY_STEP,
                                      ''BASE'',
                                      ''D'')) +
                               TO_NUMBER(GET_GRADE_STEP_OTHER(H.CPNY_ID,
                                                              H.PA_MONTH,
                                                              H.PAY_GRADE,
                                                              H.PAY_STEP,
                                                              ''BASE'',
                                                              ''M''))
                                  ELSE
                                     GET_GHR_VALUE( H.CPNY_ID,H.PA_MONTH,H.PERSON_ID,1)
                                     + GET_GHR_VALUE( H.CPNY_ID,H.PA_MONTH,H.PERSON_ID,2)
                                  END ';
    ELSIF CPNY_ID_I = 'LGESY' THEN
      VAR_SUB_INSERT := ' AND H.PA_MONTH = ''' || YEARMONTH || '''
                 AND H.EMPTYPE_GROUPNO = ''211808''
                 AND H.EMP_TYPE_CODE <> ''211791''';
      V_BASE_FORMUAL := 'PKG_ANNUAL_BONUS.F_GET_BASE_SALARY(H.PERSON_ID,H.CPNY_ID,H.BASE_SALARY_STD)';
    END IF;
    VAR_INSERT := 'INSERT INTO PA_VACATION_SALARY
                    SELECT ''' || substr(YEARMONTH,1,4) || ''',''' ||
                         YEARMONTH || ''',
                         H.CPNY_ID,
                         H.PERSON_ID,
                         H.EMPID,
                         H.LOCAL_NAME,
                         H.DEPTNO,
                         H.DEPT_NAME,
                         H.EMP_TYPE_CODE,
                         H.EMP_TYPE_NAME,
                         (' || V_BASE_FORMUAL || '),
                         ROUND( (' || V_BASE_FORMUAL || ') / 21.75 * 2, 2),
                         TOT_VAC_CNT,
                         MONTH_VAC,
                         USE_VAC,
                         TOT_VAC_CNT - USE_VAC,
                         MONTH_VAC - USE_VAC,
                         CASE
                           WHEN MONTH_VAC - USE_VAC > 0 THEN
                            ROUND( (' || V_BASE_FORMUAL || ') / 21.75 * 2 * (MONTH_VAC - USE_VAC), 2)
                           ELSE
                            0
                         END SALARY,
                         SYSDATE
                    FROM PA_SUMMARY_' || CPNY_ID_I || ' H,
                         (SELECT PERSON_ID,
                                 TOT_VAC_CNT,
                                 TOT_VAC_CNT / 12 * TO_NUMBER(:MONTH) MONTH_VAC,
                                 CASE
                                   WHEN LAST_YEAR_VAC - USE_VAC > 0 THEN
                                    0
                                   ELSE
                                    USE_VAC - LAST_YEAR_VAC
                                 END USE_VAC
                            FROM (SELECT A.PERSON_ID, TOT_VAC_CNT, LAST_YEAR_VAC, AR_USE_VACATION_NEW(''' || substr(YEARMONTH,1,4) || ''',A.PERSON_ID,A.CPNY_ID,'''')/8 USE_VAC
                                    FROM AR_VAC_EMP A
                                   WHERE VAC_ID = ''' || substr(YEARMONTH,1,4) || '''
                                     AND CPNY_ID = :CPNY_ID_I
                                     AND A.VAC_TP = ''2637'')) VAC
                   WHERE H.PERSON_ID = VAC.PERSON_ID
                     AND H.DATE_LEFT IS NULL';
    EXECUTE IMMEDIATE VAR_INSERT || VAR_SUB_INSERT
      USING MONTH,CPNY_ID_I;

    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                   '--ERROR: PKG_ANNUAL_BONUS.AR_VACATION_REIMBURSE_SAL_PRO -- ' ||
                   SQLERRM || VAR_INSERT || VAR_SUB_INSERT);
        ROLLBACK;
  END;

  BEGIN

    DELETE XXACF_CHRS_SALARY_S_IF Y
     WHERE USER_JE_CATEGORY_NAME = V_CATEGURY
       AND PERIOD_NAME = PERIOD_NAME
       AND LEGAL_ENTITY_NAME = CPNY_ID_I;

    --获取V_CNT序列号
    SELECT ACCRUAL_SEND_SEQ.NEXTVAL INTO V_CNT FROM DUAL;

    INSERT INTO XXACF_CHRS_SALARY_S_IF
      (LEGAL_ENTITY_NAME,
       PERIOD_NAME,
       CURRENCY_CODE,
       USER_JE_CATEGORY_NAME,
       AC_SUB_CATEGORY_NAME,
       ACCOUNTING_UNIT_CODE,
       TARGET_ACCOUNTING_UNIT_CODE,
       DEPARTMENT_CODE,
       TARGET_DEPARTMENT_CODE,
       JOB_GRADE_CODE,
       EMPLOYEE_NO,
       SALARY_AMOUNT,
       ACTUAL_OTHER_AMOUNT,
       INCENTIVE_AMOUNT,
       TRANSFER_FLAG,
       TRANSFER_DATE,
       GLOBAL_UNIQUE_ID,
       BAM_SEQUENCE_ID,
       OLD_GLOBAL_UNIQUE_ID,
       CONTEXT,

       ATTRIBUTE1,
       ATTRIBUTE2,
       ATTRIBUTE3,
       ATTRIBUTE4,
       ATTRIBUTE5,

       ATTRIBUTE6,
       ATTRIBUTE7,
       ATTRIBUTE8,
       ATTRIBUTE9,
       ATTRIBUTE10,

       ATTRIBUTE11,
       ATTRIBUTE12,
       ATTRIBUTE13,
       ATTRIBUTE14,
       ATTRIBUTE15,

       CREATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATED_BY,
       CREATION_DATE,
       LAST_UPDATE_LOGIN)
      SELECT ST.CPNY_ID,
             V_PERIOD_NAME,
             'CNY',
             V_CATEGURY,
             DECODE(HRD.ACC_ORG_EXP_TYPE,
                  '1',
                  'ADMIN',
                  '2',
                  'SELL',
                  '3',
                  'MFG',
                  '4',
                  'RND',
                  '7',
                  'SVC',
                  'Err') DEPT_TYPE,
             HRD.ACC_DIV_CODE, --ST.DIV_CD,
             '',
             HRD.ACC_ORG_CODE, --ST.DEPT_ID,
             '',
             '',
             ST.EMPID,
             ST.SALARY,
             '',
             '',
             'X',
             SYSDATE,
             '',
             '',
             '',
             '',
             (SELECT C.DESCRIPTION
                FROM SY_CODE C
               WHERE C.CODE_NO = ST.EMP_TYPE_CODE
                 AND C.PARENT_CODE_NO = 1368), --I.Emp_Type_Code,
             '*',
             ST.CPNY_ID,
             '*',
             '' || V_PERIOD_NAME || V_CNT,

             '',
             '',
             '',
             '',
             '',

             '',
             '',
             '',
             HRD.ACC_DIV_CODE, --ST.DIV_CD,
             HRD.ACC_ORG_CODE,

             '-1',
             SYSDATE,
             '-1',
             SYSDATE,
             '-1'
        FROM PA_VACATION_SALARY ST, HR_DEPARTMENT HRD
       WHERE ST.CPNY_ID = HRD.CPNY_ID
         AND ST.DEPTNO = HRD.DEPTNO
         AND ST.CPNY_ID = CPNY_ID_I
         AND ST.PA_MONTH = YEARMONTH;

    --获取group_id序列号
    --SELECT SYS_ACCRUAL_SALARY_SEQ.NEXTVAL INTO V_GROUP_ID FROM DUAL;
    SELECT SYS_GUID () INTO V_GUID FROM DUAL;

    DELETE XXGLF_JE_S_IF Y
     WHERE USER_JE_CATEGORY_NAME = V_CATEGURY
       AND PERIOD_NAME = PERIOD_NAME
       AND LEGAL_ENTITY_NAME = CPNY_ID_I;
    --传送真正的财务接口表
    INSERT INTO XXGLF_JE_S_IF
      (LEGAL_ENTITY_NAME,
       STATUS,
       ACCOUNTING_DATE,
       CURRENCY_CODE,
       ACTUAL_FLAG,
       USER_JE_CATEGORY_NAME,
       USER_JE_SOURCE_NAME,
       LEDGER_TYPE_CODE,
       PERIOD_NAME,
       CURRENCY_CONVERSION_DATE,
       USER_CURRENCY_CONVERSION_TYPE,
       CURRENCY_CONVERSION_RATE,
       SEGMENT1,
       SEGMENT2,
       SEGMENT3,
       SEGMENT4,
       SEGMENT5,
       SEGMENT6,
       SEGMENT7,
       DEBIT_CREDIT_DELIMITER_CODE,
       ENTERED_DR,
       ENTERED_CR,
       ACCOUNTED_DR,
       ACCOUNTED_CR,
       REFERENCE1,
       REFERENCE2,
       REFERENCE4,
       REFERENCE5,
       REFERENCE10,
       CODE_COMBINATION_ID,
       GROUP_ID,
       EVENT_NAME,
       TRANSFER_FLAG,
       TRANSFER_DATE,
       GLOBAL_UNIQUE_ID,
       BAM_SEQUENCE_ID,
       OLD_GLOBAL_UNIQUE_ID,
       ATTRIBUTE1,
       ATTRIBUTE2,
       ATTRIBUTE3,
       ATTRIBUTE4,
       ATTRIBUTE5,
       ATTRIBUTE6,
       ATTRIBUTE7,
       ATTRIBUTE8,
       ATTRIBUTE9,
       ATTRIBUTE10,
       ATTRIBUTE11,
       ATTRIBUTE12,
       ATTRIBUTE13,
       ATTRIBUTE14,
       ATTRIBUTE15,
       CONTEXT,
       CREATED_BY,
       LAST_UPDATE_DATE,
       LAST_UPDATED_BY,
       CREATION_DATE,
       LAST_UPDATE_LOGIN,
       BRANCH)
      SELECT DECODE(A.LEGAL_ENTITY_NAME,'LGECH',
                         DECODE(ACCOUNTING_UNIT_CODE,'RDC','LGERD','LGECH')
                        ,LEGAL_ENTITY_NAME),
             'NEW' STATUS,
             ADD_MONTHS(TO_DATE(V_PERIOD_NAME || '-01', 'yyyy-mm-dd'), 1) - 1 ACCOUNTING_DATE,
             'CNY' CURRENCY_CODE,
             'A' ACTUAL_FLAG,
             USER_JE_CATEGORY_NAME,
             'AUTO_CLOSING' USER_JE_SOURCE_NAME,
             'AU' LEDGER_TYPE_CODE,
             V_PERIOD_NAME PERIOD_NAME,
             NULL CURRENCY_CONVERSION_DATE,
             NULL USER_CURRENCY_CONVERSION_TYPE,
             NULL CURRENCY_CONVERSION_RATE,
             A.ACCOUNTING_UNIT_CODE SEGMENT1,
             A.DEPARTMENT_CODE SEGMENT2,
             PKG_ANNUAL_BONUS.F_GET_CATEGURY_DR_CR(CPNY_ID_I,
                                  AC_SUB_CATEGORY_NAME,
                                  USER_JE_CATEGORY_NAME,
                                  'DR',
                                  ATTRIBUTE1) SEGMENT3,
             '0000000000000' SEGMENT4,
             '0000' SEGMENT5,
             '00000000' SEGMENT6,
             '00000000' SEGMENT7,
             'DR' DEBIT_CREDIT_DELIMITER_CODE, --DEFORT  'DR'   'CR'
             SUM(A.SALARY_AMOUNT) ENTERED_DR,
             NULL ENTERED_CR,
             SUM(A.SALARY_AMOUNT) ACCOUNTED_DR,
             NULL ACCOUNTED_CR,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE1,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE2,
             A.ACCOUNTING_UNIT_CODE || '.' || V_PERIOD_NAME REFERENCE4,
             A.ACCOUNTING_UNIT_CODE || '.' || V_PERIOD_NAME REFERENCE5,
             V_PERIOD_NAME || '.' || 'Force Confirm', --'PROMOTER_ACCRUAL' REFERENCE10                       ,
             NULL CODE_COMBINATION_ID,
             '19900114' GROUP_ID, --唯一编号
             'X' EVENT_NAME,
             'X' TRANSFER_FLAG, ---先设置为’x‘法人别一起传送
             NULL TRANSFER_DATE,
             V_GUID GLOBAL_UNIQUE_ID,
             NULL BAM_SEQUENCE_ID,
             NULL OLD_GLOBAL_UNIQUE_ID,
             NULL ATTRIBUTE1,
             NULL ATTRIBUTE2,
             NULL ATTRIBUTE3,
             NULL ATTRIBUTE4,
             NULL ATTRIBUTE5,
             NULL ATTRIBUTE6,
             NULL ATTRIBUTE7,
             NULL ATTRIBUTE8,
             NULL ATTRIBUTE9,
             NULL ATTRIBUTE10,
             NULL ATTRIBUTE11,
             NULL ATTRIBUTE12,
             NULL ATTRIBUTE13,
             NULL ATTRIBUTE14,
             ATTRIBUTE1 ATTRIBUTE15,
             PKG_ANNUAL_BONUS.F_GET_CATEGURY_DR_CR(CPNY_ID_I,
                                  AC_SUB_CATEGORY_NAME,
                                  USER_JE_CATEGORY_NAME,
                                  'DR',
                                  ATTRIBUTE1) CONTEXT,
             '-1' CREATED_BY,
             SYSDATE LAST_UPDATE_DATE,
             '-1' LAST_UPDATED_BY,
             SYSDATE CREATION_DATE,
             '-1' LAST_UPDATE_LOGIN,
             NULL BRANCH
        FROM XXACF_CHRS_SALARY_S_IF A
       WHERE A.LEGAL_ENTITY_NAME = CPNY_ID_I
         AND A.TRANSFER_FLAG = 'X'
         AND A.PERIOD_NAME = V_PERIOD_NAME
         AND A.ATTRIBUTE5 LIKE '%' || V_PERIOD_NAME || V_CNT
         AND A.ACCOUNTING_UNIT_CODE <> 'RDC'
       GROUP BY A.USER_JE_CATEGORY_NAME,
                A.LEGAL_ENTITY_NAME,
                A.AC_SUB_CATEGORY_NAME,
                A.ACCOUNTING_UNIT_CODE,
                DEPARTMENT_CODE,
                A.ATTRIBUTE1,
                A.ATTRIBUTE4
      UNION ALL
      SELECT DECODE(A.LEGAL_ENTITY_NAME,'LGECH',
                         DECODE(ACCOUNTING_UNIT_CODE,'RDC','LGERD','LGECH')
                        ,LEGAL_ENTITY_NAME),
             'NEW' STATUS,
             ADD_MONTHS(TO_DATE(V_PERIOD_NAME || '-01', 'yyyy-mm-dd'), 1) - 1 ACCOUNTING_DATE,
             'CNY' CURRENCY_CODE,
             'A' ACTUAL_FLAG,
             USER_JE_CATEGORY_NAME,
             'AUTO_CLOSING' USER_JE_SOURCE_NAME,
             'AU' LEDGER_TYPE_CODE,
             V_PERIOD_NAME PERIOD_NAME,
             NULL CURRENCY_CONVERSION_DATE,
             NULL USER_CURRENCY_CONVERSION_TYPE,
             NULL CURRENCY_CONVERSION_RATE,
             A.ACCOUNTING_UNIT_CODE SEGMENT1,
             A.DEPARTMENT_CODE SEGMENT2,
             PKG_ANNUAL_BONUS.F_GET_CATEGURY_DR_CR(CPNY_ID_I,
                                  AC_SUB_CATEGORY_NAME,
                                  USER_JE_CATEGORY_NAME,
                                  'CR',
                                  ATTRIBUTE1) SEGMENT3, --科目 72010111  dr  21171503  cr
             '0000000000000' SEGMENT4,
             '0000' SEGMENT5,
             '00000000' SEGMENT6,
             '00000000' SEGMENT7,
             'CR' DEBIT_CREDIT_DELIMITER_CODE, --DEFORT  'DR'   'CR'
             NULL ENTERED_DR,
             SUM(A.SALARY_AMOUNT) ENTERED_CR,
             NULL ACCOUNTED_DR,
             SUM(A.SALARY_AMOUNT) ACCOUNTED_CR,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE1,
             A.ACCOUNTING_UNIT_CODE || '.' ||
             TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') REFERENCE2,
             A.ACCOUNTING_UNIT_CODE || '.' || V_PERIOD_NAME REFERENCE4,
             A.ACCOUNTING_UNIT_CODE || '.' || V_PERIOD_NAME REFERENCE5,
             V_PERIOD_NAME || '.' || 'Force Confirm', --'PROMOTER_ACCRUAL' REFERENCE10                       ,
             NULL CODE_COMBINATION_ID,
             '19900114' GROUP_ID, --唯一编号
             'X' EVENT_NAME,
             'X' TRANSFER_FLAG, ---先设置为’x‘法人别一起传送
             NULL TRANSFER_DATE,
             V_GUID GLOBAL_UNIQUE_ID,
             NULL BAM_SEQUENCE_ID,
             NULL OLD_GLOBAL_UNIQUE_ID,
             NULL ATTRIBUTE1,
             NULL ATTRIBUTE2,
             NULL ATTRIBUTE3,
             NULL ATTRIBUTE4,
             NULL ATTRIBUTE5,
             NULL ATTRIBUTE6,
             NULL ATTRIBUTE7,
             NULL ATTRIBUTE8,
             NULL ATTRIBUTE9,
             NULL ATTRIBUTE10,
             NULL ATTRIBUTE11,
             NULL ATTRIBUTE12,
             NULL ATTRIBUTE13,
             NULL ATTRIBUTE14,
             ATTRIBUTE1 ATTRIBUTE15,
             PKG_ANNUAL_BONUS.F_GET_CATEGURY_DR_CR(CPNY_ID_I,
                                  AC_SUB_CATEGORY_NAME,
                                  USER_JE_CATEGORY_NAME,
                                  'CR',
                                  ATTRIBUTE1) CONTEXT,
             '-1' CREATED_BY,
             SYSDATE LAST_UPDATE_DATE,
             '-1' LAST_UPDATED_BY,
             SYSDATE CREATION_DATE,
             '-1' LAST_UPDATE_LOGIN,
             NULL BRANCH
        FROM XXACF_CHRS_SALARY_S_IF A
       WHERE A.LEGAL_ENTITY_NAME = CPNY_ID_I
         AND A.TRANSFER_FLAG = 'X'
         AND A.PERIOD_NAME = V_PERIOD_NAME
         AND A.ATTRIBUTE5 LIKE '%' || V_PERIOD_NAME || V_CNT
         AND A.ACCOUNTING_UNIT_CODE <> 'RDC'
       GROUP BY A.USER_JE_CATEGORY_NAME,
                A.LEGAL_ENTITY_NAME,
                A.AC_SUB_CATEGORY_NAME,
                A.ACCOUNTING_UNIT_CODE,
                DEPARTMENT_CODE,
                A.ATTRIBUTE1,
                A.ATTRIBUTE4;
    --更新group_id
    FOR ACCRUAL_DATA IN CUR_ACCRUAL_DATA LOOP
        --获取group_id序列号
        SELECT SYS_ACCRUAL_SALARY_SEQ.NEXTVAL INTO V_GROUP_ID FROM DUAL;
        --批量更新相同法人，科目，AU的group_id
        UPDATE XXGLF_JE_S_IF T
           SET T.CREATION_DATE = SYSDATE,
               T.GROUP_ID = V_GROUP_ID
         WHERE T.USER_JE_CATEGORY_NAME = ACCRUAL_DATA.USER_JE_CATEGORY_NAME
           AND T.PERIOD_NAME = V_PERIOD_NAME
           AND T.GROUP_ID = '19900114'
           AND T.LEGAL_ENTITY_NAME = ACCRUAL_DATA.LEGAL_ENTITY_NAME
           AND T.SEGMENT1 = ACCRUAL_DATA.SEGMENT1;
    END LOOP;
  END;
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(SQLCODE ||
               '--ERROR: PKG_ANNUAL_BONUS.AR_VACATION_REIMBURSE_SAL_PRO -- ' ||
               SQLERRM || VAR_INSERT || VAR_SUB_INSERT);
    ROLLBACK;
END AR_VACATION_REIMBURSE_SAL_PRO;
/

