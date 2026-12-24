CREATE OR REPLACE PROCEDURE "MQ_SND_PAY_GHRS_TRANSFER" (V_CPNY_ID        IN VARCHAR2,--法人
                                                     V_JOB_TP_GR      IN VARCHAR2, --人员类型组ser
                                                     V_YYYYMM         IN VARCHAR2,  --月份
                                                     V_PAY_AREA_NO    IN VARCHAR2, --大区
                                                     V_PROVISION_FLAG IN VARCHAR2,
                                                     V_OUTPUT_STR     OUT VARCHAR2) IS

  cnt number := 0;
  /**
   财务传送页面调用存储


   by:wang  qiang

   date : 2014-09-09
  **/

  STR              VARCHAR2(30000);
  V_ORG_NAME_LOCAL VARCHAR2(100);
  IS_NO_TRANSFER   NUMBER := 0; --财务是否已经传送
  IS_PA_LOCK       NUMBER := 0; --工资是否锁定
  IS_AR_CONFIRM    NUMBER := 0;

  /*
  by:wangqiang  data:2014-11-21
  */

begin

  pa_insert_pay_p_cai(V_CPNY_ID, V_YYYYMM, V_JOB_TP_GR, V_PAY_AREA_NO);

  BEGIN
    IF V_CPNY_ID = 'LGECH' THEN

      select DISTINCT   PA.PA_LOCK_FLAG,PA.ATT_MO_LOCK_FLAG
        INTO IS_PA_LOCK,IS_AR_CONFIRM
        FROM AR_STATISTIC_DATE_PARAM ASDP,
             AR_STATISTIC_EMPTYPE    ASE,
             PA_PROGRESS             PA,
             HR_JOB_TYPE_SETUP       SE
       WHERE ASDP.STAT_NO = ASE.STAT_NO
         AND ASDP.CPNY_ID = ASE.CPNY_ID(+)
         AND ASDP.STAT_NO = PA.STAT_NO
         AND ASDP.CPNY_ID = PA.CPNY_ID
         AND ASE.EMP_TYPE_CODE = SE.JOBTYPE_NO
         AND ASE.CPNY_ID = SE.CPNY_ID
         AND ASE.CPNY_ID = V_CPNY_ID
         AND PA.PA_MONTH_STR = V_YYYYMM
         AND SE.JOBTYPE_GROUP_NO = V_JOB_TP_GR
         AND PA.AR_DEPT_NO = V_PAY_AREA_NO
         AND ROWNUM = 1;
     ELSE
       select DISTINCT   PA.PA_LOCK_FLAG,PA.ATT_MO_LOCK_FLAG
        INTO IS_PA_LOCK,IS_AR_CONFIRM
        FROM AR_STATISTIC_DATE_PARAM ASDP,
             AR_STATISTIC_EMPTYPE    ASE,
             PA_PROGRESS             PA,
             HR_JOB_TYPE_SETUP       SE
       WHERE ASDP.STAT_NO = ASE.STAT_NO
         AND ASDP.CPNY_ID = ASE.CPNY_ID(+)
         AND ASDP.STAT_NO = PA.STAT_NO
         AND ASDP.CPNY_ID = PA.CPNY_ID
         AND ASE.EMP_TYPE_CODE = SE.JOBTYPE_NO
         AND ASE.CPNY_ID = SE.CPNY_ID
         AND ASE.CPNY_ID = V_CPNY_ID
         AND PA.PA_MONTH_STR = V_YYYYMM
         AND SE.JOBTYPE_GROUP_NO = V_JOB_TP_GR
         AND ROWNUM = 1;
     END IF;

  EXCEPTION

    WHEN NO_DATA_FOUND THEN

      IS_PA_LOCK := 0;
      IS_AR_CONFIRM :=0;
  END;


   BEGIN


      IF V_CPNY_ID = 'LGECH' THEN
      select NVL(COUNT(EMPLOYEE_NUMBER), 0)
        INTO IS_NO_TRANSFER
        from XGINF_PAY_GHRS_HISTORY_IF x
       where x.yyyymm = V_YYYYMM
         AND X.SUBSIDIARY = V_CPNY_ID
         AND X.PAY_AREA_NO = V_PAY_AREA_NO
         AND X.TRANSFER_FLAG = 'Y'
            --AND X.TRANSFER_FLAG<>'212738'
         AND X.ATTRIBUTE1 IN (SELECT get_description_code(SE.JOBTYPE_NO)
                                FROM HR_JOB_TYPE_SETUP SE
                               WHERE SE.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                 AND SE.CPNY_ID = V_CPNY_ID);

      ELSE
      select NVL(COUNT(EMPLOYEE_NUMBER), 0)
        INTO IS_NO_TRANSFER
        from XGINF_PAY_GHRS_HISTORY_IF x
       where x.yyyymm = V_YYYYMM
         AND X.SUBSIDIARY = V_CPNY_ID

         AND X.TRANSFER_FLAG = 'Y'
            --AND X.TRANSFER_FLAG<>'212738'
         AND X.ATTRIBUTE1 IN (SELECT get_description_code(SE.JOBTYPE_NO)
                                FROM HR_JOB_TYPE_SETUP SE
                               WHERE SE.JOBTYPE_GROUP_NO = V_JOB_TP_GR
                                 AND SE.CPNY_ID = V_CPNY_ID);
      END IF;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN

        IS_NO_TRANSFER := 0;
    END;


  IF V_CPNY_ID = 'LGECH' THEN

    SELECT T.ORG_NAME_LOCAL
      INTO V_ORG_NAME_LOCAL
      FROM HR_DEPARTMENT T
     WHERE T.CPNY_ID = V_CPNY_ID
       AND T.DEPTID = V_PAY_AREA_NO
       AND ROWNUM = 1;


    IF IS_NO_TRANSFER = 0 THEN

      IF IS_PA_LOCK = 1 THEN
           IF IS_AR_CONFIRM = 1 THEN

                  /* FOR FORMULAR_ROW_TWO IN  PA_GROUP_NO LOOP*/
                  MQ_SND_PAY_GHRS_LGECH(V_JOB_TP_GR, --大区
                                        V_YYYYMM,
                                        --人员类型组
                                        V_PAY_AREA_NO,
                                        'N',
                                        V_OUTPUT_STR);

                  IF V_OUTPUT_STR = 'FALSE' THEN
                    V_OUTPUT_STR := V_ORG_NAME_LOCAL || 'Send failed.';

                  ELSE
                    V_OUTPUT_STR := V_ORG_NAME_LOCAL || 'Send success.';
                  END IF;
          ELSE

            V_OUTPUT_STR := V_ORG_NAME_LOCAL || '考勤未确认,Send failed. ';

          END IF;
      ELSE

        V_OUTPUT_STR := V_ORG_NAME_LOCAL || '工资未确认,Send failed. ';

      END IF;

    ELSE
      V_OUTPUT_STR := V_ORG_NAME_LOCAL || '已传送过,不可再传; ';

    END IF;

  ELSE




    IF IS_NO_TRANSFER = 0 THEN

      IF IS_PA_LOCK = 1 THEN


            IF IS_AR_CONFIRM = 1 THEN

                  MQ_SND_PAY_GHRS_PRODUCE(V_CPNY_ID, V_YYYYMM, V_JOB_TP_GR, V_OUTPUT_STR);

              IF V_OUTPUT_STR = 'FALSE' THEN
                V_OUTPUT_STR := get_wq_name(V_JOB_TP_GR)|| 'Send failed.';

              ELSE
                V_OUTPUT_STR := get_wq_name(V_JOB_TP_GR)|| 'Send success.';
              END IF;
            ELSE

              V_OUTPUT_STR := get_wq_name(V_JOB_TP_GR)|| '考勤未确认,Send failed. ';

            END IF;
      ELSE

        V_OUTPUT_STR := get_wq_name(V_JOB_TP_GR)|| '工资未确认,Send failed. ';

      END IF;

    ELSE
      V_OUTPUT_STR := get_wq_name(V_JOB_TP_GR)|| '已传送过,不可再传; ';

    END IF;



  END IF;

  COMMIT;

EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE(SQLCODE ||
                         '-- PKG_MQ_INFO.MQ_SND_PAY_LGECH ERROR -- ' ||
                         SQLERRM);

end;
/

