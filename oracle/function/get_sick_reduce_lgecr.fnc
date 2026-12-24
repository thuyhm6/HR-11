CREATE OR REPLACE FUNCTION "GET_SICK_REDUCE_LGECR" (IN_PERSON_ID    VARCHAR2,
                                                   IN_CPNY_ID      VARCHAR2,
                                                   IN_AR_MONTHSTR  VARCHAR2,
                                                   IN_STAT_NO      VARCHAR2,
                                                   IN_DATE_STARTED DATE,
                                                   IN_HOUR_SALARY  NUMBER)
  RETURN NUMBER IS
  VAR_RESULT    NUMBER; --病假扣减
  VAR_START_STR VARCHAR2(10); --考勤周期开始日期
  VAR_END_STR   VARCHAR2(10); --考勤周期结束日期
  VAR_RESULT_LEAVE NUMBER; --长期病假天数
BEGIN
  --获取当月考勤的开始和结束日期
  SELECT TO_CHAR(get_Ar_Start_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                 'YYYY/MM/DD'),
         TO_CHAR(get_Ar_End_date(IN_AR_MONTHSTR, IN_CPNY_ID, IN_STAT_NO),
                 'YYYY/MM/DD')
    INTO VAR_START_STR, VAR_END_STR
    FROM DUAL;


    --获取长期病假申请小于6个月的时候和大于6个月分开计算（先是小于6个月的）
    --目前是从休假申请表里面查长期病假已经审批通过的
SELECT APPLY_LENGTH INTO VAR_RESULT_LEAVE FROM(
SELECT AL.APPLY_LENGTH
  FROM ESS_LEAVE_APPLY_TB AL
 WHERE AL.APPLY_TYPE = 'PERSON'
   AND AL.PERSON_ID = IN_PERSON_ID
   AND AL.Leave_Type_Code = '15822'
   AND AL.AFFIRM_FLAG = '1'
   AND ((TO_CHAR(VAR_START_STR,'YYYYMMDD') BETWEEN TO_CHAR(AL.LEAVE_FROM_TIME,'YYYYMMDD') AND TO_CHAR(AL.LEAVE_TO_TIME,'YYYYMMDD')) OR
   ((TO_CHAR(VAR_END_STR,'YYYYMMDD') BETWEEN TO_CHAR(AL.LEAVE_FROM_TIME,'YYYYMMDD') AND TO_CHAR(AL.LEAVE_TO_TIME,'YYYYMMDD'))))
UNION
SELECT ALB.APPLY_LENGTH
  FROM ESS_LEAVE_APPLY_TB       AL,
       ESS_LEAVE_APPLY_TB_BATCH ALB
 WHERE AL.APPLY_NO = ALB.APPLY_NO
   AND ALB.PERSON_ID = IN_PERSON_ID
   AND ALB.LEAVE_TYPE_CODE = '15822'
   AND AL.APPLY_TYPE = 'BATCH'
   AND AL.AFFIRM_FLAG = '1'
    AND ((TO_CHAR(VAR_START_STR,'YYYYMMDD') BETWEEN TO_CHAR(AL.LEAVE_FROM_TIME,'YYYYMMDD') AND TO_CHAR(AL.LEAVE_TO_TIME,'YYYYMMDD')) OR
        ((TO_CHAR(VAR_END_STR,'YYYYMMDD') BETWEEN TO_CHAR(AL.LEAVE_FROM_TIME,'YYYYMMDD') AND TO_CHAR(AL.LEAVE_TO_TIME,'YYYYMMDD')))));

  IF VAR_RESULT_LEAVE/30 < 6 THEN
  SELECT NVL(SUM(IN_HOUR_SALARY * AR_DETAIL.QUANTITY * CASE
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) < 2 THEN
                0.4
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 2 AND 4 THEN
                0.3
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 4 AND 6 THEN
                0.2
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 6 AND 8 THEN
                0.1
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) > 8 THEN
                0
             END),
             0)
    INTO VAR_RESULT
    FROM AR_DETAIL_LGECR AR_DETAIL
   WHERE AR_DETAIL.PERSON_ID = IN_PERSON_ID
     AND AR_DETAIL.AR_DATE_STR BETWEEN VAR_START_STR AND VAR_END_STR
     AND AR_DETAIL.ITEM_NO = 141464;
     ELSE
         SELECT NVL(SUM(IN_HOUR_SALARY * AR_DETAIL.QUANTITY * CASE
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 0.5 AND 1 THEN
                0.6
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) BETWEEN 1 AND 3 THEN
                0.5
               WHEN ROUND(MONTHS_BETWEEN(TO_DATE(AR_DETAIL.AR_DATE_STR,
                                                 'YYYY/MM/DD'),
                                         IN_DATE_STARTED+1) / 12,
                          2) > 3 THEN
                0.4
             END),
             0)
    INTO VAR_RESULT
    FROM AR_DETAIL_LGECR AR_DETAIL
   WHERE AR_DETAIL.PERSON_ID = IN_PERSON_ID
     AND AR_DETAIL.AR_DATE_STR BETWEEN VAR_START_STR AND VAR_END_STR
     AND AR_DETAIL.ITEM_NO = 141464;
     END IF;
   RETURN VAR_RESULT;
END GET_SICK_REDUCE_LGECR;
/

