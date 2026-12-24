CREATE OR REPLACE PROCEDURE "AR_AUTO_PINRI_LASTMONTH" (IN_PERSON_ID    VARCHAR2,
                                                        IN_AR_DATE_STR  VARCHAR2,
                                                        IN_INTIME DATE ,
                                                        IN_OUTTIME DATE,
                                                        IN_CPNY_ID VARCHAR2,
                                                        IN_WORKSHIFTNO VARCHAR2,
                                                        IN_AR_MONTH_STR VARCHAR2,
                                                        IN_DATETYPE VARCHAR2)
  AUTHID CURRENT_USER IS

  VAR_OT_TIME_START DATE;  ---加班开始时间
  VAR_OT_MINS   NUMBER ;--加班时常
  VAR_QUANTITY  NUMBER :=0 ;
  VAR_TO_TIME    varchar2(20);
  VAR_FROM_TIME    varchar2(20);
  VAR_COUNT   NUMBER ;--
   VAR_SUM_OT   NUMBER ;
     VAR_PK_NO   varchar2(20) ;
  /******************************************************************************
     NAME    :    -- AR_AUTO_PINRI_OT_CAL
     PURPOSE :    --  平日自动加班 加班计算
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-11-10 13:38:08
     UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  ******************************************************************************/
BEGIN

/*
DECODE(MAX(B.OT_TIME_START),
                              NULL,
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' ||
                                          TO_CHAR(A.TO_TIME, 'HH24:mi:ss'),
                                          'YYYY/MM/DD HH24:mi:ss')),
                              MAX(END_DAY_OFFSET +
                                  TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))

                              )  INTO VAR_OT_TIME_START

*/
      SELECT   MAX(END_DAY_OFFSET +
                    TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))
                      INTO VAR_OT_TIME_START
                FROM AR_SHIFT020 A, AR_SHIFT010 B
                 WHERE B.SHIFT_NO = A.SHIFT_NO
                   AND A.SHIFT_NO =IN_WORKSHIFTNO
                 GROUP BY A.ITEM_NO;
 -- DBMS_OUTPUT.PUT_LINE('VAR_OT_TIME_START '|| TO_CHAR(VAR_OT_TIME_START, 'YYYY-MM-DD HH24:MI') );
 -- DBMS_OUTPUT.PUT_LINE('IN_INTIME '|| TO_CHAR(IN_INTIME, 'YYYY-MM-DD HH24:MI') );
 -- DBMS_OUTPUT.PUT_LINE('IN_OUTTIME '|| TO_CHAR(IN_OUTTIME, 'YYYY-MM-DD HH24:MI') );

    IF   IN_INTIME  IS NOT NULL AND   IN_OUTTIME  IS NOT NULL
      AND IN_INTIME <=VAR_OT_TIME_START AND ( IN_OUTTIME >=  VAR_OT_TIME_START  + 1/48  or ( IN_CPNY_ID='LGEQH'  and IN_OUTTIME >=  VAR_OT_TIME_START ) )
       THEN
         SELECT  ( IN_OUTTIME - VAR_OT_TIME_START ) * 24 * 60  INTO VAR_QUANTITY FROM dual ;

         if IN_CPNY_ID='LGEQH'
           then
               if IN_OUTTIME >= to_date(IN_AR_DATE_STR ||''||'17:30:00','YYYY/MM/DD HH24:MI:SS') then
             BEGIN
                  select COUNT(PERSON_ID ),sum(NVL(QUANTITY,0)) into  VAR_COUNT,VAR_SUM_OT
                    from  AR_DETAIL_LASTMONTH_TEMP where  PERSON_ID=IN_PERSON_ID
                  and ITEM_NO='141444' and AR_DATE_STR=IN_AR_DATE_STR;
             EXCEPTION
                  WHEN NO_DATA_FOUND
                  THEN
                    VAR_COUNT:=0;
                    VAR_SUM_OT:=0;
             END;

            if VAR_COUNT > 0 and VAR_SUM_OT > 0 then
                 select NO into VAR_PK_NO
                 from  AR_DETAIL_LASTMONTH_TEMP where  PERSON_ID=IN_PERSON_ID
                 and ITEM_NO='141444' and AR_DATE_STR=IN_AR_DATE_STR and rownum =1;

                update  AR_DETAIL_LASTMONTH_TEMP set QUANTITY= QUANTITY + 60
                where NO= VAR_PK_NO;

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
                   '141444', ---平日加班（付薪）
                   to_date(IN_AR_DATE_STR ||''||'16:30:00','YYYY/MM/DD HH24:MI:SS'),
                   VAR_OT_TIME_START,
                   IN_WORKSHIFTNO,
                   IN_AR_DATE_STR,
                   IN_AR_MONTH_STR,
                   60,-------------加班长度
                   'N',
                   IN_DATETYPE,
                   SYSDATE,
                   'HOUR',
                   1,
                   '0'
                   );
             end if ;
            end if ;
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
                   '141444', ---平日加班（付薪）
                   VAR_OT_TIME_START,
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

              end if ;
        END IF ;


END;
/

