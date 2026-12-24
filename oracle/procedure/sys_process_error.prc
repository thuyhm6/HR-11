CREATE OR REPLACE PROCEDURE "SYS_PROCESS_ERROR" (SUBSD_CD  IN VARCHAR2,
                                             PR_NAME   IN VARCHAR2,
                                             TB_NAME   IN VARCHAR2,
                                             PR_TYPE   IN VARCHAR2,
                                             ERROR_CD  IN VARCHAR2,
                                             ERROR_MSG IN VARCHAR2,
                                             ERROR_SQL IN LONG) IS
   /******************************************************************************
     NAME:       SYS_PROCESS_ERROR
     PURPOSE:    Error Monitoring

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0       2012-10-29    DaiHuiBin        1. Created this procedure,CSR:C20120903_75618
  ******************************************************************************/
  V_EMAIL_COUNT   NUMBER;

BEGIN

   IF UPPER(PR_NAME) = 'IDCARD' AND ERROR_CD = '1' AND UPPER(TB_NAME) LIKE '%IDCARDRAW%' THEN
      NULL;
   ELSE

       SELECT NVL(MAX(ERR_COUNT),0)
        INTO V_EMAIL_COUNT
        FROM SYS_PROCESS_ERROR_LOG
       WHERE SUBSD_CD = UPPER(SUBSD_CD)
         AND PROCESS_NAME = UPPER(PR_NAME)
         AND TABLE_NAME = UPPER(TB_NAME)
         AND PROCESS_TYPE = UPPER(PR_TYPE)
         AND ERR_CODE = ERROR_CD
         AND ERR_DATE >= TRUNC(SYSDATE);

       IF V_EMAIL_COUNT < 3 THEN


            BEGIN
              INSERT INTO SYS_PROCESS_ERROR_LOG
                (SUBSD_CD,PROCESS_NAME, TABLE_NAME, PROCESS_TYPE, ERR_DATE, ERR_CODE, ERR_MSG,ERR_COUNT,ERR_SQL)
              VALUES
                (UPPER(SUBSD_CD),
                 UPPER(PR_NAME),
                 UPPER(TB_NAME),
                 UPPER(PR_TYPE),
                 SYSDATE,
                 ERROR_CD,
                 SUBSTR(ERROR_MSG,1,2000),
                 V_EMAIL_COUNT+1,
                 ERROR_SQL);
            EXCEPTION
              WHEN OTHERS THEN
                ROLLBACK;
                --DBMS_OUTPUT.PUT_LINE('INSERT INTO MOB_PROCESS_ERROR_LOG ERROR:'||SQLCODE || ':' || SQLERRM);
            END;

            COMMIT;



       END IF;

   END IF;

END SYS_PROCESS_ERROR;
/

