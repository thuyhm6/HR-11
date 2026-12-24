CREATE OR REPLACE FUNCTION "GET_DUTY_CHANGE_VALUE" (V_AR_MONTH  VARCHAR2,
                                           V_CPNY_ID   VARCHAR2,
                                           V_PERSON_ID VARCHAR2,IN_STAT_NO VARCHAR2)
  RETURN NUMBER IS
  V_DUTY_FLAG NUMBER(10);

  V_MIN_DATE      VARCHAR2(20);
  V_MIN_DUTY      VARCHAR2(100);
  V_MIN_COUNT     NUMBER(10);
  V_MAX_DATE       VARCHAR2(20);
  V_MAX_DUTY      VARCHAR2(100);
  V_CHANGE_DATE   DATE ;
  V_FIRST_DATE    DATE;
  V_LAST_DATE     DATE;
  V_ACTIVITY_DATE  DATE;
  V_FRONT_MONEY    NUMBER(10);
  V_ACTIVITY_MONEY NUMBER(10);
  V_KOUJIAN_ONE    NUMBER(10);
  V_KOUJIAN_TWO    NUMBER(10);
  V_KOUJIAN        NUMBER(10) := 0;


  CURSOR  CUR_AR_DETAIL IS
        SELECT Z.QUANTITY,Z.AR_DATE_STR
   FROM AR_DETAIL_LGEHZ Z
     WHERE Z.ITEM_NO = '141454'
       AND Z.AR_MONTH_STR = V_AR_MONTH
       AND Z.PERSON_ID = V_PERSON_ID;


BEGIN

       --考勤月开始时间
  SELECT get_ar_start_date(V_AR_MONTH, V_CPNY_ID, IN_STAT_NO)
    INTO V_FIRST_DATE
    FROM DUAL;
  --考勤月结束时间
  SELECT get_ar_end_date(V_AR_MONTH, V_CPNY_ID, IN_STAT_NO)
    INTO V_LAST_DATE
    FROM DUAL;

     BEGIN
     select COUNT(DISTINCT NVL(DUTY_NO, 'A'))
       INTO V_DUTY_FLAG
    from hr_emp_history_status
   where AR_MONTH = V_AR_MONTH
     AND CPNY_ID = V_CPNY_ID
     AND PERSON_ID = V_PERSON_ID;

      EXCEPTION
      WHEN NO_DATA_FOUND
      THEN
         V_DUTY_FLAG:= 1;
      WHEN OTHERS
      THEN
         RAISE;

     END;
    --判断是否有职责变换 >1 有
    IF V_DUTY_FLAG >1 THEN

                   --查找变换前的职责
    /* select  DATE_STR ,NVL(DUTY_NO,'A') INTO V_MIN_DATE,V_MIN_DUTY
      from hr_emp_history_status T
     where  AR_MONTH = V_AR_MONTH
       AND CPNY_ID = 'LGEHZ'
       AND PERSON_ID=V_PERSON_ID
       AND DATE_STR =    ( select  MIN(DATE_STR)
      from hr_emp_history_status T
     where  AR_MONTH = V_AR_MONTH
       AND CPNY_ID = 'LGEHZ'
       AND PERSON_ID=V_PERSON_ID);*/

       --查找职责变换的日期
         /* select TO_DATE( V_MIN_DATE,'YYYY/MM/DD')+COUNT(*) INTO V_CHANGE_DATE
      from hr_emp_history_status T
     where  AR_MONTH = V_AR_MONTH
       AND CPNY_ID = 'LGEHZ'
       AND PERSON_ID=V_PERSON_ID
       AND NVL(DUTY_NO,'A')=V_MIN_DUTY;*/



    ---职责变换后的生效日期,职责津贴标准
    --疑问职责变换的生效日期怎么确定，目前大致确定。

 /* BEGIN

    select e.change_date,e.position_allowance INTO V_ACTIVITY_DATE,V_ACTIVITY_MONEY  from hr_allowance e where e.person_id=V_PERSON_ID
             and e.change_date between
             V_FIRST_DATE  AND  V_LAST_DATE
              and  e.change_date = (select max(change_date) from hr_allowance e where e.person_id=V_PERSON_ID
             and e.change_date between
             V_FIRST_DATE  AND  V_LAST_DATE)
             ;
      EXCEPTION
      WHEN NO_DATA_FOUND THEN

      V_ACTIVITY_DATE :=NULL;

      V_ACTIVITY_MONEY :=0;
      WHEN OTHERS THEN
      RAISE;
      END;*/

     ---职责变换前的生效日期,职责津贴标准

      /*
       IF V_MIN_DUTY<> 'A' THEN  --职责不为null的时候查找之前职责标准
     BEGIN

      select  e.position_allowance INTO  V_FRONT_MONEY  from hr_allowance e where e.person_id=V_PERSON_ID
      AND E.change_date < V_ACTIVITY_DATE
       and  e.change_date = (select max(change_date) from hr_allowance e where e.person_id=V_PERSON_ID AND   E.change_date < V_ACTIVITY_DATE
            )
      ;

      EXCEPTION
      WHEN NO_DATA_FOUND THEN
      V_FRONT_MONEY :=0;
      WHEN OTHERS THEN
      RAISE;
      END;

     ELSE
     V_FRONT_MONEY :=0;

     END IF;*/


     --循环每一天的事假，按天去查找标准进行扣除，再合计扣除

     FOR AR_DETAIL_NUM IN CUR_AR_DETAIL  LOOP

     BEGIN

     SELECT AR_DETAIL_NUM.QUANTITY * EE.position_allowance / 21.75 / 8  INTO  V_KOUJIAN_ONE

       FROM HR_ALLOWANCE EE
      WHERE   EE.person_id = V_PERSON_ID
        AND EE.change_date =
            (select max(change_date)
               from hr_allowance e
              where e.person_id = V_PERSON_ID
                AND E.change_date <
                    TO_DATE(AR_DETAIL_NUM.AR_DATE_STR, 'YYYY/MM/DD'));
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
        V_KOUJIAN_ONE :=0;
        WHEN OTHERS THEN

        RAISE;
        END;

         V_KOUJIAN := V_KOUJIAN+V_KOUJIAN_ONE;


     END LOOP;





    END IF;



     RETURN V_KOUJIAN;

END;
/

