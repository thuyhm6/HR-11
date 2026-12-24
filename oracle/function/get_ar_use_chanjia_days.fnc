CREATE OR REPLACE FUNCTION "GET_AR_USE_CHANJIA_DAYS" ( IN_PAY_DATE     IN VARCHAR2,
                                                       IN_PERSONID   VARCHAR2,
                                                       IN_CNPY_ID VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --使用产假天数
  V_STR            VARCHAR2(2000);

  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
  -- 公司日历游标
BEGIN
  BEGIN
    SELECT (CHANJIA+CHANJIA1) INTO v_days
    FROM (SELECT COUNT(PK_NO) CHANJIA FROM V_AR_DETAIL_TOTAL
         WHERE PERSON_ID = IN_PERSONID
              AND ACTIVITY = '1'
              AND ITEM_NO = '141461'
    ) ADTA,(SELECT COUNT(APPLY_NO) CHANJIA1 FROM ESS_LEAVE_APPLY_TB
         WHERE AFFIRM_FLAG IN('14014306','14014307')
         AND CPNY_ID = IN_CNPY_ID
         AND LEAVE_TYPE_CODE = '27'
         AND ACTIVITY = '1'
    ) EL;
   
  EXCEPTION 
         WHEN NO_DATA_FOUND
         THEN
            v_days := 0;
      END;

  RETURN v_days;
END ;
/

