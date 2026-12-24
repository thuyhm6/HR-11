CREATE OR REPLACE PROCEDURE "AR_AUTO_ZHOUMO_LASTMONTH" (IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_INTIME DATE ,
                                                        IN_OUTTIME DATE,
                                                        IN_CPNY_ID VARCHAR2,
                                                        IN_WORKSHIFTNO VARCHAR2,
                                                        IN_AR_MONTH_STR VARCHAR2,
                                                        IN_DATETYPE VARCHAR2)
  AUTHID CURRENT_USER IS


  VAR_QUANTITY  NUMBER :=0 ;
  VAR_OT_DEDUCT NUMBER:=0 ;
  VAR_SHANGBAN_WORKSHIFTNO varchar2(10);----上班的班次号
  VAR_IN_START_TIME date;
  VAR_DANGRIBANCI varchar2(20):='bai';
  /******************************************************************************
     NAME    :    -- AR_AUTO_ZHOUMO_OT_CAL
     PURPOSE :    --  周末 法定 自动加班 加班计算
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-11-20
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN


    IF   IN_INTIME  IS NOT NULL AND   IN_OUTTIME  IS NOT NULL

       THEN

        VAR_SHANGBAN_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , IN_CPNY_ID );

        VAR_OT_DEDUCT:=GET_SHENGCHAN_OT_DEDUCT (IN_INTIME,
                                           IN_OUTTIME,
                                           VAR_SHANGBAN_WORKSHIFTNO,
                                           IN_AR_DATE_STR)  ;



      SELECT MIN(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR  || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss')   ) into VAR_IN_START_TIME
     FROM AR_SHIFT020 WHERE    SHIFT_NO=VAR_SHANGBAN_WORKSHIFTNO;

     /*   DBMS_OUTPUT.PUT_LINE('周末加班');
        DBMS_OUTPUT.PUT_LINE(VAR_SHANGBAN_WORKSHIFTNO);
        DBMS_OUTPUT.PUT_LINE('VAR_IN_START_TIME '|| TO_CHAR(VAR_IN_START_TIME, 'YYYY-MM-DD HH24:MI') );
        DBMS_OUTPUT.PUT_LINE('IN_INTIME '|| TO_CHAR(IN_INTIME, 'YYYY-MM-DD HH24:MI') );
        DBMS_OUTPUT.PUT_LINE('IN_OUTTIME '|| TO_CHAR(IN_OUTTIME, 'YYYY-MM-DD HH24:MI') );
     */
           if IN_INTIME < VAR_IN_START_TIME  then  ----进门时间小于平时上班开始时间 以平时上班开始时间为准

              SELECT  ( IN_OUTTIME - VAR_IN_START_TIME ) * 24 * 60 - VAR_OT_DEDUCT  INTO VAR_QUANTITY FROM dual ;

           else
               SELECT  ( IN_OUTTIME - IN_INTIME ) * 24 * 60 - VAR_OT_DEDUCT  INTO VAR_QUANTITY FROM dual ;

           end if;
        --DBMS_OUTPUT.PUT_LINE('VAR_OT_DEDUCT '|| VAR_OT_DEDUCT );
        --  DBMS_OUTPUT.PUT_LINE('VAR_QUANTITY '|| VAR_QUANTITY );
   if IN_CPNY_ID ='LGETA' then
          if INSTR( GET_GLOBAL_NAME(IN_WORKSHIFTNO, 'zh'),'夜') > 0 then --根据当天是夜班休息还还是白班休息判断是不是夜班加班
          VAR_DANGRIBANCI :='ye';
       else

         VAR_DANGRIBANCI :='bai';
       end if;
   end if;
    --  DBMS_OUTPUT.PUT_LINE(VAR_DANGRIBANCI );
         INSERT INTO AR_DETAIL_LASTMONTH_TEMP
            (NO,
             PERSON_ID,
             ITEM_NO,
             FROM_TIME,
             TO_TIME,
             SHIFT_NO,
             AR_DATE_STR,
             AR_MONTH_STR,
             QUANTITY,
             LOCK_YN,
             DATE_TYPE,
             CREATE_DATE,
             UNIT,
             ITEM_TYPE,TEMP_QUANTITY)
          VALUES
            (AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
             IN_PERSON_ID,
             ( CASE
              when  VAR_DANGRIBANCI = 'bai' then   decode(IN_DATETYPE,'1441','141445','1442','141446','141445')  ---白班加班
              WHEN  VAR_DANGRIBANCI = 'ye' THEN   decode(IN_DATETYPE,'1441','217874','1442','217875','217874')  ---夜班加班
               else null   END ) ,
             IN_INTIME,
             IN_OUTTIME,
             IN_WORKSHIFTNO,
             IN_AR_DATE_STR,
             IN_AR_MONTH_STR,
             VAR_QUANTITY,-------------加班长度
             'N',
             IN_DATETYPE,
             SYSDATE,
             'HOUR',
             1,
             '0'
             );
        END IF ;


END;
/

