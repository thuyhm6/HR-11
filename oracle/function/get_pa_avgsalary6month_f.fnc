CREATE OR REPLACE FUNCTION "GET_PA_AVGSALARY6MONTH_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                                                        IN_PERSONID VARCHAR2,
                                                                                        IN_CPNY_ID VARCHAR2)
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --基数
  VAR_TEMP         NUMBER ;
  VAR_TEMP2         NUMBER :=0;

  /******************************************************************************
     NAME:       GET_PA_AVGSALARY6MONTH_F
     PURPOSE:    获取六个月的平均工资 工资项目取 保险基数

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017/12/6  Esprince       1. Created this procedure.

  ******************************************************************************/
  -- 工资支付计划游标 取前6个月的
  CURSOR CUS_PAY IS
  SELECT T.PAY_SCHEDULE_NO FROM PA_PAY_SCHEDULE T
        WHERE T.PAY_DATE < (
        SELECT TT.PAY_DATE FROM PA_PAY_SCHEDULE TT
        WHERE TT.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
        )
        AND ROWNUM <= 6;
BEGIN
   IF IN_CPNY_ID = 'HTSV'THEN 
      FOR PAY_ROW IN CUS_PAY LOOP
        BEGIN
          SELECT NVL(PSH.INSURANCE_BASE,0) INTO  VAR_TEMP
          FROM PA_SUMMARY_HTSV PSH
          WHERE PSH.PAY_SCHEDULE_NO = PAY_ROW.PAY_SCHEDULE_NO
             AND PSH.PERSON_ID = IN_PERSONID;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
              VAR_TEMP := 0;
          END;

        VAR_TEMP2 := VAR_TEMP2 + VAR_TEMP ;
      END LOOP;

      VAR_FEE := VAR_TEMP2 / 6 ;
      
   ELSIF IN_CPNY_ID = 'HAE'THEN 
         FOR PAY_ROW IN CUS_PAY LOOP
          BEGIN
            SELECT NVL(PSH.BASIC_SALARY_FORCAL,0) INTO  VAR_TEMP
            FROM PA_SUMMARY_HAE PSH
            WHERE PSH.PAY_SCHEDULE_NO = PAY_ROW.PAY_SCHEDULE_NO
               AND PSH.PERSON_ID = IN_PERSONID;
          EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_TEMP := 0;
            END;

          VAR_TEMP2 := VAR_TEMP2 + VAR_TEMP ;
        END LOOP;

        VAR_FEE := VAR_TEMP2 / 6 ;
   END IF;

  RETURN VAR_FEE;
END GET_PA_AVGSALARY6MONTH_F;
/

