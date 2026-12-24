CREATE OR REPLACE PROCEDURE "AR_DETAIL_LASTMONTH_LGECR_CAL" (IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_INTIME DATE ,
                                                        IN_OUTTIME DATE,
                                                        IN_CPNY_ID VARCHAR2,
                                                        IN_WORKSHIFTNO VARCHAR2,
                                                        IN_AR_MONTH_STR VARCHAR2,
                                                        IN_DATETYPE VARCHAR2)
  AUTHID CURRENT_USER IS
  VAR_COUNT_TEMP            INT; --记数
  VAR_TEMP_QUANTITY  NUMBER;--临时数据时长
  VAR_QUANTITY  NUMBER :=0 ;
  VAR_SUM_OT   NUMBER ;
  VAR_CHIDAO_QUANTITY  NUMBER :=0 ;
  VAR_ZAOTUI_QUANTITY  NUMBER :=0 ;
   VAR_OT_DEDUCT NUMBER :=0 ;
  /******************************************************************************
     NAME    :    -- AR_DETAIL_LGECR_CAL
     PURPOSE :    --  CR正常出勤 和 迟到早退计算
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2015-2-11 13:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN
---删除当天计算出的正常出勤 迟到 早退 旷工
DELETE FROM AR_DETAIL_LASTMONTH_TEMP   WHERE AR_DATE_STR = IN_AR_DATE_STR AND  PERSON_ID = IN_PERSON_ID
 AND  ITEM_NO IN ('141439','141443','141441','141442');


       SELECT COUNT(*),   nvl(SUM(QUANTITY),0)
                  INTO VAR_COUNT_TEMP, VAR_TEMP_QUANTITY
                                      FROM AR_DETAIL_LASTMONTH_TEMP A, AR_ITEM B
                                      WHERE A.PERSON_ID = IN_PERSON_ID
                                      AND A.AR_DATE_STR = IN_AR_DATE_STR
                                      AND A.ITEM_NO = B.ITEM_NO
                                      AND B.ITEM_GROUP_CODE IN ('1431')
                                      AND A.ITEM_NO NOT IN( '141462' );
      DBMS_OUTPUT.PUT_LINE('当天（除去哺乳假 ）有没有休假   '||VAR_COUNT_TEMP );
    if VAR_COUNT_TEMP > 0  then
      ---有半天休假
          if IN_INTIME is null or IN_OUTTIME is null or IN_OUTTIME ='' or IN_INTIME='' then


              SELECT TRUNC( (  to_date(to_char(IN_OUTTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI') - to_date(to_char(IN_INTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI')   ) *24/0.5 ) *0.5 into  VAR_QUANTITY  FROM DUAL ;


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
                           '141443',---旷工
                           IN_INTIME,
                           IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           4,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
      else
          if   VAR_TEMP_QUANTITY > 0  and VAR_TEMP_QUANTITY <= 4    then
              if  VAR_QUANTITY >=2 then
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
                           '141439',---正长出勤
                           IN_INTIME,
                           IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           CASE
                              when  VAR_QUANTITY >= 4 THEN 4
                              else VAR_QUANTITY END  ,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
              else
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
                           '141443',---旷工
                           IN_INTIME,
                           IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           4,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
              end if ;

          end if;

      end if ;
   else
      ---无休假
      if IN_INTIME is null or IN_OUTTIME is null or IN_OUTTIME ='' or IN_INTIME='' then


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
                           '141443',---旷工
                           IN_INTIME,
                           IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           8,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
      else
          VAR_OT_DEDUCT:=GET_SHENGCHAN_OT_DEDUCT (IN_INTIME,
                                           IN_OUTTIME,
                                           IN_WORKSHIFTNO,
                                           IN_AR_DATE_STR)  ;


              SELECT TRUNC( (  to_date(to_char(IN_OUTTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI') - to_date(to_char(IN_INTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI')   ) *24/0.5 ) *0.5 - TRUNC((VAR_OT_DEDUCT/60)) into  VAR_QUANTITY  FROM DUAL ;
              SELECT TRUNC( (   to_date(to_char(IN_INTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI') - to_date(IN_AR_DATE_STR||' 09:30','YYYY/MM/DD HH24:MI') ) *24*60 )into  VAR_CHIDAO_QUANTITY  FROM DUAL ;
              SELECT TRUNC( (   to_date(IN_AR_DATE_STR||' 15:30','YYYY/MM/DD HH24:MI') -  to_date(to_char(IN_OUTTIME,'YYYY/MM/DD HH24:MI'),'YYYY/MM/DD HH24:MI')  ) *24*60 )into  VAR_ZAOTUI_QUANTITY  FROM DUAL ;

              if VAR_CHIDAO_QUANTITY > 0 then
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
                           '141441',---chidao
                           to_date(IN_AR_DATE_STR||' 09:30:00','YYYY/MM/DD HH24:MI:SS')  ,
                           IN_INTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           VAR_CHIDAO_QUANTITY,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'MINUTE',
                           1,
                           '0'
                           );



              end if ;

                 if VAR_ZAOTUI_QUANTITY > 0 then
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
                           '141442',---早退
                           IN_OUTTIME,
                           to_date(IN_AR_DATE_STR||' 15:30:00','YYYY/MM/DD HH24:MI:SS')  ,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           VAR_ZAOTUI_QUANTITY,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'MINUTE',
                           1,
                           '0'
                           );



              end if ;
          if VAR_QUANTITY >= 0 then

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
                           '141439',---正长出勤
                           IN_INTIME,
                           IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,

                            CASE
                              when  VAR_QUANTITY >= 8 THEN 8
                              else VAR_QUANTITY END  ,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );

            end if;
          if  VAR_CHIDAO_QUANTITY <> 0 and VAR_ZAOTUI_QUANTITY <> 0 then
             if ( VAR_CHIDAO_QUANTITY >=120 or  VAR_ZAOTUI_QUANTITY >= 120 ) and VAR_QUANTITY <=0 then
              DELETE FROM AR_DETAIL_LASTMONTH_TEMP   WHERE AR_DATE_STR = IN_AR_DATE_STR AND  PERSON_ID = IN_PERSON_ID
                  and ITEM_NO in ( '141441','141442', '141443', '141439' );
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
                           '141443',---旷工
                           null,-- IN_INTIME,
                            null,-- IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           8,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
             end if;
             if ( VAR_CHIDAO_QUANTITY >=120 or VAR_ZAOTUI_QUANTITY >= 120 ) and  VAR_QUANTITY > 0 then
                 DELETE FROM AR_DETAIL_LASTMONTH_TEMP   WHERE AR_DATE_STR = IN_AR_DATE_STR AND  PERSON_ID = IN_PERSON_ID
                  and ITEM_NO in ( '141441','141442');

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
                           '141443',---旷工
                          null,--- IN_INTIME,
                         null,---  IN_OUTTIME,
                           IN_WORKSHIFTNO,
                           IN_AR_DATE_STR,
                           IN_AR_MONTH_STR,
                           4,
                           'N',
                           IN_DATETYPE,
                           SYSDATE,
                           'HOUR',
                           1,
                           '0'
                           );
             end if ;

          end if ;

         end if ;
    end if ;

END;
/

