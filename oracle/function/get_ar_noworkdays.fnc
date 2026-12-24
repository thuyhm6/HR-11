CREATE OR REPLACE FUNCTION "GET_AR_NOWORKDAYS" (       IN_PERSON_ID VARCHAR2,
                                                       IN_CPNY_ID    VARCHAR2,
                                                       IN_DATE_STARTED  VARCHAR2,--入职日期
                                                       IN_DATE_LEFT  VARCHAR2,--离职日期
                                                       IN_HR_START_DATE  VARCHAR2,--发令开始日期
                                                       IN_HR_END_DATE  VARCHAR2,--发令结束日期
                                                       IN_WORK_DAYS NUMBER--工作天数
                                           )
  RETURN NUMBER IS
  V_DAYS           NUMBER := 0; --未勤天数
  V_RILI_DAYS       NUMBER := 0; --个人日历有班次天数
  V_WAGE_TYPE       VARCHAR2(20);
  /******************************************************************************
    应出勤  非休息天数
  ******************************************************************************/
BEGIN
     --日状态表imeiyou工资类型
      SELECT WAGE_TYPE INTO V_WAGE_TYPE FROM HR_EMPLOYEE WHERE PERSON_ID = IN_PERSON_ID;
  IF IN_CPNY_ID IN ( 'HTSV', 'HAE' )  THEN--北京法人、天津法人未勤天数
    SELECT COUNT(AC.DDATE_STR)INTO V_RILI_DAYS
            FROM AR_CALENDER AC
           WHERE AC.CPNY_ID = IN_CPNY_ID
              AND AC.DDATE_STR BETWEEN IN_HR_START_DATE AND NVL(IN_DATE_LEFT,IN_HR_END_DATE)
             AND GET_AR_DATETYPE(IN_PERSON_ID,AC.DDATE_STR,IN_CPNY_ID) IN (1440,1442);
	   --判断是否当月入职
     IF IN_DATE_STARTED > IN_HR_START_DATE AND IN_DATE_STARTED <= IN_HR_END_DATE THEN
     --  V_DAYS := V_RILI_DAYS - IN_WORK_DAYS ;
     --  IF V_DAYS < 0 THEN
     --    V_DAYS := 0;
     --  END IF;  
        --月初到入职当天工作日加法定日作为未勤天数
         SELECT COUNT(AC.DDATE_STR)INTO V_DAYS
            FROM AR_CALENDER AC
           WHERE AC.CPNY_ID = IN_CPNY_ID
              AND AC.DDATE_STR BETWEEN IN_HR_START_DATE AND TO_CHAR(TO_DATE(IN_DATE_STARTED,'YYYY/MM/DD')-1,'YYYY/MM/DD')
             AND AC.TYPEID IN (1440);
            --后加这四个工资类型的用22-出勤天数计算(MXQ) 
         IF V_WAGE_TYPE IN ('14015831','14015826','14015827','14015829') AND IN_CPNY_ID = 'HTSV'  THEN
             V_DAYS := 22 - IN_WORK_DAYS ;
               IF V_DAYS < 0 THEN
                 V_DAYS := 0;
                END IF;  
         END IF;
     --判断是否当月离职
     ELSIF IN_DATE_LEFT BETWEEN IN_HR_START_DATE AND IN_HR_END_DATE THEN
         --离职当天到月底的工作日加法定日作为未勤天数
         SELECT COUNT(AC.DDATE_STR)INTO V_DAYS
            FROM AR_CALENDER AC
           WHERE AC.CPNY_ID = IN_CPNY_ID
              AND AC.DDATE_STR BETWEEN IN_DATE_LEFT AND IN_HR_END_DATE
             AND AC.TYPEID IN (1440,1442);
     END IF;
  END IF;  

  RETURN V_DAYS;
END GET_AR_NOWORKDAYS;
/

