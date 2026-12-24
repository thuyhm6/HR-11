CREATE OR REPLACE FUNCTION "GET_AR_OT_TOTAIL_INTERVAL" (IN_AR_FROMDATE_STR    VARCHAR2,
                                                        IN_AR_TODATE_STR  VARCHAR2,
                                                        IN_CPNY_ID  VARCHAR2,
                                                        IN_PERSON_ID  VARCHAR2,
                                                        IN_ITEM_NO  NUMBER)
   RETURN NUMBER
IS

   v_ovet_time                            NUMBER :=0;
   V_AR_FROMDATE_STR                      VARCHAR2(20);
   V_AR_TODATE_STR                        VARCHAR2(20);

/******************************************************************************
   NAME    :    -- GET_AR_OT_TOTAIL_INTERVAL
   PURPOSE :    -- 获取日起期间内的加班合计/平日/周末/节假日
   IMPUT   :    -- IN_AR_FROMDATE_STR 开始日期,IN_AR_TODATE_STR 结束十日,
                -- IN_CPNY_ID 公司ID,IN_PERSON_ID ,IN_ITEM_NO
   OUTPUT  :    -- v_ovet_time
   Author  :    -- lipeng
   CreateDate : -- 2017-11-08 14:17:33
   UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）
******************************************************************************/

BEGIN
   
    V_AR_FROMDATE_STR := REPLACE(REPLACE(IN_AR_FROMDATE_STR,'.','/'),'-','/');
    V_AR_TODATE_STR := REPLACE(REPLACE(IN_AR_TODATE_STR,'.','/'),'-','/');

   IF V_AR_TODATE_STR = '' OR V_AR_TODATE_STR IS NULL THEN
     V_AR_TODATE_STR := TO_CHAR(SYSDATE,'YYYY/MM/DD');
   END IF;

   /*取当年所有已申请及已经算到ar_detail_HTSV的加班数据*/ 
   IF IN_ITEM_NO = '200' THEN
         BEGIN
          --SELECT NVL((OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time  个人加班现况页面使用(现在只查明细表)
          SELECT NVL((T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(
                 SELECT NVL(SUM(QUANTITY),0) QUANTITY 
                 FROM V_AR_DETAIL_TOTAL WHERE 
                   PERSON_ID = IN_PERSON_ID
                   AND (AR_DATE_STR BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                   AND ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301')
                   AND CPNY_ID=IN_CPNY_ID
                   AND ACTIVITY = '1'
                 )T;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        
        end;
  ELSIF IN_ITEM_NO = '141444' THEN
           BEGIN
           --SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
           SELECT NVL((T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('32')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND ITEM_NO IN ('90000295','90000296','90000297')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
              EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
   ELSIF IN_ITEM_NO = '141445' THEN
           BEGIN
           --SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
           SELECT NVL((T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('33')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND ITEM_NO IN ('90000298','90000299')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
         EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
    ELSIF IN_ITEM_NO = '141446' THEN
           BEGIN
           --SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
           SELECT NVL((T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('34','278597')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_FROMDATE_STR AND V_AR_TODATE_STR)
                 AND ITEM_NO IN ('90000300','90000301')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
                  EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
       END IF;
   RETURN v_ovet_time;
END GET_AR_OT_TOTAIL_INTERVAL;
/

