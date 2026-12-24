CREATE OR REPLACE PROCEDURE "AR_DETAIL_ALLCPNY_PROC" (INVAR_START_DATE VARCHAR2,
                                                     INVAR_END_DATE   VARCHAR2)
-----------LGE 考勤 所有法人 日考勤计算 proc
AUTHID CURRENT_USER IS
  VAR_OUTSTR VARCHAR2(1000) := NULL;
  VAR_EMP    VARCHAR2(1000) := NULL;

  VAR_TIME DATE := SYSDATE;
  NO_PERMIT EXCEPTION;

  CURSOR CUR_CPNY IS
    SELECT T.SUPERVISORID, T.CPNY_ID
      FROM HR_COMPANY_FOR_CAL T
     WHERE T.ACTIVITY = 1
     ORDER BY T.ORDERNO;

BEGIN

  FOR CPNY_ROW IN CUR_CPNY LOOP
    BEGIN
      ar_record_read_proc(to_char(to_date(INVAR_START_DATE, 'YYYY-MM-DD'), 'YYYY-MM-DD'),
                          to_char(to_date(INVAR_END_DATE, 'YYYY-MM-DD') ,'YYYY-MM-DD'),
                          CPNY_ROW.CPNY_ID,
                          VAR_OUTSTR);
    END;
  END LOOP;

  FOR CPNY_ROW IN CUR_CPNY LOOP
    BEGIN
      BEGIN
        VAR_EMP := '';
        ar_detail_cal_p(to_char(INVAR_START_DATE, 'YYYY-MM-DD'),
                        to_char(INVAR_END_DATE, 'YYYY-MM-DD'),
                        'SUPERVISOR',
                        CPNY_ROW.SUPERVISORID,
                        '',
                        '',
                        CPNY_ROW.CPNY_ID,
                        'ALL',
                        VAR_EMP);
      EXCEPTION
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR(-20101,
                                  '员工 [' || NVL(VAR_EMP, '') || '] 计算发生异常',
                                  TRUE);
          VAR_OUTSTR := '员工 [' || NVL(VAR_EMP, '') || '] 计算发生异常';
          AUTO_PROC_LOG_PROC('AR_DETAIL_DAILY_PROC', VAR_OUTSTR);
          continue;
      END;
    END;
  END LOOP;
END;
/

