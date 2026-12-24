CREATE OR REPLACE PROCEDURE "AR_DETAIL_CREATE_LATE_EARLY"
-----------根据班次及个人的进出门打卡时间生成迟到早退的数据
AUTHID CURRENT_USER IS
  V_IN_DOOR  VARCHAR2(30);
  V_FIRST_TIME  VARCHAR2(30);
  V_OUT_DOOR  VARCHAR2(30);
  V_LAST_TIME  VARCHAR2(30);
  V_IN_TIME    VARCHAR2(30);
   V_OUT_TIME    VARCHAR2(30);
  V_APPLY_NUM_C NUMBER := 0;
  V_APPLY_NUM_Z NUMBER := 0;
  V_APPLY_COUNT NUMBER := 0;
  NO_PERMIT EXCEPTION;
-- 定义当天所有人的班次，开始时间，结束时间的游标
 CURSOR CUR_AR_ALL IS
    SELECT TSTO.PK_NO,TSTO.SHIFT_NO,TSTO.PERSON_ID,
           GET_AR_SHIFT_TIME(TSTO.SHIFT_NO,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'TSTO','FIRST') FIRST_TIME,
           GET_AR_SHIFT_TIME(TSTO.SHIFT_NO,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'TSTO','LAST') LAST_TIME
        FROM AR_DETAIL_TSTO_APPLY TSTO
       WHERE TSTO.ITEM_NO  ='141439'
       AND   TSTO.DATE_TYPE ='1440'
       AND   TSTO.AR_DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD');
BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
     FOR AR_ROW IN CUR_AR_ALL LOOP

            BEGIN
             --获取每个人进门打卡时间
             V_IN_DOOR := GET_AR_MAC_TIME_FOR_LATE(AR_ROW.PERSON_ID,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'IN');
             V_OUT_DOOR := GET_AR_MAC_TIME_FOR_LATE(AR_ROW.PERSON_ID,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'OUT');
             V_IN_TIME:= GET_AR_MAC_TIME(AR_ROW.PERSON_ID,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'IN');
             V_OUT_TIME := GET_AR_MAC_TIME(AR_ROW.PERSON_ID,TO_CHAR(SYSDATE,'YYYY/MM/DD'),'OUT');
             V_FIRST_TIME := SUBSTR(AR_ROW.FIRST_TIME,0,16);
             V_LAST_TIME := SUBSTR(AR_ROW.LAST_TIME,0,16);
             SELECT COUNT(*) INTO V_APPLY_NUM_C
             FROM AR_DETAIL_TSTO_APPLY TSTO
             WHERE TSTO.ITEM_NO  ='141439'
             AND   TSTO.DATE_TYPE ='1440'
             AND   TSTO.NULL_FLAG=1
             AND   TSTO.DELETE_FLAG=1
             AND   TSTO.PERSON_ID=AR_ROW.PERSON_ID
             AND   TSTO.AR_DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD');
            --迟到的插入
             IF  V_IN_DOOR <> 'NOCARD' AND V_IN_DOOR > V_FIRST_TIME THEN
                 SELECT COUNT(*) INTO V_APPLY_COUNT
                       FROM AR_DETAIL_TSTO_APPLY TSTO
                       WHERE TSTO.ITEM_NO  ='141441'
                       AND   TSTO.DATE_TYPE ='1440'
                       AND   TSTO.NULL_FLAG=1
                       AND   TSTO.DELETE_FLAG=1
                       AND   TSTO.PERSON_ID=AR_ROW.PERSON_ID
                       AND   TSTO.AR_DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD');
               IF V_APPLY_NUM_C <> 0 THEN
                UPDATE AR_DETAIL_TSTO_APPLY A
                  SET A.DELETE_FLAG = 0,
                      A.NULL_FLAG = 0,
                      A.ACTIVITY = 0,
                      A.UPDATED_BY = 'SYS',
                      A.UPDATE_DATE = SYSDATE
                WHERE A.PK_NO=AR_ROW.PK_NO;
              --插入一条迟到数据
                 IF V_APPLY_COUNT = 0 THEN
                 AR_CREATE_DETAIL_NOTFIND141441(TO_CHAR(SYSDATE,'YYYY/MM/DD'),TO_CHAR(SYSDATE,'YYYY/MM/DD'),'TSTO',AR_ROW.PERSON_ID,'CHIDAO',V_IN_TIME,V_OUT_TIME);
                 END IF;
               END IF;
             END IF;
             --早退的生成
               SELECT COUNT(*) INTO V_APPLY_NUM_Z
             FROM AR_DETAIL_TSTO_APPLY TSTO
             WHERE TSTO.ITEM_NO  ='141439'
             AND   TSTO.DATE_TYPE ='1440'
             AND   TSTO.NULL_FLAG=1
             AND   TSTO.DELETE_FLAG=1
             AND   TSTO.PERSON_ID=AR_ROW.PERSON_ID
             AND   TSTO.AR_DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD');
               IF  V_IN_DOOR <> 'NOCARD' AND V_OUT_DOOR < V_LAST_TIME THEN
                 SELECT COUNT(*) INTO V_APPLY_COUNT
                       FROM AR_DETAIL_TSTO_APPLY TSTO
                       WHERE TSTO.ITEM_NO  ='141442'
                       AND   TSTO.DATE_TYPE ='1440'
                       AND   TSTO.NULL_FLAG=1
                       AND   TSTO.DELETE_FLAG=1
                       AND   TSTO.PERSON_ID=AR_ROW.PERSON_ID
                       AND   TSTO.AR_DATE_STR = TO_CHAR(SYSDATE,'YYYY/MM/DD');
               IF V_APPLY_NUM_Z <> 0 THEN
                UPDATE AR_DETAIL_TSTO_APPLY A
                  SET A.NULL_FLAG = 0,
                      A.DELETE_FLAG = 0,
                      A.ACTIVITY = 0,
                      A.UPDATED_BY = 'SYS',
                      A.UPDATE_DATE = SYSDATE
                WHERE A.PK_NO=AR_ROW.PK_NO;
                --再次插入一条迟到数据
                  IF V_APPLY_COUNT = 0 THEN
                AR_CREATE_DETAIL_NOTFIND141441(TO_CHAR(SYSDATE,'YYYY/MM/DD'),TO_CHAR(SYSDATE,'YYYY/MM/DD'),'TSTO',AR_ROW.PERSON_ID,'ZAOTUI',V_IN_TIME,V_OUT_TIME);
                  END IF;
               ELSE
                 --再次插入一条迟到数据
                 IF V_APPLY_COUNT = 0 THEN
                 AR_CREATE_DETAIL_NOTFIND141441(TO_CHAR(SYSDATE,'YYYY/MM/DD'),TO_CHAR(SYSDATE,'YYYY/MM/DD'),'TSTO',AR_ROW.PERSON_ID,'ZAOTUI',V_IN_TIME,V_OUT_TIME);
                 END IF;
               END IF;
             END IF;
            END ;
    END LOOP;
    COMMIT;
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

