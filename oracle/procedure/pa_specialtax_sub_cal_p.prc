CREATE OR REPLACE PROCEDURE "PA_SPECIALTAX_SUB_CAL_P" (IN_PAY_SCHEDULE_NO   NUMBER)
  AUTHID CURRENT_USER IS
  /******************************************************************************
     NAME:       PA_SPECIALTAX_SUB_CAL_P
     PURPOSE:    激励金税金补助计算

     REVISIONS:
     Ver        Date        Author           Description
     ---------  ----------  ---------------  ------------------------------------
     1.0        2015/11/06   Esprince       1. Created this procedure.

  ******************************************************************************/

  I                      INTEGER;
  V_CASTR                VARCHAR2(20000); -- 更新T_PA_RESULT表的工资项目值的SQL
  VAR_STIME         DATE := SYSDATE; --计算开始时间
  V_CONDITION_COUNT      INT; -- 工资项目空条件数量
  V_FOMULAR_COUNT        INT; -- 工资项目公式数量
  V_FORMULAR_NOCONDITION VARCHAR2(2000);
  V_TABLE_NAME           VARCHAR2(30) := 'PA_SUMMARY_TSTO';
  VAR_LOG_FLAG  NUMBER :=0 ;
  V_TEMP_NUMBER        NUMBER ;
  V_MAX_NUMBER        NUMBER := 0;
  V_CAL_FLAG        NUMBER := 0;


  -- 工资项目游标
  CURSOR CUS_ITEM IS
    SELECT PA_ITEM.ITEM_NO, DATATYPE, PRICISION, CARRY_BIT, ITEM_ID
      FROM PA_ITEM, PA_ITEM_PARAM
     WHERE PA_ITEM.ITEM_NO = PA_ITEM_PARAM.ITEM_NO
       AND CPNY_ID = 'TSTO'
       AND PA_ITEM.ACTIVITY = 1
       AND PA_ITEM_PARAM.CALCU_ORDER > 36
     ORDER BY CALCU_ORDER;

  -- 工资公式游标
  CURSOR CUS_FORMULAR(ITEM_NO_IN NUMBER) IS
    SELECT FORMULAR_NO, CONDITION, FORMULAR, CONDITION_SEQ
      FROM PA_FORMULAR
     WHERE ITEM_NO = ITEM_NO_IN
       AND CPNY_ID = 'TSTO'
     ORDER BY CONDITION_SEQ DESC;
  
  --获取到倒推税所需要用到的数据
  CURSOR CUS_PA_VALUE IS
  SELECT PST.TAXABLE_INCOME+PST.P_TAX_STD AS TAXABLE_INCOME,
           PST.PERSONAL_INCOME_TAX,
           PST.P_NEWSTART_BONUS,
           PST.P_TAX_STD,
           PST.PERSON_ID
  FROM PA_SUMMARY_TSTO PST
  WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
  AND PST.P_NEWSTART_BONUS > 0 AND PST.P_NEWS_BONUS_TAXADD = -0.01
  AND PST.P_NEWSTART_BONUS+GROSS_PAY - INSURANCE_TOTAL_PER + P_OTHER_TAX - P_OTHER_FREE_TAX - P_TAX_STD - COOLHOT_FEE_TWO  > 0;

BEGIN
  EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
  -- 设置输出缓冲区大小
  -- SET OUTPUT ON SIZE 50000;
  DBMS_OUTPUT.ENABLE(5000000);
  
  --循环处理每个有激励金的人的扣税补贴
  FOR ROW_PA_VALUE IN CUS_PA_VALUE LOOP
    V_MAX_NUMBER := 0 ;
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('ROW_PA_VALUE.TAXABLE_INCOME = '||ROW_PA_VALUE.TAXABLE_INCOME);
         DBMS_OUTPUT.PUT_LINE('ROW_PA_VALUE.PERSONAL_INCOME_TAX = '||ROW_PA_VALUE.PERSONAL_INCOME_TAX);
         DBMS_OUTPUT.PUT_LINE('ROW_PA_VALUE.P_NEWSTART_BONUS = '||ROW_PA_VALUE.P_NEWSTART_BONUS);
         DBMS_OUTPUT.PUT_LINE('ROW_PA_VALUE.P_TAX_STD = '||ROW_PA_VALUE.P_TAX_STD);
         DBMS_OUTPUT.PUT_LINE('ROW_PA_VALUE.PERSON_ID = '||ROW_PA_VALUE.PERSON_ID);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-0)/(1-0.03);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 0 ----- 0.03 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-105)/(1-0.1);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 105 ----- 0.1 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-555)/(1-0.2);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 555 ----- 0.2 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-1005)/(1-0.25);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 1005 ----- 0.25 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-2755)/(1-0.3);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 2755 ----- 0.3 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-5505)/(1-0.35);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 5505 ----- 0.35 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
      END IF;
    
      V_TEMP_NUMBER := (ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.PERSONAL_INCOME_TAX
                                       +ROW_PA_VALUE.P_NEWSTART_BONUS-ROW_PA_VALUE.P_TAX_STD-13505)/(1-0.45);
      IF V_TEMP_NUMBER > V_MAX_NUMBER THEN
        V_MAX_NUMBER := V_TEMP_NUMBER ;
      END IF;
    
      IF VAR_LOG_FLAG = 1 THEN
         DBMS_OUTPUT.PUT_LINE('------- 13505 ----- 0.45 ');
         DBMS_OUTPUT.PUT_LINE('V_TEMP_NUMBER = '||V_TEMP_NUMBER);
         DBMS_OUTPUT.PUT_LINE('V_MAX_NUMBER = '||V_MAX_NUMBER);
         DBMS_OUTPUT.PUT_LINE('P_NEWS_BONUS_TAXADD = '||(ROUND(V_MAX_NUMBER+3500,2)-ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.P_NEWSTART_BONUS));
      END IF;
      
      UPDATE PA_SUMMARY_TSTO PST
      SET PST.P_NEWS_BONUS_TAXADD = ROUND(V_MAX_NUMBER+3500,2)-ROW_PA_VALUE.TAXABLE_INCOME-ROW_PA_VALUE.P_NEWSTART_BONUS 
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
      AND PST.PERSON_ID = ROW_PA_VALUE.PERSON_ID ;
      
      V_CAL_FLAG := V_CAL_FLAG + 1 ;
  
  END LOOP ;
  
  IF V_CAL_FLAG > 0 THEN
  
  UPDATE PA_SUMMARY_TSTO PST
      SET PST.P_NEWS_BONUS_TAXADD = 0 
      WHERE PST.PAY_SCHEDULE_NO = IN_PAY_SCHEDULE_NO
      AND PST.P_NEWS_BONUS_TAXADD = -0.01 ;

 ---------------------------------------------------   工资项目计算   -------------------------------------------------------------
  IF VAR_LOG_FLAG = 1 THEN
     DBMS_OUTPUT.PUT_LINE(CHR(13) ||
                       '  -------------------  THIS IS THE CALCU PA ITEMS STRING ---------');
  END IF;
  BEGIN

    FOR PAITEM_VAL IN CUS_ITEM LOOP

      -- 字符类型工资项目
      IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'VARC' THEN
        V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                   PAITEM_VAL.ITEM_ID || '" = ';
        -- 数值类型工资项目
      ELSE
        V_CASTR := CHR(13) || 'UPDATE ' || V_TABLE_NAME || ' set "' ||
                  --PAITEM_VAL.ITEM_ID || '" = TRUNC((' ||
                   /*PAITEM_VAL.ITEM_ID || '" = NVL(TRUNC((' ||
                   PAITEM_VAL.CARRY_BIT || ' + ';*/
                   PAITEM_VAL.ITEM_ID || '" = NVL(ROUND((' ;
      END IF;

      /************************************************计算所有工资项目**************************************
         公式五种情况：
         1.    无公式                  0
         2.    单一公式无条件          直接列公式
         3.    单一公式有条件          CASE WHEN 条件 THEN 公式 ELSE 0 END
         4.    多公式均有条件          CASE 循环(WHEN 条件 THEN 公式) ELSE 0 END
         5.    多公式，其中一条无条件  CASE 循环(WHEN 条件 THEN 公式) ELSE 公式 END
      *******************************************************************************************************/

      -- 取得当前工资项目的公式数量
      SELECT COUNT(*)
        INTO V_FOMULAR_COUNT
        FROM PA_FORMULAR
       WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
         AND CPNY_ID = 'TSTO';

      -- 取得当前工资项目的空公式条件数量
      SELECT COUNT(*)
        INTO V_CONDITION_COUNT
        FROM PA_FORMULAR
       WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
         AND CPNY_ID = 'TSTO'
         AND (REPLACE(REPLACE(RTRIM(LTRIM(CONDITION)), CHR(9), ''), ' ', '') = '' OR
             CONDITION IS NULL);

      IF V_FOMULAR_COUNT = 0 THEN
        V_CASTR := V_CASTR || '0';
      ELSIF V_FOMULAR_COUNT = 1 AND V_CONDITION_COUNT = 1 THEN
        SELECT V_CASTR || FORMULAR
          INTO V_CASTR
          FROM PA_FORMULAR
         WHERE ITEM_NO = PAITEM_VAL.ITEM_NO
           AND CPNY_ID = 'TSTO';
      ELSE
        V_CASTR := V_CASTR || ' CASE ';

        FOR FORMULAR_ROW IN CUS_FORMULAR(PAITEM_VAL.ITEM_NO) LOOP
          IF REPLACE(REPLACE(RTRIM(LTRIM(FORMULAR_ROW.CONDITION)),
                             CHR(9),
                             ''),
                     ' ',
                     '') = '' OR FORMULAR_ROW.CONDITION IS NULL THEN
            V_FORMULAR_NOCONDITION := FORMULAR_ROW.FORMULAR;
          ELSE
            V_CASTR := V_CASTR || ' WHEN ' || FORMULAR_ROW.CONDITION ||
                       ' THEN ' || FORMULAR_ROW.FORMULAR;
          END IF;
        END LOOP;

        IF V_CONDITION_COUNT = 0 THEN

          -- 字符类型工资项目
          IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) = 'VARC' THEN
            V_CASTR := V_CASTR || ' ELSE '''' END ';
          ELSE
            V_CASTR := V_CASTR || ' ELSE 0 END ';
          END IF;
        ELSE
          V_CASTR := V_CASTR || ' ELSE ' || V_FORMULAR_NOCONDITION ||
                     ' END ';
        END IF;
      END IF;

      -- 数值类型工资项目
      IF UPPER(SUBSTR(PAITEM_VAL.DATATYPE, 1, 4)) <> 'VARC' THEN
        --V_CASTR := V_CASTR || '),' || PAITEM_VAL.PRICISION || ')';
        V_CASTR := V_CASTR || '),' || PAITEM_VAL.PRICISION || '),0)';
      END IF;
      
      V_CASTR := V_CASTR ||' WHERE pay_schedule_no='||IN_PAY_SCHEDULE_NO||' AND P_NEWSTART_BONUS > 0';

      I := 0;

      WHILE I * 150 <= LENGTH(V_CASTR) LOOP
        IF VAR_LOG_FLAG = 1 THEN
          DBMS_OUTPUT.PUT_LINE(SUBSTR(V_CASTR, I * 150, 150));
        END IF;

        I := I + 1;
      END LOOP;

      BEGIN
          IF VAR_LOG_FLAG = 1 THEN
             DBMS_OUTPUT.put_line ('CALCULATE PA CAL DATA  前'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
          END IF;
          EXECUTE IMMEDIATE V_CASTR;
          IF VAR_LOG_FLAG = 1 THEN
             DBMS_OUTPUT.put_line ('CALCULATE PA CAL DATA  后'|| TRUNC((SYSDATE - VAR_STIME) * 24 * 60 * 60 + 0.005, 2));
          END IF;
          COMMIT;
        EXCEPTION
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20101,
                                    '计算项目计算失败: [' || V_CASTR || ']',
                                    TRUE);
       END;
      END LOOP;

  END;

  END IF;
  
  COMMIT;

  EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';

END;
/

