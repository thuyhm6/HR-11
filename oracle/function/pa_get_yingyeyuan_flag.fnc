CREATE OR REPLACE FUNCTION "PA_GET_YINGYEYUAN_FLAG" (PA_MONTH_STR VARCHAR2,STAT_NO VARCHAR2, interCpnyID VARCHAR2,DEPT_NO VARCHAR2)
 RETURN NUMBER
IS
   COUNTNUM_HIST   NUMBER;
   COUNTNUM_CALC   NUMBER := 0;
   RETURNNUM NUMBER:=0;
   STR      VARCHAR2(30000);
--SELECT *FROM inc_promtr_inctv_hist
--SELECT *FROM inc_inctv_calc
/*
   根据 月份，区间 ，大区 和法人
 取     营业员或者促销员是否已经预提

 *** BY:WANGQIANG   CREATE_DATE:2014/12/2

*/

BEGIN
   BEGIN

        --營業員


     SELECT  COUNT(a.attribute15) INTO COUNTNUM_HIST
            FROM XXGLF_JE_S_IF A
           WHERE A.period_name =  substr(PA_MONTH_STR,1,4)||'-'||substr(PA_MONTH_STR,5,6)
         AND A.Legal_Entity_Name=interCpnyID
         AND A.PAY_AREA_NO = DEPT_NO
           AND  A.ATTRIBUTE15  IN    (
         SELECT   get_description_code( SE.JOBTYPE_NO)
                      FROM AR_STATISTIC_EMPTYPE AR, HR_JOB_TYPE_SETUP SE
                     WHERE SE.JOBTYPE_NO = AR.EMP_TYPE_CODE
                       AND AR.STAT_NO =STAT_NO
                       AND SE.CPNY_ID = interCpnyID
                  ) ;


        RETURNNUM := COUNTNUM_HIST;





      IF RETURNNUM > 0 THEN
         RETURNNUM := 1;
      END IF;

   EXCEPTION
        WHEN NO_DATA_FOUND THEN
           RETURNNUM := 0;

   END;

RETURN RETURNNUM;
END PA_GET_YINGYEYUAN_FLAG;
/

