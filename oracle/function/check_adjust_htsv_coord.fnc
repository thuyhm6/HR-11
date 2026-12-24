CREATE OR REPLACE FUNCTION "CHECK_ADJUST_HTSV_COORD"(IN_AR_DATE_STR VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_TO_TIME     VARCHAR2,
                                               IN_PERSON_ID   VARCHAR2,
                                               IN_PK_NO  VARCHAR2,
                                               IN_APPLY_LENGTH VARCHAR2,
                                               IN_ITEM_NO VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR       VARCHAR2(200) := 'OK';
  V_IS_ALL_NUM       NUMBER:=0;
  V_IS_OT_NUM       NUMBER:=0;
  V_IS_APPLY_TYPE  VARCHAR2(10);
  V_DATE_TYPE    VARCHAR2(10);
  V_OT_LENGTH   NUMBER:=0;
  V_PK_NO       NUMBER;
  V_ALL_PK_NO   NUMBER;
  V_ALL_PK_NO_OA   NUMBER;
  V_IN_PK_NO    NUMBER := TO_NUMBER(IN_PK_NO);
  V_IN_APPLY_LENGTH NUMBER(6,2) := TO_NUMBER(IN_APPLY_LENGTH);
  V_FROM_TIME  DATE;
  V_TO_TIME    DATE;




  /******************************************************************************
  倒休管理中对倒休数据的验证
  ******************************************************************************/
BEGIN

  BEGIN
       --获取该人当天的日期类型
       V_DATE_TYPE := get_ar_from_ar_detail_datetype(IN_PERSON_ID,IN_AR_DATE_STR,'TSTO');

       IF  V_DATE_TYPE = '1440' THEN
         RETURN '平日不能进行倒休申请';
       END IF;
       IF  IN_ITEM_NO <> '141452' THEN
            --获取数量
            SELECT count(1)
             INTO  V_IS_ALL_NUM
              FROM AR_DETAIL_TSTO_APPLY ESS
             WHERE ESS.PERSON_ID= IN_PERSON_ID
             AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
             AND   ESS.ITEM_NO ='141452'
             AND   ESS.DELETE_FLAG = 1
             AND   ESS.NULL_FLAG =1;
            IF V_IS_ALL_NUM > 0  THEN
                --获取当天加班he倒休PK_NO
               SELECT ESS.PK_NO
                INTO  V_ALL_PK_NO_OA
                FROM AR_DETAIL_TSTO_APPLY ESS
                WHERE ESS.PERSON_ID= IN_PERSON_ID
                AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
                AND   ESS.ITEM_NO ='141452'
                AND   ESS.DELETE_FLAG = 1
                AND   ESS.NULL_FLAG =1;
            END IF; 
            IF  V_IN_PK_NO NOT IN (V_ALL_PK_NO_OA) OR V_IS_ALL_NUM = 0  THEN
               RETURN '倒休处理页面不能添加加班数据，请到批量加班处理页面进行操作！';
            END IF;
       END IF;
        --倒休时间必须是4小时或者8小时
       IF V_IN_APPLY_LENGTH NOT IN (4,8) THEN
             RETURN '倒休只能做4小时或者8小时的申请';
       END IF;
       --获取当天加班条数
       SELECT COUNT(1)
       INTO  V_IS_OT_NUM
       FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.PERSON_ID= IN_PERSON_ID
       AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
       AND   ESS.ITEM_NO IN ('141444','141445','141446','141452')
       AND   ESS.DELETE_FLAG = 1
       AND   ESS.NULL_FLAG =1
       AND   ESS.QUANTITY  > 0 ;

       IF V_IS_OT_NUM = 1 THEN
           --获取当天加班类型
                SELECT ESS.ITEM_NO,ESS.QUANTITY,ESS.PK_NO,ESS.FROM_TIME,ESS.TO_TIME
                 INTO  V_IS_APPLY_TYPE,V_OT_LENGTH,V_PK_NO,V_FROM_TIME,V_TO_TIME
                 FROM AR_DETAIL_TSTO_APPLY ESS
                 WHERE ESS.PERSON_ID= IN_PERSON_ID
                 AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
                 AND   ESS.ITEM_NO IN ('141444','141445','141446','141452')
                 AND   ESS.DELETE_FLAG = 1
                 AND   ESS.NULL_FLAG =1
                 AND   ESS.QUANTITY >0 ;
           IF V_IS_APPLY_TYPE = '141452' AND V_OT_LENGTH > 4 AND V_PK_NO != V_IN_PK_NO THEN
             RETURN '当天已进行了8小时倒休申请!';
           ELSIF V_IS_APPLY_TYPE = '141452' AND V_OT_LENGTH = 4  THEN
             IF  V_PK_NO != V_IN_PK_NO THEN
                RETURN '当天已进行了4小时倒休申请,在原有倒休数据上做修改即可!';
             END IF;
           ELSIF  V_IS_APPLY_TYPE <> '141452' THEN
             IF  V_OT_LENGTH >4 THEN
                 RETURN '当天已进行了8小时加班申请,不允许在倒休添加,请在加班数据上做修改即可!';
             END IF;
             IF  V_OT_LENGTH =4 THEN
                IF
                 ((TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME  AND V_TO_TIME)
                   OR
                  (TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME  AND V_TO_TIME)
                   OR
                  (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') >=V_FROM_TIME AND TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_FROM_TIME ) 
                   OR
                  (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') >=V_TO_TIME AND TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_TO_TIME ))
                THEN
                  RETURN '和已申请加班时间冲突!';
                END IF;

             END IF;
           END IF;
       END IF;
        IF V_IS_OT_NUM = 2 THEN
           --获取当天加班he倒休PK_NO
            SELECT ESS.PK_NO
             INTO  V_ALL_PK_NO
              FROM AR_DETAIL_TSTO_APPLY ESS
             WHERE ESS.PERSON_ID= IN_PERSON_ID
             AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
             AND   ESS.ITEM_NO IN ('141452')
             AND   ESS.DELETE_FLAG = 1
             AND   ESS.NULL_FLAG =1
             AND   ESS.QUANTITY >0 ;
             IF V_IN_PK_NO NOT IN (V_ALL_PK_NO) THEN
                 RETURN '当天累计申请加班或者倒休已达到8小时!';
             END IF;
        END IF;
  END;
  RETURN V_OUT_STR;
END;
/

