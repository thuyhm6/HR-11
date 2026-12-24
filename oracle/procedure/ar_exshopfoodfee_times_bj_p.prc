CREATE OR REPLACE PROCEDURE "AR_EXSHOPFOODFEE_TIMES_BJ_P" (IN_PAY_SCHEDULE_NO  IN NUMBER --工资支付计划No
                                                          )
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       AR_EXSHOPFOODFEE_TIMES_BJ_P
     PURPOSE:    北京法人 店铺制造和店铺营业的员工 出勤时间+加班时间大于等于11小时则再多加一次餐补次数（之前 ）
                 
                北京法人 店铺制造和店铺营业的员工 加班时间大于等于4小时则再多加一次餐补次数（现在）
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2016/12/2   Esprince       1. Created this procedure.

  ******************************************************************************/
  VAR_TIMES             NUMBER :=0;
  -- 人员游标
  CURSOR CUS_EMP IS
    SELECT AR.PERSON_ID,AR.AR_START_DATE,AR.AR_END_DATE
      FROM AR_SUMMARY_HTSV AR
     WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND AR.POST_GRADE_GROUP IN ('店铺营业', '店铺制造');
BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  DBMS_OUTPUT.ENABLE(5000000);

  FOR EMP_ROW IN CUS_EMP LOOP
    
    BEGIN
      --出勤时间+加班时间大于等于11小时则再多加一次餐补次数（前）
      /**SELECT COUNT(A.PERSON_ID) INTO VAR_TIMES FROM (
      SELECT AD.PERSON_ID
         FROM AR_DETAIL_HTSV AD
        WHERE AD.PERSON_ID = EMP_ROW.PERSON_ID
           AND AD.AR_DATE_STR BETWEEN EMP_ROW.AR_START_DATE AND EMP_ROW.AR_END_DATE
           AND AD.ITEM_NO IN (141439,141444,141445,141446)
       GROUP BY AD.PERSON_ID,AD.AR_DATE_STR
       HAVING SUM(AD.QUANTITY) >= 11 )A;**/
       
       --加班时间大于等于4小时则再多加一次餐补次数（现在 ）
       SELECT COUNT(1) INTO VAR_TIMES
                           FROM AR_DETAIL_HTSV AD
                          WHERE PERSON_ID = EMP_ROW.PERSON_ID
                          AND AD.AR_DATE_STR BETWEEN EMP_ROW.AR_START_DATE AND EMP_ROW.AR_END_DATE
                          AND ITEM_NO IN ('14016214',
                                          '80000249', 
                                          '14015981',
                                          '278598', 
                                          '218198',
                                          '141444',
                                          '141445',
                                          '141446', 
                                          '141452',
                                          '141453',
                                          '14016213',
                                          '80000237')
                          AND QUANTITY >= 4;
     EXCEPTION
      WHEN NO_DATA_FOUND THEN  VAR_TIMES := 0 ;
      WHEN OTHERS THEN VAR_TIMES := 0 ;
     END;
     --DBMS_OUTPUT.put_line ('PERSON_ID=='|| EMP_ROW.PERSON_ID||'    VAR_TIMES=='|| VAR_TIMES);
     UPDATE AR_SUMMARY_HTSV AR
         SET AR.MEAL_ALLOWANCE_DAYS = AR.MEAL_ALLOWANCE_DAYS + VAR_TIMES
       WHERE AR.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
          AND AR.PERSON_ID = EMP_ROW.PERSON_ID ;
         
  END LOOP;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

