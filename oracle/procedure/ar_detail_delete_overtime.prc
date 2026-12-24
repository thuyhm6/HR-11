CREATE OR REPLACE PROCEDURE "AR_DETAIL_DELETE_OVERTIME"(
                                               IN_PK_NO  VARCHAR2,IN_CPNY_ID VARCHAR2)
 AUTHID CURRENT_USER IS

  V_IN_PK_NO    NUMBER := TO_NUMBER(IN_PK_NO);
  V_IS_APPLY_NUM    NUMBER := 0;
  V_QUANTITY     NUMBER(6,2);
  V_PERSON_ID   VARCHAR2(10);
  V_AR_DATE_STR VARCHAR2(20);
  V_SHIFT_NO  VARCHAR2(20);
  var_last_time   VARCHAR(20);
  var_first_time   VARCHAR(20);
  var_last_time_temp   VARCHAR(20);
  var_first_time_temp   VARCHAR(20);
  V_DATE_TYPE   VARCHAR(20);
  V_ITEM_NO      VARCHAR(20);
  V_PK_ITEM_NO      VARCHAR(20);
  NO_PERMIT EXCEPTION;

  /******************************************************************************
  加班管理中删除
  ******************************************************************************/
BEGIN
  --获取PK_NO对应的数据
   SELECT   ESS.Person_Id,ESS.AR_DATE_STR ,ESS.SHIFT_NO,ESS.DATE_TYPE
     INTO  V_PERSON_ID,V_AR_DATE_STR,V_SHIFT_NO,V_DATE_TYPE
    FROM AR_DETAIL_TSTO_APPLY ESS WHERE ESS.PK_NO=V_IN_PK_NO;

    var_first_time_temp := GET_AR_SHIFT_TIME_U(V_SHIFT_NO,V_AR_DATE_STR,IN_CPNY_ID,'FIRST');
    var_last_time_temp := GET_AR_SHIFT_TIME_U(V_SHIFT_NO,V_AR_DATE_STR,IN_CPNY_ID,'LAST');

    IF V_DATE_TYPE ='1440' THEN
       V_ITEM_NO := '141444';
       var_first_time := var_first_time_temp;
       var_last_time := var_last_time_temp;
    ELSIF V_DATE_TYPE ='1441' THEN
       V_ITEM_NO := '141445';
      var_first_time := var_first_time_temp;
      var_last_time := var_first_time_temp;
    ELSE
        V_ITEM_NO := '141446';
         var_first_time := var_first_time_temp;
      var_last_time := var_first_time_temp;
    END IF;

    --获取V_IN_PK_NO对应的时长,如果长度为0是不允许被删除的
      SELECT ESS.QUANTITY
        INTO V_QUANTITY
        FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.PK_NO=V_IN_PK_NO;
        --获取V_IN_PK_NO对应的ITEM_NO,倒休的话删除掉要重新插入一条数据
      SELECT ESS.Item_No
        INTO V_PK_ITEM_NO
        FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.PK_NO=V_IN_PK_NO;

       --判断当天是否有初倒休以外的其他加班数据
       SELECT count(1)
        INTO V_IS_APPLY_NUM
       FROM AR_DETAIL_TSTO_APPLY ESS
       WHERE ESS.AR_DATE_STR=V_AR_DATE_STR
       AND   ESS.PERSON_ID = V_PERSON_ID
       AND   ESS.NULL_FLAG=1
       AND   ESS.DELETE_FLAG=1
       AND   ESS.ITEM_NO = '141452';
   IF V_IS_APPLY_NUM >0 THEN
      DELETE AR_DETAIL_TSTO_APPLY ESS WHERE ESS.PK_NO=V_IN_PK_NO;
      IF  V_PK_ITEM_NO='141452' THEN
         AR_CREATE_TSTO_NOT_NULL_ADJUST(V_AR_DATE_STR,V_AR_DATE_STR,'TSTO',V_PERSON_ID);
      END IF;
   ELSE
      IF V_QUANTITY > 0 THEN
        UPDATE AR_DETAIL_TSTO_APPLY AA
           SET AA.ACTIVITY = 0,
               AA.QUANTITY =0,
               AA.FROM_TIME = TO_DATE(var_first_time,'YYYY-MM-DD HH24:MI:SS'),
               AA.TO_TIME = TO_DATE(var_last_time,'YYYY-MM-DD HH24:MI:SS'),
               AA.AFFIRM_FLAG=14014306,
               AA.ITEM_NO=V_ITEM_NO,
               AA.APPLY_NO = '',
               AA.REASON_OTHER = '',
               AA.UPDATE_DATE = '',
               AA.UPDATED_IP = '',
               AA.UPDATED_BY = '',
               AA.CREATED_BY = 'SYSD',
               AA.CREATE_DATE = SYSDATE
         WHERE PK_NO = V_IN_PK_NO;
      END IF;
   END IF;
END;
/

