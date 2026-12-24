CREATE OR REPLACE PROCEDURE "AR_INSERT_DETAIL_PROC" (IN_CPNY_ID VARCHAR2)

AUTHID CURRENT_USER IS
  -----------因为晚发令而 不存在ar_detail的数据的人 从新计算 从入职到现在的 考勤

  TYPE REF_CURSOR_TYPE IS REF CURSOR; --定义一个动态 游标
  TABLENAME VARCHAR2(200) DEFAULT 'ess_client';
  V_SQL     VARCHAR2(10000);
  EMPS    VARCHAR2(100);
  EMP_DATE    DATE;
  var_person_id    VARCHAR2(100);
  USRS      REF_CURSOR_TYPE;
BEGIN
 /*  V_SQL :=  '  SELECT HR.PERSON_ID, HR.DATE_STARTED '||
                    '  FROM HR_EMPLOYEE HR '||
                    '   WHERE      HR.CPNY_ID = '''||IN_CPNY_ID || ''' AND  (HR.DATE_LEFT IS NULL OR '||
                    '       (GET_AR_MONTH_LGE(HR.DATE_STARTED, '||
                    '                          CPNY_ID, '||
                    '                         GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)) = '||
                    '       GET_AR_MONTH_LGE(HR.DATE_LEFT, '||
                    '                          CPNY_ID, '||
                    '                          GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)) '||
                    '        )) '||
                    '   AND (HR.DATE_STARTED >= '||
                    '       GET_AR_START_DATE(GET_AR_MONTH_LGE(SYSDATE, '||
                                                         '      CPNY_ID, '||
                                                         '     GET_AR_STATNO(HR.PERSON_ID, '||
                                                         '                    HR.CPNY_ID)), '||
                                        '      HR.CPNY_ID, '||
                                        '      GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)) OR '||
                     '      HR.DATE_STARTED >= '||
                     '      GET_AR_START_DATE(TO_CHAR(ADD_MONTHS(TO_DATE(GET_AR_MONTH_LGE(SYSDATE, '||
                                                                                       '   CPNY_ID, '||
                                                                                       '   GET_AR_STATNO(HR.PERSON_ID, '||
                                                                                       '    HR.CPNY_ID)), '||
                                                                       '   ''YYYYMM'' ), '||
                                                                ' -1),'||
                                                    '  ''YYYYMM''),  HR.CPNY_ID, GET_AR_STATNO(HR.PERSON_ID, HR.CPNY_ID)) ) '||

                      '  AND (0 = (SELECT COUNT(AR.PERSON_ID) '||
                       '            FROM AR_DETAIL_'||IN_CPNY_ID || ' AR '||
                       '           WHERE AR.PERSON_ID = HR.PERSON_ID)) and  HR.DATE_STARTED <=  sysdate  ';

*/
 V_SQL :=  '  SELECT HR.PERSON_ID, HR.DATE_STARTED '||
                    '  FROM HR_EMPLOYEE HR '||
                    '   WHERE      HR.CPNY_ID = '''||IN_CPNY_ID || ''' AND  (HR.DATE_LEFT IS NULL OR  HR.DATE_LEFT >=  sysdate     )    '||
                     '  AND (0 = (SELECT COUNT(AR.PERSON_ID) '||
                       '            FROM AR_DETAIL_'||IN_CPNY_ID || ' AR '||
                       '           WHERE AR.PERSON_ID = HR.PERSON_ID)) and  HR.DATE_STARTED <=  sysdate  and HR.DATE_STARTED >= to_date(''2014/12/01'',''YYYY/MM/DD'') ';



   -- DBMS_OUTPUT.PUT_LINE(V_SQL);

  --打开游标
  OPEN USRS FOR V_SQL;
 LOOP
    FETCH USRS
      INTO EMPS,EMP_DATE ;
    EXIT WHEN USRS%NOTFOUND;
    ---   DBMS_OUTPUT.PUT_LINE(EMPS);
    ---   DBMS_OUTPUT.PUT_LINE(to_char( EMP_DATE,'YYYY/MM/DD'));
     ---  DBMS_OUTPUT.PUT_LINE( to_char(SYSDATE-1,'YYYY-MM-DD'));
      var_person_id:=EMPS;

      IF  to_char( EMP_DATE,'YYYY/MM/DD') <=   to_char(SYSDATE-1,'YYYY/MM/DD') THEN
           ---    DBMS_OUTPUT.PUT_LINE(var_person_id );
       ar_detail_cal_p( to_char( EMP_DATE,'YYYY/MM/DD'),
                  to_char(SYSDATE-1,'YYYY-MM-DD'),
                  'EMP',
                  NULL,
                  NULL ,
                  NULL,
                  IN_CPNY_ID ,
                  'ALL',
                  var_person_id );

         ---    DBMS_OUTPUT.PUT_LINE(var_person_id );
          END IF;

  END LOOP;


END;
/

