CREATE OR REPLACE PROCEDURE AR_DETAIL_SAME_FROM_END_SST (IN_FROM_DATE VARCHAR2,
                                                  IN_TO_DATE VARCHAR2,IN_OLD_FROM_DATE VARCHAR2,IN_OLD_TO_DATE VARCHAR2,
                                                  IN_LEAVE_FROM_TIME VARCHAR2,
                                                  IN_LEAVE_TO_TIME VARCHAR2,
                                                  IN_NEW_LENGTH NUMBER,
                                                  IN_CPNY_ID  VARCHAR2,
                                                  IN_ITEM_NO  VARCHAR2,
                                                  IN_PERSON_ID VARCHAR2)
----------修改已生成多天数据的开始结束日期
AUTHID CURRENT_USER IS
VAR_SELECT_EDATE      DATE:=TO_DATE(IN_LEAVE_TO_TIME,'YYYY/MM/DD HH24:MI:SS');--修改的结束时间
VAR_SELECT_SDATE      DATE:=TO_DATE(IN_LEAVE_FROM_TIME,'YYYY/MM/DD HH24:MI:SS');--修改的开始时间
  NO_PERMIT EXCEPTION;


BEGIN

   /**********************************************************************/
   /*  在多天假的基础上把多天假的开始日期改成往后延改成其他假期，其他不变*/
    /*********************************************************************/
     ---修改  old_from_date 到 from_date 之间的休假数据的toTime
    UPDATE AR_DETAIL_SST_APPLY ADTA
       SET ADTA.TO_TIME = TO_DATE(IN_FROM_DATE || '17:00:00','YYYY/MM/DD HH24:MI:SS')-1
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR BETWEEN IN_OLD_FROM_DATE AND TO_CHAR(TO_DATE(IN_FROM_DATE,'YYYY/MM/DD') - 1,'YYYY/MM/DD')
    AND ADTA.DATE_TYPE = '1440'
    AND ADTA.DELETE_FLAG=1
    AND ADTA.NULL_FLAG = 1
    AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');

     ---修改  from_date 到 old_to_date 之间的休假数据的toTime
    UPDATE AR_DETAIL_SST_APPLY ADTA
       SET ADTA.FROM_TIME = TO_DATE(IN_FROM_DATE || '08:00:00','YYYY/MM/DD HH24:MI:SS'),
           ADTA.ITEM_NO = IN_ITEM_NO
    WHERE ADTA.PERSON_ID = IN_PERSON_ID
    AND ADTA.AR_DATE_STR BETWEEN IN_FROM_DATE AND IN_OLD_TO_DATE
    AND ADTA.DATE_TYPE = '1440'
    AND ADTA.DELETE_FLAG=1
    AND ADTA.NULL_FLAG = 1
    AND ADTA.ITEM_NO NOT IN('141444','141445','141446','141452');
END;
/

