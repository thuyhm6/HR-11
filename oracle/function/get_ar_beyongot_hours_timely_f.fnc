CREATE OR REPLACE FUNCTION "GET_AR_BEYONGOT_HOURS_TIMELY_F" (
                                                       IN_PERSONID   VARCHAR2,
                                                       IN_DATE_STARTED   VARCHAR2,
                                                       IN_DATE_END   VARCHAR2,
                                                       IN_AR_START_DATE   VARCHAR2,
                                                       IN_AR_END_DATE   VARCHAR2
                                                       )
  RETURN NUMBER IS
  V_HOURS           NUMBER := 0; --超出加班时数
  V_PRESON_HOURS     NUMBER ;--个人当月总工时数
  V_STD_HOURS     NUMBER ; --公司当月总工时数
  V_START_DATE VARCHAR2(10) ;
  V_END_DATE VARCHAR2(10) ;

  /******************************************************************************
    获取超时加班的时数
  ******************************************************************************/
BEGIN
  BEGIN
    IF IN_DATE_STARTED > IN_AR_START_DATE THEN
      V_START_DATE := IN_DATE_STARTED;
    ELSE
      V_START_DATE := IN_AR_START_DATE;
    END IF;
    
    IF IN_DATE_END > IN_AR_END_DATE THEN
      V_END_DATE := IN_DATE_END;
    ELSE
      V_END_DATE := IN_AR_END_DATE;
    END IF;

    --统计公司日历标准工作总时数
    SELECT  SUM(AS010.SHIFT_LENGTH) INTO V_STD_HOURS
        FROM AR_CALENDER AC,AR_SHIFT010 AS010
        WHERE AC.CPNY_ID = 'TSTO'
        AND AC.DDATE_STR BETWEEN V_START_DATE AND V_END_DATE
        AND AC.SHIFT_NO = AS010.SHIFT_NO
        AND get_global_name(AC.SHIFT_NO,'zh') NOT LIKE '%休息%';

    /*SELECT SUM(AS010.SHIFT_LENGTH)INTO V_PRESON_HOURS
    FROM(
    SELECT ADTA.AR_DATE_STR,ADTA.SHIFT_NO
    FROM AR_DETAIL_TSTO_APPLY ADTA
    WHERE ADTA.AR_MONTH_STR = TO_CHAR(TO_DATE(IN_PAY_DATE,'YYYY-MM-DD'),'YYYYMM')
    AND ADTA.PERSON_ID = IN_PERSONID
    AND ADTA.ACTIVITY = 1
    AND get_global_name(ADTA.SHIFT_NO,'zh') NOT LIKE '%休息%'
    GROUP BY ADTA.AR_DATE_STR,ADTA.SHIFT_NO)A,AR_SHIFT010 AS010
    WHERE A.SHIFT_NO = AS010.SHIFT_NO;*/
    SELECT SUM(AS010.SHIFT_LENGTH)INTO V_PRESON_HOURS
    FROM(
    SELECT ADTA.AR_DATE_STR,MAX(ADTA.SHIFT_NO)SHIFT_NO
    FROM AR_DETAIL_TSTO_APPLY ADTA
    WHERE ADTA.AR_DATE_STR BETWEEN V_START_DATE AND V_END_DATE
    AND ADTA.PERSON_ID = IN_PERSONID
    AND ADTA.DELETE_FLAG=1 AND ADTA.NULL_FLAG=1
    AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452')
    AND ADTA.DATE_TYPE = 1440
    AND get_global_name(ADTA.SHIFT_NO,'zh') NOT LIKE '%休息%'
    GROUP BY ADTA.AR_DATE_STR)A,AR_SHIFT010 AS010
    WHERE A.SHIFT_NO = AS010.SHIFT_NO;



    --如果个人总工时超出公司标准总工时 返回超出部分
    IF V_PRESON_HOURS > V_STD_HOURS THEN
      V_HOURS := V_PRESON_HOURS - V_STD_HOURS ;
    END IF;

 EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_HOURS := 0;
      WHEN OTHERS THEN
        V_HOURS := 0;
    END;

  RETURN V_HOURS;
END GET_AR_BEYONGOT_HOURS_TIMELY_F;
/

