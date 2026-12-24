CREATE OR REPLACE FUNCTION "GET_NEXT_CONTRACT_DATE" (
   in_person_id         VARCHAR2,
   in_cpny_id           VARCHAR2
)
   RETURN VARCHAR2
IS
   var_contract_date   VARCHAR2(10);
/******************************************************************************
   NAME    :    -- GET_CONTRACT_DATE
   PURPOSE :    -- 得到此员工的最后的合同到期日
   IMPUT   :    -- in_person_id 员工号,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- system
   CreateDate : -- 2013-01-17 11:50:52
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

******************************************************************************/
BEGIN
     BEGIN
        SELECT TO_CHAR(NVL(END_CONTRACT_DATE,TO_DATE('9999-12-31','YYYY-MM-DD'))+1,'YYYY-MM-DD')
          INTO var_contract_date
          FROM (SELECT *
                  FROM HR_CONTRACT HC
                 WHERE HC.PERSON_ID IN
                       (SELECT PERSON_ID
                          FROM HR_EMPLOYEE
                         WHERE CPNY_ID = nvl(in_cpny_id, 'C01'))
                   AND PERSON_ID = in_person_id
                 ORDER BY HC.START_CONTRACT_DATE DESC, HC.END_CONTRACT_DATE DESC) T
         WHERE ROWNUM = 1;
     EXCEPTION
        WHEN NO_DATA_FOUND
        THEN
           var_contract_date := to_char(sysdate,'yyyy-mm-dd');
     END;

   RETURN var_contract_date;
END ;
/

