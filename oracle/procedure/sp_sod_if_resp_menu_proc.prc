CREATE OR REPLACE PROCEDURE "SP_SOD_IF_RESP_MENU_PROC" is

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
/*2010-04-22 lin zhao feng     00.1      Initial Coding                       */
/*2012-10-29 DaiHuiBin          1.1      Add job monitoring, CSR:C20120903_75618 */
/*2014-07-2 Wangqiang    00.1      Initial Coding                       */
/*权限对应菜单                    */
/******************************************************************************/

ERR_MSG            VARCHAR2(100);
PGM_ID  CONSTANT   VARCHAR2(30) := 'SP_SOD_IF_RESP_MENU_PROC';
P_EXP              EXCEPTION;
--v_bam_guid VARCHAR2(100) := EAI.bam_handler.getnewguid;

begin

    /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'START',
                        'SP_SOD_IF_RESP_MENU_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */

    Begin

      UPDATE SOD_IF_RESPONSIBILITY_MENU
         SET transfer_flag = 'X'
       WHERE transfer_flag = 'N';

      DELETE FROM SOD_IF_RESPONSIBILITY_MENU a
            WHERE a.transfer_date < add_months( SYSDATE, -1);

    EXCEPTION
      WHEN OTHERS THEN
       ERR_MSG   := 'DELETE ERROR : SOD_IF_MENU ';
       RAISE P_EXP;
    END;

    BEGIN
     for cur in(

SELECT 'CHRS_CIC' SYSTEM_CODE,
       A.RESPONSIBILITY_CODE RESPONSIBILITY_CODE,
       '-1' RESPONSIBILITY_OPTION_CODE,
       A.MENU_CODE MENU_CODE,
       A.HIGH_MENU_CODE HIGH_MENU_CODE,
       A.MENU_ORDER_NO MENU_ORDER_NO,
       'N' EXCLUDE_FLAG,
       'N' INQUIRY_AUTHORITY_FLAG,
       'N' SOD_EXCEPTION_FLAG,
       'Y' USE_FLAG,
       A.CREATE_DATE CREATION_DATE,
       '-1' CREATED_BY_CODE,
       A.UPDATE_DATE LAST_UPDATE_DATE,
       A.UPDATED_BY LAST_UPDATED_BY_CODE,
       COUNT(*) OVER() TRANSMISSION_COUNT
  FROM (SELECT RESPONSIBILITY_CODE,
               MIN(ROWNUM) ROW_NUM,
               MN_LVL,
               MENU_ORDER_NO,
               HIGH_MENU_CODE,
               MENU_CODE,
               CREATE_DATE,
               UPDATE_DATE,
               UPDATED_BY
          FROM (SELECT RESPONSIBILITY_CODE,
                       MAX(MN_LVL) MN_LVL,
                       MAX(MENU_ORDER_NO) MENU_ORDER_NO,
                       MAX(HIGH_MENU_CODE) HIGH_MENU_CODE,
                       MENU_CODE,
                       MAX(CREATE_DATE) CREATE_DATE,
                       MAX(UPDATE_DATE) UPDATE_DATE,
                       MAX(UPDATED_BY) UPDATED_BY
                  FROM (SELECT TO_CHAR(GSOD.GROUPNO) RESPONSIBILITY_CODE,
                               SM.DEPTH MN_LVL,
                               SM.ORDERNO MENU_ORDER_NO,
                               SM.MENU_PARENT_NO HIGH_MENU_CODE,
                               SM.MENU_NO MENU_CODE,
                               SYSDATE CREATE_DATE,
                               SYSDATE UPDATE_DATE,
                               'admin' UPDATED_BY

                          FROM SY_ROLE_GROUP_GSOD     GSOD,
                               SY_ROLE_GROUP          SGP,
                               SY_ROLE                SR,
                               SY_ROLE_GROUP_RELATION SRGR,
                               SY_ROLE_RELATION       SRR,
                               SY_MENU                SM,
                               SY_MENU                C
                         WHERE SGP.ROLE_GROUP_NO = SRGR.ROLE_GROUP_NO(+)
                           AND SRGR.ROLE_NO = SR.ROLE_NO
                           AND GSOD.SY_ROLE_GROUP_NO = SGP.ROLE_GROUP_NO(+)
                           AND SGP.ACTIVITY = '1'
                           AND SRR.SELECTR = 1
                           AND SM.ACTIVITY = '1'
                           AND SM.MENU_PARENT_NO = C.MENU_NO(+)
                           AND SM.MENU_NO IN
                               (SELECT SMP.MENU_NO
                                  FROM SY_MENU_PARAM SMP
                                 WHERE SMP.CPNY_ID(+) = SR.CPNY_ID)
                           AND SR.ROLE_NO = SRR.ROLE_NO(+)
                           AND SRR.MENU_NO = SM.MENU_NO(+)
                         GROUP BY GSOD.GROUPNO,
                                  SM.MENU_NO,
                                  SM.DEPTH,
                                  SM.ORDERNO,
                                  SM.MENU_PARENT_NO) BB
                 WHERE 1 = 1
                 GROUP BY RESPONSIBILITY_CODE, MENU_CODE)
        CONNECT BY RESPONSIBILITY_CODE = PRIOR RESPONSIBILITY_CODE
               AND HIGH_MENU_CODE = PRIOR MENU_CODE
         START WITH 1 = 1
         GROUP BY RESPONSIBILITY_CODE,
                  MN_LVL,
                  MENU_ORDER_NO,
                  HIGH_MENU_CODE,
                  MENU_CODE,
                  CREATE_DATE,
                  UPDATE_DATE,
                  UPDATED_BY) A
     )LOOP
         BEGIN

          INSERT INTO SOD_IF_RESPONSIBILITY_MENU
            (IF_RESPONSIBILITY_MENU_ID,
             SYSTEM_CODE,
             RESPONSIBILITY_CODE,
             RESPONSIBILITY_OPTION_CODE,
             MENU_CODE,
             MENU_TYPE_CODE,
             HIGH_MENU_CODE,
             HIGH_MENU_TYPE_CODE,
             MENU_ORDER_NO,
             EXCLUDE_FLAG,
             INQUIRY_AUTHORITY_FLAG,
             SOD_EXCEPTION_FLAG,
             REMARKS,
             USE_FLAG,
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
            (SOD_IF_RESP_MENU_ID_SEQ.NEXTVAL,
             CUR.SYSTEM_CODE,
             CUR.RESPONSIBILITY_CODE,
             CUR.RESPONSIBILITY_OPTION_CODE,
             CUR.MENU_CODE,
             'N/A',
             CUR.HIGH_MENU_CODE,
             'N/A',
             CUR.MENU_ORDER_NO,
             CUR.EXCLUDE_FLAG,
             CUR.INQUIRY_AUTHORITY_FLAG,
             CUR.SOD_EXCEPTION_FLAG,
             NULL,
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
             NVL(CUR.CREATION_DATE,SYSDATE),
             CUR.CREATED_BY_CODE,
             NVL(CUR.LAST_UPDATE_DATE,SYSDATE),
             CUR.LAST_UPDATED_BY_CODE,
             CUR.TRANSMISSION_COUNT,
             'X',
             NULL,
             NULL,
             NULL
             --  ,v_bam_guid --global_unique_id
             --   ,EAI.bam_handler.getnextseq --bam_sequence_id
            ,
             NULL);
             EXCEPTION
               WHEN OTHERS THEN
               ERR_MSG   := 'INSERT ERROR : SOD_IF_RESPONSIBILITY_MENU ' || cur.responsibility_code || ' : ' || cur.menu_code;
               RAISE P_EXP;
             END;
     END LOOP;

    END;

    COMMIT;

   /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE',
                        'END',
                        'SP_SOD_IF_RESP_MENU_PROC',
                        '每天00:00');
  /*End: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */

    DBMS_OUTPUT.put_line(PGM_ID || ': SUCCESS('||ERR_MSG||')');
    --------------------------------------------------------
    -- Get Exception
    --------------------------------------------------------
    EXCEPTION
       WHEN P_EXP THEN
        ROLLBACK;
        DBMS_OUTPUT.put_line(PGM_ID || ': ERROR('||ERR_MSG||')');
       WHEN OTHERS THEN
         ROLLBACK;
         DBMS_OUTPUT.put_line(PGM_ID || ': ERROR('||ERR_MSG||')');

end SP_SOD_IF_RESP_MENU_PROC;
/

