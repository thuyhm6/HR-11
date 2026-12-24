CREATE OR REPLACE PROCEDURE "SP_SOD_IF_USER_PROC" IS

  /******************************************************************************/
  /*                                                                            */
  /* Project      : GSOD Project                                                */
  /* Module       : GSOD                                                        */
  /* Program Name : SSP_SOD_IF_USER_PROC                                         */
  /* Description  : 1.DELETE A MONTH AGO DATA                                   */
  /*                2.INTERFACING                                               */
  /* Program History                                                            */
  /*----------------------------------------------------------------------------*/
  /*   Date    In Charge         Version   Description                          */
  /*----------------------------------------------------------------------------*/

  /*2014-7-2 wang qiang   update the procedure  */

  /*员工信息传输  */
  /******************************************************************************/

  ERR_MSG VARCHAR2(100);
  PGM_ID CONSTANT VARCHAR2(30) := 'SOD_IF_USER_PROC';
  P_EXP EXCEPTION;
  --V_BAM_GUID VARCHAR2(100) := EAI.BAM_HANDLER.GETNEWGUID;

BEGIN
  /*Start:  */
  SYS_BATCH_JOB_MONITOR('LGE', 'START', 'SP_SOD_IF_USER_PROC', '每天00:00');
  /*  */
  BEGIN
    --
    UPDATE SOD_IF_USER SET TRANSFER_FLAG = 'X' WHERE TRANSFER_FLAG = 'N';

    DELETE FROM SOD_IF_USER A
    WHERE  A.TRANSFER_DATE < ADD_MONTHS(SYSDATE, -1);

  EXCEPTION
    WHEN OTHERS THEN
      SYS_PROCESS_ERROR('LGE',
                        'SP_SOD_IF_USER_PROC',
                        'SOD_IF_USER',
                        'UPDATE',
                        SQLCODE,
                        SUBSTR(SQLERRM, 1, 2000),
                        NULL);
      ERR_MSG := 'DELETE ERROR : SOD_IF_USER ';
      RAISE P_EXP;
  END;

  BEGIN
    FOR C1 IN (SELECT 'CHRS_CIC' SYSTEM_CODE,
                      e.EMPID USER_CODE,
                      e.CPNY_ID CORPORATION_CODE,
                      e.local_name USER_NAME,
                      i.email MAIL_ADDR,
                      e.empid EMPLOYEE_NO,
                      e.english_name EMPLOYEE_ENG_NAME,
                      'N' ADMINISTRATOR_FLAG,
                      e.deptno DEPARTMENT_CODE,
                      NVL(e.duty_no, e.JOB_FAM) JOB_NAME ,
                      NVL(e.position_no, e.JOB_TITLE_CD) POSITION_NAME ,
                      'N' SOD_EXCEPTION_FLAG,
                 NVL(TO_CHAR(e.PROB_STRT_DATE,'yyyymmdd'),to_char(e.DATE_STARTED,'yyyymmdd'))   EFFECTIVE_START_YYYYMMDD,
                    NVL(to_char(e.DATE_RETIRE,'yyyymmdd'), '29991120')  EFFECTIVE_END_YYYYMMDD,
                      decode(e.ACTIVITY,'1','Y','N') USE_FLAG,
               TO_DATE('19000202', 'yyyymmdd') CREATION_DATE,
                      '-1' CREATED_BY_CODE,
                      E.UPDATE_DATE LAST_UPDATE_DATE,
                      '-1' LAST_UPDATED_BY_CODE,
                      COUNT(*) OVER() TRANSMISSION_COUNT
               FROM   HR_EMPLOYEE E,Hr_Personal_Info i
               WHERE     NVL(to_char(e.DATE_RETIRE,'yyyymmdd'), '29991020') >=
                      TO_CHAR(SYSDATE, 'yyyymmdd')
               AND    e.activity = '1'
               and e.person_id=i.person_id
               )
    LOOP

      BEGIN
        INSERT INTO SOD_IF_USER
          (IF_USER_ID,
           SYSTEM_CODE,
           USER_CODE,
           AFFILIATE_CODE,
           CORPORATION_CODE,
           SSO_USER_ID,
           USER_NAME,
           MAIL_ADDR,
           EMPLOYEE_NO,
           KOR_EMPLOYEE_NO,
           EMPLOYEE_ENG_NAME,
           ADMINISTRATOR_FLAG,
           DIVISION_CODE,
           ORGANIZATION_ID,
           DEPARTMENT_CODE,
           DEPARTMENT_NAME,
           JOB_NAME,
           POSITION_NAME,
           SOD_EXCEPTION_FLAG,
           SOD_EXCEPTION_REASON_DESC,
           EFFECTIVE_START_YYYYMMDD,
           EFFECTIVE_END_YYYYMMDD,
           REMARKS,
           USE_FLAG,
           GERP_USER_NAME,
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
          (SOD_IF_USER_ID_SEQ.NEXTVAL,
           C1.SYSTEM_CODE,
           C1.USER_CODE,
           NULL,
           C1.CORPORATION_CODE,
           NULL,
           C1.USER_NAME,
           C1.MAIL_ADDR,
           C1.EMPLOYEE_NO,
           NULL,
           C1.EMPLOYEE_ENG_NAME,
           C1.ADMINISTRATOR_FLAG,
           NULL,
           NULL,
           C1.DEPARTMENT_CODE,
           NULL,
           C1.JOB_NAME,
           C1.POSITION_NAME,
           C1.SOD_EXCEPTION_FLAG,
           NULL,
           C1.EFFECTIVE_START_YYYYMMDD,
           C1.EFFECTIVE_END_YYYYMMDD,
           NULL,
           NVL(C1.USE_FLAG,'Y'),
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
           NVL(C1.CREATION_DATE,SYSDATE),
           C1.CREATED_BY_CODE,
           NVL(C1.LAST_UPDATE_DATE,SYSDATE),
           C1.LAST_UPDATED_BY_CODE,
           C1.TRANSMISSION_COUNT,
           'X',
           NULL,
          NULL,
          -- V_BAM_GUID,
          NULL,
         --  EAI.BAM_HANDLER.GETNEXTSEQ  , --bam_sequence_id

           NULL);
      EXCEPTION
        WHEN OTHERS THEN
          SYS_PROCESS_ERROR('LGE',
                            'SP_SOD_IF_USER_PROC',
                            'SOD_IF_USER',
                            'INSERT',
                            SQLCODE,
                            SUBSTR(SQLERRM, 1, 2000),
                            NULL);
          ERR_MSG := 'INSERT ERROR : SOD_IF_USER ' || C1.USER_CODE;
          RAISE P_EXP;
      END;
    END LOOP;
  END;
  COMMIT;

  /*Start: Add job monitoring , CSR:C20120903_75618,DaiHuiBin,2012.10.29   */
  SYS_BATCH_JOB_MONITOR('LGE', 'END', 'SP_SOD_IF_USER_PROC', '每天00:00');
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

END SP_SOD_IF_USER_PROC;
/

