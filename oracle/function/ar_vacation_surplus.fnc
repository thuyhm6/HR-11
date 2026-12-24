CREATE OR REPLACE FUNCTION "AR_VACATION_SURPLUS" (IN_YEAR      VARCHAR2,
                                                 IN_PERSON_ID VARCHAR2,
                                                 IN_CPNY_ID   VARCHAR2,
                                                 IN_APPLY_NO  VARCHAR --需要排除的申请（适用修改休假申请）
                                                 ) RETURN NUMBER IS
  /******************************************************************************
     NAME:       AR_VACATION_SURPLUS
     PURPOSE:    年假剩余天数查询

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2014-9-03    weizhengchen    1. modify this function
  /******************************************************************************/
  VAR_VAC      NUMBER := 0;
  VAR_FULI_VAC NUMBER := 0;
  VAR_USE      NUMBER := 0;
  VAR_SURPLUS  NUMBER := 0;
  VAR_CPNY_ID  VARCHAR2(10);
BEGIN
  BEGIN
    --如果法人为空，根据传入的perosn_id获取法人代码
    IF '' = IN_CPNY_ID OR IN_CPNY_ID IS NULL THEN
      SELECT CPNY_ID
        INTO VAR_CPNY_ID
        FROM HR_EMPLOYEE
       WHERE PERSON_ID = IN_PERSON_ID
         AND ROWNUM = 1;
    ELSE
      VAR_CPNY_ID := IN_CPNY_ID;
    END IF;
    --查询年假总数（包括移年，扣除）
    SELECT A.TOT_VAC_CNT + A.LAST_YEAR_VAC
      INTO VAR_VAC
      FROM AR_VAC_EMP A
     WHERE VAC_ID = IN_YEAR
       AND PERSON_ID = IN_PERSON_ID
       AND VAC_TP = 2637;
    --查询福利年假总数（包括福利年假，福利年假调整）
    BEGIN
      SELECT A.TOT_VAC_CNT + A.ADD_VAC
        INTO VAR_FULI_VAC
        FROM AR_VAC_EMP A
       WHERE VAC_ID = IN_YEAR
         AND PERSON_ID = IN_PERSON_ID
         AND VAC_TP = 2648;
    EXCEPTION
      WHEN OTHERS THEN
        VAR_FULI_VAC := 0;
    END;
    --查询已使用年假
    SELECT AR_USE_VACATION_NEW(IN_YEAR,
                               IN_PERSON_ID,
                               VAR_CPNY_ID,
                               IN_APPLY_NO)/8
      INTO VAR_USE
      FROM DUAL;
    --剩余年假=年假+福利年假-已使用
    VAR_SURPLUS := VAR_VAC + VAR_FULI_VAC - VAR_USE;
  EXCEPTION
    WHEN OTHERS THEN
      VAR_SURPLUS := 0;
  END;

  RETURN VAR_SURPLUS;
END AR_VACATION_SURPLUS;
/

