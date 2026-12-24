CREATE OR REPLACE PROCEDURE "SP_SOD_IF_USER_RESP_PROC" IS

  /******************************************************************************/
  /*                                                                            */
  /* Project      : GSOD Project                                                */
  /* Module       : GSOD                                                        */
  /* Program Name : SP_SOD_IF_RESPONSIBILITY_MENU_PROC                          */
  /* Description  : 1.DELETE A MONTH AGO DATA                                   */
  /*                2.INTERFACING                                               */
  /* Program History                                                            */
  /*----------------------------------------------------------------------------*/
  /*   Date    In Charge         Version   Description                          */
  /*----------------------------------------------------------------------------*/

  /*2014-7-2  Wang Qiang    00.1      Initial Coding  员工对应的权限(角色)                    */
  /******************************************************************************/

  ERR_MSG VARCHAR2(100);
  PGM_ID CONSTANT VARCHAR2(30) := 'SP_SOD_IF_USER_RESP_PROC';
  P_EXP EXCEPTION;
  --V_BAM_GUID VARCHAR2(100) := EAI.BAM_HANDLER.GETNEWGUID;

BEGIN
  /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'START',
                        'SP_SOD_IF_USER_RESP_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  BEGIN

    UPDATE SOD_IF_USER_RESPONSIBILITY
    SET    TRANSFER_FLAG = 'X'
    WHERE  TRANSFER_FLAG = 'N';

    DELETE FROM SOD_IF_USER_RESPONSIBILITY A
    WHERE  A.TRANSFER_DATE < ADD_MONTHS(SYSDATE, -1);

  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_USER_RESP_PROC',
                        'SOD_IF_USER_RESPONSIBILITY',
                        'UPDATE',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'DELETE ERROR : SOD_IF_USER_RESPONSIBILITY ';
      RAISE P_EXP;
  END;

  BEGIN
    FOR CUR IN (
            SELECT /*+ ordered */
             'CHRS_CIC' SYSTEM_CODE,
             C.EMPID USER_CODE,
             C.CPNY_ID USER_CORPORATION_CODE,
             GSOD.GROUPNO RESPONSIBILITY_CODE,
             '-1' RESPONSIBILITY_OPTION_CODE,
             'N' INQUIRY_AUTHORITY_FLAG,
             '19000101' EFFECTIVE_START_YYYYMMDD,
             '29991231' EFFECTIVE_END_YYYYMMDD,
             'Y' USE_FLAG,
             SUR.CREATE_DATE CREATION_DATE,
             '-1' CREATION_BY_CODE,
             SUR.UPDATE_DATE LAST_UPDATE_DATE,
             SUR.UPDATED_BY LAST_UPDATED_BY_CODE,
             COUNT(*) OVER() TRANSMISSION_COUNT
              FROM HR_EMPLOYEE        C,
                   SY_USER            SU,
                   SY_USER_RELATION   SUR,
                   SY_ROLE_GROUP_GSOD GSOD
             WHERE GSOD.CPNY_ID = C.CPNY_ID
               AND GSOD.SY_ROLE_GROUP_NO = SUR.ROLE_GROUP_NO
               AND SU.USER_NO = SUR.USER_NO(+)
               AND C.PERSON_ID = SU.PERSON_ID
               AND SUR.ACTIVITY = '1'
               AND SU.ACTIVITY = '1'
               AND C.DATE_LEFT IS NULL
               AND C.ACTIVITY = '1'
               AND NVL(TO_CHAR(C.DATE_RETIRE, 'yyyymmdd'), '99991231') >=
                   TO_CHAR(SYSDATE, 'yyyymmdd')
         --   AND SUR.ROLE_GROUP_NO<>'2'

                )
    LOOP
      BEGIN
        INSERT INTO SOD_IF_USER_RESPONSIBILITY
          (IF_USER_RESPONSIBIILITY_ID,
           SYSTEM_CODE,
           USER_CODE,
           USER_AFFILIATE_CODE,
           USER_CORPORATION_CODE,
           RESPONSIBILITY_CODE,
           RESPONSIBILITY_OPTION_CODE,
           INQUIRY_AUTHORITY_FLAG,
           EFFECTIVE_START_YYYYMMDD,
           EFFECTIVE_END_YYYYMMDD,
           USE_FLAG,
           REMARKS,
           GERP_USER_NAME,
           APPLICATION_SHORT_NAME,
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
          (SOD_IF_USER_RESP_ID_SEQ.NEXTVAL,
           CUR.SYSTEM_CODE,
           CUR.USER_CODE,
           NULL,
           CUR.USER_CORPORATION_CODE,
           CUR.RESPONSIBILITY_CODE,
           CUR.RESPONSIBILITY_OPTION_CODE,
           CUR.INQUIRY_AUTHORITY_FLAG,
           CUR.EFFECTIVE_START_YYYYMMDD,
           CUR.EFFECTIVE_END_YYYYMMDD,
           NVL(CUR.USE_FLAG,'Y'),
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
           NULL,
           NULL,
           NVL(CUR.CREATION_DATE,SYSDATE),
           CUR.CREATION_BY_CODE,
           NVL(CUR.LAST_UPDATE_DATE,SYSDATE),
           CUR.LAST_UPDATED_BY_CODE,
           CUR.TRANSMISSION_COUNT,
           'X',
           NULL,
           NULL,
           NULL,
          -- V_BAM_GUID, --global_unique_id
         --  EAI.BAM_HANDLER.GETNEXTSEQ , --bam_sequence_id
           NULL);
      EXCEPTION
        WHEN OTHERS THEN
          SYS_PROCESS_ERROR('LGE',
                            'SP_SOD_IF_USER_RESP_PROC',
                            'SOD_IF_USER_RESPONSIBILITY',
                            'INSERT',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
          ERR_MSG := 'INSERT ERROR : SOD_IF_USER_RESPONSIBILITY ' ||
                     CUR.USER_CODE || ' : ' || CUR.RESPONSIBILITY_CODE;
          RAISE P_EXP;
      END;
    END LOOP;
  END;
  COMMIT;

  /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'END',
                        'SP_SOD_IF_USER_RESP_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  DBMS_OUTPUT.PUT_LINE(PGM_ID || ': SUCCESS(' || ERR_MSG || ')');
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
END SP_SOD_IF_USER_RESP_PROC;
/

