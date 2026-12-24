CREATE OR REPLACE PROCEDURE "AR_DETAIL_PN_OT_CAL" (IN_CPNY_ID     VARCHAR2,
                                                IN_PERSON_ID   VARCHAR2,
                                                IN_AR_DATE_STR VARCHAR2,
                                                IN_IN_TIME     DATE,
                                                IN_OUT_TIME    DATE)

AUTHID CURRENT_USER IS
  VAR_COUNT            INT; --记数
  VAR_PK_NO            VARCHAR2(12);
  VAR_APPLY_START_TIME DATE;
  VAR_APPLY_END_TIME   DATE;
  VAR_JISUAN_START_TIME   DATE;
  VAR_JISUAN_END_TIME   DATE;
  VAR_JOB_TYPE_NO VARCHAR2(12);
  VAR_IWEEK      VARCHAR2(12);
  VAR_TYPEID      VARCHAR2(12);

BEGIN

  /******************************************************************************
       NAME    :    -- AR_DETAIL_PN_OT_CAL
       PURPOSE :    --PN人管理职 周末加班计算逻辑
       NOTES:
       IMPUT   :    --IN_CPNY_ID 法人号 IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
       Author  :    -- roby
       CreateDate : -- 2014-9-18 13:38:08
       UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  周末以及法定加班： （ 141445 ,141452 ,141446 ---周末付薪 ， 周末转调休 ， 法定加班）

   管理职 :周六加班 有三个段：8:00-17:00 8:00-12：00 8:00-19:30 进门卡晚于8点 全部作废
                  如果早下班 按照半天计算 不足半天 为0

  管理职：周日、节假日加班：8:00-12:00 8:00-17：00 13:00-17:00 不足按半天为单位计算，不够半天算弃权

  ******************************************************************************/

  SELECT COUNT(P.PERSON_ID)
    INTO VAR_COUNT
    FROM AR_DETAIL_TEMP P
   WHERE P.PERSON_ID = IN_PERSON_ID
     AND P.AR_DATE_STR = IN_AR_DATE_STR
     AND P.ITEM_NO IN ('141445', '141452', '141446')
     AND P.QUANTITY > 0; -----周末付薪 ， 周末转调休 ， 法定加班
  VAR_JOB_TYPE_NO :=    GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,IN_PERSON_ID)   ;
  IF VAR_COUNT > 0 AND VAR_JOB_TYPE_NO='211792' THEN

     SELECT P.NO, P.FROM_TIME, P.TO_TIME
      INTO VAR_PK_NO, VAR_APPLY_START_TIME, VAR_APPLY_END_TIME
      FROM AR_DETAIL_TEMP P
     WHERE P.PERSON_ID = IN_PERSON_ID
       AND P.AR_DATE_STR = IN_AR_DATE_STR
       AND P.ITEM_NO IN ('141445', '141452', '141446')
       AND P.QUANTITY > 0
       AND ROWNUM = 1;

     SELECT T.TYPEID, T.IWEEK INTO VAR_TYPEID , VAR_IWEEK
          FROM AR_CALENDER T
         WHERE  T.DDATE = TO_DATE(IN_AR_DATE_STR, 'YYYY/MM/DD')
           AND T.CPNY_ID =IN_CPNY_ID;
   IF VAR_TYPEID ='1442' OR VAR_IWEEK='0'THEN
     ---节假 周日
        IF   VAR_APPLY_START_TIME =  to_date(IN_AR_DATE_STR||'08:00:00','YYYY/MM/DD HH24:mi:ss')
             AND VAR_APPLY_END_TIME  = to_date(IN_AR_DATE_STR||'12:00:00','YYYY/MM/DD HH24:mi:ss')
        THEN --8:00  --12:00
          IF ( IN_IN_TIME <=  VAR_APPLY_START_TIME AND  IN_OUT_TIME >= VAR_APPLY_END_TIME ) THEN
              UPDATE AR_DETAIL_TEMP   SET quantity=  240 WHERE no=VAR_PK_NO;
              RETURN ;
          ELSE
               DELETE FROM AR_DETAIL_TEMP WHERE no=VAR_PK_NO;
               RETURN ;
          END IF ;

        END IF ;

         IF   VAR_APPLY_START_TIME =  to_date(IN_AR_DATE_STR||'08:00:00','YYYY/MM/DD HH24:mi:ss')
             AND VAR_APPLY_END_TIME  = to_date(IN_AR_DATE_STR||'17:00:00','YYYY/MM/DD HH24:mi:ss')
        THEN --8:00  --17:00
          IF ( IN_IN_TIME <=  VAR_APPLY_START_TIME AND  IN_OUT_TIME >= VAR_APPLY_END_TIME ) THEN
              UPDATE AR_DETAIL_TEMP   SET quantity=  480 WHERE no=VAR_PK_NO;
              RETURN ;
          ELSE
              DELETE FROM AR_DETAIL_TEMP WHERE no=VAR_PK_NO;
              RETURN ;
          END IF ;

        END IF ;

        IF   VAR_APPLY_START_TIME =  to_date(IN_AR_DATE_STR||'13:00:00','YYYY/MM/DD HH24:mi:ss')
             AND VAR_APPLY_END_TIME  = to_date(IN_AR_DATE_STR||'17:00:00','YYYY/MM/DD HH24:mi:ss')
        THEN --13:00  --17:00
          IF ( IN_IN_TIME <=  VAR_APPLY_START_TIME AND  IN_OUT_TIME >= VAR_APPLY_END_TIME ) THEN
              UPDATE AR_DETAIL_TEMP   SET quantity=  240 WHERE no=VAR_PK_NO;
              RETURN ;
          ELSE
              DELETE FROM AR_DETAIL_TEMP WHERE no=VAR_PK_NO;
              RETURN ;
          END IF ;

        END IF ;

        IF   VAR_APPLY_START_TIME =  to_date(IN_AR_DATE_STR||'09:00:00','YYYY/MM/DD HH24:mi:ss')
             AND VAR_APPLY_END_TIME  = to_date(IN_AR_DATE_STR||'18:30:00','YYYY/MM/DD HH24:mi:ss')
        THEN --09:00  --18:30
          IF ( IN_IN_TIME <=  VAR_APPLY_START_TIME AND  IN_OUT_TIME >= VAR_APPLY_END_TIME ) THEN
              UPDATE AR_DETAIL_TEMP   SET quantity=  480 WHERE no=VAR_PK_NO;
              RETURN ;
          ELSE
              DELETE FROM AR_DETAIL_TEMP WHERE no=VAR_PK_NO;
              RETURN ;
          END IF ;

        END IF ;
   ELSE

  --    DBMS_OUTPUT.PUT_LINE('PNzhouliu IN_IN_TIME' || to_char(IN_IN_TIME,'yyyy-mm-dd HH24:MI:SS'));
    --  DBMS_OUTPUT.PUT_LINE('PNzhouliu: IN_OUT_TIME ' || to_char(IN_OUT_TIME,'yyyy-mm-dd HH24:MI:SS'));
   --    DBMS_OUTPUT.PUT_LINE('PNzhouliu IN_IN_TIME' || to_char(IN_IN_TIME,'yyyy-mm-dd HH24:MI:SS'));
   --   DBMS_OUTPUT.PUT_LINE('PNzhouliu: VAR_APPLY_END_TIME ' || to_char(VAR_APPLY_END_TIME,'yyyy-mm-dd HH24:MI:SS'));

     ---周六
      IF   IN_IN_TIME > to_date(IN_AR_DATE_STR||'08:00:00','YYYY/MM/DD HH24:mi:ss')   THEN
          DELETE FROM AR_DETAIL_TEMP WHERE no=VAR_PK_NO;
                  RETURN ;
      END IF ;

      IF IN_OUT_TIME >  to_date(IN_AR_DATE_STR||'12:00:00','YYYY/MM/DD HH24:mi:ss')
        AND VAR_APPLY_END_TIME >= to_date(IN_AR_DATE_STR||'12:00:00','YYYY/MM/DD HH24:mi:ss')
      THEN
            UPDATE AR_DETAIL_TEMP   SET quantity=  240 WHERE no=VAR_PK_NO;
      END IF ;
      IF IN_OUT_TIME >=  to_date(IN_AR_DATE_STR||'17:00:00','YYYY/MM/DD HH24:mi:ss')
        AND VAR_APPLY_END_TIME >= to_date(IN_AR_DATE_STR||'17:00:00','YYYY/MM/DD HH24:mi:ss')
      THEN
            UPDATE AR_DETAIL_TEMP   SET quantity=  480 WHERE no=VAR_PK_NO;
      END IF ;
      IF IN_OUT_TIME >=  to_date(IN_AR_DATE_STR||'19:30:00','YYYY/MM/DD HH24:mi:ss')
        AND VAR_APPLY_END_TIME >= to_date(IN_AR_DATE_STR||'19:30:00','YYYY/MM/DD HH24:mi:ss')
      THEN
            UPDATE AR_DETAIL_TEMP   SET quantity=  600 WHERE no=VAR_PK_NO;
      END IF ;
   END IF;

 END IF;

END AR_DETAIL_PN_OT_CAL;
/

