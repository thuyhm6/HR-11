CREATE OR REPLACE FUNCTION "GET_AR_OT_TOTAIL" (IN_AR_DATE_STR    VARCHAR2,
                                               IN_CPNY_ID  VARCHAR2,
                                               IN_PERSON_ID  VARCHAR2,
                                               IN_ITEM_NO  NUMBER)
   RETURN NUMBER
IS

   v_ovet_time                            NUMBER :=0;
   V_AR_DATE_STR                          VARCHAR2(20);
   V_AR_END_DATE_STR                      VARCHAR2(20);
   V_AR_DATE_MONTH_STR                    VARCHAR2(20);
   V_AR_END_DATE_MONTH_STR                VARCHAR2(20);
   V_AR_MONTH                             VARCHAR2(10);
   V_AR_MONTH_STR                         VARCHAR2(10);
/******************************************************************************
   NAME    :    -- GET_AR_OT_TOTAIL
   PURPOSE :    -- ？取加班合？/平日/周末/？假日
   IMPUT   :    -- in_ddate 日期,  IN_CPNY_ID 公司ID
   OUTPUT  :    -- none
   Author  :    -- LUFENG
   CreateDate : -- 2013-07-02 16:57:33
   UpdateDate : -- 函？更改信息（包括作者、？？、更改？容等）
******************************************************************************/

BEGIN
    --？月 YYYY/MM
    V_AR_MONTH := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'),'YYYY/MM');
    --？月 YYYYMM
    V_AR_MONTH_STR := TO_CHAR(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'), 'YYYYMM');
    --？年第一天
    V_AR_DATE_STR := TO_CHAR(trunc(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'), 'yy'),'YYYY/MM/DD');
    --？年最后一天
    V_AR_END_DATE_STR := TO_CHAR(last_day(ADD_MONTHS(trunc(TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD'), 'yy'),11)) ,'YYYY/MM/DD');
    --？月第一天
    
    
    IF TO_DATE(IN_AR_DATE_STR,'YYYY/MM/DD') >= TO_DATE(V_AR_MONTH||'/25','YYYY/MM/DD') THEN
     --？月第一天
     V_AR_DATE_MONTH_STR := TO_CHAR(TRUNC(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'MM'), 'YYYY/MM/DD');--TO_CHAR(TO_DATE(V_AR_MONTH||'/01','YYYY/MM/DD'),'YYYY/MM/DD');
     --？月最后一天
     V_AR_END_DATE_MONTH_STR := TO_CHAR(LAST_DAY(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD')), 'YYYY/MM/DD');--TO_CHAR(ADD_MONTHS(TO_DATE(V_AR_MONTH||'/24','YYYY/MM/DD'),1),'YYYY/MM/DD');
    ELSE 
     --？月第一天
     V_AR_DATE_MONTH_STR := TO_CHAR(TRUNC(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), 'MM'), 'YYYY/MM/DD');--TO_CHAR(ADD_MONTHS(TO_DATE(V_AR_MONTH||'/25','YYYY/MM/DD'),-1),'YYYY/MM/DD');
     --？月最后一天
     V_AR_END_DATE_MONTH_STR := TO_CHAR(LAST_DAY(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD')), 'YYYY/MM/DD');--TO_CHAR(TO_DATE(V_AR_MONTH||'/24','YYYY/MM/DD'),'YYYY/MM/DD');
    END IF;
    
   
   
   /*取？年所有已申？及已？算到ar_detail_HTSV的加班？据*/ 
   IF IN_ITEM_NO = '200' THEN
         BEGIN
          SELECT NVL((OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(
                 SELECT NVL(SUM(QUANTITY),0) QUANTITY 
                 FROM V_AR_DETAIL_TOTAL WHERE 
                   PERSON_ID = IN_PERSON_ID
                   AND (AR_DATE_STR BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR)
                   AND ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301')
                   AND CPNY_ID=IN_CPNY_ID
                   AND ACTIVITY = '1'
                 )T;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        
        end;
  ELSIF IN_ITEM_NO = '30' THEN 
          BEGIN
          SELECT NVL((OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(
                 SELECT NVL(SUM(QUANTITY),0) QUANTITY 
                 FROM V_AR_DETAIL_TOTAL WHERE 
                   PERSON_ID = IN_PERSON_ID
                   AND (AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                   AND ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301')
                   AND CPNY_ID=IN_CPNY_ID
                   AND ACTIVITY = '1'
                 )T;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        
        end;
        --平日加班
  ELSIF IN_ITEM_NO = '141444' THEN
           BEGIN
           SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('32')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND ITEM_NO IN ('90000295','90000296','90000297')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
              EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
          --周末加班
   ELSIF IN_ITEM_NO = '141445' THEN
           BEGIN
           SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('33')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND ITEM_NO IN ('90000298','90000299')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
         EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
          --？假日加班
    ELSIF IN_ITEM_NO = '141446' THEN
           BEGIN
                  SELECT NVL(SUM(OT.OT_APPLY_HOUR+T.QUANTITY),0) INTO v_ovet_time
                FROM (
                SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND CONFIRM_FLAG = '0'
                 AND OT_TYPE_CODE IN ('34','278597')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ) OT,(SELECT NVL(SUM(QUANTITY),0) QUANTITY FROM V_AR_DETAIL_TOTAL WHERE 
                 PERSON_ID = IN_PERSON_ID
                 AND (AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND ITEM_NO IN ('90000300','90000301')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'
                 )T;
                  EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;
      /*ELSIF IN_ITEM_NO = '311' THEN
           BEGIN
                  SELECT NVL(SUM(OT_APPLY_HOUR),0) OT_APPLY_HOUR INTO v_ovet_time
                FROM ESS_APPLY_OT WHERE
                       PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014310')
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1'  ;
         
         EXCEPTION
          WHEN NO_DATA_FOUND THEN
            v_ovet_time := 0;
          end;*/
       --月加班
      ELSIF IN_ITEM_NO = '31' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        --月加班（平日加班）
        ELSIF IN_ITEM_NO = '311' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('90000295','90000296','90000297');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        --月加班（？薪假加班）
        ELSIF IN_ITEM_NO = '312' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.DATE_TYPE_REAL = '90000425'
               AND T.ITEM_NO IN ('90000298','90000299');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        --月加班（周末加班）
        ELSIF IN_ITEM_NO = '313' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.DATE_TYPE_REAL <> '90000425'
               AND T.ITEM_NO IN ('90000298','90000299');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        --月加班（？日加班）
        ELSIF IN_ITEM_NO = '314' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        
        ELSIF IN_ITEM_NO = '315' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('80000237','14013804','218126','14013805','14013803');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        
        ELSIF IN_ITEM_NO = '316' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('14013783','14015953','218253');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        
        ELSIF IN_ITEM_NO = '317' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND T.AR_MONTH_STR = V_AR_MONTH_STR 
               AND T.ITEM_NO IN ('278599','278598');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
   ELSIF IN_ITEM_NO = '201' THEN 
          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND TO_CHAR(TO_DATE(T.AR_MONTH_STR,'YYYYMM'),'YYYY') = TO_CHAR(TO_DATE(V_AR_MONTH_STR,'YYYYMM'),'YYYY') 
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
   
   --Tổng tăng ca Tháng - gồm cả thưởng thứ 7     
   ELSIF IN_ITEM_NO = '500' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301','278598','278599');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;     
   
   --Tổng tăng ca Tháng 
   ELSIF IN_ITEM_NO = '600' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
    
   ELSIF IN_ITEM_NO = '700' THEN 

          BEGIN
          SELECT NVL(SUM(OT_APPLY_HOUR),0) into v_ovet_time 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND GET_AR_DATETYPE_DETAIL(IN_PERSON_ID, TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD'), 'HTSV') = '90000425'
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1' ;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
    
   --Tổng request tháng    
    ELSIF IN_ITEM_NO = '800' THEN 

          BEGIN
          SELECT NVL(SUM(OT_APPLY_HOUR),0) into v_ovet_time 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND GET_AR_DATETYPE_DETAIL(IN_PERSON_ID, TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD'), 'HTSV') != '90000425'
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1' ;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
            
    ELSIF IN_ITEM_NO = '900' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_MONTH_STR AND V_AR_END_DATE_MONTH_STR
               AND T.ITEM_NO IN ('278598','278599');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
     --Lấy cả năm   
      ELSIF IN_ITEM_NO = '5001' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301','278598','278599');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;     
    
   ELSIF IN_ITEM_NO = '6001' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR
               AND T.ITEM_NO IN ('90000295','90000296','90000297','90000298','90000299','90000300','90000301');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
    
   ELSIF IN_ITEM_NO = '7001' THEN 

          BEGIN
          SELECT NVL(SUM(OT_APPLY_HOUR),0) into v_ovet_time 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND GET_AR_DATETYPE_DETAIL(IN_PERSON_ID, TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD'), 'HTSV') = '90000425'
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1' ;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        
    ELSIF IN_ITEM_NO = '8001' THEN 

          BEGIN
          SELECT NVL(SUM(OT_APPLY_HOUR),0) into v_ovet_time 
                FROM ESS_APPLY_OT 
                WHERE PERSON_ID = IN_PERSON_ID
                 AND (TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD') BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR)
                 AND AFFIRM_FLAG NOT IN ('14014309','14014310')
                 AND GET_AR_DATETYPE_DETAIL(IN_PERSON_ID, TO_CHAR(APPLY_OT_DATE,'YYYY/MM/DD'), 'HTSV') != '90000425'
                 AND CONFIRM_FLAG = '0'
                 AND CPNY_ID=IN_CPNY_ID
                 AND ACTIVITY = '1' ;
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
            
    ELSIF IN_ITEM_NO = '9001' THEN 

          BEGIN
          SELECT NVL(SUM(T.QUANTITY),0) INTO v_ovet_time
              FROM AR_DETAIL_HTSV T
              WHERE PERSON_ID = IN_PERSON_ID
               AND AR_DATE_STR BETWEEN V_AR_DATE_STR AND V_AR_END_DATE_STR
               AND T.ITEM_NO IN ('278598','278599');
       EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_ovet_time := 0;
        end;
        
        
       END IF;
       
   RETURN v_ovet_time;
END GET_AR_OT_TOTAIL;
/

