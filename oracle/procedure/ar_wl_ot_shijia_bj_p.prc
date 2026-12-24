CREATE OR REPLACE PROCEDURE "AR_WL_OT_SHIJIA_BJ_P" (IN_PAY_SCHEDULE_NO  IN NUMBER --工资支付计划No
                                                          )
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       AR_WL_OT_SHIJIA_BJ_P
     PURPOSE:    物流员工 汇总平日加班时 实际工时减去法定工时后为加班时间 如果当月有事假 则用加班时间冲抵事假
                      库房及以下部门的人并且职种是现场物流的
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/12/2   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_WORKHOUR             NUMBER :=0;--工作工时
  VAR_EXOTHOUR             NUMBER :=0;--工作工时减去法定工时
  VAR_TEMPHOUR             NUMBER :=0;--临时时数
  -- 人员考勤信息游标
  CURSOR CUS_EMP IS
    SELECT AR.PERSON_ID,AR.AR_START_DATE,AR.AR_END_DATE,AR.WORKHOURS_STD,AR.WEEKDAY_OT_TOTAL,
            AR.TOTAL_PERSONAL_LEAVE
      FROM AR_SUMMARY_HTSV AR
     WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
        AND AR.POSITION_NAME = '现场物流'
        AND EXISTS (SELECT B1.DEPTID
                  FROM HR_DEPARTMENT B1
				         WHERE B1.DEPTNO = AR.DEPTNO
				         START WITH B1.DEPTNO = 'BJ060301'
				       CONNECT BY PRIOR B1.DEPTNO = B1.PARENT_DEPT_NO);
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);

  FOR EMP_ROW IN CUS_EMP LOOP
    BEGIN
      --实际工时减去法定工时后为加班时间 如果当月有事假 则用加班时间冲抵事假
      SELECT COUNT(AD.PERSON_ID)*8 INTO VAR_WORKHOUR
         FROM AR_DETAIL_HTSV AD
        WHERE AD.PERSON_ID = EMP_ROW.PERSON_ID
           AND AD.AR_DATE_STR BETWEEN EMP_ROW.AR_START_DATE AND EMP_ROW.AR_END_DATE
           AND GET_GLOBAL_NAME(AD.SHIFT_NO,'zh') NOT LIKE '%休息%' ;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN  VAR_WORKHOUR := 0 ;
      WHEN OTHERS THEN VAR_WORKHOUR := 0 ;
     END;
     --获取超出的工时 + 当月已经产生的加班
     VAR_EXOTHOUR := ( VAR_WORKHOUR - EMP_ROW.WORKHOURS_STD ) + EMP_ROW.WEEKDAY_OT_TOTAL ;
     --如果加班小时数大于0
     IF VAR_EXOTHOUR > 0 THEN
       --如果事假大于0 则需要用加班时间抵扣事假
       IF EMP_ROW.TOTAL_PERSONAL_LEAVE > 0 THEN
         --如果超出的工时大于当月事假总数
         IF VAR_EXOTHOUR >= EMP_ROW.TOTAL_PERSONAL_LEAVE THEN
           --更新加班时数
           VAR_TEMPHOUR := VAR_EXOTHOUR - EMP_ROW.TOTAL_PERSONAL_LEAVE ;
           UPDATE AR_SUMMARY_HTSV AR
               SET AR.WEEKDAY_OT_TOTAL = VAR_TEMPHOUR
            WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
               AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
           --更新事假为0
           UPDATE AR_SUMMARY_HTSV AR
               SET AR.TOTAL_PERSONAL_LEAVE = 0,
                    AR.SHORT_PERSONAL_LEAVE = 0,
                    AR.LONG_PERSONAL_LEAVE = 0,
                    AR.MONTH_PERSONAL_LEAVE = 0
            WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
               AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
         ELSE--如果小于事假
           VAR_TEMPHOUR := EMP_ROW.TOTAL_PERSONAL_LEAVE - VAR_EXOTHOUR;
           --先把当月加班更新为0
           UPDATE AR_SUMMARY_HTSV AR
               SET AR.WEEKDAY_OT_TOTAL = 0
            WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
               AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
           --如果剩余事假时数小于等于40
           IF VAR_TEMPHOUR <= 40 THEN
             UPDATE AR_SUMMARY_HTSV AR
                 SET AR.TOTAL_PERSONAL_LEAVE = VAR_TEMPHOUR,
                      AR.SHORT_PERSONAL_LEAVE = VAR_TEMPHOUR,
                      AR.LONG_PERSONAL_LEAVE = 0,
                      AR.MONTH_PERSONAL_LEAVE = 0
              WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                 AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
           ELSE
             UPDATE AR_SUMMARY_HTSV AR
                 SET AR.TOTAL_PERSONAL_LEAVE = VAR_TEMPHOUR,
                      AR.SHORT_PERSONAL_LEAVE = 0,
                      AR.LONG_PERSONAL_LEAVE = VAR_TEMPHOUR,
                      AR.MONTH_PERSONAL_LEAVE = 0
              WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
                 AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
           END IF;
         END IF;
       ELSE--如果当月没有事假 则直接把超出的工时更新到当月汇总的平时加班中
         UPDATE AR_SUMMARY_HTSV AR
             SET AR.WEEKDAY_OT_TOTAL = VAR_EXOTHOUR
          WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
             AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
       END IF ;
     END IF ;

  END LOOP;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

