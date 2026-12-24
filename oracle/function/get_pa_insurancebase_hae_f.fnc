CREATE OR REPLACE FUNCTION "GET_PA_INSURANCEBASE_HAE_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                                                        IN_PERSONID VARCHAR2,
                                                                                        IN_OTHERTOTAL NUMBER--其它的补贴项目之和
                                                                                        )
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --保险基数
  VAR_TEMP         NUMBER ;

  /******************************************************************************
     NAME:       GET_PA_INSURANCEBASE_F
     PURPOSE:    获取 保险基数
     保险基数中 职责津贴
     以上个月15号为基准
     如果15号之前发生了职责变化 按照变化后的 如果15号以后变化的 按照变化前的
     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017/12/6  Esprince       1. Created this procedure.

  ******************************************************************************/

BEGIN

    VAR_FEE := IN_OTHERTOTAL ;

    --判断员工职责变化的情况
    BEGIN
      SELECT HEED.ALLOWANCE INTO VAR_TEMP
        FROM HR_EMP_EXP_DAYS HEED
       WHERE HEED.PERSON_ID = IN_PERSONID
         AND HEED.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
         AND HEED.START_DATE = (
             SELECT MAX(T.START_DATE)
               FROM HR_EMP_EXP_DAYS T
              WHERE T.PERSON_ID = IN_PERSONID
              AND T.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
              AND TO_NUMBER(TO_CHAR(T.START_DATE,'DD')) < 15
         );
    EXCEPTION
          WHEN NO_DATA_FOUND THEN
            VAR_TEMP := 0;
        END;

   VAR_FEE := VAR_FEE + VAR_TEMP ;


  RETURN VAR_FEE;
END GET_PA_INSURANCEBASE_HAE_F;
/

