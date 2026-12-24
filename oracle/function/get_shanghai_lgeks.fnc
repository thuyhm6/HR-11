CREATE OR REPLACE FUNCTION "GET_SHANGHAI_LGEKS"
(
  IN_NJ NUMBER
) RETURN NUMBER IS

  NEW_NJ                NUMBER;
  /******************************************************************************
     NAME:
     PURPOSE:     LGEKS法人 上海外地，保留一位小数，小数后有数就进位1 如3.11= 3.2
IN_NJ：要处理的小数
NEW_NJ:     处理完的年假
  ******************************************************************************/
BEGIN


         IF  substr(trunc(round(to_char(IN_NJ,'9999.99'),2),2),-1) >0
         THEN  NEW_NJ:=0.1+TRUNC(round(IN_NJ,2),1);

         ELSE
             NEW_NJ:=TRUNC(round(IN_NJ,2),1);

         END IF;




  RETURN NEW_NJ;
END   GET_SHANGHAI_LGEKS;
/

