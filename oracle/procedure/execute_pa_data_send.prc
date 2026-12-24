CREATE OR REPLACE PROCEDURE "EXECUTE_PA_DATA_SEND" (IN_PARAM_NO VARCHAR2,IN_CPNY_ID VARCHAR2,IN_PAMONTH VARCHAR2,IN_MAP_CODE VARCHAR2) is
OUT_STR VARCHAR2(50);
  BEGIN

    BEGIN

        IF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '619' THEN
        --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND
                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)
            BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
             DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';

       ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '331' THEN

         --先删除原有数据
          DELETE PA_PARAM_DATA PPD
           WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
           AND  PT.PARAM_NO!='619'
           AND PT.MAP_CODE = IN_MAP_CODE
        )

             AND
                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)


               BETWEEN PPD.START_MONTH AND
                 NVL(PPD.END_MONTH, '204912');
          --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
             DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

       ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '256' THEN
        --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND


                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)
            BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
               DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';


       ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '333' THEN

         --先删除原有数据
          DELETE PA_PARAM_DATA PPD
           WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
           AND PT.PARAM_NO!='256'
           AND PT.MAP_CODE = IN_MAP_CODE
        )

             AND


                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)
              BETWEEN PPD.START_MONTH AND
                 NVL(PPD.END_MONTH, '204912');
          --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                '219948',
                TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                '219946',
                TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                CPIAP.APP_MON),
         DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                '219948',
                TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                '219946',
                TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

    ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '708' THEN

         --先删除原有数据
          DELETE PA_PARAM_DATA PPD
           WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
           AND PT.PARAM_NO!='746'
           AND PT.MAP_CODE = IN_MAP_CODE
        )

             AND


                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)

              BETWEEN PPD.START_MONTH AND
                 NVL(PPD.END_MONTH, '204912');
          --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
           DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

    ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '746' THEN
        --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND

                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)

            BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
               DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';

     ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '242' THEN

         --先删除原有数据
          DELETE PA_PARAM_DATA PPD
           WHERE PPD.CPNY_ID = IN_CPNY_ID

           AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
              -- AND PT.PARAM_NO='443'
           AND PT.MAP_CODE = IN_MAP_CODE
           AND  PT.PARAM_NO!='614'
        )

             AND

                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)

              BETWEEN PPD.START_MONTH AND
                 NVL(PPD.END_MONTH, '204912');
          --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
               DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

    ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '614' THEN
        --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND


                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)

            BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
             DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';

     ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '603' THEN

         --先删除原有数据
          DELETE PA_PARAM_DATA PPD
           WHERE PPD.CPNY_ID = IN_CPNY_ID
             AND PPD.PARAM_NO != '615'
           AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
            AND  PT.PARAM_NO!='615'
           AND PT.MAP_CODE = IN_MAP_CODE
        )

             AND


                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)

              BETWEEN PPD.START_MONTH AND
                 NVL(PPD.END_MONTH, '204912');
          --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
             DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

    ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '615' THEN
        --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND
                 DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)


                     BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
               DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                      '219948',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      '219946',
                      TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                      CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';

    ELSIF IN_CPNY_ID = 'LGECH' AND IN_PARAM_NO= '617' THEN
    --保险补扣
        --先删除原有数据 --删除工资数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
           AND PPD.PARAM_NO = IN_PARAM_NO
           AND

           DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)


          BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');
       --删除保险数据
        DELETE IS_PARAM_DATA IPD
         WHERE IPD.CPNY_ID = IN_CPNY_ID
           AND IPD.PARAM_NO = '402'
           AND

           DECODE(GET_AR_STATNO(IPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)



           BETWEEN IPD.START_MONTH AND
               NVL(IPD.END_MONTH, '204912');
        --再插入数据,工资数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
           DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE='211791';

        --再插入数据,保险数据
        INSERT INTO IS_PARAM_DATA
          (PARAM_DATA_NO,
            PARAM_NO,
            PERSON_ID,
            RETURN_VALUE,
            CPNY_ID,
            START_MONTH,
            END_MONTH,
            CREATE_DATE,
            CREATED_BY,
            ACTIVITY
               )
          SELECT IS_PARAM_DATA_SEQ.NEXTVAL,
                '402',
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 CPIAP.SUBSD_CD,
                 DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
             DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                    CPIAP.APP_MON),
                 SYSDATE,
                 'SYS',
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO
             AND HRE.EMP_TYPE_CODE!='211791';

    ELSIF IN_CPNY_ID = 'LGECH' THEN
    --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
        -- AND  PPD.PARAM_NO = IN_PARAM_NO
        AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
              -- AND PT.PARAM_NO='443'
           AND PT.MAP_CODE = IN_MAP_CODE
        )
         AND

         DECODE(GET_AR_STATNO(PPD.PERSON_ID, 'LGECH'),
                    '219948',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    '219946',
                    TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -1), 'YYYYMM'),
                    IN_PAMONTH)



         BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');

        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
           DECODE(GET_AR_STATNO(get_emp_personid(HRE.EMPID, 'LGECH'), 'LGECH'),
                  '219948',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  '219946',
                  TO_CHAR(ADD_MONTHS(TO_DATE(CPIAP.APP_MON, 'YYYYMM'), -1), 'YYYYMM'),
                  CPIAP.APP_MON),
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO;

       ELSE

      --先删除原有数据
        DELETE PA_PARAM_DATA PPD
         WHERE PPD.CPNY_ID = IN_CPNY_ID
        -- AND  PPD.PARAM_NO = IN_PARAM_NO
        AND PPD.PARAM_NO IN (

        SELECT
               PT.PARAM_NO
          FROM PA_PARAM_ITEM P, SY_GLOBAL_NAME SY2, PA_PARAM_ITEM_PARAM PT
         WHERE P.PARAM_ITEM_NO = SY2.NO(+)
           AND P.ACTIVITY = 1
           AND SY2.LANGUAGE = 'zh'
           AND P.PARAM_ITEM_NO = PT.PARAM_ITEM_NO(+)
           AND PT.ACTIVITY = 1
           AND pt.cpny_id = IN_CPNY_ID
           AND PT.DISTINCT_FIELD = 'PERSON_ID'
              -- AND PT.PARAM_NO='443'
           AND PT.MAP_CODE = IN_MAP_CODE
        )
         AND TO_CHAR(ADD_MONTHS(TO_DATE(IN_PAMONTH, 'YYYYMM'), -0),
                       'YYYYMM') BETWEEN PPD.START_MONTH AND
               NVL(PPD.END_MONTH, '204912');

        --再插入数据
        INSERT INTO PA_PARAM_DATA
          (PARAM_DATA_NO,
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
           ACTIVITY)
          SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMP_NO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 CPIAP.APP_MON,
                 CPIAP.APP_MON,
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
            FROM CON_PAY_INDIV_APP_PAY CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMP_NO;
        /* SELECT PA_PARAM_DATA_SEQ.NEXTVAL,
                IN_PARAM_NO,
                 get_emp_personid(CPIAP.EMPNO, CPIAP.SUBSD_CD),
                 CPIAP.PAYMNT_AMT,
                 CPIAP.PAYMNT_MON,
                 CPIAP.PAYMNT_MON,
                 '',
                 '',
                 '',
                 'REMARK',
                 CPIAP.SUBSD_CD,
                 SYSDATE,
                 'SYS',
                 NULL,
                 NULL,
                 NULL,
                 1
           FROM data_check_pay_hist CPIAP, HR_EMPLOYEE HRE
           WHERE CPIAP.PAY_CD = IN_MAP_CODE
             AND CPIAP.SUBSD_CD = IN_CPNY_ID
             AND HRE.EMPID = CPIAP.EMPNO
              AND CPIAP.PAYMNT_MON=IN_PAMONTH;*/
    END IF;
    EXCEPTION
       WHEN OTHERS THEN
       ROLLBACK;
        OUT_STR := '操作失败';
       END;


end EXECUTE_PA_DATA_SEND;
/

