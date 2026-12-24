CREATE OR REPLACE PROCEDURE "AR_DETAIL_LAST_FUNVQINGNIAN" (IN_CPNY_ID     VARCHAR2,
                                                IN_PERSON_ID   VARCHAR2,
                                                IN_AR_DATE_STR VARCHAR2,
                                                IN_SHIFTNO VARCHAR2
                                                )

AUTHID CURRENT_USER IS
  VAR_COUNT             INT; --记数

  VAR_SEXCODE           VARCHAR2(10);
  VAR_XIUJIA_COUNT      INT; --记数
  VAR_ZHENGCHANG        VARCHAR2(10);
  VAR_ZAOTUI            VARCHAR2(10);
  VAR_TYPEID            VARCHAR2(12);
  VAR_QUANTITY          VARCHAR2(12);
  VAR_FROM_TIME         DATE;
  VAR_TO_TIME           DATE;
  VAR_ZAOTUI_TIME       DATE;
  VAR_AGE               NUMBER;
BEGIN

  /******************************************************************************
       NAME    :    -- AR_DETAIL_LAST_FUNVQINGNIAN
       PURPOSE :    --妇女节 青年节 加班计算逻辑 追溯
       NOTES:
       IMPUT   :    --IN_CPNY_ID 法人号 IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
       Author  :    -- roby
       CreateDate : -- 2014-9-19 13:38:08
       UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）


  ******************************************************************************/
  /*
    HZ 法人 妇女节下午放假时 加班按照周末加班计算，下班后按照平日加班计算
     青年节
  */
 IF IN_CPNY_ID IN ('LGEHZ','LGEND') THEN


            SELECT H.SEXCODE ,
            TRUNC(MONTHS_BETWEEN(TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD'), H.DOB) / 12)
            INTO VAR_SEXCODE ,VAR_AGE
             FROM HR_EMPLOYEE T, HR_PERSONAL_INFO H
             WHERE T.PERSON_ID = H.PERSON_ID
                     AND T.CPNY_ID = IN_CPNY_ID
                     AND T.PERSON_ID= IN_PERSON_ID ;

     SELECT T.TYPEID  INTO VAR_TYPEID
          FROM AR_CALENDER T
         WHERE T.DDATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD')
           AND T.CPNY_ID =IN_CPNY_ID;

  IF (to_char( to_date(IN_AR_DATE_STR ,'YYYY/MM/DD'),'MMDD')='0308' AND VAR_TYPEID =  '1440'
     AND VAR_SEXCODE='F' AND  IN_CPNY_ID IN ('LGEHZ','LGEND')  )
     OR
     (to_char( to_date(IN_AR_DATE_STR ,'YYYY/MM/DD'),'MMDD')='0504' AND VAR_TYPEID =  '1440'
     AND VAR_AGE <= 28 AND IN_CPNY_ID IN ('LGEHZ') )
     THEN
           SELECT COUNT(A.PERSON_ID)
                   INTO VAR_COUNT
                    FROM AR_DETAIL_LASTMONTH_TEMP A
                    WHERE   A.PERSON_ID = IN_PERSON_ID
                           AND A.AR_DATE_STR = IN_AR_DATE_STR
                           AND A.ITEM_NO ='141439' ; --正常出勤
            SELECT COUNT(A.PERSON_ID)
                   INTO VAR_XIUJIA_COUNT
                    FROM AR_DETAIL_LASTMONTH_TEMP A , AR_ITEM B, AR_ITEM_PARAM C
                    WHERE  A.ITEM_NO = B.ITEM_NO
                           AND A.ITEM_NO = C.ITEM_NO
                           AND C.CPNY_ID = IN_CPNY_ID
                           AND B.ITEM_GROUP_CODE   IN ('1431', '1435') --休假
                           AND A.PERSON_ID = IN_PERSON_ID
                           AND A.AR_DATE_STR = IN_AR_DATE_STR;

              IF   VAR_COUNT > 0 AND VAR_XIUJIA_COUNT= 0
                THEN
                   SELECT A.Quantity INTO VAR_ZHENGCHANG

                    FROM AR_DETAIL_LASTMONTH_TEMP A
                    WHERE   A.PERSON_ID = IN_PERSON_ID
                           AND A.AR_DATE_STR = IN_AR_DATE_STR
                           AND A.ITEM_NO ='141439' ; --正常出勤
                  BEGIN
                           SELECT A.Quantity INTO VAR_ZAOTUI  --, a.From_Time INTO VAR_ZAOTUI_TIME
                            FROM AR_DETAIL_LASTMONTH_TEMP A
                            WHERE   A.PERSON_ID = IN_PERSON_ID
                                   AND A.AR_DATE_STR = IN_AR_DATE_STR
                                   AND A.ITEM_NO ='141442' ; --早退
                    EXCEPTION
                        WHEN NO_DATA_FOUND
                        THEN
                           VAR_ZAOTUI := 0;
                     END;

         SELECT MAX(BEGIN_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(FROM_TIME, 'HH24:mi:ss'), 'YYYY/MM/DD HH24:mi:ss')  ),
           MAX(END_DAY_OFFSET +
               TO_DATE(IN_AR_DATE_STR || ' ' || TO_CHAR(TO_TIME, 'HH24:mi:ss'),'YYYY/MM/DD HH24:mi:ss') )
         INTO  VAR_FROM_TIME, VAR_TO_TIME
            FROM AR_SHIFT020
         WHERE SHIFT_NO = IN_SHIFTNO;



                        IF   VAR_ZHENGCHANG >= 8 AND   VAR_ZAOTUI  =0 THEN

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
                           ITEM_TYPE)
                          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                                 A.PERSON_ID,
                                 '141445',
                                 VAR_FROM_TIME,
                                 VAR_TO_TIME,
                                 A.Shift_No,
                                 A.AR_DATE_STR,
                                 A.AR_MONTH_STR,
                                 '4',
                                 'N',
                                 A.DATE_TYPE,
                                 SYSDATE,
                                 A.UNIT,
                                 3
                          FROM AR_DETAIL_LASTMONTH_TEMP A
                         WHERE   A.PERSON_ID = IN_PERSON_ID
                           AND   A.AR_DATE_STR = IN_AR_DATE_STR
                           AND   A.ITEM_NO ='141439' AND rownum= 1  ; --正常出勤
                         END IF ;
                      IF   VAR_ZHENGCHANG >= 8 AND VAR_ZAOTUI > 0  THEN
                      SELECT   (4-VAR_ZAOTUI/60)  INTO VAR_QUANTITY FROM dual;
                      IF VAR_QUANTITY >0 THEN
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
                           ITEM_TYPE)
                          SELECT AR_DETAIL_LASTMONTH_TEMP_SEQ.NEXTVAL,
                                 A.PERSON_ID,
                                 '141445',
                                 VAR_FROM_TIME,
                                 VAR_TO_TIME,
                                 A.Shift_No,
                                 A.AR_DATE_STR,
                                 A.AR_MONTH_STR,
                                 VAR_QUANTITY ,
                                 'N',
                                 A.DATE_TYPE,
                                 SYSDATE,
                                 A.UNIT,
                                 3
                          FROM AR_DETAIL_LASTMONTH_TEMP A
                         WHERE   A.PERSON_ID = IN_PERSON_ID
                           AND   A.AR_DATE_STR = IN_AR_DATE_STR
                           AND   A.ITEM_NO ='141439' AND rownum= 1  ; --正常出勤
                      END IF ;
                    END IF;
                END IF ;


     END IF ;

  END IF;



END AR_DETAIL_LAST_FUNVQINGNIAN;
/

