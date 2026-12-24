CREATE OR REPLACE PROCEDURE "MQ_SND_CAIWU_TRANS" (S_YYYYMM      varchar2,
                                               V_PAY_AREA_CD varchar2,
                                               V_JOB_TP_GR   varchar2,
                                               V_PAY_AREA_NO varchar2,
                                               V_START_DATE  varchar2,
                                               P_YYYYMM      varchar2,V_OUTPUT_STR     OUT VARCHAR2)


 is
  ---财务传送如 SBJ直接跳过下面的一些代码
  --被存储mq_snd_pay_ghrs_lgech 调用
  V_IF_NUM number := 0;
  V_IF_COUNT  number := 0;

BEGIN
  ----查出不相等的数据---
  ---用pa_ceshi  存储测试时需注释掉一下
  select count(NVL(ddd.ce - ddd.credit, 0))
    INTO V_IF_NUM
    from (SELECt aaa.employee_number, yyyymm, debit ce, credit
            FROM (select EMPLOYEE_NUMBER,
                         sum(debit) debit,
                         sum(credit) credit,
                         attribute1,
                         attribute2,
                         yyyymm
                    from XGINF_PAY_GHRS_HISTORY_IF_TEMP DD
                   where 1 = 1
                     AND
        DD.PAY_AREA_NO = V_PAY_AREA_NO

                     AND DD.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
                     AND DD.ATTRIBUTE1 IN
                         (SELECT HJ.JOBTYPE_NO
                            FROM HR_JOB_TYPE_SETUP HJ
                           WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                             AND HJ.CPNY_ID = 'LGECH')

                   GROUP BY DD.EMPLOYEE_NUMBER,
                            attribute1,
                            attribute2,
                            yyyymm) aaa
           WHERE debit <> credit) ddd
   where ddd.ce <> ddd.credit;


    BEGIN

     select
             count(*) into V_IF_COUNT
                  from XGINF_PAY_GHRS_HISTORY_IF_TEMP  DD
                 where 1 = 1
                   AND

                     DD.PAY_AREA_NO = V_PAY_AREA_NO
                   AND DD.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
                   AND DD.ATTRIBUTE1 IN
                       (SELECT HJ.JOBTYPE_NO
                          FROM HR_JOB_TYPE_SETUP HJ
                         WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                           AND HJ.CPNY_ID = 'LGECH');
 EXCEPTION
            WHEN
      NO_DATA_FOUND THEN
      V_IF_COUNT :=0;
  END;

  /*   2.0系统一个工资代码对应许多工资项目，需要group by */

  IF V_IF_NUM = 0 AND V_IF_COUNT >0 THEN

    BEGIN
      DELETE FROM XGINF_PAY_GHRS_HISTORY_IF F
       WHERE   F.BRANCH = V_PAY_AREA_CD
         AND F.PAY_AREA_NO = V_PAY_AREA_NO
         AND F.YYYYMM =  DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
         AND F.ATTRIBUTE1 IN (SELECT  get_description_code(HJ.JOBTYPE_NO)
                                FROM HR_JOB_TYPE_SETUP HJ
                               WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                 AND HJ.CPNY_ID = 'LGECH');
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        SYS_PROCESS_ERROR('LGE',
                          'PKG_MQ_INFO.MQ_SND_PAY_GHRS_LGECH',
                          'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                          'DELETE1',
                          SQLCODE,
                          SUBSTR(SQLERRM, 1, 2000),
                          NULL);
    END;

   --测试 先更新为 X
/*
    UPDATE XGINF_PAY_GHRS_HISTORY_IF_TEMP F
       SET TRANSFER_FLAG = 'X'
     WHERE  F.BRANCH = V_PAY_AREA_CD
       AND F.PAY_AREA_NO = V_PAY_AREA_NO
       AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
       AND F.TRANSFER_FLAG <> 'X'
       AND F.ATTRIBUTE1 IN (SELECT HJ.JOBTYPE_NO
                              FROM HR_JOB_TYPE_SETUP HJ
                             WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                               AND HJ.CPNY_ID = 'LGECH'); */

    --插入到财务接口表
    INSERT INTO XGINF_PAY_GHRS_HISTORY_IF
      (SUBSIDIARY,
       YYYYMM,
       PAYMENT_DATE,
       BRANCH,
       PERIOD,
       EMPLOYEE_NUMBER,
       EMPLOYEE_NAME,
       ACCOUNT_UNIT,
       ACCOUNT_CODE,
       SALARY_TYPE,
       GL_ACCOUNT,
       REMARK,
       DEBIT,
       CREDIT,
       CURRENCY,
       EXCHANGE_RATE,
       RATE_DATE,
       RETIRE_PAY_FLAG,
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
       TRANSFER_DATE,
       TRANSFER_FLAG,
       SYS_DATE,
       LAST_UPDATE_DATE,
       PAY_AREA_NO)

      select SUBSIDIARY,
             YYYYMM,
             PAYMENT_DATE,
             BRANCH,
             PERIOD,
             EMPLOYEE_NUMBER,
             EMPLOYEE_NAME,
             ACCOUNT_UNIT,
             ACCOUNT_CODE,
             SALARY_TYPE,
             GL_ACCOUNT,
             REMARK,
             SUM(DEBIT),
             SUM(CREDIT),
             CURRENCY,
             EXCHANGE_RATE,
             RATE_DATE,
             RETIRE_PAY_FLAG,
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
             SYSDATE,
             TRANSFER_FLAG,
             SYSDATE,
             SYSDATE,
             PAY_AREA_NO
        from XGINF_PAY_GHRS_HISTORY_IF_TEMP F
       WHERE 1 = 1
         AND   F.BRANCH = V_PAY_AREA_CD
         AND F.PAY_AREA_NO = V_PAY_AREA_NO
         AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
         AND F.ATTRIBUTE1 IN (SELECT HJ.JOBTYPE_NO
                                FROM HR_JOB_TYPE_SETUP HJ
                               WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                 AND HJ.CPNY_ID = 'LGECH')
      /* 这里不插入临时职，临时职另外插入，按acc别产品别插入*/
           AND F.ATTRIBUTE1   NOT IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH')

       GROUP BY SUBSIDIARY,
                YYYYMM,
                PAYMENT_DATE,
                BRANCH,
                PERIOD,
                EMPLOYEE_NUMBER,
                EMPLOYEE_NAME,
                ACCOUNT_UNIT,
                ACCOUNT_CODE,
                SALARY_TYPE,
                GL_ACCOUNT,
                REMARK,
                CURRENCY,
                EXCHANGE_RATE,
                RATE_DATE,
                RETIRE_PAY_FLAG,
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
                TRANSFER_FLAG,
                PAY_AREA_NO;



              INSERT INTO XGINF_PAY_GHRS_HISTORY_IF
                 (SUBSIDIARY,
                  YYYYMM,
                  PAYMENT_DATE,
                  BRANCH,
                  PERIOD,
                  EMPLOYEE_NUMBER,
                  EMPLOYEE_NAME,
                  ACCOUNT_UNIT,
                  ACCOUNT_CODE,
                  SALARY_TYPE,
                  GL_ACCOUNT,
                  REMARK,
                  DEBIT,
                  CREDIT,
                  CURRENCY,
                  EXCHANGE_RATE,
                  RATE_DATE,
                  RETIRE_PAY_FLAG,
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
                  TRANSFER_DATE,
                  TRANSFER_FLAG,
                  SYS_DATE,
                  LAST_UPDATE_DATE,
                  PAY_AREA_NO)

                 select SUBSIDIARY,
                        YYYYMM,
                        PAYMENT_DATE,
                        BRANCH,
                        PERIOD,
                        'DEPT',
                        'DEPT',
                        ACCOUNT_UNIT,
                        ACCOUNT_CODE,
                        SALARY_TYPE,
                        GL_ACCOUNT,
                        REMARK,
                        SUM(DEBIT),
                        SUM(CREDIT),
                        CURRENCY,
                        EXCHANGE_RATE,
                        RATE_DATE,
                        RETIRE_PAY_FLAG,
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
                        SYSDATE,
                        TRANSFER_FLAG,
                        SYSDATE,
                        SYSDATE,
                        PAY_AREA_NO
                   from XGINF_PAY_GHRS_HISTORY_IF_TEMP F
                  WHERE 1 = 1
                    AND   F.BRANCH = V_PAY_AREA_CD
                    AND F.PAY_AREA_NO = V_PAY_AREA_NO
                    AND F.YYYYMM =    DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)
                    AND F.ATTRIBUTE1 IN
                        (SELECT HJ.JOBTYPE_NO
                           FROM HR_JOB_TYPE_SETUP HJ
                          WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                            AND HJ.CPNY_ID = 'LGECH')
                  /* 这里不插入临时职，临时职另外插入，按acc别产品别插入*/
                 AND F.ATTRIBUTE1    IN (SELECT E.TEMP_EMPTYPE FROM HR_TEMP_EMPTYPE E WHERE E.CPNY_NAME ='LGECH' AND E.TRANSFER_FLAG<>'N')

                  GROUP BY SUBSIDIARY,
                           YYYYMM,
                           PAYMENT_DATE,
                           BRANCH,
                           PERIOD,
                           'DEPT',
                           'DEPT',
                           ACCOUNT_UNIT,
                           ACCOUNT_CODE,
                           SALARY_TYPE,
                           GL_ACCOUNT,
                           REMARK,
                           CURRENCY,
                           EXCHANGE_RATE,
                           RATE_DATE,
                           RETIRE_PAY_FLAG,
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
                           TRANSFER_FLAG,
                           PAY_AREA_NO;




    UPDATE XGINF_PAY_GHRS_HISTORY_IF F
       SET F.ATTRIBUTE2 = get_description_code(F.ATTRIBUTE2)
     WHERE   F.BRANCH = V_PAY_AREA_CD
       AND F.PAY_AREA_NO = V_PAY_AREA_NO
       AND F.YYYYMM = DECODE(V_START_DATE, '01',
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM) ,
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)

       )
       AND F.ATTRIBUTE1 IN (SELECT HJ.JOBTYPE_NO
                              FROM HR_JOB_TYPE_SETUP HJ
                             WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                               AND HJ.CPNY_ID = 'LGECH');


       --人员类型和人员类型组由数字更新为code
    UPDATE XGINF_PAY_GHRS_HISTORY_IF F
       SET F.ATTRIBUTE1 =  get_description_code(F.ATTRIBUTE1)
     WHERE   F.BRANCH = V_PAY_AREA_CD
       AND F.PAY_AREA_NO = V_PAY_AREA_NO
       AND F.YYYYMM = DECODE(V_START_DATE, '01',
          DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( P_YYYYMM, 'yyyymm'), -1), 'yyyymm'), P_YYYYMM) ,
           DECODE(V_JOB_TP_GR,'211812',TO_CHAR(ADD_MONTHS(TO_DATE( S_YYYYMM, 'yyyymm'), -1), 'yyyymm'), S_YYYYMM)

       )
       AND F.ATTRIBUTE1 IN (SELECT HJ.JOBTYPE_NO
                              FROM HR_JOB_TYPE_SETUP HJ
                             WHERE HJ.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                               AND HJ.CPNY_ID = 'LGECH');


           V_OUTPUT_STR := 'TRUE';  --财务传送成功

           ELSE

           V_OUTPUT_STR := 'FALSE';  --财务传送失败


  END IF;
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                         '-- PKG_MQ_INFO.MQ_SND_PAY_LGECH ERROR -- ' ||
                         SQLERRM);
    SYS_PROCESS_ERROR('LGE',
                      'MQ_SND_PAY_GHRS_LGECH',
                      'XGINF_PAY_GHRS_HISTORY_IF_TEMP  ',
                      'Transfer failed',
                      SQLCODE,
                      SUBSTR(SQLERRM, 1, 2000),
                      NULL);
END;
/

