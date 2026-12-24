CREATE OR REPLACE PROCEDURE "AR_RECORD_READ_SPC"(IN_PERSON_ID   VARCHAR2,
                                                 IN_AR_DATE_STR VARCHAR2,
                                                 IN_CPNY_ID     VARCHAR2,
                                                 IN_POST_FAMILY VARCHAR2, --SHIFT 班次  OTHER 手动时间排班
                                                 INOUT_EMPID    IN OUT VARCHAR2)
-----------LGE 考勤读取 proc   个人读取
AUTHID CURRENT_USER IS
  VAR_DATE_COUNT              INT := 0;
  VAR_TIME                    DATE := SYSDATE;
  VAR_INTIME                  DATE;
  VAR_OUTTIME                 DATE;
  VAR_SHIFTNO                 VARCHAR2(30); --当前班次
  VAR_NEXT_SHIFTNO            VARCHAR2(30); --次日班次
  VAR_SHIFTFROMTIME           DATE; --当前班次开始时间
  VAR_NEXT_SHIFTFROMTIME      DATE; --次日班次开始时间
  VAR_SHIFTFROMTIME_CAL       DATE; --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_CAL  DATE; --次日班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_TEMP DATE; --次日班次开始时间 计算用
  VAR_TEMP                    VARCHAR2(50);
  VAR_IF_TIME                 DATE; --判断时间
  VAR_IF_TIME2                DATE; --判断时间
  VAR_INOUT_TYPE              VARCHAR2(20); --进出门判断
  VAR_ITEM_NO                 VARCHAR2(20);
  VAR_NEXT_ITEM_NO            VARCHAR2(20);--次日状态   
  VAR_TEST                    VARCHAR2(20);--测试使用 
  VAR_TEST1                   VARCHAR2(20);--测试使用 
  NO_PERMIT EXCEPTION;
  VAR_POST_FAMILY             VARCHAR2(20);--职群
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  ---更新刷卡库标示
  IF IN_POST_FAMILY = 'SHIFT' THEN
    ---当天班次no
    VAR_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID);
    VAR_POST_FAMILY := NVL(GET_EMP_HISTORY_INFO(IN_PERSON_ID,IN_AR_DATE_STR,'POST_FAMILY'),0);
    ---次日班次no
    VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(IN_PERSON_ID,
                                       TO_CHAR(TO_DATE(IN_AR_DATE_STR,
                                                       'YYYY/MM/DD') + 1,
                                               'YYYY/MM/DD'),
                                       IN_CPNY_ID);
    BEGIN
      /*取出当前日日班次标准开始 */
      SELECT MIN(BEGIN_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                         'YYYY/MM/DD HH24:MI:SS'))
      
        INTO VAR_SHIFTFROMTIME
        FROM AR_SHIFT020
       WHERE SHIFT_NO = VAR_SHIFTNO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_SHIFTFROMTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00',
                                     'YYYY/MM/DD HH24:MI:SS');
    END;
  
    BEGIN
      /*取出次日 班次标准开始 */
      SELECT MIN(BEGIN_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' ||
                         TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                         'YYYY/MM/DD HH24:MI:SS') + 1)
      
        INTO VAR_NEXT_SHIFTFROMTIME
        FROM AR_SHIFT020
       WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        VAR_NEXT_SHIFTFROMTIME := TO_DATE(IN_AR_DATE_STR || ' 00:00:00 ',
                                          'YYYY/MM/DD HH24:MI:SS');
    END;
    ------北京后加物流人员 为5小时    MXQ
    IF VAR_POST_FAMILY = '14015818' AND IN_CPNY_ID = 'HTSV' THEN
      
      ---当日班次开始时间-5小时
      SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 5 / 24,
                             'YYYY/MM/DD HH24:MI:SS'),
                     'YYYY/MM/DD HH24:MI:SS')
        INTO VAR_SHIFTFROMTIME_CAL
        FROM DUAL;
    
      SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh') INTO VAR_TEMP FROM DUAL;
      --不是手动时间排班的人 所有法人都是一样的取法
      ----如果第二天是休息 取卡范围 是当天上班时间+19小时
      ---如果是正常班次 取第二天上班时间的前5小时
    
      IF INSTR(VAR_TEMP, '休息') > 0 THEN
        SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME + 19 / 24,
                               'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD HH24:MI:SS')
          INTO VAR_NEXT_SHIFTFROMTIME_CAL
          FROM DUAL;
      ELSE
        SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME - 5 / 24,
                               'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD HH24:MI:SS')
          INTO VAR_NEXT_SHIFTFROMTIME_CAL
          FROM DUAL;
      END IF;
    ELSE
      
      ---当日班次开始时间-3小时
      SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                             'YYYY/MM/DD HH24:MI:SS'),
                     'YYYY/MM/DD HH24:MI:SS')
        INTO VAR_SHIFTFROMTIME_CAL
        FROM DUAL;
    
      SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh') INTO VAR_TEMP FROM DUAL;
      --不是手动时间排班的人 所有法人都是一样的取法
      ----如果第二天是休息 取卡范围 是当天上班时间+21小时
      ---如果是正常班次 取第二天上班时间的前3小时
    
      IF INSTR(VAR_TEMP, '休息') > 0 THEN
        SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME + 21 / 24,
                               'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD HH24:MI:SS')
          INTO VAR_NEXT_SHIFTFROMTIME_CAL
          FROM DUAL;
      ELSE
        SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME - 3 / 24,
                               'YYYY/MM/DD HH24:MI:SS'),
                       'YYYY/MM/DD HH24:MI:SS')
          INTO VAR_NEXT_SHIFTFROMTIME_CAL
          FROM DUAL;
      END IF;
     END IF;
    VAR_TEST := to_char(VAR_SHIFTFROMTIME_CAL,'YYYY/MM/DD HH24:MI');
    VAR_TEST1 := to_char(VAR_NEXT_SHIFTFROMTIME_CAL,'YYYY/MM/DD HH24:MI');
    ---清除考勤表数据当天
  
    /*select TO_CHAR(VAR_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')
      into VAR_SHIFTFROMTIME_STR_CAL
      from dual;
    select TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')
      into VAR_NEXT_SHIFTFROMTIME_STR_CAL
      from dual;*/
 
  ELSE
   
    IF IN_CPNY_ID IN ('HTSV', 'HAE', 'SPC_DL') THEN
      BEGIN
        SELECT CASE
                 WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 1 THEN
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
                          'YYYY/MM/DD HH24:MI')
                 ELSE
                  NULL
               END,
               CASE
                 WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_TO_TIME) = 0 OR
                      PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 0 THEN
                  NULL
                 WHEN AR.FINAL_CONFIRM_TO_TIME < AR.FINAL_CONFIRM_FROM_TIME THEN
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
                          'YYYY/MM/DD HH24:MI') + 1
                 ELSE
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
                          'YYYY/MM/DD HH24:MI')
               END,
               FINAL_CONFIRM_ITEM_NO
          INTO VAR_SHIFTFROMTIME_CAL,
               VAR_NEXT_SHIFTFROMTIME_CAL,
               VAR_ITEM_NO
          FROM AR_SHOP_SHIFT AR
         WHERE AR_DATE_STR = IN_AR_DATE_STR
           AND PERSON_ID = IN_PERSON_ID;
      EXCEPTION
        WHEN OTHERS THEN
          VAR_SHIFTFROMTIME_CAL      := NULL;
          VAR_NEXT_SHIFTFROMTIME_CAL := NULL;
          VAR_ITEM_NO                := ' ';
      END;
    
      IF VAR_SHIFTFROMTIME_CAL IS NOT NULL AND
         VAR_NEXT_SHIFTFROMTIME_CAL IS NOT NULL THEN
        BEGIN
          SELECT CASE
                   WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 1 THEN
                    TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
                            'YYYY/MM/DD HH24:MI')
                   ELSE
                    NULL
                 END
            INTO VAR_NEXT_SHIFTFROMTIME_TEMP
            FROM AR_SHOP_SHIFT AR
           WHERE AR_DATE_STR = TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') + 1,
                                       'YYYY/MM/DD')
             AND PERSON_ID = IN_PERSON_ID;
        EXCEPTION
          WHEN OTHERS THEN
            VAR_NEXT_SHIFTFROMTIME_TEMP := NULL;
        END;
      
        IF VAR_NEXT_SHIFTFROMTIME_TEMP IS NOT NULL THEN
          VAR_NEXT_SHIFTFROMTIME_CAL := VAR_NEXT_SHIFTFROMTIME_TEMP - 1 / 8;
        ELSE
          VAR_NEXT_SHIFTFROMTIME_CAL := VAR_NEXT_SHIFTFROMTIME_CAL + 5 / 12;
        END IF;
        VAR_SHIFTFROMTIME_CAL := VAR_SHIFTFROMTIME_CAL - 1 / 8;
      END IF;
    ELSE
       --第二天为休息会发生前一天out卡出不来（未解决）问法人取值范围
      BEGIN
        SELECT CASE
                 WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 1 THEN
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
                          'YYYY/MM/DD HH24:MI')
                 ELSE
                  NULL
               END,
               CASE
                 WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_TO_TIME) = 0 OR
                      PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 0 THEN
                  NULL
                 WHEN AR.FINAL_CONFIRM_TO_TIME < AR.FINAL_CONFIRM_FROM_TIME THEN
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
                          'YYYY/MM/DD HH24:MI') + 1
                 ELSE
                  TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_TO_TIME,
                          'YYYY/MM/DD HH24:MI')
               END,
               FINAL_CONFIRM_ITEM_NO
          INTO VAR_SHIFTFROMTIME_CAL,
               VAR_NEXT_SHIFTFROMTIME_CAL,
               VAR_ITEM_NO
          FROM AR_SHOP_SHIFT_SH AR
         WHERE AR_DATE_STR = IN_AR_DATE_STR
           AND PERSON_ID = IN_PERSON_ID;
      EXCEPTION
        WHEN OTHERS THEN
          VAR_SHIFTFROMTIME_CAL      := NULL;
          VAR_NEXT_SHIFTFROMTIME_CAL := NULL;
          VAR_ITEM_NO                := ' ';
      END;
    
      IF VAR_SHIFTFROMTIME_CAL IS NOT NULL AND
         VAR_NEXT_SHIFTFROMTIME_CAL IS NOT NULL THEN
        BEGIN
          SELECT CASE
                   WHEN PKG_TEMP_EMP_PROCESS.ISDATE(AR.FINAL_CONFIRM_FROM_TIME) = 1 THEN
                    TO_DATE(AR_DATE_STR || ' ' || AR.FINAL_CONFIRM_FROM_TIME,
                            'YYYY/MM/DD HH24:MI')
                   ELSE
                    NULL
                 END,
                 FINAL_CONFIRM_ITEM_NO
            INTO VAR_NEXT_SHIFTFROMTIME_TEMP,
                 VAR_NEXT_ITEM_NO
            FROM AR_SHOP_SHIFT_SH AR
           WHERE AR_DATE_STR = TO_CHAR(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') + 1,
                                       'YYYY/MM/DD')
             AND PERSON_ID = IN_PERSON_ID;
        EXCEPTION
          WHEN OTHERS THEN
            VAR_NEXT_SHIFTFROMTIME_TEMP := NULL;
            VAR_NEXT_ITEM_NO            := ' ';
        END;
        IF VAR_NEXT_ITEM_NO <> '141440' THEN
          IF VAR_NEXT_SHIFTFROMTIME_TEMP IS NOT NULL THEN
            VAR_NEXT_SHIFTFROMTIME_CAL := VAR_NEXT_SHIFTFROMTIME_TEMP - 1 / 4;
          ELSE
            VAR_NEXT_SHIFTFROMTIME_CAL := VAR_NEXT_SHIFTFROMTIME_CAL + 5 / 12;
          END IF;
        ELSE
            VAR_NEXT_SHIFTFROMTIME_CAL := VAR_SHIFTFROMTIME_CAL + 2 / 3;
        END IF;
        VAR_SHIFTFROMTIME_CAL := VAR_SHIFTFROMTIME_CAL - 1 / 4;
      END IF;
    END IF;
    --没排班取当天的
    IF (VAR_SHIFTFROMTIME_CAL IS NULL OR VAR_NEXT_SHIFTFROMTIME_CAL IS NULL) AND
       VAR_ITEM_NO <> '141440' THEN
      VAR_SHIFTFROMTIME_CAL      := TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') +
                                    5 / 24;
      VAR_NEXT_SHIFTFROMTIME_CAL := TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') + 1 +
                                    5 / 24;
    ELSIF VAR_ITEM_NO = '141440' THEN
      VAR_SHIFTFROMTIME_CAL      := TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') +
                                    5 / 24;
      VAR_NEXT_SHIFTFROMTIME_CAL := TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD') + 1;
    END IF;
    VAR_TEST := to_char(VAR_SHIFTFROMTIME_CAL,'YYYY/MM/DD HH24:MI');
    VAR_TEST1 := to_char(VAR_NEXT_SHIFTFROMTIME_CAL,'YYYY/MM/DD HH24:MI');
  END IF;
  IF VAR_SHIFTFROMTIME_CAL IS NOT NULL AND
     VAR_NEXT_SHIFTFROMTIME_CAL IS NOT NULL THEN
    EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                      '   SET DOOR_TYPE = ''0'',
                              AR_DATE_STR = ''' ||
                      IN_AR_DATE_STR || '''
                        WHERE PERSON_ID = ''' ||
                      IN_PERSON_ID ||
                      ''' AND R_TIME >= :VAR_SHIFTFROMTIME_CAL 
                          AND R_TIME <= :VAR_NEXT_SHIFTFROMTIME_CAL'
                          --AND INSERT_BY = ''M''
      USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL;
  
    DBMS_OUTPUT.PUT_LINE('取值范围开始时间=' ||
                         TO_CHAR(VAR_SHIFTFROMTIME_CAL,
                                 'YYYY/MM/DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('取值范围结束时间=' ||
                         TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL,
                                 'YYYY/MM/DD HH24:MI:SS'));
  
    ---第一次读取时间范围内的 最大卡和最小卡
    EXECUTE IMMEDIATE 'SELECT MIN(T.R_TIME), MAX(T.R_TIME)
      FROM AR_MAC_RECORDS_' || IN_CPNY_ID || ' T
     WHERE T.PERSON_ID = ''' || IN_PERSON_ID || '''
       AND T.R_TIME >= :VAR_SHIFTFROMTIME_CAL 
       AND T.R_TIME <= :VAR_NEXT_SHIFTFROMTIME_CAL '
       --AND INSERT_BY = ''M'' 
      INTO VAR_INTIME, VAR_OUTTIME
      USING VAR_SHIFTFROMTIME_CAL, VAR_NEXT_SHIFTFROMTIME_CAL;
  
    ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
    /*UPDATE ATT_ID_CARD_RAW T
       SET T.TRANS_YN = 'X'
     WHERE T.EMPNO = EMP_ROW.EMPID
       AND T.IN_OUT_DTIME BETWEEN
           TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') - 1 / 24 / 60 AND
           TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') + 1 / 24 / 60
       AND T.IN_OUT_DTIME <> TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')
       AND T.SUBSD_CD = IN_CPNY_ID;
       
    --  过滤完 再读一遍  取出最终时间 （第二次）
    SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
           MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
      INTO VAR_INTIME, VAR_OUTTIME
      FROM ATT_ID_CARD_RAW T
     WHERE T.EMPNO = EMP_ROW.EMPID
       AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
           VAR_NEXT_SHIFTFROMTIME_CAL
       AND T.TRANS_YN = 'Y'
       AND T.SUBSD_CD = IN_CPNY_ID;
    -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
    --   DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);*/
  
    IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL AND
       VAR_INTIME <> VAR_OUTTIME THEN
      --两卡都存在 正常
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                        '   SET DOOR_TYPE = ''IN''
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID ||
                        ''' AND R_TIME = :VAR_INTIME'
                           -- AND INSERT_BY = ''M''
        USING VAR_INTIME;
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                        '   SET DOOR_TYPE = ''OUT''
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID ||
                        ''' AND R_TIME = :VAR_OUTTIME'
                           -- AND INSERT_BY = ''M''
        USING VAR_OUTTIME;
    END IF;
  
    IF VAR_INTIME = VAR_OUTTIME AND
       (VAR_INTIME IS NOT NULL OR VAR_OUTTIME IS NOT NULL) THEN
      IF IN_POST_FAMILY = 'SHIFT' THEN
        -- 一张卡  存在
        --按班次开始时间，四个之内的算进门卡，之后的算出门卡
        --如果8点上班，12点之前的算进门卡
        SELECT MAX(BEGIN_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')),
               MIN(BEGIN_DAY_OFFSET +
                   TO_DATE(IN_AR_DATE_STR || ' ' ||
                           TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS'))
          INTO VAR_IF_TIME, VAR_IF_TIME2
          FROM AR_SHIFT020
         WHERE SHIFT_NO = VAR_SHIFTNO;
      
        IF VAR_IF_TIME = VAR_IF_TIME2 THEN
          VAR_IF_TIME := VAR_IF_TIME + 1 / 6;
        END IF;
      
        IF VAR_INTIME <= VAR_IF_TIME THEN
          VAR_INOUT_TYPE := 'IN';
        ELSE
          VAR_INOUT_TYPE := 'OUT';
        END IF;
      ELSE
        VAR_IF_TIME := VAR_SHIFTFROMTIME_CAL + 1 / 4;
        IF VAR_INTIME <= VAR_IF_TIME THEN
          VAR_INOUT_TYPE := 'IN';
        ELSE
          VAR_INOUT_TYPE := 'OUT';
        END IF;
      END IF;
      EXECUTE IMMEDIATE 'UPDATE AR_MAC_RECORDS_' || IN_CPNY_ID ||
                        '   SET DOOR_TYPE = ''' || VAR_INOUT_TYPE || '''
                          WHERE PERSON_ID = ''' ||
                        IN_PERSON_ID ||
                        ''' AND R_TIME = :VAR_INTIME'
                          --  AND INSERT_BY = ''M''
        USING VAR_INTIME;
    END IF;
  END IF;
  INOUT_EMPID := TO_CHAR(VAR_DATE_COUNT) || ' 天刷卡数据读取完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

