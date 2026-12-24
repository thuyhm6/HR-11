CREATE OR REPLACE PROCEDURE "AR_SVC_AUTO_OT_LGECH_CAL" (IN_PERSON_ID    VARCHAR2,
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
  VAR_NOW_OT_TOTAL  NUMBER :=0 ;
  /******************************************************************************
     NAME    :    -- AR_SVC_AUTO_OT_LGECH_CAL
     PURPOSE :    -- CH法人 SVC班次 平日自动加班 加班计算
     IMPUT   :    -- IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
     Author  :    -- roby
     CreateDate : -- 2014-11-4 13:38:08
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

      SELECT    MAX(END_DAY_OFFSET +
                    TO_DATE(IN_AR_DATE_STR || ' ' || B.OT_TIME_START,
                                          'YYYY/MM/DD HH24:mi:ss'))
                  INTO VAR_OT_TIME_START

                  FROM AR_SHIFT020 A, AR_SHIFT010 B
                 WHERE B.SHIFT_NO = A.SHIFT_NO
                   AND A.SHIFT_NO =IN_WORKSHIFTNO
                  GROUP BY A.ITEM_NO;


    IF   IN_INTIME  IS NOT NULL AND   IN_OUTTIME  IS NOT NULL
      AND IN_INTIME <=VAR_OT_TIME_START AND  IN_OUTTIME >= VAR_OT_TIME_START  + 1/24
       THEN
         SELECT  ( IN_OUTTIME - VAR_OT_TIME_START ) * 24 * 60  INTO VAR_OT_MINS FROM dual ;
         IF VAR_OT_MINS >= 60
           THEN
            IF IN_WORKSHIFTNO in ('299001','299000')  --- 售后C 和售后A+B 加班最多1小时
              THEN
                VAR_QUANTITY :=60;
              END IF;
            IF   IN_WORKSHIFTNO in ('299002','299007')   --- 售后B+C 和 售后A+C 加班最多2小时
             THEN
                 IF  VAR_OT_MINS >120    THEN
                   VAR_QUANTITY :=120;
                 ELSIF VAR_OT_MINS >60 and VAR_OT_MINS <120  THEN
                   VAR_QUANTITY :=60;
                 else
                      VAR_QUANTITY :=VAR_OT_MINS;
                 END IF ;
            END IF;

          END IF ;
  VAR_NOW_OT_TOTAL :=  GET_OT_COUNT_CH(IN_PERSON_ID,IN_CPNY_ID,IN_AR_DATE_STR)*60;
 -- dbms_output.put_line(VAR_NOW_OT_TOTAL);
  -- dbms_output.put_line(VAR_QUANTITY);
  if VAR_NOW_OT_TOTAL < 2160 then

       if  VAR_NOW_OT_TOTAL  + VAR_QUANTITY > 2160
         then
           VAR_QUANTITY:= 2160 - VAR_NOW_OT_TOTAL;
         end if;

         INSERT INTO AR_DETAIL_TEMP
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
            (AR_DETAIL_TEMP_SEQ.NEXTVAL,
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

     end if;

 END IF ;

 --------不用计算中午的迟到和早退
select to_char(MIN(t.to_time), 'HH24:MI:SS')
  into VAR_TO_TIME
  from AR_SHIFT020 t
 WHERE t.shift_no = IN_WORKSHIFTNO; --早退 141442
select to_char(MAX(t.from_time), 'HH24:MI:SS')
  into VAR_FROM_TIME
  from AR_SHIFT020 t
 WHERE t.shift_no = IN_WORKSHIFTNO; ---迟到   141441

DELETE FROM AR_DETAIL_TEMP
 WHERE PERSON_ID = IN_PERSON_ID
   AND AR_DATE_STR = IN_AR_DATE_STR
   AND ITEM_NO = '141441'
   AND from_time = to_date(IN_AR_DATE_STR || ' ' || VAR_FROM_TIME,'YYYY/MM/DD HH24:MI:SS'); --迟到   141441

DELETE FROM AR_DETAIL_TEMP
 WHERE PERSON_ID = IN_PERSON_ID
   AND AR_DATE_STR = IN_AR_DATE_STR
   AND ITEM_NO = '141442'
   AND to_time = to_date(IN_AR_DATE_STR || ' ' || VAR_TO_TIME,'YYYY/MM/DD HH24:MI:SS'); --早退 141442
END;
/

