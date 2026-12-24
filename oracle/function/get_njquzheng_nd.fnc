CREATE OR REPLACE FUNCTION "GET_NJQUZHENG_ND"
(
  IN_NJ NUMBER
) RETURN NUMBER IS

  NEW_NJ                NUMBER;
  /******************************************************************************
     NAME:       GET_NJQUZHENG_ND
     PURPOSE:    根据sy计算年假逻辑计算年假
IN_NJ：要处理的小数
NEW_NJ:     处理完的年假
  ******************************************************************************/
BEGIN

         IF (TRUNC(ROUND(IN_NJ,1),1)-FLOOR(IN_NJ))*10=0
         THEN  NEW_NJ:=0;
         ELSIF (TRUNC(IN_NJ,1)-FLOOR(IN_NJ))*10> 5
         THEN
            -- 如果小数大于0.5那么加1
            NEW_NJ:=FLOOR(IN_NJ)+1;
         ELSE
            -- 如果小数小于0.5取0.5
             NEW_NJ:=FLOOR(IN_NJ)+0.5;

         END IF;




  RETURN NEW_NJ;
END   GET_NJQUZHENG_ND;
/

