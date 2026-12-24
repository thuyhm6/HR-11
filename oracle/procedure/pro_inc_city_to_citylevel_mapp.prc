CREATE OR REPLACE PROCEDURE "PRO_INC_CITY_TO_CITYLEVEL_MAPP" IS
/******************************************************************************
       REVISIONS:
       Ver        Date            Author               Description
       ---------  ----------  ---------------  ------------------------------------
       1.0        2014-07-29     fanjiancai        1. Add error monitoring
  ***********************************************************************************/
BEGIN
  INSERT INTO INC_CITY_TO_CITYLEVEL_MAPP
    (STATE_CD,
     CITY_CD,
     REGION_CD,
     STATE_NM,
     CITY_NM,
     REGION_NM,
     CITY_LEVEL)
    SELECT DISTINCT S3.CD_CODE,
                    S2.CD_CODE,
                    S1.CD_CODE,
                    S3.DESC_LOC,
                    S2.DESC_LOC,
                    S1.DESC_LOC,
                    S1.TXT_VALUE2
    FROM   SPMS_COMM_CD@dl_ezretailshop_lgespm   S1,
           SPMS_COMM_CD@dl_ezretailshop_lgespm S2,
           SPMS_COMM_CD@dl_ezretailshop_lgespm S3
    WHERE  S1.CD_CLASS = 'REGION'
    AND    S1.TXT_VALUE1 = S2.CD_CODE
    AND    S2.TXT_VALUE1 = S3.CD_CODE
    AND    S3.CD_CLASS = 'STATE'
    AND    S1.CD_CODE <> '*';
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('SQLCODE' || 'SQLERRM');
    ROLLBACK;
    /*Start: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
    SYS_PROCESS_ERROR('LGE',
                      'PRO_INC_CITY_TO_CITYLEVEL_MAPP',
                      'INC_CITY_TO_CITYLEVEL_MAPP',
                      'INSERT',
                      SQLCODE,
                      SUBSTR(SQLERRM, 1, 2000),
                      NULL);
    /*End: CSR:C20120903_75618,DaiHuiBin,Add error monitoring  */
END;
/

