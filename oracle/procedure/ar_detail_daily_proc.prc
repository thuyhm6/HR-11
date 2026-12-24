CREATE OR REPLACE PROCEDURE "AR_DETAIL_DAILY_PROC" (IN_DAYORNIGHT VARCHAR2 )
-----------LGE 考勤定时日考勤计算 proc
AUTHID CURRENT_USER IS
  VAR_OUTSTR VARCHAR2(1000) := NULL;
  VAR_EMP VARCHAR2(1000) := NULL;

  VAR_TIME                   DATE := SYSDATE;
  NO_PERMIT EXCEPTION;
                                -------------IN_DAYORNIGHT VARCHAR2 (DAY / NIGHT)
   CURSOR CUR_CPNY IS
   SELECT T.DEPTNO, T.CPNY_ID FROM HR_DEPARTMENT T WHERE  T.DEPT_LEVEL = '1'
   AND T.PARENT_DEPT_NO = '0'
   AND T.USE_YN = 'Y'
   AND T.CPNY_ID <> 'LGESH';
 -- SELECT T.DEPTNO, T.CPNY_ID FROM HR_DEPARTMENT T WHERE T.Deptno = '112775';


BEGIN

     FOR CPNY_ROW IN CUR_CPNY LOOP
        BEGIN
       ar_record_read_proc(to_char(SYSDATE-1,'YYYY-MM-DD'),
                           to_char(SYSDATE  ,'YYYY-MM-DD'),
                           CPNY_ROW.CPNY_ID ,
                           VAR_OUTSTR);
        -----------因为晚发令而 不存在ar_detail的数据的人 从新计算 从入职到现在的 考勤
     ---  ar_insert_detail_proc(CPNY_ROW.CPNY_ID );

        END;
     END LOOP;


  VAR_TIME   := SYSDATE;

  IF IN_DAYORNIGHT ='DAY' THEN
     FOR CPNY_ROW IN CUR_CPNY LOOP
        BEGIN
           BEGIN
             VAR_EMP :='';
             ar_detail_cal_p(to_char(SYSDATE-1,'YYYY-MM-DD'),
                             to_char(SYSDATE-1,'YYYY-MM-DD'),
                  'DEPT',
                  NULL,
                  CPNY_ROW.DEPTNO ,
                  'YES',
                  CPNY_ROW.CPNY_ID ,
                  IN_DAYORNIGHT,
                  VAR_EMP);
           EXCEPTION
                  WHEN OTHERS THEN
                    RAISE_APPLICATION_ERROR(-20101, '员工 [' || NVL(VAR_EMP,'') || '] 计算发生异常', TRUE);
                    VAR_OUTSTR := to_char(SYSDATE-1,'YYYY-MM-DD')||'日'||  CPNY_ROW.CPNY_ID || '法人白班人员日考勤计算发生异常, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
                  AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
                   VAR_TIME   := SYSDATE;
                  continue;
          END;
          ---删除因为晚发令而存在ar_detail的数据
         --- AR_DELETE_DETAIL_PROC(CPNY_ROW.CPNY_ID);

VAR_OUTSTR :=to_char(SYSDATE-1,'YYYY-MM-DD')||'日'||  CPNY_ROW.CPNY_ID || '法人白班人员日考勤以及追溯加班休假计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';

 AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
 VAR_TIME   := SYSDATE;
        END;
     END LOOP;

  END IF;

  IF IN_DAYORNIGHT ='NIGHT' THEN
      FOR CPNY_ROW IN CUR_CPNY LOOP
        BEGIN
           BEGIN
              VAR_EMP :='';
             ar_detail_cal_p(to_char(SYSDATE-1,'YYYY-MM-DD'),
                             to_char(SYSDATE-1,'YYYY-MM-DD'),
                  'DEPT',
                  NULL,
                  CPNY_ROW.DEPTNO ,
                  'YES',
                  CPNY_ROW.CPNY_ID ,
                  IN_DAYORNIGHT,
                  VAR_EMP);
             EXCEPTION
                  WHEN OTHERS THEN
                     RAISE_APPLICATION_ERROR(-20101, '员工 [' || NVL(VAR_EMP,'') || '] 计算发生异常', TRUE);
                  VAR_OUTSTR :=to_char(SYSDATE-1,'YYYY-MM-DD')||'日'||  CPNY_ROW.CPNY_ID || '法人夜班人员日考勤计算发生异常, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
                  AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
                  VAR_TIME   := SYSDATE;
                  continue;
          END;
        ---删除因为晚发令而存在ar_detail的数据
         --- AR_DELETE_DETAIL_PROC(CPNY_ROW.CPNY_ID);

   VAR_OUTSTR :=  to_char(SYSDATE-1,'YYYY-MM-DD')||'日'||  CPNY_ROW.CPNY_ID || '法人夜班人员日考勤以及追溯加班休假计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';

   AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
   VAR_TIME   := SYSDATE;
      END;
     END LOOP;

   END IF;

    FOR CPNY_ROW IN CUR_CPNY LOOP
        BEGIN

     AR_DETAIL_SHIHOU_PROC (CPNY_ROW.CPNY_ID, VAR_OUTSTR);
        END;
     END LOOP;

   ---延时考勤计算
   AR_DETAIL_TIME_DELAY_PROC;
/* VAR_OUTSTR :=  to_char(SYSDATE-1,'YYYY-MM-DD')|| ' 日考勤以及追溯加班休假计算完成, 用时 ' ||
                 TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                 ' 秒. ';
 AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC',VAR_OUTSTR);
*/
END;
/

