CREATE OR REPLACE FUNCTION "AR_USE_MEDICAL"(IN_START_DATE     VARCHAR2,
                                             IN_END_DATE     VARCHAR2,
                                             IN_CPNYID   VARCHAR2,
                                             IN_PERSONID VARCHAR2,
                                             IN_FLAG     VARCHAR2 --'CONFIRM':已确认的   'AFFIRM':审批中的
                                             ) RETURN NUMBER IS
  VAR_NUMBER NUMBER(4,2) := 0;
  VAR_POST_FAMILY VARCHAR(20) := 0;
  VAR_LENGTH NUMBER(4,2):= 1;
  /**********************************************************
                 医疗天数审批中天数及已确认天数
  ***********************************************************/

BEGIN
  BEGIN
    SELECT   GET_POST_FAMILY(IN_PERSONID,IN_CPNYID) INTO VAR_POST_FAMILY FROM DUAL;
   -- IF IN_CPNYID <> 'SPC_SH'  THEN 
        IF IN_FLAG = 'AFFIRM' THEN 
          EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.APPLY_LENGTH / ar_get_day_hours('||IN_PERSONID||' ,TO_CHAR(A.LEAVE_FROM_TIME,''YYYY/MM/DD''))), 0)
                                  FROM ESS_LEAVE_APPLY_TB A
                                 WHERE (TO_CHAR(A.APPLY_TIME,''YYYY/MM/DD'') BETWEEN NVL('''||IN_START_DATE||''',''0000.01.01'') AND NVL('''||IN_END_DATE||''',''9999.12.31''))
                                   AND A.LEAVE_TYPE_CODE = ''15821''
                                   AND A.PERSON_ID =  ''' || IN_PERSONID || '''
                                   AND A.CONFIRM_FLAG = ''0''
                                   AND (A.AFFIRM_FLAG NOT IN (''14014309'',''14014310'') AND A.CONFIRM_FLAG <> ''2'')
                                   AND A.ACTIVITY = ''1''
                                   AND A.CPNY_ID = '''||IN_CPNYID||''''
            INTO VAR_NUMBER;
        ELSE
          --已确认个数
          EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY/ar_get_day_hours('||IN_PERSONID||',A.AR_DATE_STR)), 0) 
            FROM AR_DETAIL_' || IN_CPNYID || ' A
           WHERE (A.AR_DATE_STR BETWEEN NVL('''||IN_START_DATE||''',''0000.01.01'') AND NVL('''||IN_END_DATE||''',''9999.12.31''))
             AND ACTIVITY = 1
             AND A.ITEM_NO IN (''141464'', ''8096'')
             AND A.PERSON_ID = ''' || IN_PERSONID || ''''
            INTO VAR_NUMBER;
        END IF;
   /*  ELSE 
        IF IN_FLAG = 'AFFIRM' THEN 
          EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.APPLY_LENGTH), 0)
                                  FROM ESS_LEAVE_APPLY_TB A
                                 WHERE (TO_CHAR(A.APPLY_TIME,''YYYY/MM/DD'') BETWEEN '''||IN_START_DATE||''' AND '''||IN_END_DATE||''')
                                   AND A.LEAVE_TYPE_CODE = ''26''
                                   AND A.PERSON_ID =  ''' || IN_PERSONID || '''
                                   AND A.CONFIRM_FLAG = ''0''
                                   AND (A.AFFIRM_FLAG NOT IN (''14014309'',''14014310'') AND A.CONFIRM_FLAG <> ''2'')
                                   AND A.ACTIVITY = ''1''
                                   AND A.CPNY_ID = '''||IN_CPNYID||''''
            INTO VAR_NUMBER;
        ELSE
          --已确认个数
          EXECUTE IMMEDIATE 'SELECT NVL(SUM(A.QUANTITY), 0)
            FROM AR_DETAIL_' || IN_CPNYID || ' A
           WHERE (A.AR_DATE_STR BETWEEN '''||IN_START_DATE||''' AND '''||IN_END_DATE||''')
             AND ACTIVITY = 1
             AND A.ITEM_NO = ''141456''
             AND A.PERSON_ID = ''' || IN_PERSONID || ''''
            INTO VAR_NUMBER;
        END IF;
     END IF;*/
  EXCEPTION
    WHEN OTHERS THEN
      VAR_NUMBER := 0;
  END;

  RETURN VAR_NUMBER;
END AR_USE_MEDICAL;
/

