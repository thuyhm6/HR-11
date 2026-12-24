CREATE OR REPLACE FUNCTION "GET_PATAXAFTER_ADD_TSTO" (IN_PERSON_ID   VARCHAR2,
                                           IN_PAY_DATE VARCHAR2,
                                           IN_TAXABLE_INCOME NUMBER,
                                           FLAG NUMBER)
  /******************************************************************************
     NAME:       GET_PATAXAFTER_ADD_TSTO
     PURPOSE:    如果当月先发放过春节奖，当工资应纳税额<0时，则可以结合春节奖计算税给补到工资实发里面

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/10/10   Esprince       1. Created this FUNCTION.

  ******************************************************************************/
  RETURN NUMBER IS
  VAR_RETURN                         NUMBER := 0;
  VAR_SPRFEE_CAL_FEE          NUMBER := 0;
  VAR_SPRFEE_TAX                 NUMBER := 0;
  VAR_TAXABLE_INCOME          NUMBER := 0;
  VAR_TAX_RATE                   NUMBER := 0;
  VAR_REDUCE_NUM                 NUMBER := 0;
  VAR_TEMP                 NUMBER := 0;

BEGIN
  BEGIN
    --获取春节金应发
     SELECT PST.SPRFEE_CAL_FEE,PST.SPRFEE_TAX
     INTO VAR_SPRFEE_CAL_FEE,VAR_SPRFEE_TAX
     FROM PA_SUMMARY_TSTO PST
    WHERE PST.PERSON_ID = IN_PERSON_ID
      AND PST.SALARY_DISTIN = '春节奖'
      AND TO_CHAR(TO_DATE(PST.PAY_DATE,'YYYY/MM/DD'),'YYYYMM') = TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY/MM/DD'),'YYYYMM');
    --结合春节奖计算税金
    IF FLAG = 1 THEN
       VAR_TEMP := ( 3500 - ( IN_TAXABLE_INCOME +3500 ) ) ;
    ELSE
       VAR_TEMP := 3500 - IN_TAXABLE_INCOME ;
    END IF;
    IF VAR_SPRFEE_CAL_FEE < VAR_TEMP OR IN_TAXABLE_INCOME = 0 THEN
      VAR_RETURN := VAR_SPRFEE_TAX ;
    ELSE
      SELECT ( VAR_SPRFEE_CAL_FEE - VAR_TEMP ) / 12 INTO VAR_TAXABLE_INCOME FROM DUAL ;
    
    --计算税率
    /*
    春节金应纳税额 > 0 AND 春节金应纳税额 <= 1500 0.03
        	 	
    春节金应纳税额 > 1500 AND 春节金应纳税额 <= 4500 0.1
        	 	
    春节金应纳税额 > 4500 AND 春节金应纳税额 <= 9000 0.2
        	 	
    春节金应纳税额 > 9000 AND 春节金应纳税额 <= 35000 0.25
        	 	
    春节金应纳税额 > 35000 AND 春节金应纳税额 <= 55000 0.3
        	 	
    春节金应纳税额 > 55000 AND 春节金应纳税额 <= 80000 0.35
 	
    春节金应纳税额 > 80000 0.45
    */
    IF VAR_TAXABLE_INCOME > 0 AND VAR_TAXABLE_INCOME <= 1500 THEN
      VAR_TAX_RATE := 0.03 ;
    ELSIF VAR_TAXABLE_INCOME > 1500 AND VAR_TAXABLE_INCOME <= 4500 THEN
      VAR_TAX_RATE := 0.1 ;
    ELSIF VAR_TAXABLE_INCOME > 4500 AND VAR_TAXABLE_INCOME <= 9000 THEN
      VAR_TAX_RATE := 0.2 ;
    ELSIF VAR_TAXABLE_INCOME > 9000 AND VAR_TAXABLE_INCOME <= 35000 THEN
      VAR_TAX_RATE := 0.25 ;
    ELSIF VAR_TAXABLE_INCOME > 35000 AND VAR_TAXABLE_INCOME <= 55000 THEN
      VAR_TAX_RATE := 0.3 ;
    ELSIF VAR_TAXABLE_INCOME > 55000 AND VAR_TAXABLE_INCOME <= 80000 THEN
      VAR_TAX_RATE := 0.35 ;
    ELSIF VAR_TAXABLE_INCOME > 80000 THEN
      VAR_TAX_RATE := 0.45 ;
    END IF;
    --计算速算扣除数
    /*
    春节金税率 = 0.03 0
    春节金税率 = 0.1 105
    春节金税率 = 0.2 555
    春节金税率 = 0.25 1005
    春节金税率 = 0.3 2755
    春节金税率 = 0.35 5505
 	  春节金税率 = 0.45 13505
    */
    IF VAR_TAX_RATE = 0.03 THEN
      VAR_REDUCE_NUM := 0 ;
    ELSIF VAR_TAX_RATE = 0.1 THEN
      VAR_REDUCE_NUM := 105 ;
    ELSIF VAR_TAX_RATE = 0.2 THEN
      VAR_REDUCE_NUM := 555 ;
    ELSIF VAR_TAX_RATE = 0.25 THEN
      VAR_REDUCE_NUM := 1005 ;
    ELSIF VAR_TAX_RATE = 0.3 THEN
      VAR_REDUCE_NUM := 2755 ;
    ELSIF VAR_TAX_RATE = 0.35 THEN
      VAR_REDUCE_NUM := 5505 ;
    ELSIF VAR_TAX_RATE = 0.45 THEN
      VAR_REDUCE_NUM := 13505 ;
    END IF;
    
    --计算春节奖税后补 春节金税 - ( 应纳税额 * 税率 - 速算扣除数 )
    SELECT VAR_SPRFEE_TAX - ( ( VAR_SPRFEE_CAL_FEE - VAR_TEMP ) * VAR_TAX_RATE - VAR_REDUCE_NUM )INTO VAR_RETURN FROM DUAL ;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      VAR_RETURN := 0;
    WHEN OTHERS THEN
      VAR_RETURN := 0;
  END;

  RETURN VAR_RETURN;
END ;
/

