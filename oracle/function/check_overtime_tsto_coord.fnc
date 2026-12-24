CREATE OR REPLACE FUNCTION "CHECK_OVERTIME_TSTO_COORD"(IN_AR_DATE_STR VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_TO_TIME     VARCHAR2,
                                               IN_PERSON_ID   VARCHAR2,
                                               IN_PK_NO  VARCHAR2,
                                               IN_APPLY_LENGTH VARCHAR2,
                                               IN_ITEM_NO VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR       VARCHAR2(200) := 'OK';

  V_IS_OT_NUM       NUMBER:=0;
  V_IS_OT_LIN_NUM       NUMBER:=0;
  V_IS_APPLY_TYPE  VARCHAR2(10);
  V_DATE_TYPE    VARCHAR2(10);
  V_POST_DIFF    VARCHAR2(10);
  V_OT_LENGTH   NUMBER:=0;
 /* V_OT_LENGTH_PK   NUMBER:=0;*/
  V_IN_APPLY_LENGTH    NUMBER(6,2) := TO_NUMBER(IN_APPLY_LENGTH);
  V_PK_NO       NUMBER;
  V_ALL_PK_NO   NUMBER;
  V_IN_PK_NO    NUMBER := TO_NUMBER(IN_PK_NO);
  V_FROM_TIME  DATE;
  V_TO_TIME    DATE;
  V_FROM_TIME_AJ  DATE;
  V_TO_TIME_AJ    DATE;
  /******************************************************************************
  加班管理中对加班数据的验证
  ******************************************************************************/
BEGIN

  BEGIN

     /* IF IN_ITEM_NO = '141452' THEN
         SELECT ESS.QUANTITY
          INTO  V_OT_LENGTH_PK
         FROM AR_DETAIL_TSTO_APPLY ESS
         WHERE ESS.PK_NO=V_IN_PK_NO;
         IF V_OT_LENGTH_PK=0 THEN
            RETURN '!';
         END IF;
      END IF;*/
       --获取该人当天的日期类型
       V_DATE_TYPE := get_ar_from_ar_detail_datetype(IN_PERSON_ID,IN_AR_DATE_STR,'TSTO');
        --获取G/P
       V_POST_DIFF := GET_FINAL_G_P(IN_PERSON_ID,IN_AR_DATE_STR,'TSTO');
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
        --获取当天加班0的条数
       SELECT COUNT(1)
       INTO  V_IS_OT_LIN_NUM
       FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.PERSON_ID= IN_PERSON_ID
       AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
       AND   ESS.ITEM_NO IN ('141444','141445','141446','141452')
       AND   ESS.DELETE_FLAG = 1
       AND   ESS.NULL_FLAG =1
       AND   ESS.QUANTITY  = 0 ;
         --内务加班时长的验证，当天加班时长不能超过8小时
       IF V_DATE_TYPE <> '1440' THEN
          IF V_POST_DIFF = 'G' THEN
             IF  V_IN_APPLY_LENGTH >8 THEN
                 RETURN 'G职周末申请的加班时长不能超过8小时!';
             END IF;
          END IF;
       END IF;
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
                IF
                  ((TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME  AND V_TO_TIME)
                   OR
                  (TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME  AND V_TO_TIME)
                   OR
                  (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') >=V_FROM_TIME AND TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_FROM_TIME )
                   OR
                  (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') >=V_TO_TIME AND TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_TO_TIME ))
                THEN
                  RETURN '和已申请数据的时间冲突!';
                END IF;
             END IF;
           ELSIF  V_IS_APPLY_TYPE <> '141452' THEN
             IF  V_OT_LENGTH <> 0 THEN
                  IF   V_PK_NO != V_IN_PK_NO AND IN_ITEM_NO <> '141452' THEN
                    RETURN '当天已进行了4小时加班申请,请在原先加班数据上修改即可!';
                  END IF;
             END IF;
           END IF;
       END IF;
        IF V_IS_OT_NUM = 2 AND V_IS_OT_LIN_NUM <> 0 THEN
                 RETURN '当天已经分别进行了加班和倒休申请,请在原先基础上修改即可!';
        END IF;
        IF V_IS_OT_NUM = 2  THEN
             SELECT ESS.FROM_TIME,ESS.TO_TIME
                 INTO  V_FROM_TIME_AJ,V_TO_TIME_AJ
                 FROM AR_DETAIL_TSTO_APPLY ESS
                 WHERE ESS.PERSON_ID= IN_PERSON_ID
                 AND   ESS.AR_DATE_STR=IN_AR_DATE_STR
                 AND   ESS.ITEM_NO = '141452'
                 AND   ESS.DELETE_FLAG = 1
                 AND   ESS.NULL_FLAG =1
                 AND   ESS.QUANTITY >0 ;
             IF
                  ((TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME_AJ AND V_TO_TIME_AJ)
                   OR
                   (TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI') BETWEEN V_FROM_TIME_AJ AND V_TO_TIME_AJ)
                   OR
                   (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI')>=V_FROM_TIME_AJ AND  TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_FROM_TIME_AJ )
                   OR
                   (TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI')>=V_TO_TIME_AJ AND  TO_DATE(IN_TO_TIME,'YYYY.MM.DD HH24:MI')<=V_TO_TIME_AJ )
                   )
             THEN
                 RETURN '和已申请数据的时间冲突!';
             END IF;
        END IF;
  END;
  RETURN V_OUT_STR;
END;
/

