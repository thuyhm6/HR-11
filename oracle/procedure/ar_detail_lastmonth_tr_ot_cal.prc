CREATE OR REPLACE PROCEDURE "AR_DETAIL_LASTMONTH_TR_OT_CAL" (IN_CPNY_ID     VARCHAR2,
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
    VAR_WORKSHIFTNO VARCHAR2(20);
  VAR_OT_DEDUCT                      NUMBER:=0; -- 加班扣除时间
BEGIN

  /******************************************************************************
       NAME    :    -- AR_DETAIL_TR_OT_CAL
       PURPOSE :    -- TR 法人管理职 周末加班计算逻辑
       NOTES:
       IMPUT   :    --IN_CPNY_ID 法人号 IN_PERSON_ID 员工号, IN_AR_DATE_STR 考勤日期,
       Author  :    -- roby
       CreateDate : -- 2014-9-16 13:38:08
       UpdateDate : -- 函数更改信息（包括作者、时间、更改内容等）

  周末以及法定加班： （ 141445 ,141452 ,141446 ---周末付薪 ， 周末转调休 ， 法定加班）
  管理职：上午加班8:00开始 下午加班13:00开始
  分析：例：上午9点来 12走 不算加班
        上午9来 下午15走
        计算从13开始 15-13为时常
        下午13以后来就算0加班
    管理职的上限是8小时
   ******************************************************************************/

  SELECT COUNT(P.PERSON_ID)
    INTO VAR_COUNT
    FROM AR_DETAIL_LASTMONTH_TEMP P
   WHERE P.PERSON_ID = IN_PERSON_ID
     AND P.AR_DATE_STR = IN_AR_DATE_STR
     AND P.ITEM_NO IN ('141445', '141452', '141446')
     AND P.QUANTITY > 0; -----周末付薪 ， 周末转调休 ， 法定加班
  VAR_JOB_TYPE_NO :=    GET_JOB_TYPE_CODE_DAILY(IN_AR_DATE_STR,IN_PERSON_ID)   ;
  IF VAR_COUNT > 0 AND VAR_JOB_TYPE_NO='211792' THEN

   SELECT P.NO, P.FROM_TIME, P.TO_TIME
      INTO VAR_PK_NO, VAR_APPLY_START_TIME, VAR_APPLY_END_TIME
      FROM AR_DETAIL_LASTMONTH_TEMP P
     WHERE P.PERSON_ID = IN_PERSON_ID
       AND P.AR_DATE_STR = IN_AR_DATE_STR
       AND P.ITEM_NO IN ('141445', '141452', '141446')
       AND P.QUANTITY > 0
       AND ROWNUM = 1;
/* DBMS_OUTPUT.PUT_LINE('LGETR_OT');
 DBMS_OUTPUT.PUT_LINE('VAR_APPLY_START_TIME: ' || TO_CHAR(VAR_APPLY_START_TIME,'YYYY-MM-DD HH24:MI:SS'));

 DBMS_OUTPUT.PUT_LINE('VAR_APPLY_END_TIME: ' || TO_CHAR(VAR_APPLY_END_TIME,'YYYY-MM-DD HH24:MI:SS'));

 DBMS_OUTPUT.PUT_LINE('IN_IN_TIME: ' || TO_CHAR(IN_IN_TIME,'YYYY-MM-DD HH24:MI:SS'));

 DBMS_OUTPUT.PUT_LINE('IN_OUT_TIME: ' || TO_CHAR(IN_OUT_TIME,'YYYY-MM-DD HH24:MI:SS'));
 DBMS_OUTPUT.PUT_LINE('LGETR_OT');
*/
  IF IN_IN_TIME > to_date(IN_AR_DATE_STR||'13:00:00','YYYY/MM/DD HH24:mi:ss')THEN
     DELETE FROM AR_DETAIL_LASTMONTH_TEMP WHERE no=VAR_PK_NO;
                  RETURN ;
  END IF;
  IF to_char(VAR_APPLY_START_TIME,'HH24MI') ='0800'
    THEN
         IF  IN_IN_TIME > VAR_APPLY_START_TIME THEN
           --真实进门时间>申请时间
               IF  to_char(VAR_APPLY_END_TIME,'HH24MI') >'1300' THEN
                  VAR_JISUAN_START_TIME := to_date(IN_AR_DATE_STR||'13:00:00','YYYY/MM/DD HH24:mi:ss');
               ELSE
                  DELETE FROM AR_DETAIL_LASTMONTH_TEMP WHERE no=VAR_PK_NO;
                  RETURN ;
               END  IF ;
         ELSE
              VAR_JISUAN_START_TIME:= VAR_APPLY_START_TIME;

         END IF ;
     END IF ;
 if to_char(VAR_APPLY_START_TIME,'HH24MI') ='1300' then
     IF  IN_IN_TIME > VAR_APPLY_START_TIME THEN
           --真实进门时间>申请时间 下午加班超过13点来的 无效
            DELETE FROM AR_DETAIL_LASTMONTH_TEMP WHERE no=VAR_PK_NO;
            RETURN ;

         ELSE
              VAR_JISUAN_START_TIME:= VAR_APPLY_START_TIME;

         END IF ;

  END IF;
  IF IN_OUT_TIME <= VAR_APPLY_END_TIME THEN
    VAR_JISUAN_END_TIME :=IN_OUT_TIME;
  ELSE
      VAR_JISUAN_END_TIME :=VAR_APPLY_END_TIME;
  END IF ;
--DBMS_OUTPUT.PUT_LINE('VAR_JISUAN_END_TIME: ' || TO_CHAR(VAR_JISUAN_END_TIME,'YYYY-MM-DD HH24:MI:SS'));
---DBMS_OUTPUT.PUT_LINE('VAR_JISUAN_START_TIME: ' || TO_CHAR(VAR_JISUAN_START_TIME,'YYYY-MM-DD HH24:MI:SS'));
  VAR_WORKSHIFTNO := GET_EMP_WORKSHIFTNO ( IN_PERSON_ID ,IN_AR_DATE_STR , IN_CPNY_ID );
  VAR_OT_DEDUCT:=GET_SHENGCHAN_OT_DEDUCT (VAR_JISUAN_START_TIME,
                                           VAR_JISUAN_END_TIME,
                                           VAR_WORKSHIFTNO,
                                           IN_AR_DATE_STR)  ;
  UPDATE AR_DETAIL_LASTMONTH_TEMP   SET quantity= CASE WHEN ( ( VAR_JISUAN_END_TIME - VAR_JISUAN_START_TIME )* 24 * 60 ) >= 480 THEN  480
                                       ELSE nvl(( ( VAR_JISUAN_END_TIME - VAR_JISUAN_START_TIME)* 24 * 60 - VAR_OT_DEDUCT ),0) END
  WHERE no=VAR_PK_NO;

 END IF;

END AR_DETAIL_LASTMONTH_TR_OT_CAL;
/

