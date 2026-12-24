CREATE OR REPLACE PROCEDURE "AR_DETAIL_SHIHOU_PROC" (VAR_CPNY_ID VARCHAR2, VAR_OUTSTR    OUT VARCHAR2
                                              )
----------- 明细计算页面  算 事后申请的考勤信息
AUTHID CURRENT_USER IS

  VAR_TIME   DATE := SYSDATE;
  VAR_SDATE      VARCHAR2(20);
  VAR_EDATE      VARCHAR2(20);
  VAR_CPNY      VARCHAR2(20);
  VAR_EMPID      VARCHAR2(200);
  VAR_PERSON_ID     VARCHAR2(200);
  var_delete_sql     VARCHAR2(2000);
  NO_PERMIT EXCEPTION;

  CURSOR CUR_DATA IS

   SELECT T.NO,T.PERSON_ID, T.CPNY_ID, T.DATE_STR  SDATE,
    DECODE( NVL(T.END_DATE_STR,''),'',T.DATE_STR,T.END_DATE_STR)   EDATE
  FROM AR_SHIFT_CHANGE T
 WHERE T.ACTIVITY = 0 and t.cpny_id=VAR_CPNY_ID
 ORDER BY T.CREATE_DATE;


 CURSOR CUR_DATE2(CUR_START_DATE VARCHAR2,
                            CUR_END_DATE  VARCHAR2 ) IS
    SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR
      FROM AR_CALENDER
     WHERE DDATE BETWEEN TO_DATE(CUR_START_DATE, 'YYYY-MM-DD') AND
           TO_DATE(CUR_END_DATE, 'YYYY-MM-DD')
       AND CPNY_ID = VAR_CPNY_ID
     ORDER BY DDATE;

BEGIN
   AR_SHIFT_CHANGE_DATA_CLEAN();
 --  dbms_output.put_line('删除晚发令的离职人的 离职后的考勤信息前'|| TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒. ');
   AR_DELETE_DETAIL_PROC(VAR_CPNY_ID);  ---删除晚发令的离职人的 离职后的考勤信息
 --  dbms_output.put_line('删除晚发令的离职人的 离职后的考勤信息后'|| TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒. ');

   AR_INSERT_DETAIL_PROC(VAR_CPNY_ID);  ---计算晚入职 而没有生成的考勤信息
  -- dbms_output.put_line('计算晚入职 而没有生成的考勤信息'|| TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒. ');

   ---计算AR_SHIFT_CHANGE表中 晚申请的加班或者休假信息
   FOR DATE_ROW IN CUR_DATA LOOP
        BEGIN
        SELECT e.empid INTO  VAR_EMPID  FROM Hr_Employee e WHERE  e.person_id=DATE_ROW.PERSON_ID ;
     --- dbms_output.put_line(VAR_EMPID);
     ---  dbms_output.put_line(DATE_ROW.SDATE);
     --   dbms_output.put_line(DATE_ROW.EDATE );
        ---先从新读卡
        AR_RECORD_READ_PERSONID_PROC (DATE_ROW.SDATE ,DATE_ROW.EDATE ,DATE_ROW.CPNY_ID ,DATE_ROW.PERSON_ID ,VAR_EMPID )  ;
        ----再从新计算
        VAR_PERSON_ID :=DATE_ROW.PERSON_ID;
        VAR_SDATE :=DATE_ROW.SDATE;
        VAR_EDATE :=DATE_ROW.EDATE  ;
        VAR_CPNY := DATE_ROW.CPNY_ID;
         FOR DATA_ROW IN CUR_DATE2(VAR_SDATE,VAR_EDATE) LOOP
              BEGIN
                    IF GET_DAILY_STATUS( DATA_ROW.AR_DATE_STR,
                                        VAR_CPNY,
                                        VAR_PERSON_ID ) <> 1  then
                      BEGIN
                       AR_DETAIL_CALCULATE_P(VAR_PERSON_ID ,
                                              DATA_ROW.AR_DATE_STR,
                                              VAR_OUTSTR);

                       EXCEPTION
                        WHEN OTHERS THEN
                          -- 自定义可以传达到客户端的专有错误
                          RAISE_APPLICATION_ERROR(-20101,
                                                  '员工 [' ||VAR_PERSON_ID ||
                                                  '] 计算发生异常',
                                                  TRUE);
                      END;
                    END IF;



              END ;
          END LOOP;

        END ;

        UPDATE AR_SHIFT_CHANGE SET ACTIVITY =1 WHERE NO=DATE_ROW.NO;
   END LOOP;

   var_delete_sql:=  ' DELETE FROM AR_DETAIL_' || VAR_CPNY_ID ||'  ' ||
             '  WHERE ROWID NOT IN (SELECT MIN(ROWID) '||
             '          FROM AR_DETAIL_' || VAR_CPNY_ID ||'  ' ||
             '         GROUP BY PERSON_ID , '||
             '                  ITEM_NO,    '||
             '                  FROM_TIME,  '||
             '                  TO_TIME,    '||
             '                  QUANTITY,   '||
             '                  AR_DATE_STR, LOCK_YN , AR_MONTH_STR ) ';

   dbms_output.put_line(var_delete_sql);

   EXECUTE IMMEDIATE var_delete_sql;

VAR_OUTSTR := '事后申请考勤计算完成, 用时 ' || TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒. ';
AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_CPNY_ID||VAR_OUTSTR);
END;
/

