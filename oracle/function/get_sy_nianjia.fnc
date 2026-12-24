CREATE OR REPLACE FUNCTION "GET_SY_NIANJIA"
(
  IN_AR_DATE_STR VARCHAR2,
  VAC_DAY_CNT    VARCHAR2
) RETURN NUMBER IS
  VAR_DATE             VARCHAR2(100);
  VAR_COUNT             NUMBER;
  OLD_NJ1                  NUMBER;
  OLD_NJ2                  NUMBER;
  NEW_NJ1                NUMBER;
  NEW_NJ2                NUMBER;
  /******************************************************************************
     NAME:       GET_SY_NIANJIA
     PURPOSE:    根据sy计算年假逻辑计算年假
IN_AR_DATE_STR：入职日期
VAC_DAY_CNT:     年假长度
  ******************************************************************************/
BEGIN
  SELECT  TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'),'MMDD')INTO VAR_DATE FROM DUAL;
  SELECT  floor(to_date(VAR_DATE,'MMDD')-to_date(to_char(sysdate,'mmdd'),'mmdd')) into VAR_COUNT  FROM  dual;
   IF VAR_COUNT >= 0 THEN
      -- 如果入职月份在当天之后，入职减当天
      SELECT floor(to_date(VAR_DATE,'MMDD')-to_date(to_char(sysdate,'mmdd'),'mmdd') ) INTO VAR_COUNT FROM DUAL;

   ELSE
      -- 如果入职月份在当天之前，入职日期+1减当天
      SELECT FLOOR(TO_DATE(TO_CHAR(TO_CHAR(SYSDATE,'YYYY')+1)||VAR_DATE,'YYYYMMDD')-to_date(to_char(sysdate,'YYYYMMDD'),'YYYYMMDD')) INTO VAR_COUNT FROM DUAL
   EXIT;
   END IF;

   IF VAR_COUNT =0
   THEN  NEW_NJ1:=VAC_DAY_CNT /8;
         NEW_NJ2:=0;
   ELSE
         /*年假时间 乘以 前档入职时间除以365*/

         OLD_NJ1:=VAC_DAY_CNT / 8*VAR_COUNT/365;
         IF (TRUNC(OLD_NJ1,1)-FLOOR(OLD_NJ1))*10=0
         THEN  NEW_NJ1:=0;
         ELSIF (TRUNC(OLD_NJ1,1)-FLOOR(OLD_NJ1))*10> 5
         THEN
            -- 如果小数大于0.5那么加1
            NEW_NJ1:=FLOOR(OLD_NJ1)+1;
         ELSE
            -- 如果小数小于0.5取0.5
             NEW_NJ1:=FLOOR(OLD_NJ1)+0.5;

         END IF;

         /*年假时间 乘以 后档档入职时间除以365*/
         OLD_NJ2:=(VAC_DAY_CNT+40) / 8*(365-VAR_COUNT)/365;
         IF (TRUNC(OLD_NJ2,1)-FLOOR(OLD_NJ2))*10=0
         THEN  NEW_NJ2:=0;
         ELSIF (TRUNC(OLD_NJ2,1)-FLOOR(OLD_NJ2))*10 > 5
         THEN
            -- 如果小数大于0.5那么加1
            NEW_NJ2:=FLOOR(OLD_NJ2)+1;

         ELSE
           -- 如果小数小于0.5取0.5
             NEW_NJ2:=FLOOR(OLD_NJ2)+0.5;

         END IF;
   END IF;



  RETURN NEW_NJ1+NEW_NJ2;
END   GET_SY_NIANJIA;
/

