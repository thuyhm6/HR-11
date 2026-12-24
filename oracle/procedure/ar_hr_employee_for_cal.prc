CREATE OR REPLACE PROCEDURE "AR_HR_EMPLOYEE_FOR_CAL"
-----------LGE 每月考勤结束日 记录每人的信息 每月重复替换
AUTHID CURRENT_USER IS
  VAR_OUTSTR VARCHAR2(1000) := NULL;
  VAR_END_DAY VARCHAR2(30);
  NO_PERMIT EXCEPTION;

  CURSOR CUR_AR_STATISTIC_DATE_PARAM IS
    SELECT AR_STATISTIC_DATE.STAT_NO,
           AR_STATISTIC_DATE.END_DAY,
           AR_STATISTIC_DATE_PARAM.CPNY_ID
      FROM AR_STATISTIC_DATE, AR_STATISTIC_DATE_PARAM
     WHERE AR_STATISTIC_DATE.STAT_NO(+) = AR_STATISTIC_DATE_PARAM.STAT_NO;

BEGIN
  FOR AR_STATISTIC_DATE_PARAM_ROW IN CUR_AR_STATISTIC_DATE_PARAM LOOP
    BEGIN
     if  AR_STATISTIC_DATE_PARAM_ROW.END_DAY = '31'
        then
        SELECT TO_CHAR(LAST_DAY(SYSDATE), 'DD') into    VAR_END_DAY  from dual;
     else
        VAR_END_DAY := AR_STATISTIC_DATE_PARAM_ROW.END_DAY ;
        end if;

      IF  TO_CHAR(SYSDATE, 'DD') = VAR_END_DAY THEN
        ---当前日期是考勤日最后一天
        ----删除HR_EMPLOYEE_FOR_CAL表中当前考勤周期的人
        DELETE FROM HR_EMPLOYEE_FOR_CAL
         WHERE PERSON_ID IN
               (SELECT HR.PERSON_ID
                  FROM HR_EMPLOYEE HR, AR_STATISTIC_EMPTYPE T
                 WHERE
                 HR.EMP_TYPE_CODE = T.EMP_TYPE_CODE(+)
                 AND HR.CPNY_ID = AR_STATISTIC_DATE_PARAM_ROW.CPNY_ID
                 AND T.STAT_NO = AR_STATISTIC_DATE_PARAM_ROW.STAT_NO
                 AND ( hr.date_left IS NULL OR  hr.date_left  >= get_ar_start_date(to_char(sysdate,'YYYYMM'),AR_STATISTIC_DATE_PARAM_ROW.CPNY_ID, AR_STATISTIC_DATE_PARAM_ROW.STAT_NO))
                 )

                 ;
        INSERT INTO HR_EMPLOYEE_FOR_CAL
          (EMPID,
           CHINESE_PINYIN,
           ENGLISH_NAME,
           POSITION_NO,
           DUTY_NO,
           POST_NO,
           POST_GRADE_NO,
           STATUS_CODE,
           DATE_STARTED,
           DATE_LEFT,
           END_PROBATION_DATE,
           EMP_TYPE_CODE,
           CPNY_ID,
           PERSON_ID,
           DEPTNO,
           LOCAL_NAME,
           JOIN_COMPANY_DATE,
           OUTER_WORK_YEAR,
           WORK_AREA,
           JOIN_BLOC_DATE,
           EMP_TP,
           FSE_YN,
           ID_CARD_NO,
           JOB_FAM,
           JOB_GR,
           JOB_TITLE_CD,
           PROB_STRT_DATE,
           SHIFT_GR,
           SHIFT_NO,
           COMM_YN,
           INSRAREA_ID,
           PART_TIME_YN,
           PAY_AREA_CD,
           PROD_TP,
           PROMTR_TP,
           PROMTR_WORK_TP,
           STAR_TP,
           YY_VAC_STD_DATE,
           MANUAL_NUM,
           EMP_OFFICE,
           WHETHER_COMMUNIST,
           WHETHER_THE_UNION_MEMBERS,
           BEFORE_END_PROBATION_DATE,
           DATE_RETIRE,
           EVS_TYPE_CODE,
           ASSIGNMENT_CATEGORY,
           INSRAREA_ID_INS,
           CREATE_DATE,
           CREATED_BY,
           ACTIVITY,
           EMP_TYPE_START_DATE )
          SELECT EMPID,
                 CHINESE_PINYIN,
                 ENGLISH_NAME,
                 POSITION_NO,
                 DUTY_NO,
                 POST_NO,
                 POST_GRADE_NO,
                 STATUS_CODE,
                 DATE_STARTED,
                 DATE_LEFT,
                 END_PROBATION_DATE,
                 EMP_TYPE_CODE,
                 CPNY_ID,
                 PERSON_ID,
                 DEPTNO,
                 LOCAL_NAME,
                 JOIN_COMPANY_DATE,
                 OUTER_WORK_YEAR,
                 WORK_AREA,
                 JOIN_BLOC_DATE,
                 EMP_TP,
                 FSE_YN,
                 ID_CARD_NO,
                 JOB_FAM,
                 JOB_GR,
                 JOB_TITLE_CD,
                 PROB_STRT_DATE,
                 SHIFT_GR,
                 SHIFT_NO,
                 COMM_YN,
                 INSRAREA_ID,
                 PART_TIME_YN,
                 PAY_AREA_CD,
                 PROD_TP,
                 PROMTR_TP,
                 PROMTR_WORK_TP,
                 STAR_TP,
                 YY_VAC_STD_DATE,
                 MANUAL_NUM,
                 EMP_OFFICE,
                 WHETHER_COMMUNIST,
                 WHETHER_THE_UNION_MEMBERS,
                 BEFORE_END_PROBATION_DATE,
                 DATE_RETIRE,
                 EVS_TYPE_CODE,
                 ASSIGNMENT_CATEGORY,
                 INSRAREA_ID_INS,
                 SYSDATE,
                 'SYS',
                 '1',
                 EMP_TYPE_START_DATE
            FROM HR_EMPLOYEE D
           WHERE   D.PERSON_ID IN
               (SELECT HR.PERSON_ID
                  FROM HR_EMPLOYEE HR, AR_STATISTIC_EMPTYPE T
                 WHERE
                 HR.EMP_TYPE_CODE = T.EMP_TYPE_CODE(+)
                 AND HR.CPNY_ID = AR_STATISTIC_DATE_PARAM_ROW.CPNY_ID
                 AND T.STAT_NO = AR_STATISTIC_DATE_PARAM_ROW.STAT_NO
                 AND ( hr.date_left IS NULL OR  hr.date_left  >= get_ar_start_date(to_char(sysdate,'YYYYMM'),AR_STATISTIC_DATE_PARAM_ROW.CPNY_ID, AR_STATISTIC_DATE_PARAM_ROW.STAT_NO))
                 )


                 ;


       VAR_OUTSTR :=  AR_STATISTIC_DATE_PARAM_ROW.CPNY_ID ||'月考勤结束日'||get_global_name(AR_STATISTIC_DATE_PARAM_ROW.STAT_NO,'zh') ||'  员工人的信息记录完成';

       AUTO_PROC_LOG_PROC('AR_HR_EMPLOYEE_FOR_CAL',VAR_OUTSTR);
     END IF;
    END;
  END LOOP;
   COMMIT;


END;
/

