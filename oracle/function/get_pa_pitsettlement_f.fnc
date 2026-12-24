CREATE OR REPLACE FUNCTION "GET_PA_PITSETTLEMENT_F" ( IN_PAY_SCHEDULE_NO   NUMBER,
                                                                                        IN_PERSONID VARCHAR2,
                                                                                        IN_CPNY_ID VARCHAR2)
  RETURN NUMBER IS
  VAR_FEE           NUMBER := 0; --数值
  VAR_LASTYEAR         NUMBER ;--上一年度
  VAR_COUNT        NUMBER :=0;--计数
  VAR_INCOME_BEFORE_TAX   NUMBER :=0;--税前工资
  VAR_INSURANCE_PER   NUMBER :=0;--个人社保合计
  VAR_TAX_STD   NUMBER :=0;--扣税基数
  VAR_TAX_PER   NUMBER :=0;--个人所得税
  VAR_IB_TAX_TOTAL   NUMBER :=0;--税前工资累计
  VAR_INS_PER_TOTAL   NUMBER :=0;--个人社保合计累计
  VAR_TAX_STD_TOTAL   NUMBER :=0;--扣税基数累计
  VAR_TAX_PER_TOTAL   NUMBER :=0;--个人所得税累计
  
  /*如果修改了 “应纳税所得额” “的计算公式*/
  /*需要再此声明需要 + 或者 - 的项目*/
  VAR_P_ONLY_FOR_DEDUCT_TAX NUMBER :=0;               --扣税项目
  VAR_OT_SALARY_NOT_PIT NUMBER :=0;                   --加班免税项目
  VAR_P_WELFARE NUMBER :=0;                           --Welfare
  VAR_TRADE_UNION NUMBER := 0;                        --工会费个人
  VAR_P_MEAL_ALLOWANCE NUMBER := 0;                   --餐贴
  VAR_OTHER_PLUS_TOTAL   NUMBER :=0;                  --其他算税项目合计
  VAR_OTHER_MINUS_TOTAL NUMBER :=0;                   --其他免税项目合计
  
  /*变化特殊扣税个数*/
  VAR_TAX_FAMILY_CHANGE_CNT NUMBER :=0;              --变化的特殊扣税人数
  VAR_TAX_FAMILY_CHANGE_TOTAL NUMBER :=0;            --变化的特殊扣税人数总计
  VAR_TAX_FAMILY_OLD_CNT NUMBER :=0;                 --计算工资时的特殊扣税人数
  VAR_TAX_FAMILY_OLD_TOTAL NUMBER :=0;               --计算工资时的特殊扣税人数总计
  VAR_P_TAX_DEDUCT_STD NUMBER :=0;                   --扣税基准
  VAR_P_TAX_FAMILY_DEDUCT_STD NUMBER :=0;            --特殊扣税基准
  VAR_TAX_STD_CHANGE_TOTAL NUMBER :=0;               --变更特殊扣税人数计算出来的扣税基数
  
  VAR_TAXABLE_INCOME NUMBER :=0;--应纳税额合计
  VAR_TAX_RAT           NUMBER :=0;--个税税率
  VAR_TAX_PER_TOTAL_FORCAL  NUMBER :=0;--个税合计(计算)

  /******************************************************************************
     NAME:       GET_PA_PITSETTLEMENT_F
     PURPOSE:   个人所得税年度核算
     每年一到三月中会有一个月计算 去年12月到今年11月(按照支付日期1.10-12.10)
     税前总数 - 社保总数 - 扣税基准总数 计算出总的应纳税额
     总的应纳税额 / 12 得到平均 应纳税额 然后计算税后再乘以 12 计算出 去年应该上的税金总数
     用 去年应该上的税金总数 跟 实际每个月工资里面的个税的总和做对比 多退少补
     去年12月到今年11月(按照支付日期1.10-12.10) 里 不满12个月的 则不用计算这个

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2017/12/14 Esprince       1. Created this procedure.

  ******************************************************************************/
  -- 工资支付计划游标
  CURSOR CUS_PAY(P_S_DATE VARCHAR2,P_E_DATE VARCHAR2) IS
  SELECT T.PAY_SCHEDULE_NO FROM PA_PAY_SCHEDULE T
        WHERE T.CPNY_ID = IN_CPNY_ID
           AND T.SALARY_DISTIN_NO = 14015882
           AND TO_CHAR(T.PAY_DATE,'YYYYMM') BETWEEN P_S_DATE AND P_E_DATE
           AND T.PAY_SCHEDULE_NO IN (SELECT PAY_SCHEDULE_NO 
                                       FROM PA_SUMMARY_HTSV PA 
                                      WHERE PA.PERSON_ID = IN_PERSONID);
BEGIN

    --1.判断员工是否满12个月 不满12个月则为0
    --1.1 先根据IN_PAY_SCHEDULE_NO获取支付日期所在的年的上一年
    SELECT TO_NUMBER(TO_CHAR(PPS.PAY_DATE,'YYYY'))-1 
      INTO VAR_LASTYEAR
      FROM PA_PAY_SCHEDULE PPS 
     WHERE PPS.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO ;
     
    --1.2 判断是否够12月
    /*SELECT COUNT(PPS.PAY_SCHEDULE_NO) INTO VAR_COUNT FROM PA_PAY_SCHEDULE PPS
    WHERE PPS.CPNY_ID = IN_CPNY_ID
       AND PPS.SALARY_DISTIN_NO = 14015882
       AND TO_CHAR(PPS.PAY_DATE,'YYYYMM') BETWEEN VAR_LASTYEAR||'01' AND VAR_LASTYEAR||'12';*/
    --1.3不满12月则不用计算
    --IF VAR_COUNT = 12 THEN

       IF IN_CPNY_ID = 'HTSV' THEN
         
         /*查询需要核对的月份,不一定是12个月*/ 
         SELECT COUNT(PA.PAY_SCHEDULE_NO)
          INTO VAR_COUNT
          FROM PA_SUMMARY_HTSV PA
         WHERE PA.PERSON_ID = IN_PERSONID
           AND PA.SALARY_DISTIN_NO = 14015882
           AND TO_CHAR(TO_DATE(PA.PAY_DATE,'YYYY-MM-DD'),'YYYYMM') BETWEEN VAR_LASTYEAR||'01' AND VAR_LASTYEAR||'12';
       
         --2 获取12个月的 税前工资、个人社保合计、扣税基数总和、个人所得税
         FOR PAY_ROW IN CUS_PAY(VAR_LASTYEAR||'01',VAR_LASTYEAR||'12') LOOP

          BEGIN
            SELECT NVL(PSH.INCOME_BEFORE_TAX,0) ,
                      NVL(PSH.PERSONAL_INS_TOTAL,0) ,
                      NVL(PSH.P_TAX_DEDUCT_STD,0)+NVL(PSH.P_TAX_FAMILY_DEDUCT_STD,0)*NVL(PSH.P_TAX_FAMILY_DEDUCT_COUNT,0) ,
                      NVL(PSH.P_TAX_FAMILY_DEDUCT_COUNT, 0),
                      NVL(PSH.P_TAX_DEDUCT_STD ,0),
                      NVL(PSH.P_TAX_FAMILY_DEDUCT_STD ,0),
                      NVL(PSH.PERSONAL_TAX,0),
                      NVL(PSH.P_ONLY_FOR_DEDUCT_TAX, 0),
                      NVL(PSH.OT_SALARY_NOT_PIT, 0),
                      NVL(PSH.P_WELFARE, 0),
                      NVL(PSH.TRADE_UNION, 0),
                      NVL(PSH.P_MEAL_ALLOWANCE, 0)
               INTO  VAR_INCOME_BEFORE_TAX,
                     VAR_INSURANCE_PER,
                     VAR_TAX_STD,
                     VAR_TAX_FAMILY_OLD_CNT,
                     VAR_P_TAX_DEDUCT_STD,
                     VAR_P_TAX_FAMILY_DEDUCT_STD,
                     VAR_TAX_PER,
                     VAR_P_ONLY_FOR_DEDUCT_TAX,
                     VAR_OT_SALARY_NOT_PIT,
                     VAR_P_WELFARE,
                     VAR_TRADE_UNION,
                     VAR_P_MEAL_ALLOWANCE
               FROM PA_SUMMARY_HTSV PSH
             WHERE PSH.PAY_SCHEDULE_NO = PAY_ROW.PAY_SCHEDULE_NO
                AND PSH.PERSON_ID = IN_PERSONID;
          EXCEPTION
              WHEN NO_DATA_FOUND THEN
                VAR_INCOME_BEFORE_TAX := 0;
                VAR_INSURANCE_PER := 0;
                VAR_TAX_STD := 0;
                VAR_TAX_FAMILY_OLD_CNT := 0;
                VAR_P_TAX_DEDUCT_STD := 0;
                VAR_P_TAX_FAMILY_DEDUCT_STD := 0;
                VAR_TAX_PER := 0;
                VAR_P_ONLY_FOR_DEDUCT_TAX := 0;
                VAR_OT_SALARY_NOT_PIT := 0;
                VAR_P_WELFARE := 0;
                VAR_TRADE_UNION := 0;
                VAR_P_MEAL_ALLOWANCE := 0;
            END;
            
            VAR_IB_TAX_TOTAL := VAR_IB_TAX_TOTAL + VAR_INCOME_BEFORE_TAX;
            VAR_INS_PER_TOTAL := VAR_INS_PER_TOTAL + VAR_INSURANCE_PER;
            VAR_TAX_STD_TOTAL := VAR_TAX_STD_TOTAL + VAR_TAX_STD;
            VAR_TAX_FAMILY_OLD_TOTAL := VAR_TAX_FAMILY_OLD_TOTAL + VAR_TAX_FAMILY_OLD_CNT;
            VAR_TAX_PER_TOTAL := VAR_TAX_PER_TOTAL + VAR_TAX_PER;
            VAR_OTHER_PLUS_TOTAL := VAR_OTHER_PLUS_TOTAL + VAR_P_ONLY_FOR_DEDUCT_TAX;
            VAR_OTHER_MINUS_TOTAL := VAR_OTHER_MINUS_TOTAL + VAR_OT_SALARY_NOT_PIT + VAR_P_WELFARE 
                                                           + VAR_TRADE_UNION + VAR_P_MEAL_ALLOWANCE;
                                                           
            --根据新的特殊扣税个数,重新计算扣税基准总和
            BEGIN
                SELECT SUM(NVL(P.RETURN_VALUE, 0))
                    INTO VAR_TAX_FAMILY_CHANGE_CNT   --变更后的特殊扣税人数
                  FROM PA_PARAM_DATA P
                 WHERE P.PARAM_NO = (SELECT PARAM_NO
                                      FROM PA_PARAM_ITEM_PARAM
                                     WHERE CPNY_ID = IN_CPNY_ID
                                       AND PARAM_ITEM_NO = '540139'  
                                       AND ACTIVITY = 1)
                   AND P.ACTIVITY = 1
                   AND P.PERSON_ID = IN_PERSONID
                   AND (SELECT TO_DATE(TO_CHAR(PPS.PAY_DATE,'YYYYMM'),'YYYYMM') 
                          FROM PA_PAY_SCHEDULE PPS 
                         WHERE PPS.PAY_SCHEDULE_NO = PAY_ROW.PAY_SCHEDULE_NO) BETWEEN TO_DATE(P.START_MONTH,'MMYYYY') 
                                                                              AND NVL(TO_DATE(END_MONTH,'MMYYYY'),TO_DATE('129999','MMYYYY'));
                                                                                                                              
                      VAR_TAX_FAMILY_CHANGE_TOTAL :=  VAR_TAX_FAMILY_CHANGE_TOTAL  +  VAR_TAX_FAMILY_CHANGE_CNT;
                      
               /*相加每个月变更扣税个数后的 扣税基准总和*/                                                                                                         
               VAR_TAX_STD_CHANGE_TOTAL :=  VAR_TAX_STD_CHANGE_TOTAL + VAR_P_TAX_DEDUCT_STD + VAR_P_TAX_FAMILY_DEDUCT_STD *  VAR_TAX_FAMILY_CHANGE_CNT;                                                                         
                      
              END;
            
          END LOOP;
          
          --计算出总的应纳税额 总的应纳税额 / 12 得到平均 应纳税额 然后计算税后再乘以 12 计算出 去年应该上的税金总数
          IF VAR_TAX_FAMILY_CHANGE_TOTAL > 0 AND VAR_TAX_FAMILY_CHANGE_TOTAL <> VAR_TAX_FAMILY_OLD_TOTAL THEN
                   VAR_TAXABLE_INCOME := ( VAR_IB_TAX_TOTAL - VAR_INS_PER_TOTAL - VAR_TAX_STD_CHANGE_TOTAL 
                                           + VAR_OTHER_PLUS_TOTAL - VAR_OTHER_MINUS_TOTAL) / VAR_COUNT; --12
          ELSE
                   VAR_TAXABLE_INCOME := ( VAR_IB_TAX_TOTAL - VAR_INS_PER_TOTAL - VAR_TAX_STD_TOTAL 
                                           + VAR_OTHER_PLUS_TOTAL - VAR_OTHER_MINUS_TOTAL) / VAR_COUNT; --12
          END IF;
          
          --通过平均应纳税额，找出对应税率
          IF VAR_TAXABLE_INCOME > 0 AND VAR_TAXABLE_INCOME <= 5000000 THEN
             VAR_TAX_RAT := 0.05;
          ELSIF VAR_TAXABLE_INCOME  > 5000000 AND VAR_TAXABLE_INCOME <= 10000000  THEN
             VAR_TAX_RAT := 0.1;
          ELSIF VAR_TAXABLE_INCOME  > 10000000 AND VAR_TAXABLE_INCOME <= 18000000  THEN
             VAR_TAX_RAT := 0.15;
          ELSIF VAR_TAXABLE_INCOME  > 18000000 AND VAR_TAXABLE_INCOME <= 32000000  THEN
             VAR_TAX_RAT := 0.2;
          ELSIF VAR_TAXABLE_INCOME  > 32000000 AND VAR_TAXABLE_INCOME <= 52000000  THEN
             VAR_TAX_RAT := 0.25;
          ELSIF VAR_TAXABLE_INCOME  > 52000000 AND VAR_TAXABLE_INCOME <= 80000000  THEN
             VAR_TAX_RAT := 0.3;
          ELSIF VAR_TAXABLE_INCOME  > 80000000  THEN
             VAR_TAX_RAT := 0.35;
          END IF;
          VAR_TAX_PER_TOTAL_FORCAL := VAR_TAXABLE_INCOME * VAR_TAX_RAT * VAR_COUNT; --12
          --用 去年应该上的税金总数 跟 实际每个月工资里面的个税的总和做对比 多退少补
          VAR_FEE := VAR_TAX_PER_TOTAL - VAR_TAX_PER_TOTAL_FORCAL ;
          
       --END IF;

    END IF;

  RETURN VAR_FEE;
END GET_PA_PITSETTLEMENT_F;
/

