CREATE OR REPLACE PROCEDURE "AR_DETAIL_Time_delay_PROC"
-----------LGE 考勤定时日考勤计算 proc
AUTHID CURRENT_USER IS
  VAR_OUTSTR VARCHAR2(1000) := NULL;

  VAR_TIME DATE := SYSDATE;
  NO_PERMIT EXCEPTION;
  -------------IN_DAYORNIGHT VARCHAR2 (DAY / NIGHT)
  CURSOR CUR_CPNY IS
    SELECT T.DEPTNO, T.CPNY_ID
      FROM HR_DEPARTMENT T
     WHERE T.DEPT_LEVEL = '1'
       AND T.PARENT_DEPT_NO = '0'
       AND T.USE_YN = 'Y';

BEGIN

  FOR CPNY_ROW IN CUR_CPNY LOOP
    BEGIN
      ar_record_read_proc(to_char(SYSDATE - 1, 'YYYY-MM-DD'),
                          to_char(SYSDATE, 'YYYY-MM-DD'),
                          CPNY_ROW.CPNY_ID,
                          VAR_OUTSTR);
    END;
  END LOOP;

  VAR_TIME := SYSDATE;

  FOR CPNY_ROW IN CUR_CPNY LOOP
    BEGIN

      BEGIN
        ar_detail_cal_p(to_char(SYSDATE - 1, 'YYYY-MM-DD'),
                        to_char(SYSDATE - 1, 'YYYY-MM-DD'),
                        'DEPT',
                        NULL,
                        CPNY_ROW.DEPTNO,
                        'YES',
                        CPNY_ROW.CPNY_ID,
                        'DAY',
                        VAR_OUTSTR);
      EXCEPTION
        WHEN OTHERS THEN
          VAR_OUTSTR := to_char(SYSDATE - 1, 'YYYY-MM-DD') || '日' ||
                        CPNY_ROW.CPNY_ID || '法人白班人员日考勤计算发生异常, 用时 ' ||
                        TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005,
                              2) || ' 秒. ';
          AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC', VAR_OUTSTR);
          VAR_TIME := SYSDATE;
          continue;
      END;
      VAR_OUTSTR := to_char(SYSDATE - 1, 'YYYY-MM-DD') || '日' ||
                    CPNY_ROW.CPNY_ID || '法人白班人员日考勤以及追溯加班休假计算完成, 用时 ' ||
                    TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                    ' 秒. ';

      AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC', VAR_OUTSTR);
      VAR_TIME := SYSDATE;
    END;
  END LOOP;

  VAR_OUTSTR := to_char(SYSDATE - 1, 'YYYY-MM-DD') ||
                ' 日考勤以及追溯加班休假计算完成, 用时 ' ||
                TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                ' 秒. ';
  AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC', VAR_OUTSTR);
END;
/

