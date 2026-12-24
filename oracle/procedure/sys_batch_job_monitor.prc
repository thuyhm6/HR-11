CREATE OR REPLACE PROCEDURE "SYS_BATCH_JOB_MONITOR" (V_SUBSD_CD     IN VARCHAR2,
																									V_JOB_TYPE     IN VARCHAR2,
																									V_JOB_NAME     IN VARCHAR2,
																									V_JOB_INTERVAL IN VARCHAR2) IS
   /******************************************************************************
     NAME:       SYS_BATCH_JOB_MONITOR
     PURPOSE:    Batch Job Monitoring

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0       2012-10-29    DaiHuiBin        1. Created this procedure,CSR:C20120903_75618
  ******************************************************************************/
 V_COUNT NUMBER;

BEGIN

  V_COUNT := 0;

  IF V_JOB_NAME <> 'IDCARD' THEN

      SELECT COUNT(*)
        INTO V_COUNT
    	 FROM SYS_BATCH_JOB_LOG
    	WHERE YYYYMMDD = TO_CHAR(SYSDATE, 'YYYYMMDD')
    		AND JOB_NAME = V_JOB_NAME
    		AND SUBSD_CD = V_SUBSD_CD;

      IF V_COUNT <= 0 THEN

    		 INSERT INTO SYS_BATCH_JOB_LOG
    			 (SUBSD_CD,
    				YYYYMMDD,
    				JOB_NAME,
    				JOB_INTERVAL,
    				START_TIME,
    				END_TIME,
    				REMARK)
    		 VALUES
    			 (V_SUBSD_CD,
    				TO_CHAR(SYSDATE, 'YYYYMMDD'),
    				UPPER(SUBSTR(V_JOB_NAME, 1, 100)),
    				SUBSTR(V_JOB_INTERVAL, 1, 100),
    				DECODE(UPPER(V_JOB_TYPE), 'START', SYSDATE, NULL),
    				DECODE(UPPER(V_JOB_TYPE), 'END', SYSDATE, NULL),
    				NULL);
      ELSE

    		 UPDATE SYS_BATCH_JOB_LOG
    				SET START_TIME = DECODE(UPPER(V_JOB_TYPE), 'START', SYSDATE, START_TIME),
    						END_TIME   = DECODE(UPPER(V_JOB_TYPE), 'END', SYSDATE, END_TIME)
    			WHERE YYYYMMDD = TO_CHAR(SYSDATE, 'YYYYMMDD')
    				AND JOB_NAME = V_JOB_NAME
    				AND SUBSD_CD = V_SUBSD_CD;

      END IF;

    ELSE

       SELECT COUNT(*)
        INTO V_COUNT
    	 FROM SYS_BATCH_JOB_LOG
    	WHERE JOB_NAME = V_JOB_NAME
    		AND SUBSD_CD = V_SUBSD_CD
        AND JOB_INTERVAL = V_JOB_INTERVAL;

      IF V_COUNT <= 0 THEN

    		 INSERT INTO SYS_BATCH_JOB_LOG
    			 (SUBSD_CD,
    				YYYYMMDD,
    				JOB_NAME,
    				JOB_INTERVAL,
    				START_TIME,
    				END_TIME,
    				REMARK)
    		 VALUES
    			 (V_SUBSD_CD,
    				TO_CHAR(SYSDATE, 'YYYYMMDD'),
    				UPPER(SUBSTR(V_JOB_NAME, 1, 100)),
    				SUBSTR(V_JOB_INTERVAL, 1, 100),
    				SYSDATE,
    				NULL,
    				(select 'IP:'||sys_context('userenv','ip_address') from dual));
      ELSE

    		 UPDATE SYS_BATCH_JOB_LOG
    				SET END_TIME   = SYSDATE
    			WHERE JOB_NAME = V_JOB_NAME
    				AND SUBSD_CD = V_SUBSD_CD
            AND JOB_INTERVAL = V_JOB_INTERVAL;

      END IF;

    END IF;

     COMMIT;


END SYS_BATCH_JOB_MONITOR;
/

