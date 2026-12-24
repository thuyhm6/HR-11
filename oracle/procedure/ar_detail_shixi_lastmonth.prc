CREATE OR REPLACE PROCEDURE "AR_DETAIL_SHIXI_LASTMONTH" (IN_CPNY_ID VARCHAR2 ,IN_PERSON_ID   VARCHAR2,IN_AR_DATE_STR VARCHAR2,IN_STAT_NO VARCHAR2)
---CH  实习生 不参考班次 取每日进出门卡 计算每天的出勤小时数
AUTHID CURRENT_USER IS
  VAR_COUNT            INT; --记数
  VAR_STATUS         varchar2(20); --员工状态-正式，试用，实习
  VAR_CARD_COUNT            INT; --刷卡记数
  VAR_INTIME               DATE ;
  VAR_OUTTIME               DATE ;

begin


/*

  VAR_FINAL_ITEM_NORMAL        INT := 141439; -- 常量，"正常出勤"的考勤项目号 16381
  VAR_FINAL_ITEM_ABSENT        INT := 141443; -- 常量，"旷工"的考勤项目号 16385
  VAR_FINAL_ITEM_HOLIDAY       INT := 141440; -- 常量，"休息"的考勤项目号 16382
  VAR_FINAL_ITEM_TARDINESS     INT := 141441; -- 常量，"迟到"的考勤项目号 16383
  VAR_FINAL_ITEM_TRUANCY       INT := 141442; -- 常量，"早退"的考勤项目号 16384


*/
   IF IN_CPNY_ID = 'LGECH' THEN
      ---  CH 法人
     SELECT GET_STATUS_CODE_DAILY(IN_AR_DATE_STR, IN_PERSON_ID)
       INTO VAR_STATUS FROM DUAL;
        --判断当前人是否是实习生
      IF   VAR_STATUS = '1373' THEN

       --删除实习生当天未锁定的考勤
      DELETE FROM  AR_DETAIL_LASTMONTH_TEMP  WHERE PERSON_ID = IN_PERSON_ID AND AR_DATE_STR = IN_AR_DATE_STR
                   AND ITEM_NO IN ('141439','141443','141440','141441','141442') ; --正常出勤,旷工,休息,迟到,早退


      SELECT COUNT(*) INTO VAR_COUNT FROM AR_DETAIL_LGECH A
                                    WHERE A.PERSON_ID = IN_PERSON_ID
                                    AND A.AR_DATE_STR = IN_AR_DATE_STR
                                    AND A.ITEM_NO  IN ('141439','141443','141440','141441','141442')
                                    AND A.LOCK_YN = 'Y';


 --- DBMS_OUTPUT.PUT_LINE('当天未锁定锁定的考勤 '|| VAR_COUNT );

             --当天如果有未锁定锁定的考勤 计算当日出勤小时数
            IF VAR_COUNT = 0 THEN
                 EXECUTE IMMEDIATE ' SELECT MIN( A.R_TIME )  FROM AR_MAC_RECORDS_' ||
                                IN_CPNY_ID || ' A ' ||
                                ' WHERE A.Person_Id = :IN_PERSON_ID  and TO_CHAR(A.R_TIME,''YYYY/MM/DD'')=:IN_AR_DATE_STR AND A.ACTIVITY = 1 ' ||
                                '   AND A.DOOR_TYPE = ''IN'' ' || 'and  ROWNUM = 1 '
                 INTO VAR_INTIME
                 USING IN_PERSON_ID , IN_AR_DATE_STR;

                 EXECUTE IMMEDIATE ' SELECT  MAX( A.R_TIME ) FROM AR_MAC_RECORDS_' ||
                                IN_CPNY_ID || ' A ' ||
                                ' WHERE A.Person_Id = :IN_PERSON_ID  and TO_CHAR(A.R_TIME,''YYYY/MM/DD'')=:IN_AR_DATE_STR AND A.ACTIVITY = 1 ' ||
                                '   AND A.DOOR_TYPE = ''OUT'' ' || 'and  ROWNUM = 1 '
                 INTO  VAR_OUTTIME
                 USING IN_PERSON_ID , IN_AR_DATE_STR;
                 IF VAR_INTIME IS NOT NULL AND VAR_OUTTIME IS NOT NULL
                 THEN
                   --插入一条正式出勤
                       INSERT INTO AR_DETAIL_LASTMONTH_TEMP
                                                 (NO,
                                                       PERSON_ID,
                                                       ITEM_NO,
                                                       FROM_TIME,
                                                       TO_TIME,
                                                       SHIFT_NO,
                                                       AR_DATE_STR,
                                                       AR_MONTH_STR,
                                                       QUANTITY,
                                                       LOCK_YN,
                                                       DATE_TYPE,
                                                       CREATE_DATE,
                                                       UNIT,
                                                       ITEM_TYPE)
                                                    VALUES
                                                      (AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                                                       IN_PERSON_ID,
                                                       141439,
                                                       VAR_INTIME ,
                                                       VAR_OUTTIME ,
                                                       '',--GET_AR_SHIFTNO(IN_PERSON_ID, IN_AR_DATE_STR, IN_CPNY_ID),
                                                       IN_AR_DATE_STR,
                                                       GET_AR_MONTH_LGE(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'),IN_CPNY_ID,IN_STAT_NO),
                                                       TRUNC(
                                                              ( (VAR_OUTTIME - VAR_INTIME)*24*60 - GET_SHIXI_DEDUCT(VAR_INTIME,VAR_OUTTIME,IN_AR_DATE_STR) )
                                                               /60 /0.5
                                                             )*0.5    --（ 出门 -进门 -扣除吃饭时间 以半小时为单位）
                                                       ,
                                                       'N',
                                                       '1440',
                                                       SYSDATE,
                                                       'HOUR',
                                                       3);
                                  DELETE FROM AR_DETAIL_LASTMONTH_TEMP AR_DETAIL
                                                WHERE QUANTITY <= 0
                                          AND ITEM_NO = 141439
                                          AND PERSON_ID = IN_PERSON_ID
                                          AND AR_DATE_STR = IN_AR_DATE_STR;

                     END IF ;



            END IF;

       END IF  ;
    END IF;


end AR_DETAIL_SHIXI_LASTMONTH;
/

