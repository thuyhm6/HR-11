CREATE OR REPLACE PROCEDURE "SP_SOD_IF_MENU_PROC" IS

  /******************************************************************************/
  /*                                                                            */
  /* Project      : GSOD Project                                                */
  /* Module       : GSOD                                                        */
  /* Program Name : SP_SOD_IF_MENU_PROC                                         */
  /* Description  : 1.DELETE A MONTH AGO DATA                                   */
  /*                2.INTERFACING                                               */
  /* Program History                                                            */
  /*----------------------------------------------------------------------------*/
  /*   Date    In Charge         Version   Description                          */
  /*----------------------------------------------------------------------------*/
  /*  1.0       2012-10-29    wangqiang       1. Created this procedure,CSR:C20120903_75618*/
  /*2014-07-2 wang qiang   00.1    update the procedure                       */
  /* 系统菜单传输 */
  /******************************************************************************/

  ERR_MSG VARCHAR2(100);
  PGM_ID CONSTANT VARCHAR2(30) := 'SOD_IF_MENU_PROC';
  P_EXP EXCEPTION;
 -- V_BAM_GUID VARCHAR2(100) := EAI.BAM_HANDLER.GETNEWGUID;

  CURSOR CSR2 IS
   SELECT 'CHRS_CIC' SYSTEM_CODE,
          S.MENU_NO MENU_CODE,
          'N/A' MENU_TYPE_CODE,
          DECODE(S.ACTIVITY, '1', 'Y', 'N') ACTIVITY_MENU_FLAG,

          'N' INQUIRY_AUTHORITY_FLAG,
          'N' SOD_EXCEPTION_FLAG,
          N.CONTENT MENU_NAME,
          M.CONTENT MENU_ENG_NAME,
          '' MENU_DESC,
          S.MENU_URL REMARKS,
          'Y' USE_FLAG,
          S.CREATE_DATE CREATION_DATE,
          -1 CREATED_BY_CODE,
          S.UPDATE_DATE LAST_UPDATE_DATE,
          S.UPDATED_BY LAST_UPDATED_BY_CODE,
          COUNT(*) OVER() TRANSMISSION_COUNT
     FROM SY_MENU S,
          SY_GLOBAL_NAME N,
          (SELECT NO, CONTENT FROM SY_GLOBAL_NAME WHERE LANGUAGE = 'ko') M
    WHERE 1 = 1
      AND S.MENU_NO = M.NO(+)
      AND S.MENU_NO = N.NO(+)
      AND N.LANGUAGE = 'zh'
      AND S.ACTIVITY = '1';

  MENU_REC CSR2%ROWTYPE;

BEGIN
  /*Start: Add job monitoring ,   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'START',
                        'SP_SOD_IF_MENU_PROC',
                        '每天00:00');
  /*End: Add job monitoring ,   */
  BEGIN

    --MQ
    UPDATE SOD_IF_MENU SET TRANSFER_FLAG = 'X' WHERE TRANSFER_FLAG = 'N';

    DELETE FROM SOD_IF_MENU A
    WHERE  A.TRANSFER_DATE < ADD_MONTHS(SYSDATE, -1);

  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_MENU_PROC',
                        'SOD_IF_MENU',
                        'DELETE',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'DELETE ERROR : SOD_IF_MENU ';
      RAISE P_EXP;
  END;

  BEGIN
    OPEN CSR2;
    LOOP
      FETCH CSR2
        INTO MENU_REC;
      EXIT WHEN CSR2%NOTFOUND;

     INSERT INTO SOD_IF_MENU
       (IF_MENU_ID,
        SYSTEM_CODE,
        MENU_CODE,
        MENU_TYPE_CODE,
        ACTIVITY_MENU_FLAG ,
        DOMAIN_CODE,
        MODULE_CODE,
        INQUIRY_AUTHORITY_FLAG,
        SOD_EXCEPTION_FLAG,
        MENU_NAME,
        MENU_ENG_NAME,
        MENU_DESC,
        REMARKS,
        USE_FLAG,
        GERP_MENU_NAME,
        ATTRIBUTE1,
        ATTRIBUTE2,
        ATTRIBUTE3,
        ATTRIBUTE4,
        ATTRIBUTE5,
        ATTRIBUTE6,
        ATTRIBUTE7,
        ATTRIBUTE8,
        ATTRIBUTE9,
        ATTRIBUTE10,
        ATTRIBUTE11,
        ATTRIBUTE12,
        ATTRIBUTE13,
        ATTRIBUTE14,
        ATTRIBUTE15,
        CREATION_DATE,
        CREATED_BY_CODE,
        LAST_UPDATE_DATE,
        LAST_UPDATED_BY_CODE,
        TRANSMISSION_COUNT,
        TRANSFER_FLAG,
        TRANSFER_DATE,
        GLOBAL_UNIQUE_ID,
        BAM_SEQUENCE_ID,
        OLD_GLOBAL_UNIQUE_ID)
     VALUES
       (SOD_IF_MENU_ID_SEQ.NEXTVAL,
        MENU_REC.SYSTEM_CODE,
        MENU_REC.MENU_CODE,
        MENU_REC.MENU_TYPE_CODE,
        MENU_REC.ACTIVITY_MENU_FLAG,
        NULL,
        NULL,
        MENU_REC.INQUIRY_AUTHORITY_FLAG,
        MENU_REC.SOD_EXCEPTION_FLAG,
        MENU_REC.MENU_NAME,
        MENU_REC.MENU_ENG_NAME,
        MENU_REC.MENU_DESC,
        MENU_REC.REMARKS,
        NVL(MENU_REC.USE_FLAG,'Y'),
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NVL(MENU_REC.CREATION_DATE,SYSDATE),
        MENU_REC.CREATED_BY_CODE,
        NVL(MENU_REC.LAST_UPDATE_DATE,SYSDATE),
        MENU_REC.LAST_UPDATED_BY_CODE,
        MENU_REC.TRANSMISSION_COUNT,
        'X',
        NULL,
        NULL,
        NULL,
        --   V_BAM_GUID, --global_unique_id
        --    EAI.BAM_HANDLER.GETNEXTSEQ  ,--bam_sequence_id
        NULL);

    END LOOP;
    CLOSE CSR2;

  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_MENU_PROC',
                        'SOD_IF_MENU',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'INSERT ERROR : SOD_IF_MENU ' || MENU_REC.MENU_CODE;
      RAISE P_EXP;
  END;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE(PGM_ID || ': SUCCESS(' || ERR_MSG || ')');
  /*Start: Add job monitoring ,    */
  SYS_BATCH_JOB_MONITOR('LGE', 'END', 'SP_SOD_IF_MENU_PROC', '每天00:00');
  /*End: Add job monitoring ,    */
  --------------------------------------------------------
  -- Get Exception
  --------------------------------------------------------
EXCEPTION
  WHEN P_EXP THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE(PGM_ID || ': ERROR(' || ERR_MSG || ')');
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE(PGM_ID || ': ERROR(' || ERR_MSG || ')');
END SP_SOD_IF_MENU_PROC;
/

