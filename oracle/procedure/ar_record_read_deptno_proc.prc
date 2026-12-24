CREATE OR REPLACE PROCEDURE "AR_RECORD_READ_DEPTNO_PROC" (IN_SDATE    VARCHAR2,
                                                  IN_EDATE    VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  IN_READ_DEPTNO  VARCHAR2,
                                                  IN_SONDEPTYN VARCHAR2,
                                                  INOUT_MSG IN OUT VARCHAR2)
-----------LGE 考勤读取 proc   部门别读取
AUTHID CURRENT_USER IS
  VAR_DATE_COUNT             INT := 0;
  VAR_TIME                   DATE := SYSDATE;
  VAR_INTIME                 VARCHAR2(100);
  VAR_OUTTIME                VARCHAR2(100);
  VAR_SHIFTNO                VARCHAR2(30); --当前班次
  VAR_NEXT_SHIFTNO           VARCHAR2(30); --次日班次
  VAR_SHIFTFROMTIME          DATE; --当前班次开始时间
  VAR_NEXT_SHIFTFROMTIME     DATE; --次日班次开始时间
  VAR_SHIFTFROMTIME_CAL      DATE; --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_CAL DATE; --次日班次开始时间 计算用
  VAR_SHIFTFROMTIME_STR_CAL       VARCHAR2(50); --当前班次开始时间 计算用
  VAR_NEXT_SHIFTFROMTIME_STR_CAL  VARCHAR2(50); --次日班次开始时间 计算用
  VAR_TEMP                   VARCHAR2(50);
  VAR_IF_TIME                DATE; --判断时间
  VAR_INOUT_TYPE             VARCHAR2(20); --进出门判断
  VAR_YEBAN_FLAG             INT := 0;
  NO_PERMIT EXCEPTION;

  CURSOR CUR_DATE IS
    SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR
      FROM AR_CALENDER
     WHERE DDATE BETWEEN TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
           TO_DATE(IN_EDATE, 'YYYY-MM-DD')
       AND CPNY_ID = IN_CPNY_ID
     ORDER BY DDATE;

  /* CURSOR CUR_RECORD ( CUR_IN_AR_DATE_STR  VARCHAR2) IS
    SELECT T.EMPNO, T.IN_OUT_DTIME, HR_EMPLOYEE.PERSON_ID
   FROM ATT_ID_CARD_RAW T, HR_EMPLOYEE
  WHERE T.EMPNO = HR_EMPLOYEE.EMPID
    AND T.SUBSD_CD = IN_CPNY_ID
    AND TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD') = CUR_IN_AR_DATE_STR
    AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
        HR_EMPLOYEE.DATE_LEFT >= TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'));
  */
  CURSOR CUR_EMP_SON(CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.EMPID, HR_EMPLOYEE.PERSON_ID
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.EMPID IN
          (SELECT T.EMPNO
              FROM ATT_ID_CARD_RAW T
             WHERE T.SUBSD_CD = IN_CPNY_ID
               AND T.IN_OUT_DTIME >= TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <  TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD') + 2 )
       AND HR_EMPLOYEE.DEPTNO IN
           (SELECT DEPTNO
              FROM HR_DEPARTMENT
						 WHERE CPNY_ID = IN_CPNY_ID
             START WITH DEPTNO = IN_READ_DEPTNO
            CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO)   ;

   CURSOR CUR_EMP_BY_IDCARD_SON(CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.EMPID, HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.ID_CARD_NO
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.ID_CARD_NO IN
       (SELECT T.ID_CARD_NO
          FROM ATT_ID_CARD_RAW T
             WHERE T.SUBSD_CD = IN_CPNY_ID
               AND T.IN_OUT_DTIME >= TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <  TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD') + 2 )
        AND HR_EMPLOYEE.DEPTNO IN
           (SELECT DEPTNO
              FROM HR_DEPARTMENT
						 WHERE CPNY_ID = IN_CPNY_ID
             START WITH DEPTNO = IN_READ_DEPTNO
            CONNECT BY PRIOR DEPTNO = PARENT_DEPT_NO)     ;

  CURSOR CUR_EMP(CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.EMPID, HR_EMPLOYEE.PERSON_ID
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.EMPID IN
          (SELECT T.EMPNO
              FROM ATT_ID_CARD_RAW T
             WHERE T.SUBSD_CD = IN_CPNY_ID
               AND T.IN_OUT_DTIME >= TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <  TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD') + 2 )
       AND HR_EMPLOYEE.DEPTNO= IN_READ_DEPTNO
             ;

   CURSOR CUR_EMP_BY_IDCARD(CUR_IN_AR_DATE_STR VARCHAR2) IS
    SELECT HR_EMPLOYEE.EMPID, HR_EMPLOYEE.PERSON_ID, HR_EMPLOYEE.ID_CARD_NO
      FROM HR_EMPLOYEE
     WHERE HR_EMPLOYEE.CPNY_ID = IN_CPNY_ID
       AND (HR_EMPLOYEE.DATE_LEFT IS NULL OR
           HR_EMPLOYEE.DATE_LEFT >=
           TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD'))
       AND HR_EMPLOYEE.ID_CARD_NO IN
       (SELECT T.ID_CARD_NO
          FROM ATT_ID_CARD_RAW T
             WHERE T.SUBSD_CD = IN_CPNY_ID
               AND T.IN_OUT_DTIME >= TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <  TO_DATE(CUR_IN_AR_DATE_STR, 'YYYY/MM/DD') + 2 )
        AND HR_EMPLOYEE.DEPTNO  = IN_READ_DEPTNO
              ;


BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
IF IN_SONDEPTYN <> 'YES'THEN
IF IN_CPNY_ID IN ( 'LGEHN','LGEPN','LGESY') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'Y' WHERE t.in_out_dtime BETWEEN  TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
           TO_DATE(IN_EDATE, 'YYYY-MM-DD')   AND T.SUBSD_CD = IN_CPNY_ID ;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP_BY_IDCARD(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;




            ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
       /*     ----如果第二天是休息 取卡范围 是当天上班时间+21小时
            ---如果是正常班次 取第二天上班时间的前3小时
            IF INSTR(VAR_TEMP,'休息') > 0 THEN
              SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME +21/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ELSE

            END IF;
         */
          SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
       select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';


 --DBMS_OUTPUT.PUT_LINE('取值范围开始时间='||TO_CHAR(VAR_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')  );
-- DBMS_OUTPUT.PUT_LINE('取值范围结束时间='||TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS'));
         ----先判断当天是否是夜班
  SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
     IF   VAR_YEBAN_FLAG >0 THEN
       ----夜班
   --  DBMS_OUTPUT.PUT_LINE('夜班');
       ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
               AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID ;

                   ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
                AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;
            --  过滤完 再读一遍  取出最终时间 （第二次）
              SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
              AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
     ELSE
        ---不是夜班
       --   DBMS_OUTPUT.PUT_LINE('不是夜班');
            ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
      /*         AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
       */        AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
            ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
       /*        AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
        */       AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;

            --  过滤完 再读一遍  取出最终时间 （第二次）
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.ID_CARD_NO = EMP_ROW.ID_CARD_NO
         /*      AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
          */     AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'  AND T.SUBSD_CD = IN_CPNY_ID  ;

     END IF  ;
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);


            IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL AND
               VAR_INTIME <> VAR_OUTTIME THEN
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;
            IF VAR_INTIME = VAR_OUTTIME AND
               (VAR_INTIME IS NOT NULL OR VAR_OUTTIME IS NOT NULL) THEN
              -- 一张卡  存在
              VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                            DATE_ROW.AR_DATE_STR,
                                            IN_CPNY_ID);
              SELECT GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh')
                INTO VAR_TEMP
                FROM DUAL;
              IF VAR_TEMP = '休息' THEN
                ---按13:00之前为进门
                SELECT TO_DATE(DATE_ROW.AR_DATE_STR || ' 13:00:00',
                               'YYYY/MM/DD HH24:MI:SS')
                  INTO VAR_IF_TIME
                  FROM DUAL;

                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';
                COMMIT;
              ELSE
                ---按班次下午开始时间为进门 之后为出门
                SELECT MAX(BEGIN_DAY_OFFSET +
                           TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                   TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                   'YYYY/MM/DD HH24:MI:SS'))
                  INTO VAR_IF_TIME
                  FROM AR_SHIFT020
                 WHERE SHIFT_NO = VAR_SHIFTNO;
                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';

                COMMIT;
              END IF;

            END IF;
          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

END IF;
IF IN_CPNY_ID IN ( 'LGECH','LGECR','LGEND','LGEQA','LGEQH','LGETA','LGETR') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T
     SET T.TRANS_YN = 'Y'
   WHERE T.IN_OUT_DTIME BETWEEN TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
         TO_DATE(IN_EDATE, 'YYYY-MM-DD')
     AND T.SUBSD_CD = IN_CPNY_ID;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
        ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
          /*  ----如果第二天是休息 取卡范围 是当天上班时间+21小时
            ---如果是正常班次 取第二天上班时间的前3小时
            IF INSTR(VAR_TEMP,'休息') > 0 THEN
              SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME +21/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ELSE

            END IF;
           */
             SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
      select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';
 --DBMS_OUTPUT.PUT_LINE('取值范围开始时间='||TO_CHAR(VAR_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')  );
-- DBMS_OUTPUT.PUT_LINE('取值范围结束时间='||TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS'));
         ----先判断当天是否是夜班
  SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
     IF   VAR_YEBAN_FLAG >0 THEN
       ----夜班
   --  DBMS_OUTPUT.PUT_LINE('夜班');
       ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
               AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID ;

                   ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.EMPNO = EMP_ROW.EMPID
                AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;
            --  过滤完 再读一遍  取出最终时间 （第二次）
              SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
              AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
     ELSE
        ---不是夜班
       --   DBMS_OUTPUT.PUT_LINE('不是夜班');
            ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
        /*       AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
         */      AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
            ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.EMPNO = EMP_ROW.EMPID
         /*      AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
          */     AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;

            --  过滤完 再读一遍  取出最终时间 （第二次）
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
           /*   AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
            */    AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'  AND T.SUBSD_CD = IN_CPNY_ID  ;

     END IF  ;
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);


            IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL AND
               VAR_INTIME <> VAR_OUTTIME THEN
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;
            IF VAR_INTIME = VAR_OUTTIME AND
               (VAR_INTIME IS NOT NULL OR VAR_OUTTIME IS NOT NULL) THEN
              -- 一张卡  存在
              VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                            DATE_ROW.AR_DATE_STR,
                                            IN_CPNY_ID);
              SELECT GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh')
                INTO VAR_TEMP
                FROM DUAL;
              IF VAR_TEMP = '休息' THEN
                ---按13:00之前为进门
                SELECT TO_DATE(DATE_ROW.AR_DATE_STR || ' 13:00:00',
                               'YYYY/MM/DD HH24:MI:SS')
                  INTO VAR_IF_TIME
                  FROM DUAL;

                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';
                COMMIT;
              ELSE
                ---按班次下午开始时间为进门 之后为出门
                SELECT MAX(BEGIN_DAY_OFFSET +
                           TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                   TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                   'YYYY/MM/DD HH24:MI:SS'))
                  INTO VAR_IF_TIME
                  FROM AR_SHIFT020
                 WHERE SHIFT_NO = VAR_SHIFTNO;
                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';

                COMMIT;
              END IF;

            END IF;
          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

  END IF;
  IF IN_CPNY_ID IN ( 'TSTO') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'Y' WHERE t.in_out_dtime BETWEEN  TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
           TO_DATE(IN_EDATE, 'YYYY-MM-DD')   AND T.SUBSD_CD = IN_CPNY_ID ;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
           

          SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ---清除考勤表数据当天 进门卡的 第二天的出门卡
       select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';
  
     
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);
          --取最小进门
          SELECT TT.IN_OUT_DTIME
            INTO VAR_INTIME
            FROM ATT_ID_CARD_RAW TT
           WHERE TT.EMPNO = EMP_ROW.PERSON_ID
             AND TT.IN_OUT_DTIME > = VAR_SHIFTFROMTIME_CAL
             AND TT.IN_OUT_DTIME < = VAR_NEXT_SHIFTFROMTIME_CAL
             AND TT.ORG_ID = 'in';
          --去最大出门
           SELECT TT.IN_OUT_DTIME
            INTO VAR_OUTTIME
            FROM ATT_ID_CARD_RAW TT
           WHERE TT.EMPNO = EMP_ROW.PERSON_ID
             AND TT.IN_OUT_DTIME > = VAR_SHIFTFROMTIME_CAL
             AND TT.IN_OUT_DTIME < = VAR_NEXT_SHIFTFROMTIME_CAL
             AND TT.ORG_ID = 'out';

            IF VAR_INTIME IS NOT NULL  THEN 
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              END IF;
              IF VAR_OUTTIME IS NOT NULL  THEN  
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;

          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

  END IF;
ELSE
  IF IN_CPNY_ID IN ( 'LGEHN','LGEPN','LGESY') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T
     SET T.TRANS_YN = 'Y'
   WHERE T.IN_OUT_DTIME BETWEEN TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
         TO_DATE(IN_EDATE, 'YYYY-MM-DD')
     AND T.SUBSD_CD = IN_CPNY_ID;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP_BY_IDCARD_SON(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
         ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
         /*   ----如果第二天是休息 取卡范围 是当天上班时间+21小时
            ---如果是正常班次 取第二天上班时间的前3小时
            IF INSTR(VAR_TEMP,'休息') > 0 THEN
              SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME +21/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ELSE

            END IF;
          */
           SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
      select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';

 --DBMS_OUTPUT.PUT_LINE('取值范围开始时间='||TO_CHAR(VAR_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')  );
-- DBMS_OUTPUT.PUT_LINE('取值范围结束时间='||TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS'));
         ----先判断当天是否是夜班
  SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
     IF   VAR_YEBAN_FLAG >0 THEN
       ----夜班
   --  DBMS_OUTPUT.PUT_LINE('夜班');
       ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
               AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID ;

                   ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE  T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
                AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;
            --  过滤完 再读一遍  取出最终时间 （第二次）
              SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE  T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
              AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
     ELSE
        ---不是夜班
       --   DBMS_OUTPUT.PUT_LINE('不是夜班');
            ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE  T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
      /*         AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
       */        AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
            ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE  T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
       /*        AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
        */       AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;

            --  过滤完 再读一遍  取出最终时间 （第二次）
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE  T.ID_CARD_NO  = EMP_ROW.ID_CARD_NO
         /*      AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
          */     AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'  AND T.SUBSD_CD = IN_CPNY_ID  ;

     END IF  ;
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);


            IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL AND
               VAR_INTIME <> VAR_OUTTIME THEN
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;
            IF VAR_INTIME = VAR_OUTTIME AND
               (VAR_INTIME IS NOT NULL OR VAR_OUTTIME IS NOT NULL) THEN
              -- 一张卡  存在
              VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                            DATE_ROW.AR_DATE_STR,
                                            IN_CPNY_ID);
              SELECT GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh')
                INTO VAR_TEMP
                FROM DUAL;
              IF VAR_TEMP = '休息' THEN
                ---按13:00之前为进门
                SELECT TO_DATE(DATE_ROW.AR_DATE_STR || ' 13:00:00',
                               'YYYY/MM/DD HH24:MI:SS')
                  INTO VAR_IF_TIME
                  FROM DUAL;

                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';
                COMMIT;
              ELSE
                ---按班次下午开始时间为进门 之后为出门
                SELECT MAX(BEGIN_DAY_OFFSET +
                           TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                   TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                   'YYYY/MM/DD HH24:MI:SS'))
                  INTO VAR_IF_TIME
                  FROM AR_SHIFT020
                 WHERE SHIFT_NO = VAR_SHIFTNO;
                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';

                COMMIT;
              END IF;

            END IF;
          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

END IF;
IF IN_CPNY_ID IN ( 'LGECH','LGECR','LGEND','LGEQA','LGEQH','LGETA','LGETR') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T
     SET T.TRANS_YN = 'Y'
   WHERE T.IN_OUT_DTIME BETWEEN TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
         TO_DATE(IN_EDATE, 'YYYY-MM-DD')
     AND T.SUBSD_CD = IN_CPNY_ID;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP_SON(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;

            ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
        /*    ----如果第二天是休息 取卡范围 是当天上班时间+21小时
            ---如果是正常班次 取第二天上班时间的前3小时
            IF INSTR(VAR_TEMP,'休息') > 0 THEN
              SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME +21/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ELSE

            END IF;
          */
       SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;

      select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';

 --DBMS_OUTPUT.PUT_LINE('取值范围开始时间='||TO_CHAR(VAR_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS')  );
-- DBMS_OUTPUT.PUT_LINE('取值范围结束时间='||TO_CHAR(VAR_NEXT_SHIFTFROMTIME_CAL, 'YYYY/MM/DD HH24:MI:SS'));
         ----先判断当天是否是夜班
  SELECT   INSTR( GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh'),'夜班'）
              INTO VAR_YEBAN_FLAG
              FROM DUAL;
     IF   VAR_YEBAN_FLAG >0 THEN
       ----夜班
   --  DBMS_OUTPUT.PUT_LINE('夜班');
       ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
               AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID ;

                   ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.EMPNO = EMP_ROW.EMPID
                AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;
            --  过滤完 再读一遍  取出最终时间 （第二次）
              SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
              AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
     ELSE
        ---不是夜班
       --   DBMS_OUTPUT.PUT_LINE('不是夜班');
            ---第一次读取时间范围内的 最大卡和最小卡
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),

                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
        /*       AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
         */      AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'   AND T.SUBSD_CD = IN_CPNY_ID  ;
            ---判断一天只打一次卡 且重复打卡（1分钟之内取最小打卡）的 过滤数据
            UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'X'
             WHERE T.EMPNO = EMP_ROW.EMPID
         /*      AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
          */     AND T.IN_OUT_DTIME BETWEEN
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') -1/24/60
                   AND
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') +1/24/60
               AND T.IN_OUT_DTIME <>
                   TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS')   AND T.SUBSD_CD = IN_CPNY_ID  ;

            --  过滤完 再读一遍  取出最终时间 （第二次）
            SELECT MIN(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS')),
                   MAX(TO_CHAR(T.IN_OUT_DTIME, 'YYYY/MM/DD HH24:MI:SS'))
              INTO VAR_INTIME, VAR_OUTTIME
              FROM ATT_ID_CARD_RAW T
             WHERE T.EMPNO = EMP_ROW.EMPID
           /*   AND T.IN_OUT_DTIME >=
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD')
               AND T.IN_OUT_DTIME <
                   TO_DATE(DATE_ROW.AR_DATE_STR, 'YYYY/MM/DD') + 1
            */    AND T.IN_OUT_DTIME BETWEEN VAR_SHIFTFROMTIME_CAL AND
                   VAR_NEXT_SHIFTFROMTIME_CAL
               AND T.TRANS_YN = 'Y'  AND T.SUBSD_CD = IN_CPNY_ID  ;

     END IF  ;
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);


            IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL AND
               VAR_INTIME <> VAR_OUTTIME THEN
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;
            IF VAR_INTIME = VAR_OUTTIME AND
               (VAR_INTIME IS NOT NULL OR VAR_OUTTIME IS NOT NULL) THEN
              -- 一张卡  存在
              VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                            DATE_ROW.AR_DATE_STR,
                                            IN_CPNY_ID);
              SELECT GET_GLOBAL_NAME(VAR_SHIFTNO, 'zh')
                INTO VAR_TEMP
                FROM DUAL;
              IF VAR_TEMP = '休息' THEN
                ---按13:00之前为进门
                SELECT TO_DATE(DATE_ROW.AR_DATE_STR || ' 13:00:00',
                               'YYYY/MM/DD HH24:MI:SS')
                  INTO VAR_IF_TIME
                  FROM DUAL;

                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';
                COMMIT;
              ELSE
                ---按班次下午开始时间为进门 之后为出门
                SELECT MAX(BEGIN_DAY_OFFSET +
                           TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                   TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                   'YYYY/MM/DD HH24:MI:SS'))
                  INTO VAR_IF_TIME
                  FROM AR_SHIFT020
                 WHERE SHIFT_NO = VAR_SHIFTNO;
                IF TO_DATE(VAR_INTIME, 'YYYY/MM/DD HH24:MI:SS') <=
                   VAR_IF_TIME THEN
                  VAR_INOUT_TYPE := 'IN';

                ELSE
                  VAR_INOUT_TYPE := 'OUT';
                END IF;
                EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                  IN_CPNY_ID ||
                                  '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                  ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                  EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                  VAR_INTIME ||
                                  ''', ''YYYY/MM/DD HH24:MI:SS''), ''' ||
                                  VAR_INOUT_TYPE ||
                                  ''', 1, ''M'', SYSDATE, SYSDATE) ';

                COMMIT;
              END IF;

            END IF;
          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

END IF;

IF IN_CPNY_ID IN ( 'TSTO') THEN
 ---更新刷卡库标示
  UPDATE ATT_ID_CARD_RAW T SET T.TRANS_YN = 'Y' WHERE t.in_out_dtime BETWEEN  TO_DATE(IN_SDATE, 'YYYY-MM-DD') AND
           TO_DATE(IN_EDATE, 'YYYY-MM-DD')   AND T.SUBSD_CD = IN_CPNY_ID ;


    FOR DATE_ROW IN CUR_DATE LOOP
      BEGIN
         FOR EMP_ROW IN CUR_EMP_SON(DATE_ROW.AR_DATE_STR) LOOP
          BEGIN
           ---当天班次no
            VAR_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                          DATE_ROW.AR_DATE_STR,
                                          IN_CPNY_ID);
           ---次日班次no
            VAR_NEXT_SHIFTNO := GET_AR_SHIFTNO(EMP_ROW.PERSON_ID,
                                               TO_CHAR(TO_DATE(DATE_ROW.AR_DATE_STR,
                                                               'YYYY-MM-DD') + 1, 'YYYY/MM/DD'),
                                               IN_CPNY_ID);
            BEGIN
              /*取出当前日日班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, ' HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS'))

                INTO VAR_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                             ' 00:00:00',
                                             'YYYY/MM/DD HH24:MI:SS');
            END;
            BEGIN
              /*取出次日 班次标准开始 */
              SELECT MIN(BEGIN_DAY_OFFSET +
                         TO_DATE(DATE_ROW.AR_DATE_STR || ' ' ||
                                 TO_CHAR(FROM_TIME, 'HH24:MI:SS'),
                                 'YYYY/MM/DD HH24:MI:SS') + 1)

                INTO VAR_NEXT_SHIFTFROMTIME
                FROM AR_SHIFT020
               WHERE SHIFT_NO = VAR_NEXT_SHIFTNO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_NEXT_SHIFTFROMTIME := TO_DATE(DATE_ROW.AR_DATE_STR ||
                                                  ' 00:00:00 ',
                                                  'YYYY/MM/DD HH24:MI:SS');
            END;
            ---当日班次开始时间-3小时
            SELECT TO_DATE(TO_CHAR(VAR_SHIFTFROMTIME - 3 / 24,
                                   'YYYY/MM/DD HH24:MI:SS'),
                           'YYYY/MM/DD HH24:MI:SS')
              INTO VAR_SHIFTFROMTIME_CAL
              FROM DUAL;
            SELECT GET_GLOBAL_NAME(VAR_NEXT_SHIFTNO, 'zh')
              INTO VAR_TEMP
              FROM DUAL;
           

          SELECT TO_DATE(TO_CHAR(VAR_NEXT_SHIFTFROMTIME -3/24,
                                     'YYYY/MM/DD HH24:MI:SS'),
                             'YYYY/MM/DD HH24:MI:SS')
                INTO VAR_NEXT_SHIFTFROMTIME_CAL
                FROM DUAL;
            ---清除考勤表数据当天 进门卡的 第二天的出门卡
       select  TO_CHAR(  VAR_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_SHIFTFROMTIME_STR_CAL from dual;

      select  TO_CHAR(  VAR_NEXT_SHIFTFROMTIME_CAL ,'YYYY/MM/DD HH24:MI:SS' ) into VAR_NEXT_SHIFTFROMTIME_STR_CAL from dual;


        EXECUTE IMMEDIATE 'DELETE FROM AR_MAC_RECORDS_' || IN_CPNY_ID ||
                              ' WHERE  PERSON_ID = ''' || EMP_ROW.PERSON_ID ||
                              '''AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') >= '''||
                                VAR_SHIFTFROMTIME_STR_CAL||
                              ''' AND TO_CHAR(R_TIME, ''YYYY/MM/DD HH24:MI:SS'') <= ''' ||
                                VAR_NEXT_SHIFTFROMTIME_STR_CAL||
                              ''' AND INSERT_BY = ''M''';
  
     
       -- DBMS_OUTPUT.PUT_LINE('最小进门='||VAR_INTIME);
      --  DBMS_OUTPUT.PUT_LINE('最大出门='||VAR_OUTTIME);
          --取最小进门
          SELECT TT.IN_OUT_DTIME
            INTO VAR_INTIME
            FROM ATT_ID_CARD_RAW TT
           WHERE TT.EMPNO = EMP_ROW.PERSON_ID
             AND TT.IN_OUT_DTIME > = VAR_SHIFTFROMTIME_CAL
             AND TT.IN_OUT_DTIME < = VAR_NEXT_SHIFTFROMTIME_CAL
             AND TT.ORG_ID = 'in';
          --去最大出门
           SELECT TT.IN_OUT_DTIME
            INTO VAR_OUTTIME
            FROM ATT_ID_CARD_RAW TT
           WHERE TT.EMPNO = EMP_ROW.PERSON_ID
             AND TT.IN_OUT_DTIME > = VAR_SHIFTFROMTIME_CAL
             AND TT.IN_OUT_DTIME < = VAR_NEXT_SHIFTFROMTIME_CAL
             AND TT.ORG_ID = 'out';

            IF VAR_INTIME IS NOT NULL  THEN 
              --两卡都存在 正常
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_INTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''IN'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
              END IF;
              IF VAR_OUTTIME IS NOT NULL  THEN  
              EXECUTE IMMEDIATE ' INSERT
              INTO AR_MAC_RECORDS_' ||
                                IN_CPNY_ID ||
                                '(RECORD_NO, PERSON_ID, R_TIME, DOOR_TYPE, ACTIVITY, INSERT_BY, INSERT_TIME, CREATE_DATE) ' ||
                                ' VALUES(AR_RECORDS_SEQ.NEXTVAL, ''' ||
                                EMP_ROW.PERSON_ID || ''', TO_DATE(''' ||
                                VAR_OUTTIME ||
                                ''', ''YYYY/MM/DD HH24:MI:SS''), ''OUT'', 1, ''M'', SYSDATE, SYSDATE) ';
              COMMIT;
            END IF;

          END;
        END LOOP;
      END;
      VAR_DATE_COUNT := VAR_DATE_COUNT + 1;
    END LOOP;

END IF;
END IF ;





  INOUT_MSG := TO_CHAR(VAR_DATE_COUNT) || ' 天刷卡数据读取完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

