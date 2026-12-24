CREATE OR REPLACE PROCEDURE "AR_RECORD_READ_HTSV"(IN_PERSON_ID   VARCHAR2,
                                                 IN_AR_DATE_STR VARCHAR2,
                                                 IN_CPNY_ID     VARCHAR2,
                                                 INOUT_EMPID    IN OUT VARCHAR2)
AUTHID CURRENT_USER IS
  VAR_TIME                    DATE := SYSDATE;
  VAR_INTIME                  DATE;
  VAR_OUTTIME                 DATE;
  VAR_SHIFTNO                 VARCHAR2(30); --当前班次
  VAR_NEXT_SHIFTNO            VARCHAR2(30); --次日班次
  IN_AR_DATE_STR_NEXT         VARCHAR(20);
  VAR_SHIFTFROMTIME           DATE; --当前班次开始时间
  VAR_NEXT_SHIFTFROMTIME      DATE; --次日班次开始时间
  VAR_SHIFTFROMTIME_CAL       DATE; --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_CAL  DATE; --次日班次开始时间 计算用
  VAR_SHIFTTOTIME             DATE; --当前班次结束时间 计算用
  VAR_NEXT_SHIFTFROMTIME_REST DATE;
  VAR_SEQ                     VARCHAR2(1000);
  VAR_DATR_TYPE               VARCHAR2(20);
  NO_PERMIT EXCEPTION;
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';

  VAR_SHIFTFROMTIME_CAL      := TO_DATE(GET_AR_SHIFT_START_TIME(IN_PERSON_ID,
                                                                IN_AR_DATE_STR,
                                                                IN_CPNY_ID),'YYYY-MM-DD HH24:MI') - 4/24;
  VAR_NEXT_SHIFTFROMTIME_REST := TO_DATE(GET_AR_SHIFT_START_TIME(IN_PERSON_ID,
                                                                IN_AR_DATE_STR,
                                                                IN_CPNY_ID),'YYYY-MM-DD HH24:MI') + 28/24; 
  VAR_NEXT_SHIFTFROMTIME_CAL := TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,
                                                                IN_AR_DATE_STR,
                                                                IN_CPNY_ID),'YYYY-MM-DD HH24:MI') + 8/24;
                                                                
  VAR_SHIFTFROMTIME          := TO_DATE(GET_AR_SHIFT_START_TIME(IN_PERSON_ID,
                                                                IN_AR_DATE_STR,
                                                                IN_CPNY_ID),'YYYY-MM-DD HH24:MI');
                                                                
  VAR_SHIFTTOTIME            := TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,
                                                                IN_AR_DATE_STR,
                                                                IN_CPNY_ID),'YYYY-MM-DD HH24:MI');
  VAR_DATR_TYPE :=GET_AR_DATETYPE(IN_PERSON_ID,IN_AR_DATE_STR, IN_CPNY_ID);
  
  IN_AR_DATE_STR_NEXT := TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY-MM-DD') + 1, 'YYYY/MM/DD');
  
   DELETE FROM ar_mac_records_htsv 
   WHERE RECORD_NO IN (SELECT A.RECORD_NO FROM ar_mac_records_htsv A WHERE (A.person_id, A.r_time, a.INSERT_BY) IN (SELECT B.person_id, B.r_time + 1/24/60, b.INSERT_BY
    FROM ar_mac_records_htsv B
    where a.record_no <> b.record_no)
    AND A.PERSON_ID = IN_PERSON_ID
    and to_char(a.r_time,'YYYY/MM/DD') = IN_AR_DATE_STR);

  IF VAR_SHIFTFROMTIME_CAL IS NOT NULL AND
     VAR_NEXT_SHIFTFROMTIME_CAL IS NOT NULL THEN
     
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || 
                 ' SET AR_DATE_STR = ''' || IN_AR_DATE_STR || '''
                      WHERE RECORD_NO =  (SELECT T.RECORD_NO FROM (select AR.RECORD_NO from AR_MAC_RECORDS_HTSV AR
                        WHERE AR.PERSON_ID =''' ||IN_PERSON_ID|| '''
                          AND TO_CHAR(AR.R_TIME,''YYYY/MM/DD'') = ''' || IN_AR_DATE_STR || '''
                          AND AR.DOOR_TYPE = ''IN'' ORDER BY AR.R_TIME DESC) T where rownum=1) AND INSERT_BY = ''M''';
     
    IF VAR_DATR_TYPE <> '1440' THEN 
    
    /* EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                      '   SET AR_DATE_STR = ''' ||
                      IN_AR_DATE_STR || '''
                        WHERE PERSON_ID = ''' ||
                      IN_PERSON_ID ||
                      ''' AND R_TIME >= :VAR_SHIFTFROMTIME_CAL
                          AND R_TIME <  :VAR_NEXT_SHIFTFROMTIME_CAL
                          AND AR_DATE_STR IS NULL'
                          --AND INSERT_BY = ''M'''
      USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL; */
      
     EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || 
                 ' A SET A.AR_DATE_STR = ''' || IN_AR_DATE_STR || '''
                      WHERE A.RECORD_NO IN  (SELECT T.RECORD_NO FROM (select AR.RECORD_NO from AR_MAC_RECORDS_HTSV AR
                        WHERE AR.PERSON_ID =''' ||IN_PERSON_ID|| '''
                          AND AR.R_TIME >= :VAR_SHIFTFROMTIME
                          AND AR.R_TIME <  :VAR_NEXT_SHIFTFROMTIME_REST
                          AND AR.DOOR_TYPE = ''OUT'' ORDER BY AR.R_TIME DESC) T) 
                          AND  ( SELECT COUNT(1) FROM AR_MAC_RECORDS_HTSV MAC 
                                        WHERE MAC.PERSON_ID = ''' ||IN_PERSON_ID|| '''
                                              AND MAC.AR_DATE_STR = ''' || IN_AR_DATE_STR || '''
                                              AND MAC.R_TIME < A.R_TIME
                                              AND MAC.DOOR_TYPE = ''IN'' ) > 0
                         AND ( SELECT COUNT(1) FROM AR_MAC_RECORDS_HTSV MA 
                                        WHERE MA.PERSON_ID = ''' ||IN_PERSON_ID|| '''
                                              AND MA.AR_DATE_STR = ''' || IN_AR_DATE_STR_NEXT || '''
                                              AND MA.R_TIME < A.R_TIME
                                              AND MA.DOOR_TYPE = ''IN'' ) = 0
                          AND A.INSERT_BY = ''M'''
                          USING VAR_SHIFTFROMTIME, VAR_NEXT_SHIFTFROMTIME_REST;
      
      ELSE 
        EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                      '   SET AR_DATE_STR = ''' || IN_AR_DATE_STR || '''
                        WHERE PERSON_ID = ''' ||  IN_PERSON_ID || ''' 
                          AND R_TIME >= :VAR_SHIFTFROMTIME_CAL
                          AND R_TIME <  :VAR_NEXT_SHIFTFROMTIME_CAL
                          AND DOOR_TYPE = ''OUT'' AND INSERT_BY = ''M'''
                          -- AND AR_DATE_STR IS NULL'
      USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL;
      
        END IF;
        
      UPDATE AR_MAC_RECORDS_HTSV
                  SET AR_DATE_STR = IN_AR_DATE_STR
                      WHERE PERSON_ID =IN_PERSON_ID
                          AND TO_CHAR(R_TIME,'YYYY/MM/DD') = IN_AR_DATE_STR
                          AND AR_DATE_STR IS NULL;
        
       

     DBMS_OUTPUT.PUT_LINE('取值范围开始时间=' ||
                         TO_CHAR(VAR_SHIFTFROMTIME_CAL,
                                 'YYYY/MM/DD HH24:MI:SS'));
     DBMS_OUTPUT.PUT_LINE('取值范围结束时间=' ||
                         TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL,
                                 'YYYY/MM/DD HH24:MI:SS'));
     
     VAR_SEQ := 'SELECT PERSON_ID,
                        COUNT(1) CARD_COUNT
                   FROM AR_MAC_RECORDS_'|| IN_CPNY_ID ||' AR
                  WHERE AR.AR_DATE_STR = '''|| IN_AR_DATE_STR ||'''
                    AND AR.PERSON_ID = ''' || IN_PERSON_ID || '''
                    AND AR.ACTIVITY = 1
                    AND AR.PERSON_ID IN (select h.person_id from hr_employee h where h.shift_no IN (''400519'',''400228''))
               GROUP BY PERSON_ID';
               
     DBMS_OUTPUT.PUT_LINE('SELECT PERSON_ID,
                        COUNT(1) CARD_COUNT
                   FROM AR_MAC_RECORDS_'|| IN_CPNY_ID ||' AR
                  WHERE AR.AR_DATE_STR = '''|| IN_AR_DATE_STR ||'''
                    AND AR.PERSON_ID = ''' || IN_PERSON_ID || '''
                    AND AR.PERSON_ID IN (select h.person_id from hr_employee h where h.shift_no IN (''400519'',''400228''))
                    AND AR.ACTIVITY = 1
               GROUP BY PERSON_ID');
     DECLARE
      
        TYPE TEMP IS REF CURSOR;
        CUR_AR_CARD TEMP;
        ROW_PERSON_ID VARCHAR(30);
        ROW_CARD_COUNT NUMBER;
        
      BEGIN
        OPEN CUR_AR_CARD FOR VAR_SEQ;

          LOOP
            FETCH CUR_AR_CARD
              INTO ROW_PERSON_ID,ROW_CARD_COUNT;
              
              EXIT WHEN CUR_AR_CARD%NOTFOUND;
              
              IF ROW_CARD_COUNT >= 2 THEN

                EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                      SET AR.DOOR_TYPE = ''IN''
                                    WHERE AR.DOOR_TYPE IS NULL
                                      AND AR.PERSON_ID = ''' ||ROW_PERSON_ID|| '''
                                      AND (AR.PERSON_ID, AR.R_TIME) IN
                                          (SELECT PERSON_ID, MIN(R_TIME)
                                             FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                            WHERE AR.R_TIME >=
                                                  TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') - 4/24
                                              AND AR.R_TIME <
                                                  TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  TO_CHAR(TO_DATE(''' || IN_AR_DATE_STR || ''',''YYYY/MM/DD'') + 1,''YYYY/MM/DD''),
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') - 4/24
                                             GROUP BY PERSON_ID)';
                                             
               EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                      SET AR.DOOR_TYPE = ''OUT''
                                    WHERE AR.DOOR_TYPE IS NULL
                                      AND AR.PERSON_ID = ''' ||ROW_PERSON_ID|| '''
                                      AND (AR.PERSON_ID, AR.R_TIME) IN
                                          (SELECT PERSON_ID, MAX(R_TIME)
                                             FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                            WHERE AR.R_TIME >=
                                                  TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'')
                                              AND AR.R_TIME <
                                                  TO_DATE(GET_AR_SHIFT_END_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') + 7/24
                                             GROUP BY PERSON_ID)';
                                             
              ELSE
                
                EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                      SET AR.DOOR_TYPE = ''IN''
                                    WHERE AR.DOOR_TYPE IS NULL
                                      AND AR.PERSON_ID = ''' ||ROW_PERSON_ID|| '''
                                      AND AR.R_TIME < TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') +
                                                      (TO_DATE(GET_AR_SHIFT_END_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') -
                                                       TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI''))/2
                                      AND (AR.PERSON_ID, AR.R_TIME) IN
                                          (SELECT PERSON_ID, MIN(R_TIME)
                                             FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                            WHERE AR.R_TIME >=
                                                  TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') - 4/24
                                             GROUP BY PERSON_ID)';
                                             
               EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                      SET AR.DOOR_TYPE = ''OUT''
                                    WHERE AR.DOOR_TYPE IS NULL
                                      AND AR.PERSON_ID = ''' ||ROW_PERSON_ID|| '''
                                      AND AR.R_TIME < TO_DATE(GET_AR_SHIFT_END_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') + 7/24
                                      AND (AR.PERSON_ID, AR.R_TIME) IN
                                          (SELECT PERSON_ID, MAX(R_TIME)
                                             FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' AR
                                            WHERE AR.R_TIME >=
                                                  TO_DATE(GET_AR_SHIFT_START_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'')
                                              AND AR.R_TIME <
                                                  TO_DATE(GET_AR_SHIFT_END_TIME(AR.PERSON_ID,
                                                                                  ''' || IN_AR_DATE_STR || ''',
                                                                                  ''' || IN_CPNY_ID || '''),''YYYY-MM-DD HH24:MI'') + 7/24
                                             GROUP BY PERSON_ID)';

              END IF;

          END LOOP;
        CLOSE CUR_AR_CARD;
       END;

    /*EXECUTE IMMEDIATE 'SELECT MIN(T.R_TIME)
        FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' T
       WHERE T.PERSON_ID = ''' || IN_PERSON_ID || '''
         AND DOOR_TYPE = ''IN''
         AND T.R_TIME >= :VAR_SHIFTFROMTIME_CAL
         AND T.R_TIME <= :VAR_NEXT_SHIFTFROMTIME_CAL '
        INTO VAR_INTIME
        USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL;

    EXECUTE IMMEDIATE 'SELECT  MAX(T.R_TIME)
        FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' T
       WHERE T.PERSON_ID = ''' || IN_PERSON_ID || '''
         AND DOOR_TYPE = ''OUT''
         AND T.R_TIME >= :VAR_SHIFTFROMTIME_CAL
         AND T.R_TIME <= :VAR_NEXT_SHIFTFROMTIME_CAL '
        INTO  VAR_OUTTIME
        USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL;*/

  END IF;

  INOUT_EMPID := '员工' || IN_PERSON_ID|| '的' ||IN_AR_DATE_STR || ' 刷卡数据读取完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

