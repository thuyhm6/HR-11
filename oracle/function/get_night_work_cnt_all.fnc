CREATE OR REPLACE FUNCTION "GET_NIGHT_WORK_CNT_ALL" (IN_PERSON_ID   VARCHAR2,
                                     IN_CPNY_ID     VARCHAR2,
                                     IN_AR_MONTHSTR VARCHAR2)
/*******************************
             获取除 ta，hz，nd之外所有法人的夜班次数
  ********************************/
 RETURN NUMBER IS
  VAR_NUMBER NUMBER := 0;

BEGIN
  --先取剩余的加班调休
  IF IN_CPNY_ID ='LGEKS' THEN
  SELECT COUNT(1)
         INTO VAR_NUMBER
    FROM (SELECT AR_DATE_STR, SHIFT_NO, SUM(AR.QUANTITY) NUM
            FROM AR_DETAIL_LGEKS AR
           WHERE PERSON_ID = IN_PERSON_ID
             AND ITEM_NO IN (141439,
                             141445,
                             141446,
                             141450,
                             141451,
                             141452,
                             141453,
                             278598,
                             278599)
             AND AR_MONTH_STR = IN_AR_MONTHSTR
           GROUP BY AR_DATE_STR, SHIFT_NO)
   WHERE SHIFT_NO IN (218192, 218190, 219630)
     AND NUM >= 4;
   ELSE

   RETURN VAR_NUMBER;
   END IF;
EXCEPTION
  WHEN OTHERS THEN
    RETURN 0;

END GET_NIGHT_WORK_CNT_ALL;
/

