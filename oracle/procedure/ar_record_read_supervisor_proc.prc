CREATE OR REPLACE PROCEDURE "AR_RECORD_READ_SUPERVISOR_PROC" (IN_SDATE    VARCHAR2,
                                                  IN_EDATE    VARCHAR2,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  IN_READ_PERSON_ID  VARCHAR2,
                                                  INOUT_EMPID IN OUT VARCHAR2)
-----------LGE 考勤读取 proc   考勤员别读取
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



BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
   
   UPDATE AR_MAC_RECORDS_HTSV_EAT A
      SET A.EAT_DATE = (CASE WHEN TO_CHAR(A.R_TIME, 'HH24:MI') >= '23:00' AND TO_CHAR(A.R_TIME, 'HH24:MI') <= '23:59' THEN 'NIGHT'
                             WHEN TO_CHAR(A.R_TIME, 'HH24:MI') >= '00:00' AND TO_CHAR(A.R_TIME, 'HH24:MI') <= '01:00' THEN 'NIGHT'
                             WHEN TO_CHAR(A.R_TIME, 'HH24:MI') >= '04:00' AND TO_CHAR(A.R_TIME, 'HH24:MI') <= '06:00' THEN 'BREAKFAST'
                             WHEN TO_CHAR(A.R_TIME, 'HH24:MI') >= '10:30' AND TO_CHAR(A.R_TIME, 'HH24:MI') <= '13:30' THEN 'LUNCH'
                             WHEN TO_CHAR(A.R_TIME, 'HH24:MI') >= '16:00' AND TO_CHAR(A.R_TIME, 'HH24:MI') <= '18:00' THEN 'DINNER'
                             ELSE '' END) 
   WHERE TO_CHAR(A.R_TIME, 'YYYY-MM-DD') BETWEEN IN_SDATE AND IN_EDATE AND A.EAT_DATE IS NULL;

  INOUT_EMPID := TO_CHAR(VAR_DATE_COUNT) || ' 天刷卡数据读取完成, 用时 ' || TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) || ' 秒. ';
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

