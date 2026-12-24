CREATE OR REPLACE FUNCTION "GET_PAY_ALL_VALUE" (CPNYID VARCHAR2,
                  PA_MONTH VARCHAR2,
                  PERSON_ID VARCHAR2,
                  JOB_TP VARCHAR2)
                  RETURN  CLOB
                  IS
    CLOB_SQL CLOB;
     CURSOR C_COL IS
      SELECT SS.ITEM_ID,SS.G_NAME,DECODE(SUBSTR(SS.CN_NAME,0,8),NULL,'无列名','','无列名',SUBSTR(SS.CN_NAME,0,8)) "CN_NAME",SS.CPNY_ID
        FROM (SELECT ITEM_ID, MAX(ITEM_NAME) G_NAME, CN_NAME, CPNY_ID,min(orderno)orderno
                FROM (
                SELECT * FROM (
                /*SELECT '基础项目' PROJECT_TYPE,
                             PT.ITEM_NO,
                             T.ITEM_ID,
                             PT.MAP_CODE,
                             'J' AS ITEM_NAME,
                             SY1.CONTENT CN_NAME,
                             PT.CPNY_ID,
                             PT.ACTIVITY,
                             PT.TO_FINANCE_FLAG
                        FROM PA_BASIC_ITEM       T,
                             SY_GLOBAL_NAME      SY1,
                             PA_BASIC_ITEM_PARAM PT
                       WHERE T.ITEM_NO = SY1.NO(+)
                         AND SY1.LANGUAGE(+) = 'zh'
                         AND T.ITEM_NO = PT.ITEM_NO
                      UNION ALL*/
                      SELECT '输入项目' PROJECT_TYPE,
                             PN.PARAM_ITEM_NO ITEM_NO,
                             P.PARAM_ITEM_ID ITEM_ID,
                             PN.MAP_CODE,
                             'SR' ITEM_NAME,
                             SY2.CONTENT CN_NAME,
                             PN.CPNY_ID,
                             PN.ACTIVITY,
                             PN.TO_FINANCE_FLAG,
                             2000 + rownum orderno
                        FROM PA_PARAM_ITEM       P,
                             SY_GLOBAL_NAME      SY2,
                             PA_PARAM_ITEM_PARAM PN
                       WHERE P.PARAM_ITEM_NO = SY2.NO(+)
                       AND PN.CPNY_ID = CPNYID
                         AND SY2.LANGUAGE(+) = 'zh'
                         AND P.PARAM_ITEM_NO = PN.PARAM_ITEM_NO

                      UNION ALL
                      SELECT '保险输入项目' PROJECT_TYPE,
                             IPN.PARAM_ITEM_NO ITEM_NO,
                             IP.PARAM_ID ITEM_ID,
                             IPN.MAP_CODE,
                             'BXSR' ITEM_NAME,
                             SY5.CONTENT CN_NAME,
                             IPN.CPNY_ID,
                             IPN.ACTIVITY,
                             IPN.TO_FINANCE_FLAG,
                             3000 + rownum orderno
                        FROM IS_PARAM_ITEM       IP,
                             SY_GLOBAL_NAME      SY5,
                             IS_PARAM_ITEM_PARAM IPN
                       WHERE IP.PARAM_ITEM_NO = SY5.NO(+)
                       AND IPN.CPNY_ID = CPNYID
                         AND SY5.LANGUAGE(+) = 'zh'
                         AND IP.PARAM_ITEM_NO = IPN.PARAM_ITEM_NO
                      UNION ALL
                      SELECT '保险计算项目' PROJECT_TYPE,
                             IPK.ITEM_NO,
                             IPA.ITEM_ID,
                             IPK.MAP_CODE,
                             'BXJS' ITEM_NAME,
                             SY6.CONTENT CN_NAME,
                             IPK.CPNY_ID,
                             IPK.ACTIVITY,
                             IPK.TO_FINANCE_FLAG,
                             4000 + rownum orderno
                        FROM IS_ITEM        IPA,
                             SY_GLOBAL_NAME SY6,
                             IS_ITEM_PARAM  IPK
                       WHERE IPA.ITEM_NO = SY6.NO(+)
                       AND IPK.CPNY_ID = CPNYID
                         AND SY6.LANGUAGE(+) = 'zh'
                         AND IPA.ITEM_NO = IPK.ITEM_NO
                         UNION ALL
                      SELECT '计算项目' PROJECT_TYPE,
                             PK.ITEM_NO,
                             PA.ITEM_ID,
                             PK.MAP_CODE,
                             'JS' ITEM_NAME,
                             SY3.CONTENT CN_NAME,
                             PK.CPNY_ID,
                             PK.ACTIVITY,
                             PK.TO_FINANCE_FLAG,
                             1000 + pk.calcu_order orderno
                        FROM PA_ITEM PA, SY_GLOBAL_NAME SY3, PA_ITEM_PARAM PK
                       WHERE PA.ITEM_NO = SY3.NO(+)
                       AND PK.CPNY_ID = CPNYID
                         AND SY3.LANGUAGE(+) = 'zh'
                         AND PA.ITEM_ID <> 'INIT_FLAG'
                         AND PA.ITEM_NO = PK.ITEM_NO)ORDER BY orderno) SD


               GROUP BY ITEM_ID, CN_NAME, CPNY_ID ORDER BY orderno ) SS
       WHERE SS.CPNY_ID = CPNYID;
    C_ROW C_COL%ROWTYPE;

  BEGIN

    FOR C_ROW IN C_COL LOOP
    CLOB_SQL := CLOB_SQL|| 'to_number(nvl(get_column_value('''|| C_ROW.ITEM_ID||''',''PA_SUMMARY_'||CPNYID||''',P.PERSON_ID,P.PA_MONTH),0)) "'||replace(C_ROW.CN_NAME,'.','点')||'",';
    END LOOP;
    CLOB_SQL := 'SELECT  E.CPNY_ID,O.DEPTID,O.ORG_NAME_LOCAL,'
      ||' I.CONTENT 地区,O.ACC_DIV_CODE 财务DIV_CD,E.EMPID 社号,'
      ||' E.ENGLISH_NAME,S.CARD_NO 银行账号,H.IDCARD_NO 身份证号码,'
      ||' E.LOCAL_NAME 姓名, E.EMP_TYPE_CODE,E.JOIN_COMPANY_DATE,'
      ||' E.DATE_LEFT,E.POSITION_NO, E.JOB_TITLE_CD,'
      ||' E.POST_GRADE_NO,S.PAY_GRADE,S.PAY_STEP, '
      ||' S.BASE_PAY,S.VARB_PAY,'||CLOB_SQL||' '' '' '
      ||'  FROM PA_SUMMARY_'||CPNYID||' P , '
      ||' HR_EMPLOYEE E,HR_EMP_PA_INFO   S,HR_DEPARTMENT O,SY_GLOBAL_NAME   I,HR_PERSONAL_INFO H  '
      ||'WHERE E.CPNY_ID = '''||CPNYID||'''AND P.PA_MONTH = '''||PA_MONTH||''''
      ||'AND E.DEPTNO IN'
      ||'    (SELECT E.DEPTNO'
      ||'       FROM PA_SUPERVISOR_INFO E'
      ||'      WHERE E.PERSON_ID = '''||PERSON_ID||''')'
      ||'AND E.EMP_TYPE_CODE IN'
      ||'    (SELECT E.EMP_TYPE_CODE'
      ||'       FROM PA_SUPERVISOR_EMPTYPE_INFO E, HR_JOB_TYPE_SETUP F'
      ||'      WHERE E.EMP_TYPE_CODE = F.JOBTYPE_NO'
      ||'        AND (DECODE('''||JOB_TP||''','''',0,1) = 0 OR F.JOBTYPE_GROUP_NO ='''||JOB_TP||''') '
      ||'        AND E.PERSON_ID = '''||PERSON_ID||''''
      ||'        AND F.CPNY_ID = '''||CPNYID||''')'
      ||'AND E.EMPID = P.EMPID AND E.CPNY_ID = P.CPNY_ID AND E.PERSON_ID = S.PERSON_ID '
      ||' AND I.NO(+) = E.INSRAREA_ID AND E.CPNY_ID = O.CPNY_ID AND E.DEPTNO = O.DEPTID AND E.PERSON_ID = H.PERSON_ID ';
      /*VAR_SQL :='SELECT '||VAR_SQL||' P.PERSON_ID FROM PA_SUMMARY_'||CPNYID||' P '
      ||'WHERE P.PA_MONTH='''||PA_MONTH||'''';*/

    RETURN CLOB_SQL;


END GET_PAY_ALL_VALUE;
/

