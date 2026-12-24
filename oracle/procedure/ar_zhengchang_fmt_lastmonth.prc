CREATE OR REPLACE PROCEDURE "AR_ZHENGCHANG_FMT_LASTMONTH" (IN_CPNY_ID VARCHAR2 ,IN_PERSON_ID   VARCHAR2,IN_AR_DATE_STR VARCHAR2,IN_SHIFTNO VARCHAR2)

AUTHID CURRENT_USER IS
  VAR_COUNT            INT; --记数
  VAR_JOB_TYPE_GROUP_NO         varchar2(100); --人员类型组NO
  VAR_CARD_COUNT            INT; --刷卡记数
  VAR_FINAL_ITEM_NORMAL_COUNT            INT; --正常出勤次数
  VAR_FROM_WORK_TIME DATE;



begin


/*

  VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
  VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
  VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
  VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
  VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384


*/
   IF IN_CPNY_ID = 'LGECH' THEN


            ----   营业职，取 营业职组中的jobtype 每天只打一次卡，均视为正常出勤

         ---   VAR_JOB_TYPE_GROUP_NAME :=  GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,IN_PERSON_ID);
          VAR_JOB_TYPE_GROUP_NO :=    GET_EMPTYPE_GROUP(IN_CPNY_ID,GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,IN_PERSON_ID))  ;
            IF VAR_JOB_TYPE_GROUP_NO ='211812' THEN ---营业职

                SELECT MIN(BEGIN_DAY_OFFSET +
                 TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss') )
                into VAR_FROM_WORK_TIME
                FROM AR_SHIFT020
                     WHERE SHIFT_NO = IN_SHIFTNO;
             --- DBMS_OUTPUT.PUT_LINE('营业职VAR_FROM_WORK_TIME '|| TO_CHAR(VAR_FROM_WORK_TIME, 'YYYY-MM-DD HH24:MI') );
           ---   DBMS_OUTPUT.PUT_LINE('营业职VAR_FROM_WORK_TIME '|| TO_CHAR(VAR_FROM_WORK_TIME, 'YYYY-MM-DD HH24:MI') );


              SELECT   COUNT(RECORD_NO) INTO VAR_CARD_COUNT
                    FROM AR_MAC_RECORDS_LGECH
                   WHERE  PERSON_ID = IN_PERSON_ID
                     AND  R_TIME >= VAR_FROM_WORK_TIME - 1/8
                     AND  R_TIME <= VAR_FROM_WORK_TIME + 21/24 ;

              SELECT COUNT(*)
                  INTO VAR_COUNT
                  FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                   AND A.ITEM_NO = B.ITEM_NO
                   AND B.ITEM_GROUP_CODE IN ('1431');

                  IF VAR_CARD_COUNT > 0    THEN

                     --如果当天有卡  就更新旷工 为正常出勤 并且删除迟到 早退
                         UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET P.ITEM_NO ='141439' --正常出勤
                         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                         AND P.ITEM_NO ='141443' ;--旷工

                      IF VAR_COUNT = 0 THEN   --没有假
                     SELECT COUNT(*)
                            INTO VAR_FINAL_ITEM_NORMAL_COUNT
                            FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
                           WHERE A.PERSON_ID = IN_PERSON_ID
                             AND A.AR_DATE_STR = IN_AR_DATE_STR
                              AND A.ITEM_NO =B.ITEM_NO
                             AND A.ITEM_NO ='141439';

                             IF VAR_FINAL_ITEM_NORMAL_COUNT > 1 THEN --- 删除多余正常出勤
                                 DELETE FROM AR_DETAIL_LASTMONTH_TEMP P WHERE   P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                                             AND P.ITEM_NO ='141439' AND ROWNUM <= VAR_FINAL_ITEM_NORMAL_COUNT-1 ;


                               UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET  --更新正常出勤开始结束
                                   P.FROM_TIME= TO_DATE(GET_AR_SHIFT_START_TIME(IN_PERSON_ID,IN_AR_DATE_STR,IN_CPNY_ID),'YYYY-MM-DD HH24:MI:SS')  ,
                                    P.TO_TIME =TO_DATE(GET_AR_SHIFT_END_TIME(IN_PERSON_ID,IN_AR_DATE_STR,IN_CPNY_ID),'YYYY-MM-DD HH24:MI:SS')  ,
                                   P.Unit='HOUR',
                                   P.QUANTITY='8'
                                    WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                                       AND P.ITEM_NO ='141439' ;
                             END IF;


                        END IF ;
                      DELETE FROM AR_DETAIL_LASTMONTH_TEMP P WHERE
                            P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                            AND P.ITEM_NO IN ('141441','141442'); --迟到 早退

                   END IF ;
            END IF ;

        ---  CH 法人特殊 修改 半天休假 正常出勤更新为4
                      /*取得当前员工在临时表中的休假记录数*/
                SELECT COUNT(*)
                  INTO VAR_COUNT
                  FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
                 WHERE A.PERSON_ID = IN_PERSON_ID
                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                   AND A.ITEM_NO = B.ITEM_NO
                   AND B.ITEM_GROUP_CODE IN ('1431', '1432');

                     IF VAR_COUNT > 0 THEN
                        --当天有休假记录的，要是休半天的 正常出勤更新为4小时
                         UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET P.QUANTITY=4
                         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                         AND P.ITEM_NO ='141439'   --正常出勤
                         AND ( P.QUANTITY=3.5 OR p.QUANTITY=4.5 OR p.QUANTITY=5  )
                         AND P.QUANTITY <> 0;

                      END IF;
                       --当天有休假记录的，要是休半天的 休假更新为4小时
                      IF VAR_COUNT > 0 THEN
                          UPDATE  AR_DETAIL_LASTMONTH_TEMP P SET P.QUANTITY=4
                         WHERE P.PERSON_ID=IN_PERSON_ID AND P.AR_DATE_STR=IN_AR_DATE_STR
                         AND P.ITEM_NO IN (
                                             SELECT B.ITEM_NO
                                              FROM AR_ITEM B
                                               WHERE B.ITEM_GROUP_CODE IN ('1431')
                                           )   --休假组code
                         AND ( P.QUANTITY=3.5 OR p.QUANTITY=4.5);

                       END IF;


    END IF;



end AR_ZHENGCHANG_FMT_LASTMONTH;
/

