CREATE OR REPLACE PROCEDURE AR_DETAIL_FORUPDATE_DAYSE_P (IN_FROM_DATE VARCHAR2,
                                                  IN_TO_DATE VARCHAR2,IN_OLD_FROM_DATE VARCHAR2,IN_OLD_TO_DATE VARCHAR2,
                                                  IN_LEAVE_FROM_TIME VARCHAR2,
                                                  IN_LEAVE_TO_TIME VARCHAR2,
                                                  IN_NEW_LENGTH NUMBER,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  IN_PERSON_ID VARCHAR2)
----------修改已生成多天数据的开始结束日期
AUTHID CURRENT_USER IS
VAR_SELECT_EDATE      DATE:=TO_DATE(IN_LEAVE_TO_TIME,'YYYY/MM/DD HH24:MI:SS');--修改的结束时间
VAR_SELECT_SDATE      DATE:=TO_DATE(IN_LEAVE_FROM_TIME,'YYYY/MM/DD HH24:MI:SS');--修改的开始时间
  NO_PERMIT EXCEPTION;


BEGIN
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = force';
    
   /**********************************************************************/
    /* 判断to_date和old_to_date之间的大小关系                            */                                 
    /* 1.to_date>old_to_date 2.to_date<=old_to_date                      */
    /*********************************************************************/
IF IN_TO_DATE <= IN_OLD_TO_DATE THEN
     ---修改  old_from_date 到 to_date 之间的休假数据的toTime
    UPDATE AR_DETAIL_TSTO_APPLY ADTA
       SET ADTA.TO_TIME = VAR_SELECT_EDATE
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR BETWEEN IN_OLD_FROM_DATE AND IN_TO_DATE
     --产假、产假1、出差、研修、会议培训 周末和节假日也要更新
    AND ( 
        ( ADTA.ITEM_NO NOT IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE = '1440')
        OR 
        ( ADTA.ITEM_NO IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE IN ( '1440','1441','1442'))
        )
    AND ADTA.DELETE_FLAG=1
    AND ADTA.NULL_FLAG = 1
    AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');

    --delete from_date 到 old_to_date之间的记录，先删除已拆分的记录，不含修改结束日期当天的
     DELETE AR_DETAIL_TSTO_APPLY ADTA
     WHERE ADTA.PERSON_ID = IN_PERSON_ID
      AND ADTA.AR_DATE_STR BETWEEN  TO_CHAR(TO_DATE(IN_TO_DATE,'YYYY/MM/DD')+1,'YYYY/MM/DD')  AND IN_OLD_TO_DATE
     AND ( 
        ( ADTA.ITEM_NO NOT IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE = '1440')
        OR 
        ( ADTA.ITEM_NO IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE IN ( '1440','1441','1442'))
        )
      AND ADTA.DELETE_FLAG=1
      AND ADTA.NULL_FLAG = 1
      AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');

      --恢复备份数据
       UPDATE AR_DETAIL_TSTO_APPLY ADTA
       SET ADTA.Activity=1,
           ADTA.DELETE_FLAG=1,
           ADTA.NULL_FLAG=1
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR BETWEEN TO_CHAR(TO_DATE(IN_TO_DATE,'YYYY/MM/DD')+1,'YYYY/MM/DD') AND IN_OLD_TO_DATE  
    AND ADTA.DELETE_FLAG=0
    AND ADTA.NULL_FLAG = 0
    AND ADTA.ITEM_NO IN ('141439','141440');
    
 ELSE
     --将old_from_date这天的假的开始、结束、时长都变成最新的时间
     
      UPDATE AR_DETAIL_TSTO_APPLY ADTA
   SET ADTA.FROM_TIME = VAR_SELECT_SDATE,
       ADTA.TO_TIME = VAR_SELECT_EDATE,
       ADTA.QUANTITY = IN_NEW_LENGTH
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR = IN_OLD_FROM_DATE 
    AND ( 
        ( ADTA.ITEM_NO NOT IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE = '1440')
        OR 
        ( ADTA.ITEM_NO IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE IN ( '1440','1441','1442'))
        )
    AND ADTA.DELETE_FLAG=1
    AND ADTA.NULL_FLAG = 1
    AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');
     
         --delete from_date 到 to_date之间的记录，先删除已拆分的记录
     DELETE AR_DETAIL_TSTO_APPLY ADTA
     WHERE ADTA.PERSON_ID = IN_PERSON_ID
      AND ADTA.AR_DATE_STR BETWEEN TO_CHAR((TO_DATE(IN_FROM_DATE,'YYYY/MM/DD')+1),'YYYY/MM/DD')  AND IN_OLD_TO_DATE
      AND ( 
        ( ADTA.ITEM_NO NOT IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE = '1440')
        OR 
        ( ADTA.ITEM_NO IN ('141461','141463','141469','14013791','218126') 
        AND ADTA.DATE_TYPE IN ( '1440','1441','1442'))
        )
      AND ADTA.DELETE_FLAG=1
      AND ADTA.NULL_FLAG = 1
      AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');

      --恢复备份数据
       UPDATE AR_DETAIL_TSTO_APPLY ADTA
       SET ADTA.Activity=1,
           ADTA.DELETE_FLAG=1,
           ADTA.NULL_FLAG=1
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR BETWEEN TO_CHAR((TO_DATE(IN_FROM_DATE,'YYYY/MM/DD')+1),'YYYY/MM/DD')  AND IN_OLD_TO_DATE
    AND ADTA.DELETE_FLAG=0
    AND ADTA.NULL_FLAG = 0
    AND ADTA.ITEM_NO  IN( '141439','141440');

    --调用拆分假的存储
    ar_change_leave_days_p;
    
    
END IF;
   EXECUTE IMMEDIATE 'alter session set cursor_sharing = exact';
END;
/

