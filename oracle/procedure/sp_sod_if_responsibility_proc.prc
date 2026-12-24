CREATE OR REPLACE PROCEDURE "SP_SOD_IF_RESPONSIBILITY_PROC" IS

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
  /*2010-04-15 lin zhao feng     00.1      Initial Coding                       */
  /*2012-10-29 DaiHuiBin          1.1      Add job monitoring, CSR:C20120903_75618 */
    /*2014-07-2 Wang  Qiang          1.1      update the procedure */
     /* 权限传输 */
  /******************************************************************************/

  ERR_MSG VARCHAR2(100);
  PGM_ID CONSTANT VARCHAR2(30) := 'SOD_IF_RESPONSIBILITY_PROC';
  P_EXP EXCEPTION;
 -- V_BAM_GUID VARCHAR2(100) := EAI.BAM_HANDLER.GETNEWGUID; --global_unique_id;

  CURSOR CSR1 IS
 SELECT DISTINCT 'CHRS_CIC' SYSTEM_CODE,
                 TO_CHAR(GSOD.GROUPNO) RESPONSIBILITY_CODE,
                 '-1' RESPONSIBILITY_OPTION_CODE,
                 GSOD.ROLE_GSOD_NAME RESPONSIBILITY_NAME,
                 GSOD.ROLE_GSOD_NAME RESPONSIBILITY_ENG_NAME,
                 'N' RESP_AFFILIATE_MNG_FLAG,
                 'N' INQUIRY_AUTHORITY_FLAG,
                 'N' SOD_EXCEPTION_FLAG,
                 GSOD.ROLE_GSOD_NAME RESPONSIBILITY_DESC,
                 DECODE(GSOD.ACTIVITY, '1', 'Y', 'N') USE_FLAG,
                 TO_CHAR(GSOD.CREATE_DATE, 'yyyymmdd') EFFECTIVE_START_YYYYMMDD,
                 '29991231' EFFECTIVE_END_YYYYMMDD,
                 GSOD.CREATE_DATE CREATION_DATE,
                 '-1' CREATED_BY_CODE,
                 NVL(GSOD.UPDATE_DATE, SYSDATE) LAST_UPDATE_DATE,
                 GSOD.UPDATED_BY LAST_UPDATED_BY_CODE,
                 COUNT(*) OVER() TRANSMISSION_COUNT
   FROM SY_ROLE_GROUP_GSOD GSOD, SY_ROLE_GROUP SG
  WHERE GSOD.SY_ROLE_GROUP_NO = SG.ROLE_GROUP_NO;

  ROLE_REC CSR1%ROWTYPE;

BEGIN
  /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'START',
                        'SP_SOD_IF_RESPONSIBILITY_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  BEGIN

    UPDATE SOD_IF_RESPONSIBILITY
    SET    TRANSFER_FLAG = 'X'
    WHERE  TRANSFER_FLAG = 'N';

    DELETE FROM SOD_IF_RESPONSIBILITY A
    WHERE  A.TRANSFER_DATE < ADD_MONTHS(SYSDATE, -1);

  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_RESPONSIBILITY_PROC',
                        'SOD_IF_RESPONSIBILITY',
                        'UPDATE',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'DELETE ERROR : SOD_IF_RESPONSIBILITY ';
      RAISE P_EXP;
  END;

  BEGIN
    OPEN CSR1;
    LOOP
      FETCH CSR1
        INTO ROLE_REC;
      EXIT WHEN CSR1%NOTFOUND;

      INSERT INTO SOD_IF_RESPONSIBILITY
        (IF_RESPONSIBILITY_ID,
         SYSTEM_CODE,
         RESPONSIBILITY_CODE,
         RESPONSIBILITY_OPTION_CODE,
         RESPONSIBILITY_NAME,
         RESPONSIBILITY_ENG_NAME,
         RESP_AFFILIATE_MNG_FLAG,
         DOMAIN_CODE,
         MODULE_CODE,
         DIVISION_CODE,
         INQUIRY_AUTHORITY_FLAG,
         SOD_EXCEPTION_FLAG,
         RESPONSIBILITY_DESC,
         REMARKS,
         USE_FLAG,
         EFFECTIVE_START_YYYYMMDD,
         EFFECTIVE_END_YYYYMMDD,
         TOP_MENU_ID,
         TOP_MENU_NAME,
         APPLICATION_SHORT_NAME,
         APPLICATION_NAME,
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
        (SOD_IF_RESPONSIBILITY_ID_SEQ.NEXTVAL,
         ROLE_REC.SYSTEM_CODE,
         ROLE_REC.RESPONSIBILITY_CODE,
         ROLE_REC.RESPONSIBILITY_OPTION_CODE,
         ROLE_REC.RESPONSIBILITY_NAME,
         ROLE_REC.RESPONSIBILITY_ENG_NAME,
         ROLE_REC.RESP_AFFILIATE_MNG_FLAG,
         NULL,
         NULL,
         NULL,
         ROLE_REC.INQUIRY_AUTHORITY_FLAG,
         ROLE_REC.SOD_EXCEPTION_FLAG,
         ROLE_REC.RESPONSIBILITY_DESC,
         NULL,
         NVL(ROLE_REC.USE_FLAG,'Y'),
         ROLE_REC.EFFECTIVE_START_YYYYMMDD,
         ROLE_REC.EFFECTIVE_END_YYYYMMDD,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         ROLE_REC.RESPONSIBILITY_NAME -- apply display responsibility name
        ,
         'Y' --apply enable flag
        ,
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
         NVL(ROLE_REC.CREATION_DATE,SYSDATE),
         ROLE_REC.CREATED_BY_CODE,
         NVL(ROLE_REC.LAST_UPDATE_DATE,SYSDATE),
         ROLE_REC.LAST_UPDATED_BY_CODE,
         ROLE_REC.TRANSMISSION_COUNT,
         'X',
         NULL,
         NULL,
         --V_BAM_GUID, --global_unique_id
         NULL,
         --  EAI.BAM_HANDLER.GETNEXTSEQ , --bam_sequence_id

         NULL);

    END LOOP;
    CLOSE CSR1;
  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_RESPONSIBILITY_PROC',
                        'SOD_IF_RESPONSIBILITY',
                        'INSERT',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'INSERT ERROR : SOD_IF_RESPONSIBILITY ' ||
                 ROLE_REC.RESPONSIBILITY_CODE;
      RAISE P_EXP;
  END;
  COMMIT;
  DBMS_OUTPUT.PUT_LINE(PGM_ID || ': SUCCESS(' || ERR_MSG || ')');
  /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'END',
                        'SP_SOD_IF_RESPONSIBILITY_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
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
END SP_SOD_IF_RESPONSIBILITY_PROC;
/

