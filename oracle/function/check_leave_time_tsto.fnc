CREATE OR REPLACE FUNCTION "CHECK_LEAVE_TIME_TSTO"(IN_APPLY_LENGTH VARCHAR2,
                                               IN_FROM_TIME   VARCHAR2,
                                               IN_TO_TIME     VARCHAR2,
                                               IN_PERSON_ID   VARCHAR2,
                                               IN_APPLY_TYPE  VARCHAR2,
                                               IN_PK_NO  VARCHAR2)
  RETURN VARCHAR IS
  V_OUT_STR       VARCHAR2(200) := 'OK';

  V_IS_APPLY       NUMBER:=0;
  V_IS_APPLY_TYPE       NUMBER:=0;


  /******************************************************************************
  休假申请中，休假时间和已申请类型的验证！
  ******************************************************************************/
BEGIN

  BEGIN
    IF V_OUT_STR <> 'OK' THEN
      RETURN V_OUT_STR;
    END IF;
    
     --一个时间段内申请同一种假的验证
       SELECT COUNT(1) INTO V_IS_APPLY_TYPE
          FROM AR_DETAIL_TSTO_APPLY T
          WHERE T.AR_DATE_STR  BETWEEN SUBSTR(IN_FROM_TIME,0,10) AND SUBSTR(IN_TO_TIME,0,10)
          AND T.PERSON_ID = IN_PERSON_ID
          AND T.ITEM_NO NOT IN('141444','141445','141446','141452','141439','141440')
          AND T.AFFIRM_FLAG  NOT IN ('14014306','14014309','14014310')
          AND T.ITEM_NO = IN_APPLY_TYPE
          AND T.DELETE_FLAG = 1 AND T.NULL_FLAG = 1;
        IF V_IS_APPLY_TYPE > 10 THEN
            RETURN  get_local_name_personid(IN_PERSON_ID,'TSTO') || '已经做了'|| get_global_name(IN_APPLY_TYPE,'zh')||'申请,请在原先基础上做修改即可!';
        END IF;
     --时间冲突的验证
      SELECT COUNT(1)
        INTO V_IS_APPLY
        FROM AR_DETAIL_TSTO_APPLY AR
       WHERE AR.PERSON_ID = IN_PERSON_ID
         AND AR.ITEM_NO NOT IN('141444','141445','141446','141452','141439','141440')
         AND AR.AFFIRM_FLAG  NOT IN ('14014306','14014309','14014310')
         AND AR.DELETE_FLAG = 1 AND AR.NULL_FLAG = 1
         AND ((AR.FROM_TIME <= TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') AND AR.FROM_TIME >= TO_DATE(IN_TO_TIME,
                                                      'YYYY.MM.DD HH24:MI')) OR
              (AR.TO_TIME >= TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') AND AR.TO_TIME <= TO_DATE(IN_TO_TIME,
                                                      'YYYY.MM.DD HH24:MI')) OR
              (AR.FROM_TIME <= TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') AND AR.TO_TIME >= TO_DATE(IN_TO_TIME,
                                                      'YYYY.MM.DD HH24:MI')) OR
              (AR.FROM_TIME >= TO_DATE(IN_FROM_TIME,'YYYY.MM.DD HH24:MI') AND AR.TO_TIME <= TO_DATE(IN_TO_TIME,
                                                      'YYYY.MM.DD HH24:MI'))
                                                      );
        IF V_IS_APPLY >10  THEN
            RETURN  get_local_name_personid(IN_PERSON_ID,'TSTO') || '当前考勤申请时间和已申请的考勤时间冲突,请重新选择开始结束时间!';
        END IF;
  END;
  RETURN V_OUT_STR;
END;
/

