CREATE OR REPLACE FUNCTION "GET_AR_SHENGYU_CHANJIA_DAYS" ( IN_PAY_DATE     IN VARCHAR2,
                                                       IN_PERSONID   VARCHAR2,
                                                       IN_CNPY_ID VARCHAR2,
                                                       IN_TYPE VARCHAR2,
                                                       IN_NUMBER VARCHAR2)
  RETURN NUMBER IS
  v_days           NUMBER := 0; --使用产假天数
  V_STR            VARCHAR2(2000);
  V_shengYu        NUMBER := 0;  --剩余产假天数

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
    IF IN_CNPY_ID = 'SPC_SH' OR IN_CNPY_ID = 'SPC_HZ' OR IN_CNPY_ID = 'SPC_NJ' THEN
         IF IN_TYPE = '14016132' THEN
           V_shengYu := 128 - v_days;
         ELSIF IN_TYPE = '14016133' THEN
           V_shengYu := 143 - v_days;
         ELSIF IN_TYPE = '14016134' THEN
           V_shengYu := 15 - v_days;
         ELSIF IN_TYPE = '14016135' THEN
           V_shengYu := 42 - v_days;
         ELSIF IN_TYPE = '14016136' THEN
               IF IN_NUMBER > 0 THEN
                  V_shengYu := 128 + ((IN_NUMBER-1) * 15) - v_days;
               ELSE
                 V_shengYu := 128  - v_days;
                END IF;
         ELSE
           V_shengYu := 0;
         END IF;
     ELSIF IN_CNPY_ID = 'SPC_DL' THEN
          IF IN_TYPE = '14016132' THEN
           V_shengYu := 158 - v_days;
          ELSIF IN_TYPE = '14016383' THEN
           V_shengYu := 173 - v_days;
          ELSIF IN_TYPE = '14016136' THEN
               IF IN_NUMBER > 0 THEN
                  V_shengYu := 158 + ((IN_NUMBER-1) * 15) - v_days;
               ELSE
                 V_shengYu := 158  - v_days;
                END IF;
          ELSE
           V_shengYu := 0;
         END IF;
      END IF;
  EXCEPTION 
         WHEN NO_DATA_FOUND
         THEN
            V_shengYu := 0;
      END;

  RETURN V_shengYu;
END ;
/

