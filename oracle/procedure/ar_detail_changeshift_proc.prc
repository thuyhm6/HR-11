CREATE OR REPLACE PROCEDURE "AR_DETAIL_CHANGESHIFT_PROC"(VAR_CPNY_ID VARCHAR2,
                                                         VAR_OUTSTR  OUT VARCHAR2)
-----------LGE 计算更改班次后从新进行明细计算
AUTHID CURRENT_USER IS

  VAR_TIME      DATE := SYSDATE;
  VAR_SDATE     VARCHAR2(20);
  VAR_EDATE     VARCHAR2(20);
  VAR_CPNY      VARCHAR2(20);
  VAR_EMPID     VARCHAR2(200);
  VAR_PERSON_ID VARCHAR2(200);
  NO_PERMIT EXCEPTION;

  CURSOR CUR_DATA IS
    SELECT T.NO,
           T.PERSON_ID,
           T.CPNY_ID,
           T.DATE_STR SDATE,
           DECODE(NVL(T.END_DATE_STR, ''), '', T.DATE_STR, T.END_DATE_STR) EDATE
      FROM AR_SHIFT_CHANGE T
     WHERE T.ACTIVITY = 0
       AND T.CPNY_ID = VAR_CPNY_ID
      --and person_id<>'35446260' --35446260
     ORDER BY T.CREATE_DATE;

  CURSOR CUR_DATE2(CUR_START_DATE VARCHAR2,
                   CUR_END_DATE   VARCHAR2,
                   CUR_PERSON_ID   VARCHAR2,
                   CUR_CPNY_ID    VARCHAR2) IS
    SELECT TO_CHAR(DDATE, 'YYYY/MM/DD') AR_DATE_STR
      FROM AR_CALENDER
     WHERE DDATE BETWEEN TO_DATE(CUR_START_DATE, 'YYYY-MM-DD') AND
           TO_DATE(CUR_END_DATE, 'YYYY-MM-DD')
       AND CPNY_ID = CUR_CPNY_ID
     ORDER BY DDATE;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);
  
  --AR_SHIFT_CHANGE 表错误数据处理
  UPDATE AR_SHIFT_CHANGE A
  SET A.DATE_STR = '2016/12/01'
  WHERE A.DATE_STR < '2016/12/01' AND A.ACTIVITY = 0;
  --更改 结束日期小于开始日期的数据
  UPDATE AR_SHIFT_CHANGE A
  SET A.END_DATE_STR = A.DATE_STR
  WHERE A.DATE_STR > A.END_DATE_STR AND A.ACTIVITY = 0;
  
  DELETE FROM AR_SHIFT_CHANGE WHERE PERSON_ID IS NULL;
  
  DELETE FROM AR_SHIFT_CHANGE WHERE PERSON_ID NOT IN (
         SELECT PERSON_ID FROM HR_EMPLOYEE
  );
  --把结束日期为空的更新为 开始日期
  UPDATE AR_SHIFT_CHANGE A
     SET A.END_DATE_STR = A.DATE_STR
   WHERE A.ACTIVITY = 0
     AND A.END_DATE_STR IS NULL;
     
  FOR DATE_ROW IN CUR_DATA LOOP
    BEGIN
      SELECT e.empid
        INTO VAR_EMPID
        FROM Hr_Employee e
       WHERE e.person_id = DATE_ROW.PERSON_ID;
    dbms_output.put_line('DATE_ROW.PERSON_ID:::'||DATE_ROW.PERSON_ID);
      ---先从新读卡
      /*AR_RECORD_READ_PERSONID_PROC(DATE_ROW.SDATE,
                                   DATE_ROW.EDATE,
                                   DATE_ROW.CPNY_ID,
                                   DATE_ROW.PERSON_ID,
                                   VAR_EMPID);*/
      ----再从新计算
      VAR_PERSON_ID := DATE_ROW.PERSON_ID;
      VAR_SDATE     := DATE_ROW.SDATE;
      VAR_EDATE     := DATE_ROW.EDATE;
      VAR_CPNY      := DATE_ROW.CPNY_ID;
      FOR DATA_ROW IN CUR_DATE2(VAR_SDATE, VAR_EDATE,VAR_PERSON_ID, VAR_CPNY) LOOP
        BEGIN
          BEGIN
            IF GET_DAILY_STATUS(DATA_ROW.AR_DATE_STR,
                                VAR_CPNY,
                                VAR_PERSON_ID) = 1 THEN
              -- 验证该天日考勤是否已经锁定
              RAISE NO_PERMIT;
            ELSE
              BEGIN
                AR_DETAIL_CALCULATE_P(VAR_PERSON_ID,
                                      DATA_ROW.AR_DATE_STR,
                                      VAR_OUTSTR);
                                      
              dbms_output.put_line('VAR_PERSON_ID:::'||VAR_PERSON_ID);
               dbms_output.put_line('DATA_ROW.AR_DATE_STR:::'||DATA_ROW.AR_DATE_STR);
               dbms_output.put_line('VAR_OUTSTR:::'||VAR_OUTSTR);
              
              EXCEPTION
              
                WHEN OTHERS THEN
                  -- 自定义可以传达到客户端的专有错误
                  RAISE_APPLICATION_ERROR(-20101,
                                          '员工 [' || VAR_PERSON_ID ||
                                          '] 计算发生异常',
                                          TRUE);
              END;
            END IF;
          EXCEPTION
            WHEN NO_PERMIT -- 如果当天考勤已经锁定不做任何处理
             THEN
              VAR_OUTSTR := '';
          END;
        
        END;
      END LOOP;
    
    END;
  
    UPDATE AR_SHIFT_CHANGE SET ACTIVITY = 1 WHERE NO = DATE_ROW.NO;
  END LOOP;
  COMMIT;
  VAR_OUTSTR := '更改班次后从新考勤计算完成, 用时 ' ||
                TRUNC((SYSDATE - VAR_TIME) * 24 * 60 * 60 + 0.005, 2) ||
                ' 秒. ';

END;
/

