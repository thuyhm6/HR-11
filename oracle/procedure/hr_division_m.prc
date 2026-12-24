CREATE OR REPLACE PROCEDURE "HR_DIVISION_M" is
V_RET INT := 0;
OUT_STR VARCHAR2(50);
  BEGIN

  begin

  OUT_STR := '操作成功';
  SELECT COUNT(1)
         INTO V_RET
         FROM XGINF_ORGANIZATION_IF
         WHERE  NVL(TRANSFER_FLAG, 'N') = 'N';
 --具体判断条件还未确定  &&&

  IF V_RET < 1 THEN
    OUT_STR := '没有需要更新的信息';
  END IF;
  END;

  BEGIN
      UPDATE MQ_SND_ORG_DIV MQ
      SET    (DIV_KIND,
              L_ABBR_NAME,
              L_FULL_NAME,
              E_ABBR_NAME,
              E_FULL_NAME,
              DIV_TYPE,
              HEAD_DIVISION,
              DIV_CURR_SIGN,
              ACCT_CD,
              DIV_MANAGER,
              PAY_TERM,
              EXPENSE_TYPE,
              EXCH_TYPE,
              PROD_CD,
              CREATE_DATE,
              UPDATE_DATE,
              USER_EMP,
              OEM_FLAG,
              INTERFACE_FLAG,
              INTERFACE_DATE,
              INST_UPDT_FLAG) =
             (SELECT 'C',
                     SUBSTRB(NVL(DIV_NAME_LOCAL, 'null'), 1, 30),
                     SUBSTRB(DIV_NAME_LOCAL, 1, 60),
                     SUBSTRB(DIV_NAME_ENG, 1, 30),
                     SUBSTRB(DIV_NAME_ENG, 1, 60),
                     DIV_TYPE,
                     HEAD_DIV,
                     DIV_CURR,
                     ACC_CODE,
                     NULL,
                     NULL,
                     F.EXPENSE_TYPE,
                     NULL,
                     NULL,
                     SYSDATE,
                     SYSDATE,
                     'chrs',
                     'N',
                     'N', /*SYSDATE*/
                     TRANSFER_DATE,
                     'U'
              FROM   XGINF_DIVISION_IF F
              WHERE  SUBSIDIARY_CODE = MQ.COM_CD
              AND    DIVISION_CODE = MQ.DIV_CD)
      WHERE  (COM_CD, DIV_CD) IN
             (SELECT A.SUBSIDIARY_CODE, A.DIVISION_CODE
              FROM   XGINF_DIVISION_IF A, MQ_SND_ORG_DIV B
              WHERE  A.SUBSIDIARY_CODE = B.COM_CD
              AND    A.DIVISION_CODE = B.DIV_CD
              AND    A.LAST_UPDATE_DATE >= B.INTERFACE_DATE);
     EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        OUT_STR := '操作失败';
     END;

     BEGIN
      INSERT INTO MQ_SND_ORG_DIV
        (COM_CD,
         DIV_KIND,
         DIV_CD,
         L_ABBR_NAME,
         L_FULL_NAME,
         E_ABBR_NAME,
         E_FULL_NAME,
         DIV_TYPE,
         HEAD_DIVISION,
         DIV_CURR_SIGN,
         ACCT_CD,
         DIV_MANAGER,
         PAY_TERM,
         EXPENSE_TYPE,
         EXCH_TYPE,
         PROD_CD,
         CREATE_DATE,
         UPDATE_DATE,
         USER_EMP,
         OEM_FLAG,
         INTERFACE_FLAG,
         INTERFACE_DATE,
         INST_UPDT_FLAG)
        SELECT SUBSIDIARY_CODE,
               'C',
               DIVISION_CODE,
               SUBSTRB(NVL(DIV_NAME_LOCAL, 'null'), 1, 30),
               SUBSTRB(DIV_NAME_LOCAL, 1, 60),
               SUBSTRB(DIV_NAME_ENG, 1, 30),
               SUBSTRB(DIV_NAME_ENG, 1, 60),
               DIV_TYPE,
               HEAD_DIV,
               DIV_CURR,
               ACC_CODE,
               NULL,
               NULL,
               F.EXPENSE_TYPE,
               NULL,
               NULL,
               SYSDATE,
               SYSDATE,
               'chrs',
               'N',
               'N', /*SYSDATE*/
               TRANSFER_DATE,
               'I'
        FROM   XGINF_DIVISION_IF F
        WHERE  (SUBSIDIARY_CODE, DIVISION_CODE) IN
               (SELECT SUBSIDIARY_CODE, DIVISION_CODE
                FROM   XGINF_DIVISION_IF
                MINUS
                SELECT COM_CD, DIV_CD
                FROM   MQ_SND_ORG_DIV
                WHERE  COM_CD <> 'LBTSC');
       EXCEPTION
       WHEN OTHERS THEN
       ROLLBACK;
        OUT_STR := '操作失败';
       END;


       /*ADD GUWQ 2010.4.27  增加将工资数据传给GHRS的功能       END*/

  /* 由于LBTSC是单独硬代码处理,所以我觉得单独处理比较好 */

    /* DIV_CD传送 */
    BEGIN
      UPDATE MQ_SND_ORG_DIV MQ
      SET    ( /*L_ABBR_NAME,   */L_FULL_NAME,
              E_ABBR_NAME,
              E_FULL_NAME,
              DIV_TYPE,
              HEAD_DIVISION,
              DIV_CURR_SIGN,
              ACCT_CD,
              DIV_MANAGER,
              PAY_TERM,
              EXPENSE_TYPE,
              EXCH_TYPE,
              PROD_CD,
              CREATE_DATE,
              UPDATE_DATE,
              USER_EMP,
              OEM_FLAG,
              INTERFACE_FLAG,
              INTERFACE_DATE,
              INST_UPDT_FLAG) =
             (SELECT /*SUBSTRB(NVL(DIV_NAME_LOCAL,'null'),1,30), */
               SUBSTRB(NVL(DIV_NAME_LOCAL, 'null'), 1, 60),
               SUBSTRB(DIV_NAME_ENG, 1, 30),
               SUBSTRB(DIV_NAME_ENG, 1, 60),
               DIV_TYPE,
               HEAD_DIV,
               DIV_CURR,
               ACC_CODE,
               NULL,
               NULL,
               NULL,
               NULL,
               NULL,
               SYSDATE,
               SYSDATE,
               'chrs',
               'N',
               'N', /*SYSDATE*/
               TRANSFER_DATE,
               'U'
              FROM   XGINF_DIVISION_IF
              WHERE  SUBSIDIARY_CODE = MQ.COM_CD
              AND    DIVISION_CODE = MQ.DIV_CD
              AND    SUBSIDIARY_CODE = 'LGECH'
              AND    DIVISION_CODE <> 'AEZ')
      WHERE  (COM_CD, DIV_CD) IN
             (
              /* SELECT COM_CD, DIV_CD
              FROM MQ_SND_ORG_DIV*/
              SELECT B.COM_CD, A.DIVISION_CODE
              FROM   XGINF_DIVISION_IF A, MQ_SND_ORG_DIV B
              WHERE  A.SUBSIDIARY_CODE = 'LGECH'
              AND    B.COM_CD = 'LBTSC'
              AND    A.DIVISION_CODE = B.DIV_CD
              AND    A.LAST_UPDATE_DATE >= B.INTERFACE_DATE);
    EXCEPTION
       WHEN OTHERS THEN
       ROLLBACK;
        OUT_STR := '操作失败';
       END;

    BEGIN
      INSERT INTO MQ_SND_ORG_DIV
        (COM_CD,
         DIV_KIND,
         DIV_CD,
         L_ABBR_NAME,
         L_FULL_NAME,
         E_ABBR_NAME,
         E_FULL_NAME,
         DIV_TYPE,
         HEAD_DIVISION,
         DIV_CURR_SIGN,
         ACCT_CD,
         DIV_MANAGER,
         PAY_TERM,
         EXPENSE_TYPE,
         EXCH_TYPE,
         PROD_CD,
         CREATE_DATE,
         UPDATE_DATE,
         USER_EMP,
         OEM_FLAG,
         INTERFACE_FLAG,
         INTERFACE_DATE,
         INST_UPDT_FLAG)
        SELECT 'LBTSC',
               1,
               DIVISION_CODE,
               SUBSTRB(NVL(DIV_NAME_LOCAL, 'null'), 1, 30),
               SUBSTRB(NVL(DIV_NAME_LOCAL, 'null'), 1, 60),
               SUBSTRB(DIV_NAME_ENG, 1, 30),
               SUBSTRB(DIV_NAME_ENG, 1, 60),
               DIV_TYPE,
               HEAD_DIV,
               DIV_CURR,
               ACC_CODE,
               NULL,
               NULL,
               NULL,
               NULL,
               NULL,
               SYSDATE,
               SYSDATE,
               'chrs',
               'N',
               'N', /*SYSDATE*/
               TRANSFER_DATE,
               'I'
        FROM   XGINF_DIVISION_IF
        WHERE  (SUBSIDIARY_CODE, DIVISION_CODE) IN
               (SELECT SUBSIDIARY_CODE, DIVISION_CODE
                FROM   XGINF_DIVISION_IF
                WHERE  SUBSIDIARY_CODE = 'LGECH'
                MINUS
                SELECT 'LGECH', DIV_CD
                FROM   MQ_SND_ORG_DIV
                WHERE  COM_CD = 'LBTSC');
    EXCEPTION
       WHEN OTHERS THEN
       ROLLBACK;
        OUT_STR := '操作失败';
       END;

end HR_DIVISION_M;
/

